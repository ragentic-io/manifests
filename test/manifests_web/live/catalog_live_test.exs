defmodule ManifestsWeb.CatalogLiveTest do
  use ManifestsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Manifests.{Catalog, CatalogFixture}

  @moduletag :tmp_dir

  setup %{tmp_dir: tmp} do
    now = System.system_time(:second)

    {:ok, _} =
      Catalog.import_dir(
        CatalogFixture.write!(
          Path.join(tmp, "a"),
          [%{id: "pay", version: "1.0.0", categories: ["finance"], not_before: now - 600}],
          sequence: 1
        )
      )

    {:ok, _} =
      Catalog.import_dir(
        CatalogFixture.write!(
          Path.join(tmp, "b"),
          [
            %{
              id: "pay",
              version: "1.1.0",
              title: "Pay Co",
              categories: ["finance"],
              operations: [
                {"get", "/charges", "ListCharges"},
                {"post", "/charges", "CreateCharge"}
              ]
            },
            %{id: "tube", version: "2.0.0", catalog: "draft", categories: ["media"]}
          ],
          sequence: 2
        )
      )

    :ok
  end

  test "search and label filters live in the URL", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/apps?labels=category:media")
    assert has_element?(view, "#catalog-count", "application")
    assert html =~ ~r/>1<\/span>\s*application/
    assert has_element?(view, "a[href^='/apps/tube']")
    refute has_element?(view, "a[href^='/apps/pay']")

    view |> element("form[role=search]") |> render_change(%{"q" => "charge"})
    assert_patch(view, "/apps?labels=category%3Amedia&q=charge")
    assert has_element?(view, "#catalog-empty")

    {:ok, view, _} = live(conn, ~p"/apps?q=charge")
    assert has_element?(view, "a[href^='/apps/pay']")
  end

  test "operation counts are pluralised and categories show their titles", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/apps?labels=category:finance")

    assert has_element?(view, "a[href^='/apps/pay']", "2 operations")
    refute has_element?(view, "a[href^='/apps/pay']", "1 operations")
    assert has_element?(view, "details", "Finance & payments")
    refute has_element?(view, "a[aria-label='Remove category:finance']", "finance")

    {:ok, view, _html} = live(conn, ~p"/apps/pay?version=latest")
    assert has_element?(view, "ul[aria-label=Labels]", "Finance & payments")
    assert has_element?(view, "header", "2 operations")
  end

  test "a single operation is not pluralised", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/apps")

    assert has_element?(view, "a[href^='/apps/tube']", "1 operation")
    refute has_element?(view, "a[href^='/apps/tube']", "1 operations")
  end

  test "fielded selectors intersect with legacy label chips", %{conn: conn} do
    {:ok, view, _} = live(conn, ~p"/apps?labels=auth:static_bearer")

    view
    |> element("#catalog-label-selector")
    |> render_submit(%{"selector" => "category in (finance,security),protocol=openapi"})

    assert has_element?(view, "a[href^='/apps/pay']")
    refute has_element?(view, "a[href^='/apps/tube']")
  end

  test "a manifest link without a version is rewritten to latest", %{conn: conn} do
    assert {:error, {:live_redirect, %{to: "/apps/pay?version=latest"}}} =
             live(conn, ~p"/apps/pay")

    {:ok, _view, html} = live(conn, ~p"/apps/pay?version=latest")
    assert html =~ "Pay Co"
    refute html =~ "The latest is"
  end

  test "an older version, a tab and an operation can be deep-linked", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/apps/pay?version=1.0.0&tab=versions")
    assert html =~ "The latest is"
    assert has_element?(view, "[role=tab][aria-selected=true]", "Versions")

    {:ok, view, html} = live(conn, ~p"/apps/pay?version=latest&op=operation:post:/charges")
    assert html =~ "CreateCharge"
    assert has_element?(view, "[role=tab][aria-selected=true]", "Operations")

    view |> element("form[phx-change=version]") |> render_change(%{"version" => "1.0.0"})
    assert_patch(view)
    assert render(view) =~ "The latest is"
  end

  test "retired applications' current pages return 404 and archived pages remain available", %{
    conn: conn,
    tmp_dir: tmp
  } do
    dir =
      CatalogFixture.write!(Path.join(tmp, "retired"), [
        %{id: "tube", version: "2.0.0", catalog: "draft"}
      ])

    assert {:ok, _} = Catalog.import_dir(dir, sequence: 2)

    assert_error_sent 404, fn -> get(conn, ~p"/apps/pay?version=latest") end
    assert_error_sent 404, fn -> get(build_conn(), ~p"/apps/pay") end

    {:ok, view, _} = live(build_conn(), ~p"/apps/pay?version=1.0.0")
    assert has_element?(view, "#application-retired")
    refute has_element?(view, ~s(#version-picker option[value="latest"]))
  end

  test "unknown apps and versions fall back", %{conn: conn} do
    assert {:error, {:live_redirect, %{to: "/apps?q=nope"}}} =
             live(conn, ~p"/apps/nope?version=latest")

    assert {:error, {:live_redirect, %{to: to}}} = live(conn, ~p"/apps/pay?version=9.9.9")
    assert to =~ "version=latest"
  end

  test "an old catalog link at the root goes to the application catalog", %{conn: conn} do
    assert {:error, {:live_redirect, %{to: to}}} = live(conn, ~p"/?labels=category:media&q=tube")
    assert to == "/apps?labels=category%3Amedia&q=tube"
  end

  test "download counts and the first import date update live", %{conn: conn} do
    {:ok, view, html} = live(conn, ~p"/apps/pay?version=latest")
    assert html =~ "first imported"

    assert view |> element("#latest-release") |> render() =~
             Calendar.strftime(Date.utc_today(), "%Y-%m-%d")

    assert view |> element("#downloads-total") |> render() =~ ~r/>\s*0\s*</

    {:ok, _, latest} = Manifests.Registry.Lookup.resolve("pay", "latest")
    Manifests.Analytics.record("pay", latest.digest)
    Manifests.Analytics.record("pay", latest.digest)

    assert view |> element("#downloads-total") |> render() =~ ~r/>\s*2\s*</
    assert view |> element("#downloads-version") |> render() =~ ~r/>\s*2\s*</
    assert has_element?(view, "#downloads-daily rect title", ": 2")
    assert has_element?(view, "#downloads-yearly rect title", "#{Date.utc_today().year}: 2")
  end
end
