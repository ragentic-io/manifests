defmodule ManifestsWeb.ItemsLiveTest do
  use ManifestsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Manifests.{Catalog, CatalogFixture}

  @moduletag :tmp_dir

  setup %{tmp_dir: tmp} do
    CatalogFixture.write_items!(tmp, [
      %{
        id: "diagram-designer",
        version: "1.0.0",
        title: "Diagram designer",
        categories: ["design"]
      },
      %{
        id: "weather-note",
        version: "1.0.0",
        title: "Weather note",
        categories: ["home"]
      },
      %{
        id: "design-team",
        version: "1.0.0",
        kind: "Team",
        title: "Design team",
        categories: ["design"]
      }
    ])

    {:ok, _} = Catalog.import_dir(tmp)
    :ok
  end

  test "lists the items grouped by kind with a count", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    assert has_element?(view, "#items-count", "3")
    assert has_element?(view, "#item-groups #items-Agent")
    assert has_element?(view, "#item-groups #items-Team")
    assert has_element?(view, "#item-diagram-designer")
    assert has_element?(view, "#item-weather-note")
    assert has_element?(view, "#item-design-team")
    assert has_element?(view, "#items-search")
    assert has_element?(view, "#items-kinds")
    assert has_element?(view, "#items-filters")
    assert has_element?(view, "#items-filters-phone")
    refute has_element?(view, "#items-clear")
    refute has_element?(view, "#items-empty")
    refute has_element?(view, "#items-error")
  end

  test "searching patches the URL and narrows the list", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view |> form("#items-search", %{"q" => "weather"}) |> render_change()
    assert_patch(view, ~p"/?#{[q: "weather"]}")

    assert has_element?(view, "#items-count", "1")
    assert has_element?(view, "#item-weather-note")
    refute has_element?(view, "#item-diagram-designer")
    refute has_element?(view, "#item-design-team")
    assert has_element?(view, "#items-clear")
  end

  test "a search with no match shows the empty state", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view |> form("#items-search", %{"q" => "zzzzqqqq"}) |> render_change()
    assert_patch(view, ~p"/?#{[q: "zzzzqqqq"]}")

    assert has_element?(view, "#items-empty")
    assert has_element?(view, "#items-count", "0")
    refute has_element?(view, "#item-weather-note")
  end

  test "a kind tab narrows to that kind", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/")

    view |> element("#items-kinds a[href='/?kind=Team']") |> render_click()
    assert_patch(view, ~p"/?#{[kind: "Team"]}")

    assert has_element?(view, "#items-count", "1")
    assert has_element?(view, "#item-design-team")
    refute has_element?(view, "#item-diagram-designer")
    assert has_element?(view, "#items-clear")
  end

  test "the clear button returns to the full list", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/?#{[q: "weather"]}")
    assert has_element?(view, "#items-count", "1")

    view |> element("#items-clear") |> render_click()
    assert_patch(view, ~p"/")

    assert has_element?(view, "#items-count", "3")
    assert has_element?(view, "#item-diagram-designer")
    refute has_element?(view, "#items-clear")
  end
end
