defmodule ManifestsWeb.CatalogLogosTest do
  use ManifestsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Manifests.{Catalog, CatalogFixture}

  @moduletag :tmp_dir
  @app_logo "https://manifests.ragentic.io/assets/catalog-logos/pay.png"
  @item_logo "https://manifests.ragentic.io/assets/catalog-logos/tasks.png"

  test "app cards and headers keep the monogram under the optional image", %{
    conn: conn,
    tmp_dir: tmp
  } do
    CatalogFixture.write!(tmp, [
      %{id: "pay", version: "1.0.0", title: "Connection to pay", logo: @app_logo},
      %{id: "weather", version: "1.0.0", title: "Connection to weather", catalog: "draft"}
    ])

    assert {:ok, _} = Catalog.import_dir(tmp)
    {:ok, browse, _} = live(conn, ~p"/apps")
    {:ok, pay, _} = live(conn, ~p"/apps/pay?version=latest")
    {:ok, weather, _} = live(conn, ~p"/apps/weather?version=latest")

    for {view, scope} <- [{browse, "a[href^='/apps/pay']"}, {pay, "#main header"}] do
      assert has_element?(view, "#{scope} span[aria-hidden='true']", "P")
      assert_overlay(view, "#{scope} span[aria-hidden='true']", @app_logo)
    end

    for {view, scope} <- [{browse, "a[href^='/apps/weather']"}, {weather, "#main header"}] do
      assert has_element?(view, "#{scope} span[aria-hidden='true']", "W")
      refute has_element?(view, "#{scope} img")
    end
  end

  test "item cards and headers keep the kind icon under the optional image", %{
    conn: conn,
    tmp_dir: tmp
  } do
    connector = %{
      "apiVersion" => "ragentic.io/v1",
      "kind" => "Connector",
      "metadata" => %{
        "name" => "tasks",
        "namespace" => "ops",
        "annotations" => %{"ragentic.io/logo" => @item_logo}
      },
      "spec" => %{"type" => "app", "description" => "Task tracker"}
    }

    CatalogFixture.write_items!(tmp, [
      %{
        id: "tasks",
        version: "1.0.0",
        kind: "Connector",
        logo: @item_logo,
        tiers: %{},
        manifests: [connector]
      },
      %{id: "note", version: "1.0.0", kind: "Agent"}
    ])

    assert {:ok, _} = Catalog.import_dir(tmp)
    {:ok, browse, _} = live(conn, ~p"/")
    {:ok, tasks, _} = live(conn, ~p"/items/tasks")
    {:ok, note, _} = live(conn, ~p"/items/note")

    for {view, scope} <- [{browse, "#item-tasks"}, {tasks, "#item-header"}] do
      assert_overlay(view, "#{scope} [aria-hidden='true'] > .hero-puzzle-piece", @item_logo)
    end

    for {view, scope} <- [{browse, "#item-note"}, {note, "#item-header"}] do
      assert has_element?(view, "#{scope} [aria-hidden='true'] > .hero-user")
      refute has_element?(view, "#{scope} img")
    end
  end

  # On a load error only the image removes itself, leaving its previous sibling visible.
  defp assert_overlay(view, fallback, url) do
    selector =
      "#{fallback} + img[src='#{url}'][alt=''][loading='lazy']" <>
        "[referrerpolicy='no-referrer'][onerror='this.remove()']"

    assert has_element?(view, selector)
  end
end
