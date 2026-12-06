defmodule ManifestsWeb.ItemLiveTest do
  use ManifestsWeb.ConnCase, async: true
  import Phoenix.LiveViewTest
  alias Manifests.Catalog
  alias Manifests.Catalog.Content
  alias Manifests.CatalogFixture

  @moduletag :tmp_dir

  setup %{tmp_dir: tmp} do
    File.mkdir_p!(Path.join(tmp, "item-bundles"))

    payloads = [
      payload("weather-note", "exercised", %{
        "params" => %{
          "workspace" => %{"default" => "home"},
          "api_key" => %{
            "label" => "Weather key",
            "kind" => "secret",
            "required" => true,
            "help" => "A key from the weather service.",
            "credential" => %{"type" => "api_key_header", "header" => "X-Api-Key"},
            "link" => %{"label" => "Get one", "url" => "https://weather.example.com/keys"}
          }
        },
        "requires" => %{
          "services" => [
            %{
              "title" => "Weather service",
              "url" => "https://weather.example.com/docs",
              "why" => "The forecast comes from it."
            }
          ]
        }
      }),
      place_payload(),
      payload("installed-note", "installed", %{}),
      payload("validated-note", "validated", %{})
    ]

    entries =
      for payload <- payloads do
        bytes = Content.encode(payload)
        digest = Content.digest(bytes)
        File.write!(Path.join([tmp, "item-bundles", "#{digest}.json"]), bytes)
        Manifests.Items.index_entry(payload, digest)
      end

    File.write!(
      Path.join(tmp, "items-index.json"),
      Content.encode(%{"kind" => "items_index", "entries" => entries})
    )

    {:ok, _} = Catalog.import_dir(tmp)
    :ok
  end

  defp place_payload do
    base =
      payload("place-note", "exercised", %{
        "params" => %{
          "workspace" => %{"default" => "home"},
          "place" => %{"label" => "Place", "default" => "Wellington"},
          "unit" => %{"label" => "Unit"}
        }
      })

    manifests =
      Enum.map(base["manifests"], fn doc ->
        put_in(doc, ["spec", "description"], "Weather in {{install.place}} in {{ install.unit }}")
      end)

    Map.put(base, "manifests", manifests)
  end

  # the fixture's payload, with the pieces it cannot express added
  defp payload(id, tested, extra_item) do
    base = CatalogFixture.item_payload(%{id: id, version: "1.0.0", title: "Note #{id}"}, 0)

    item =
      base["item"]
      |> Map.merge(extra_item)
      |> Map.put("labels", %{"origin" => "ragentic", "tested" => tested})

    base
    |> Map.put("item", item)
    |> Map.put("rights", %{"license" => "MIT"})
  end

  test "the header, description and install steps", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/weather-note")

    assert has_element?(view, "#item-header", "Note weather-note")
    assert has_element?(view, "#item-description", "The weather-note item.")
    assert has_element?(view, "#item-installs")
    assert has_element?(view, "#item-install")
    assert has_element?(view, "#item-labels")
    refute has_element?(view, "#item-missing")
  end

  test "what it needs lists the secret with its link and the outside service", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/weather-note")

    assert has_element?(view, "#item-needs", "Weather key")
    assert has_element?(view, "#item-needs", "Secret")
    assert has_element?(view, "#item-needs a[href='https://weather.example.com/keys']", "Get one")
    assert has_element?(view, "#item-needs", "Weather service")
    assert has_element?(view, "#item-needs a[href='https://weather.example.com/docs']")
  end

  test "an item with no setup asks only for a model, with no outside link", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/installed-note")

    refute has_element?(view, "#item-needs a[target='_blank']")
    assert has_element?(view, "#item-needs", "model")
    refute has_element?(view, "#item-needs", "Secret")
  end

  test "the publisher and licence", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/weather-note")

    assert has_element?(view, "#item-publisher", "Ragentic")
    assert has_element?(view, "#item-publisher", "MIT")
  end

  test "the manifests are shown as YAML", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/weather-note")

    assert has_element?(view, "#item-manifests")
    assert has_element?(view, "#item-yaml", "kind: Agent")
    assert has_element?(view, "#item-yaml", "weather-note")
  end

  test "placeholders in manifest text show the default or label, the YAML stays as published",
       %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/place-note")

    assert has_element?(view, "#item-installs", "Weather in Wellington in ‹Unit›")
    refute has_element?(view, "#item-installs", "{{install.place}}")
    assert has_element?(view, "#item-yaml", "{{install.place}}")
  end

  test "how far it was tried follows the tested label", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/weather-note")
    assert has_element?(view, "#item-tested", "Installed and run")

    {:ok, view, _html} = live(conn, ~p"/items/installed-note")
    assert has_element?(view, "#item-tested", "Installed, not run live")

    {:ok, view, _html} = live(conn, ~p"/items/validated-note")
    assert has_element?(view, "#item-tested", "Checked, not installed")
    refute has_element?(view, "#item-tested", "Installed and run")
  end

  test "an unknown id shows the missing state", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/items/no-such-item")

    assert has_element?(view, "#item-missing")
    refute has_element?(view, "#item-header")
  end
end
