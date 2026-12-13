defmodule Manifests.CatalogLogoDigestTest do
  use ExUnit.Case, async: true

  alias Manifests.Catalog.Content
  alias Manifests.CatalogTools.{Build, Catalog, Json}
  alias Manifests.Items

  @moduletag :tmp_dir
  @catalog Path.expand("../../catalog", __DIR__)
  @replacement "https://manifests.ragentic.io/assets/catalog-logos/replacement.png"

  setup %{tmp_dir: tmp} do
    File.cp!(Path.join(@catalog, "categories.json"), Path.join(tmp, "categories.json"))
    %{catalog: Catalog.new(tmp)}
  end

  test "an app logo changes only the listing index", %{catalog: c} do
    File.mkdir_p!(Catalog.apps_dir(c))
    File.cp_r!(Path.join(@catalog, "apps/adyen"), Catalog.path(c, "apps/adyen"))
    original = Build.plan(c)
    path = Catalog.path(c, "apps/adyen/MANIFEST.md")
    {listing, body} = Catalog.parse_front_matter(File.read!(path))
    {index, _, _} = Catalog.catalog!(Json.fetch!(listing, "catalog"))
    changed = Map.put(Json.plain(listing), "logo", @replacement)
    File.write!(path, Catalog.front_matter(changed) <> body)

    updated = Build.plan(c)
    refute entry(original, index)["logo"] == @replacement
    assert entry(updated, index) == Map.put(entry(original, index), "logo", @replacement)
    assert Map.delete(updated, index) == Map.delete(original, index)
  end

  test "an installed connector includes both logo fields in the hashed bytes", %{catalog: c} do
    payload = Items.load(Catalog.new(@catalog), "asana-tasks")
    Items.write!(c, payload)
    original = entry(Build.plan(c), "items-index.json")

    [doc] = payload["manifests"]
    changed = put_in(doc, ["metadata", "annotations", "ragentic.io/logo"], @replacement)
    payload = put_in(payload, ["item", "logo"], @replacement)
    Items.write!(c, %{payload | "manifests" => [changed]})

    updated = Build.plan(c)
    entry = entry(updated, "items-index.json")
    assert entry["logo"] == @replacement
    assert entry["digest"] != original["digest"]
    bytes = Map.fetch!(updated, "item-bundles/#{entry["digest"]}.json")
    assert {:ok, bundle} = Content.bundle(bytes, entry, "item", "id")
    assert bundle["item"]["logo"] == @replacement
    assert bundle["manifests"] == [changed]
  end

  defp entry(plan, index) do
    %{"entries" => [entry]} = JSON.decode!(Map.fetch!(plan, index))
    entry
  end
end
