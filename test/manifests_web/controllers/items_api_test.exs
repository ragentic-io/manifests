defmodule ManifestsWeb.ItemsApiTest do
  use ManifestsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Manifests.{Catalog, CatalogFixture}

  @moduletag :tmp_dir

  setup %{tmp_dir: tmp} do
    CatalogFixture.write!(tmp, [%{id: "pay", version: "1.0.0", categories: ["finance"]}])

    CatalogFixture.write_items!(tmp, [
      %{
        id: "diagram-designer",
        version: "1.0.0",
        provides: ["agent-label:diagrams.ragentic.io/designer"],
        labels: %{"origin" => "ragentic", "domain" => "software-engineering"}
      },
      %{
        id: "agency-team-design",
        version: "1.1.0",
        kind: "Team",
        title: "Design team",
        publisher: "agency-agents",
        labels: %{
          "origin" => "agency-agents",
          "domain" => "software-engineering",
          "role" => "architect"
        },
        categories: ["design"],
        tiers: %{
          "design-lead" => %{"tier" => "large", "tools" => true},
          "ui" => %{"tier" => "medium", "vision" => true}
        }
      }
    ])

    {:ok, _} = Catalog.import_dir(tmp)
    %{dir: tmp}
  end

  test "the plain items index and bundles are served byte for byte", %{conn: conn, dir: dir} do
    assert response(get(conn, "/v1/items-index.json"), 200) ==
             File.read!(Path.join(dir, "items-index.json"))

    [file | _] = File.ls!(Path.join(dir, "item-bundles"))
    conn = get(build_conn(), "/v1/item-bundles/#{Path.rootname(file)}")
    assert response(conn, 200) == File.read!(Path.join([dir, "item-bundles", file]))
    assert json_response(get(build_conn(), "/v1/item-bundles/#{String.duplicate("0", 64)}"), 404)

    # app bundles and item bundles never answer for each other
    assert json_response(get(build_conn(), "/v1/bundles/#{Path.rootname(file)}"), 404)
  end

  test "search and filter items by kind, category, publisher and tier", %{conn: conn} do
    assert %{"total" => 2, "items" => items} = json_response(get(conn, "/api/v1/items"), 200)
    assert Enum.map(items, & &1["id"]) == ["diagram-designer", "agency-team-design"]

    ids = fn query ->
      json_response(get(build_conn(), "/api/v1/items?" <> query), 200)["items"]
      |> Enum.map(& &1["id"])
    end

    assert ids.("kind=Team") == ["agency-team-design"]
    assert ids.("category=design") == ["agency-team-design"]
    assert ids.("publisher=ragentic") == ["diagram-designer"]
    assert ids.("tier=medium") == ["agency-team-design"]
    assert ids.("tier=large%2Btools") |> Enum.sort() == ["agency-team-design", "diagram-designer"]
    assert ids.("q=diagram") == ["diagram-designer"]
  end

  test "fielded facets intersect and apply before paging", %{conn: conn} do
    assert %{
             "total" => 1,
             "items" => [%{"id" => "agency-team-design", "labels" => %{"role" => "architect"}}],
             "facets" => %{"labels" => %{"domain" => %{"software-engineering" => 2}}}
           } =
             json_response(
               get(conn, "/api/v1/items", %{
                 "label" => ["origin=ragentic", "origin=agency-agents", "role=architect"],
                 "selector" => "domain in (software-engineering,model-serving),!vendor",
                 "limit" => "1"
               }),
               200
             )

    assert %{"total" => 1, "items" => [%{"id" => "diagram-designer"}]} =
             json_response(
               get(build_conn(), "/api/v1/items", %{"selector" => "role!=architect"}),
               200
             )

    assert %{"error" => _} =
             json_response(get(build_conn(), "/api/v1/items", %{"selector" => "role in ("}), 422)
  end

  test "an item shows its manifests and models; versions and bundle", %{conn: conn} do
    body = json_response(get(conn, "/api/v1/items/agency-team-design"), 200)
    assert body["item"]["kind"] == "Team"
    assert body["item"]["install"] == "ragentic install agency-team-design"
    assert %{"design-lead" => %{"tier" => "large"}} = body["payload"]["models"]
    assert length(body["payload"]["manifests"]) == 2

    assert %{"versions" => [%{"version" => "1.1.0", "listed" => true}]} =
             json_response(get(build_conn(), "/api/v1/items/agency-team-design/versions"), 200)

    conn = get(build_conn(), "/api/v1/items/diagram-designer/bundle")

    assert %{"kind" => "item", "id" => "diagram-designer"} =
             Jason.decode!(response(conn, 200))

    assert json_response(get(build_conn(), "/api/v1/items/nope"), 404)
  end

  test "a newer index unlists items it no longer names", %{dir: dir} do
    CatalogFixture.write_items!(dir, [%{id: "diagram-designer", version: "1.0.1"}])
    {:ok, _} = Catalog.import_dir(dir, sequence: 2)

    assert %{"items" => [%{"id" => "diagram-designer", "version" => "1.0.1"}]} =
             json_response(get(build_conn(), "/api/v1/items"), 200)

    assert json_response(get(build_conn(), "/api/v1/items/agency-team-design"), 404)
    assert json_response(get(build_conn(), "/api/v1/items/agency-team-design/bundle"), 404)

    assert %{"versions" => [%{"version" => "1.1.0", "listed" => false}]} =
             json_response(get(build_conn(), "/api/v1/items/agency-team-design/versions"), 200)

    # and an older one never brings them back
    CatalogFixture.write_items!(
      dir,
      [%{id: "agency-team-design", version: "1.1.0", kind: "Agent"}]
    )

    {:ok, _} = Catalog.import_dir(dir, sequence: 1)

    assert %{"total" => 1, "items" => [%{"id" => "diagram-designer"}]} =
             json_response(get(build_conn(), "/api/v1/items"), 200)
  end

  test "the home page lists items by kind and filters by origin and kind", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/")
    assert has_element?(view, "#items-Agent #item-diagram-designer")
    assert has_element?(view, "#items-Team #item-agency-team-design")

    view |> element(~s(#items-filters [aria-label="From: The Agency"])) |> render_click()
    assert_patch(view, "/?label[]=origin%3Dagency-agents")
    refute has_element?(view, "#item-diagram-designer")
    assert has_element?(view, "#item-agency-team-design")

    assert has_element?(
             view,
             ~s(#items-filters [aria-label="From: The Agency"][aria-pressed=true])
           )

    view |> element("#items-clear") |> render_click()
    assert has_element?(view, "#item-diagram-designer")

    view |> element("#items-kinds a", "Teams") |> render_click()
    assert_patch(view, "/?kind=Team")
    refute has_element?(view, "#item-diagram-designer")
    assert has_element?(view, "#item-agency-team-design")
    assert has_element?(view, ~s(#items-kinds a[aria-current=true]), "Teams")
  end

  test "a search with no match says so, and a bad selector says why", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/items?q=zeppelin")
    assert has_element?(view, "#items-empty")
    refute has_element?(view, "#item-diagram-designer")

    {:ok, view, _} = live(conn, ~p"/?selector=origin+in+(")
    assert has_element?(view, "#items-problem")
    assert has_element?(view, "#side-selector [role=alert]")
  end

  test "an item's page says what it installs, what it needs and how to install it", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/items/agency-team-design")

    assert has_element?(view, "#item-header h1", "Design team")
    assert has_element?(view, "#item-installs li", "design-lead")
    assert has_element?(view, "#item-needs", "large model")
    assert has_element?(view, "#item-publisher", "MIT")
    assert has_element?(view, ~s(#copy-install[data-copy="ragentic install agency-team-design"]))
    assert html =~ "Review the plan"

    {:ok, view, _} = live(conn, ~p"/items/nope")
    assert has_element?(view, "#item-missing")
  end
end
