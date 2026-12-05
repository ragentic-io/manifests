defmodule Manifests.CatalogImportTest do
  use Manifests.DataCase, async: true
  alias Manifests.{Catalog, CatalogFixture, Registry}
  alias Manifests.Registry.Lookup

  @moduletag :tmp_dir

  defp catalog(tmp_dir, name, apps, opts \\ []),
    do: CatalogFixture.write!(Path.join(tmp_dir, name), apps, opts)

  test "imports a verified catalog with labels and search text", %{tmp_dir: tmp} do
    dir =
      catalog(tmp, "v1", [
        %{id: "pay", version: "1.0.0", title: "Pay Co", categories: ["finance"]},
        %{
          id: "tube",
          version: "2.0.0",
          catalog: "draft",
          categories: ["media"],
          operations: [{"post", "/videos", "UploadVideo"}]
        }
      ])

    assert {:ok, [{"index", %{new: 1}}, {"browse_index", %{new: 1}}, {"items_index", :missing}]} =
             Catalog.import_dir(dir)

    pay = Registry.get_manifest!("pay")
    assert pay.title == "Pay Co"
    assert "category:finance" in pay.labels
    assert "catalog:published" in pay.labels
    assert "auth:static_bearer" in pay.labels

    assert ["tube"] == ids(%{labels: ["category:media"]})
    assert ["tube"] == ids(%{q: "uploadvideo"})
    assert ["pay"] == ids(%{q: "finance pay"})
    assert [] == ids(%{labels: ["category:media", "catalog:published"]})
    assert ["pay"] == ids(%{catalog: "published"})

    # Re-importing the same catalog adds nothing.
    assert {:ok, [{"index", %{new: 0}}, {"browse_index", %{new: 0}}, {"items_index", :missing}]} =
             Catalog.import_dir(dir)
  end

  test "keeps every version and resolves latest, a version, or a digest", %{tmp_dir: tmp} do
    {:ok, _} =
      Catalog.import_dir(
        catalog(tmp, "a", [%{id: "pay", version: "1.0.0"}]),
        sequence: 1
      )

    {:ok, _} =
      Catalog.import_dir(catalog(tmp, "b", [%{id: "pay", version: "1.1.0"}]), sequence: 2)

    assert {:error, :version_required} = Lookup.resolve("pay", nil)
    assert {:ok, m, latest} = Lookup.resolve("pay", "latest")
    assert latest.version == "1.1.0" and m.latest_version == "1.1.0"
    assert {:ok, _, old} = Lookup.resolve("pay", "1.0.0")
    assert old.version == "1.0.0"
    assert {:ok, _, by_digest} = Lookup.resolve("pay", "sha256:" <> old.digest)
    assert by_digest.id == old.id
    assert {:error, :version_not_found} = Lookup.resolve("pay", "9.9.9")
    assert {:error, :not_found} = Lookup.resolve("nope", "latest")
    assert ["1.1.0", "1.0.0"] == Enum.map(Lookup.versions("pay"), & &1.version)
  end

  test "an older index never rolls the listing back", %{tmp_dir: tmp} do
    {:ok, _} =
      Catalog.import_dir(catalog(tmp, "new", [%{id: "pay", version: "2.0.0"}]), sequence: 5)

    {:ok, _} =
      Catalog.import_dir(catalog(tmp, "old", [%{id: "pay", version: "1.0.0"}]), sequence: 3)

    assert Registry.get_manifest!("pay").latest_version == "2.0.0"
    assert {:ok, %{sequence: 5}} = Registry.latest_snapshot("index")
    # The older bundle is still kept as history.
    assert {:ok, _, %{version: "1.0.0"}} = Lookup.resolve("pay", "1.0.0")
  end

  test "rejects an object whose exact bytes do not match its indexed digest", %{tmp_dir: tmp} do
    dir = catalog(tmp, "v1", [%{id: "pay", version: "1.0.0"}])

    %{"entries" => [%{"digest" => digest}]} =
      dir |> Path.join("index.json") |> File.read!() |> Jason.decode!()

    path = Path.join([dir, "bundles", "#{digest}.json"])
    File.write!(path, File.read!(path) <> "\n")

    assert {:ok,
            [
              {"index", :invalid_bundle},
              {"browse_index", %{new: 0}},
              {"items_index", :missing}
            ]} =
             Catalog.import_dir(dir)

    assert {:error, _} = Registry.get_manifest("pay")
  end

  test "imports one full Git commit and retains earlier versions from history", %{tmp_dir: tmp} do
    repo = Path.join(tmp, "repo")
    File.mkdir_p!(repo)
    {_, 0} = System.cmd("git", ["-C", repo, "init", "-q"])

    catalog(repo, "catalog", [%{id: "pay", version: "1.0.0"}])
    first = commit!(repo)

    catalog(repo, "catalog", [%{id: "pay", version: "1.1.0"}])
    second = commit!(repo)

    assert byte_size(second) == 40
    assert {:error, :invalid_commit} = Catalog.import_git(repo, "main")

    assert {:ok, [{"index", %{new: 1}}, {"browse_index", %{new: 0}}, {"items_index", :missing}]} =
             Catalog.import_git(repo, second)

    assert {:ok, _, %{version: "1.1.0", commit: ^second}} = Lookup.resolve("pay", "latest")
    assert :ok = Catalog.backfill(repo, "catalog", fn _ -> :ok end)
    assert {:ok, _, %{version: "1.0.0", commit: ^first}} = Lookup.resolve("pay", "1.0.0")
    assert {:ok, _, %{version: "1.1.0"}} = Lookup.resolve("pay", "latest")
  end

  test "refreshing a Git commit removes retired applications and items from lists and facets", %{
    tmp_dir: tmp
  } do
    repo = Path.join(tmp, "repo")
    File.mkdir_p!(repo)
    {_, 0} = System.cmd("git", ["-C", repo, "init", "-q"])

    keep = %{id: "pay", version: "1.0.0", labels: %{"vendor" => "stripe"}}
    retired = %{id: "old", version: "1.0.0", labels: %{"vendor" => "retired"}}
    kept_item = %{id: "engineering", version: "1.0.0", labels: %{"domain" => "engineering"}}
    retired_item = %{id: "old-agent", version: "1.0.0", labels: %{"domain" => "retired"}}

    catalog(repo, "catalog", [keep, retired])
    |> CatalogFixture.write_items!([kept_item, retired_item])

    first = commit!(repo)
    assert {:ok, _} = Catalog.import_git(repo, first, "catalog", sequence: 1)
    assert ids(%{labels: ["vendor:retired"]}) == ["old"]
    assert {"vendor:retired", 1} in Lookup.facets(%{})["vendor"]
    assert Lookup.item_facets(%{}).labels["domain"] == %{"engineering" => 1, "retired" => 1}

    catalog(repo, "catalog", [keep])
    |> CatalogFixture.write_items!([kept_item])

    second = commit!(repo)
    assert {:ok, _} = Catalog.import_git(repo, second, "catalog", sequence: 2)
    assert {:ok, _} = Catalog.import_git(repo, first, "catalog", sequence: 1)

    assert ids(%{}) == ["pay"]
    assert ids(%{labels: ["vendor:retired"]}) == []
    assert Lookup.facets(%{})["vendor"] == [{"vendor:stripe", 1}]

    assert [%{item_id: "engineering"}] = %{} |> Lookup.item_query() |> Ash.read!(page: false)

    assert [] =
             %{label_requirements: [{:in, "domain", ["retired"]}]}
             |> Lookup.item_query()
             |> Ash.read!(page: false)

    assert Lookup.item_facets(%{}).labels["domain"] == %{"engineering" => 1}
    assert {:error, :retired} = Lookup.resolve("old", "latest")
    assert {:ok, _, %{commit: ^first, digest: digest}} = Lookup.resolve("old", "1.0.0")
    assert {:ok, _, %{digest: ^digest}} = Lookup.resolve("old", "sha256:" <> digest)
    assert [%{listed: false, commit: ^first}] = Registry.item_versions!("old-agent")
  end

  defp commit!(repo) do
    {_, 0} = System.cmd("git", ["-C", repo, "add", "catalog"])

    {_, 0} =
      System.cmd("git", [
        "-C",
        repo,
        "-c",
        "user.name=Catalog Fixture",
        "-c",
        "user.email=fixture@example.invalid",
        "commit",
        "-qm",
        "fixture"
      ])

    {sha, 0} = System.cmd("git", ["-C", repo, "rev-parse", "HEAD"])
    String.trim(sha)
  end

  defp ids(filters) do
    filters
    |> Registry.search_manifests!(page: false)
    |> Enum.map(& &1.id)
    |> Enum.sort()
  end
end
