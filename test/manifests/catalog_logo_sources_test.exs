defmodule Manifests.CatalogLogoSourcesTest do
  use ExUnit.Case, async: true

  alias Manifests.CatalogTools.Catalog
  alias Manifests.Items
  alias Manifests.Items.RagenticSources

  @root Path.expand("../../catalog", __DIR__)
  @annotation "ragentic.io/logo"

  test "authored YAML and installed connectors agree with the reviewed logo inventory" do
    c = Catalog.new(@root)
    logos = c |> Catalog.path("sources/catalog-logos.json") |> File.read!() |> JSON.decode!()
    items = MapSet.new(Items.ids(c))

    # The regular build starts at item.json and manifests.yaml, after source import.
    branded =
      for path <- RagenticSources.files(c), reduce: [] do
        ids ->
          {:ok, [source]} = YamlElixir.read_all_from_string(File.read!(path))
          id = Map.fetch!(source, "id")
          expected = Map.fetch(logos[id] || %{}, "url")
          assert Map.fetch(source, "logo") == expected, "#{path}: stale listing logo"
          check_annotations(source, expected, path)

          if expected == :error do
            ids
          else
            assert MapSet.member?(items, id), "#{path}: missing imported item"
            installed = Items.load(c, id)
            assert installed["item"]["kind"] == source["kind"]
            assert Map.fetch(installed["item"], "logo") == expected
            assert installed["provenance"]["path"] == "catalog/" <> Path.relative_to(path, @root)
            check_annotations(installed, expected, "items/#{id}/manifests.yaml")
            [id | ids]
          end
      end

    # An omitted source, duplicate ID or renamed listing must not silently drop coverage.
    expected_ids = Enum.filter(Map.keys(logos), &MapSet.member?(items, &1))
    assert Enum.sort(branded) == Enum.sort(expected_ids)
  end

  defp check_annotations(payload, logo, path) do
    kind = get_in(payload, ["item", "kind"]) || payload["kind"]
    expected = if kind == "Connector", do: logo, else: :error
    manifests = Map.fetch!(payload, "manifests")
    if expected != :error, do: assert(manifests != [], "#{path}: missing Connector")

    for doc <- manifests do
      annotations = get_in(doc, ["metadata", "annotations"]) || %{}
      if expected != :error, do: assert(doc["kind"] == "Connector", path)
      assert Map.fetch(annotations, @annotation) == expected, "#{path}: check #{@annotation}"
    end
  end
end
