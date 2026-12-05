defmodule Manifests.CatalogTools.Build do
  @moduledoc """
  Build the catalog from reviewed source files. Output is deterministic and needs
  no key, clock, network access or database. Git binds the indexes and objects.
  """

  alias Manifests.Catalog.Content
  alias Manifests.CatalogTools.{Catalog, Docs, Error, Json, Validate}
  alias Manifests.Items
  alias Manifests.Items.Validate, as: ItemValidate

  @doc "Expected relative path => exact bytes for all generated JSON objects."
  def plan(c) do
    apps =
      parallel_map(Catalog.app_ids(c), fn id ->
        {source, listing, _} = Catalog.load_app(c, id)

        case Validate.check_app(c, id, source, listing) do
          [] -> :ok
          [first | _] -> raise Error, "apps/#{id}: #{first}"
        end

        payload =
          source
          |> Json.plain()
          |> Map.drop(~w(not_before expires))
          |> Map.put("kind", "bundle")
          |> Map.put("app", id)

        bytes = Content.encode(payload)
        digest = Content.digest(bytes)
        catalog = Json.fetch!(listing, "catalog")
        entry = Catalog.index_entry(id, payload, listing, digest)
        {catalog, entry, bytes}
      end)

    groups =
      Enum.reduce(apps, %{"published" => [], "drafts" => []}, fn {catalog, entry, bytes},
                                                                 groups ->
        Map.update!(groups, catalog, &[{entry, bytes} | &1])
      end)

    app_files =
      Enum.reduce(Catalog.catalogs(), %{}, fn {catalog, {index_file, directory, kind}}, files ->
        entries = groups |> Map.fetch!(catalog) |> Enum.reverse()

        files =
          Enum.reduce(entries, files, fn {entry, bytes}, acc ->
            Map.put(acc, "#{directory}/#{entry["digest"]}.json", bytes)
          end)

        Map.put(
          files,
          index_file,
          Content.encode(%{"kind" => kind, "entries" => Enum.map(entries, &elem(&1, 0))})
        )
      end)

    categories = c |> Catalog.categories() |> Json.keys()
    app_ids = Catalog.app_ids(c)

    items =
      parallel_map(Items.ids(c), fn id ->
        payload = Items.load(c, id)
        errors = ItemValidate.check(payload, categories: categories, app_ids: app_ids)

        case errors do
          [] -> :ok
          [first | _] -> raise Error, "items/#{id}: #{first}"
        end

        if payload["id"] != id, do: raise(Error, "items/#{id}: id differs from its folder")

        bytes = Content.encode(payload)
        digest = Content.digest(bytes)
        entry = Items.index_entry(payload, digest)
        {entry, bytes}
      end)

    {item_entries, item_files} =
      Enum.reduce(items, {[], %{}}, fn {entry, bytes}, {entries, files} ->
        digest = entry["digest"]
        {[entry | entries], Map.put(files, "item-bundles/#{digest}.json", bytes)}
      end)

    app_files
    |> Map.merge(item_files)
    |> Map.put(
      Items.index_file(),
      Content.encode(%{"kind" => "items_index", "entries" => Enum.reverse(item_entries)})
    )
  end

  @doc "Write all generated objects and documentation, pruning unreferenced objects."
  def run(c) do
    files = plan(c)

    Enum.each(files, fn {rel, bytes} ->
      path = Catalog.path(c, rel)
      File.mkdir_p!(Path.dirname(path))
      if File.read(path) != {:ok, bytes}, do: File.write!(path, bytes)
    end)

    prune(c, files)
    File.rm(Catalog.path(c, "sources.json"))
    {state, _} = Catalog.built_state(c)
    Docs.regenerate(c, state)

    Enum.each(Items.ids(c), fn id ->
      listing = Path.join(Items.item_dir(c, id), "ITEM.md")
      File.write!(listing, Items.render_listing(Items.load(c, id)))
    end)

    IO.puts("built #{length(Catalog.app_ids(c))} apps and #{length(Items.ids(c))} items")
    :ok
  end

  @doc "Read-only check that generated objects and documentation match sources."
  def check(c) do
    files = plan(c)

    mismatched =
      for {rel, bytes} <- files,
          File.read(Catalog.path(c, rel)) != {:ok, bytes},
          do: rel

    unexpected =
      for directory <- ~w(bundles browse-bundles item-bundles),
          file <- list_json(c, directory),
          String.ends_with?(file, ".json"),
          rel = "#{directory}/#{file}",
          !Map.has_key?(files, rel),
          do: rel

    legacy = if File.exists?(Catalog.path(c, "sources.json")), do: ["sources.json"], else: []
    object_errors = mismatched ++ unexpected ++ legacy

    if object_errors != [] do
      report(object_errors)
    else
      {state, _} = Catalog.built_state(c)

      stale_apps =
        for id <- Catalog.app_ids(c),
            {payload, listing, body} = Catalog.load_app(c, id),
            body != Docs.render(c, id, payload, listing, state),
            do: "apps/#{id}/MANIFEST.md"

      stale_items =
        for id <- Items.ids(c),
            path = Path.join(Items.item_dir(c, id), "ITEM.md"),
            File.read(path) != {:ok, Items.render_listing(Items.load(c, id))},
            do: "items/#{id}/ITEM.md"

      catalog_doc = Catalog.path(c, "CATALOG.md")

      stale_catalog =
        if File.read(catalog_doc) == {:ok, Docs.render_catalog(c, state)},
          do: [],
          else: ["CATALOG.md"]

      report(stale_apps ++ stale_items ++ stale_catalog)
    end
  end

  defp report([]) do
    IO.puts("catalog objects and listings match source")
    :ok
  end

  defp report(errors) do
    IO.puts("#{length(errors)} generated files differ from source")
    errors |> Enum.sort() |> Enum.take(20) |> Enum.each(&IO.puts("  #{&1}"))
    {:error, 1}
  end

  defp prune(c, files) do
    for directory <- ~w(bundles browse-bundles item-bundles),
        file <- list_json(c, directory),
        String.ends_with?(file, ".json"),
        rel = "#{directory}/#{file}",
        !Map.has_key?(files, rel),
        do: File.rm!(Catalog.path(c, rel))
  end

  defp list_json(c, directory) do
    case File.ls(Catalog.path(c, directory)) do
      {:ok, files} ->
        files

      {:error, :enoent} ->
        []

      {:error, reason} ->
        raise File.Error, action: "list", path: Catalog.path(c, directory), reason: reason
    end
  end

  defp parallel_map(items, fun) do
    items
    |> Task.async_stream(fun, ordered: true, timeout: :infinity, max_concurrency: 2)
    |> Enum.map(fn {:ok, result} -> result end)
  end
end
