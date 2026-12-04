defmodule Manifests.Catalog.Import do
  @moduledoc """
  Loads plain JSON from one reviewed Git revision into the registry. Object
  digests and identities are checked before they are stored.

  A *source* is a function from a catalog-relative path (`"index.json"`,
  `"bundles/<digest>.json"`, `"apps/<id>/MANIFEST.md"`) to `{:ok, bytes}` or
  `:error`, so the same code reads a directory baked into the image or any
  commit of the catalog's git history.

  Versions are only ever added. An internal import ordinal keeps history in
  order; it is not part of the catalog wire format.
  """
  require Logger
  alias Manifests.Registry
  alias Manifests.Registry.{Item, Manifest, Snapshot, Version}
  alias Manifests.Catalog.Content

  @kinds [
    {"index", "index.json", "bundles", "published"},
    {"browse_index", "browse-index.json", "browse-bundles", "draft"}
  ]

  @doc """
  Options: `:commit` (full 40-character SHA, required) and `:sequence` (internal
  ordinal when replaying history).
  """
  def run(source, opts) do
    commit = Keyword.get(opts, :commit)

    if !is_binary(commit) or !Regex.match?(~r/\A[0-9a-f]{40}\z/, commit) do
      {:error, :invalid_commit}
    else
      results = for kind <- @kinds, do: import_kind(source, kind, opts)
      verified = for {:ok, r} <- results, do: r
      if verified != [], do: list(source, verified)
      items = import_items(source, opts)
      {:ok, Enum.map(results, &summary/1) ++ [items_summary(items)]}
    end
  end

  @doc "A source reading from a directory on disk."
  def dir(path) do
    fn rel ->
      case File.read(Path.join(path, rel)) do
        {:ok, bytes} -> {:ok, bytes}
        _ -> :error
      end
    end
  end

  @doc "A source reading one commit of a git repository."
  def git(repo, commit) do
    fn rel ->
      case System.cmd("git", ["-C", repo, "show", "#{commit}:#{rel}"], stderr_to_stdout: true) do
        {bytes, 0} -> {:ok, bytes}
        _ -> :error
      end
    end
  end

  defp summary({:ok, r}),
    do: {r.kind, %{entries: length(r.entries), new: r.new, commit: r.commit}}

  defp summary({:skip, kind, reason}), do: {kind, reason}

  defp import_kind(source, {kind, file, dir, catalog}, opts) do
    with {:ok, body} <- source.(file) |> or_skip(:missing),
         {:ok, index} <- Content.index(body, kind) |> or_skip(:invalid_index),
         true <- valid_app_objects?(source, index["entries"], dir, kind) do
      sequence = sequence(kind, opts)
      known = known_digests(Enum.map(index["entries"], & &1["digest"]))

      entries =
        Enum.flat_map(index["entries"], fn entry ->
          record_version(source, dir, catalog, entry, sequence, known, opts)
        end)

      Snapshot
      |> Ash.Changeset.for_create(:record, %{
        kind: kind,
        sequence: sequence,
        body: body,
        entries: length(index["entries"]),
        expires: far_future(),
        commit: opts[:commit]
      })
      |> Ash.create!()

      {:ok,
       %{
         kind: kind,
         catalog: catalog,
         sequence: sequence,
         entries: entries,
         new: Enum.count(entries, &(not MapSet.member?(known, &1.digest))),
         commit: opts[:commit]
       }}
    else
      {:skip, reason} ->
        Logger.warning("catalog #{kind} #{opts[:commit]}: skipped (#{reason})")
        {:skip, kind, reason}

      false ->
        {:skip, kind, :invalid_bundle}
    end
  end

  defp valid_app_objects?(source, entries, dir, kind) do
    Enum.all?(entries, fn entry ->
      with {:ok, bytes} <- source.("#{dir}/#{entry["digest"]}.json"),
           {:ok, payload} <- Content.bundle(bytes, entry, "bundle", "app"),
           true <- payload["protocol"] == entry["protocol"] do
        case kind do
          "browse_index" ->
            payload["readiness"] in ~w(discovered source_reviewed) and
              entry["readiness"] == payload["readiness"] and
              is_binary(entry["setup_verification"])

          "index" ->
            payload["readiness"] not in ~w(discovered preview_only)
        end
      else
        _ -> false
      end
    end)
  end

  defp or_skip({:ok, v}, _), do: {:ok, v}
  defp or_skip(_, reason), do: {:skip, reason}

  defp sequence(kind, opts) do
    Keyword.get_lazy(opts, :sequence, fn ->
      commit = opts[:commit]

      case Registry.latest_snapshot(kind) do
        {:ok, %{sequence: n, commit: ^commit}} -> n
        {:ok, %{sequence: n}} -> n + 1
        _ -> 1
      end
    end)
  end

  defp far_future, do: DateTime.from_unix!(253_402_300_799)

  defp known_digests(digests) do
    Version
    |> Ash.Query.filter_input(%{digest: %{in: digests}})
    |> Ash.Query.select([:digest])
    |> Ash.read!()
    |> MapSet.new(& &1.digest)
  end

  defp record_version(source, dir, catalog, entry, sequence, known, opts) do
    digest = entry["digest"]

    if MapSet.member?(known, digest) do
      # Already verified when first seen; only how recently it was published moves.
      Version
      |> Ash.Query.filter_input(%{digest: %{eq: digest}})
      |> Ash.bulk_update!(:seen, %{catalog: catalog, last_sequence: sequence}, strategy: :atomic)

      [%{entry: entry, digest: digest}]
    else
      with {:ok, body} <- source.("#{dir}/#{digest}.json"),
           {:ok, payload} <- Content.bundle(body, entry, "bundle", "app"),
           true <- payload["protocol"] == entry["protocol"] do
        ensure_manifest(entry, catalog)

        Version
        |> Ash.Changeset.for_create(:record, %{
          manifest_id: entry["id"],
          version: entry["version"],
          digest: digest,
          catalog: catalog,
          protocol: entry["protocol"],
          title: entry["title"],
          readiness: payload["readiness"],
          endpoint: get_in(payload, ["manifest", "spec", "base", "endpoint"]),
          credential: get_in(payload, ["setup", "credential", "type"]),
          bundle: body,
          operations: operations(payload),
          signed_by: "git",
          not_before: DateTime.utc_now(:second),
          expires: far_future(),
          first_sequence: sequence,
          last_sequence: sequence,
          commit: opts[:commit]
        })
        |> Ash.create!()

        [%{entry: entry, digest: digest}]
      else
        other ->
          Logger.warning(
            "bundle #{entry["id"]}@#{entry["version"]} #{digest}: rejected (#{inspect(other)})"
          )

          []
      end
    end
  end

  # A version needs its application row to exist; the listing pass fills it in.
  defp ensure_manifest(entry, catalog) do
    case Registry.get_manifest(entry["id"]) do
      {:ok, _} ->
        :ok

      _ ->
        Manifest
        |> Ash.Changeset.for_create(:upsert, %{
          id: entry["id"],
          title: entry["title"],
          protocol: entry["protocol"],
          catalog: catalog,
          latest_version: entry["version"],
          latest_digest: entry["digest"],
          listed: false
        })
        |> Ash.create!()
    end
  end

  @op_fields ~w(name method path summary safe deprecated)
  def operations(payload) do
    for %{"kind" => "operation"} = node <- get_in(payload, ["graph", "nodes"]) || [] do
      node
      |> Map.take(@op_fields)
      |> Map.put("id", node["id"])
      |> Map.update("summary", nil, &truncate/1)
    end
  end

  defp truncate(s) when is_binary(s) and byte_size(s) > 240, do: String.slice(s, 0, 237) <> "…"
  defp truncate(s), do: s

  ## Items of any kind

  # items-index.json and item-bundles/: each object's exact bytes and identity are
  # checked before it is stored.
  defp import_items(source, opts) do
    with {:ok, body} <- source.("items-index.json") |> or_skip(:missing),
         {:ok, index} <- Content.index(body, "items_index") |> or_skip(:invalid_index),
         true <- valid_item_objects?(source, index["entries"]) do
      sequence = sequence("items_index", opts)
      current =
        case Registry.latest_snapshot("items_index") do
          {:ok, %{sequence: s}} -> s
          _ -> -1
        end

      fresh? = sequence >= current

      stored =
        Enum.flat_map(index["entries"], &record_item(source, &1, sequence, fresh?, opts))

      if fresh? do
        live = MapSet.new(stored)

        Item
        |> Ash.Query.filter_input(%{listed: %{eq: true}})
        |> Ash.read!()
        |> Enum.reject(&MapSet.member?(live, &1.digest))
        |> Enum.each(&(&1 |> Ash.Changeset.for_update(:list, %{listed: false}) |> Ash.update!()))
      end

      Snapshot
      |> Ash.Changeset.for_create(:record, %{
        kind: "items_index",
        sequence: sequence,
        body: body,
        entries: length(index["entries"]),
        expires: far_future(),
        commit: opts[:commit]
      })
      |> Ash.create!()

      {:ok, %{sequence: sequence, entries: length(stored)}}
    else
      {:skip, reason} -> {:skip, reason}
      false -> {:skip, :invalid_bundle}
    end
  end

  defp valid_item_objects?(source, entries) do
    Enum.all?(entries, fn entry ->
      with {:ok, bytes} <- source.("item-bundles/#{entry["digest"]}.json"),
           {:ok, payload} <- Content.bundle(bytes, entry, "item", "id") do
        Manifests.Items.index_entry(payload, entry["digest"]) == entry
      else
        _ -> false
      end
    end)
  end

  defp items_summary({:ok, r}), do: {"items_index", r}
  defp items_summary({:skip, reason}), do: {"items_index", reason}

  defp record_item(source, entry, sequence, false = _fresh?, opts) do
    # an older index than the one served never changes what is listed
    case Registry.item_by_digest(entry["digest"]) do
      {:ok, _} -> [entry["digest"]]
      _ -> record_new_item(source, entry, sequence, false, opts)
    end
  end

  defp record_item(source, entry, sequence, true, opts),
    do: record_new_item(source, entry, sequence, true, opts)

  defp record_new_item(source, entry, sequence, fresh?, opts) do
    digest = entry["digest"]

    with {:ok, body} <- source.("item-bundles/#{digest}.json"),
         {:ok, payload} <- Content.bundle(body, entry, "item", "id"),
         true <- get_in(payload, ["item", "kind"]) == entry["kind"] do
      tiers = List.wrap(entry["tiers"])

      Item
      |> Ash.Changeset.for_create(:record, %{
        item_id: entry["id"],
        version: entry["version"],
        digest: digest,
        kind: entry["kind"],
        title: entry["title"],
        description: entry["description"],
        publisher: entry["publisher"],
        categories: List.wrap(entry["categories"]),
        keywords: List.wrap(entry["keywords"]),
        provides: List.wrap(entry["provides"]),
        tiers: tiers,
        sizes: tiers |> Enum.map(&hd(String.split(&1, "+"))) |> Enum.uniq(),
        count: entry["count"] || length(payload["manifests"] || []),
        logo: entry["logo"],
        bundle: body,
        search_text:
          [entry["id"], entry["title"], entry["description"], entry["kind"], entry["publisher"]]
          |> Kernel.++(List.wrap(entry["keywords"]) ++ List.wrap(entry["categories"]))
          |> Enum.filter(&is_binary/1)
          |> Enum.join(" ")
          |> String.downcase(),
        listed: fresh?,
        signed_by: "git",
        not_before: DateTime.utc_now(:second),
        expires: far_future(),
        first_sequence: sequence,
        last_sequence: sequence,
        commit: opts[:commit]
      })
      |> Ash.create!()

      [digest]
    else
      other ->
        Logger.warning(
          "item #{entry["id"]}@#{entry["version"]} #{digest}: rejected (#{inspect(other)})"
        )

        []
    end
  end

  ## Listing

  defp list(source, verified) do
    categories = categories(source)

    current =
      Map.new(@kinds, fn {kind, _, _, _} ->
        {kind,
         case Registry.latest_snapshot(kind) do
           {:ok, %{sequence: s}} -> s
           _ -> -1
         end}
      end)

    # Only an index at least as new as the one being served may set the listing.
    fresh = Enum.filter(verified, &(&1.sequence >= current[&1.kind]))

    for %{catalog: catalog, entries: entries} <- fresh, %{entry: entry} <- entries do
      upsert_listing(source, entry, catalog, categories)
    end

    if length(fresh) == length(@kinds) do
      listed = for %{entries: es} <- fresh, %{entry: e} <- es, into: MapSet.new(), do: e["id"]
      unlist_missing(listed)
    end

    :ok
  end

  defp upsert_listing(source, entry, catalog, categories) do
    id = entry["id"]
    front = front_matter(source, id)

    version =
      Version
      |> Ash.Query.filter_input(%{digest: %{eq: entry["digest"]}})
      |> Ash.Query.select([:readiness, :endpoint, :credential, :operations])
      |> Ash.read_one!()

    cats = List.wrap(front["categories"])
    endpoint = version.endpoint
    auth = version.credential

    labels =
      Enum.uniq(
        Enum.map(cats, &"category:#{&1}") ++
          ["protocol:#{entry["protocol"]}", "catalog:#{catalog}"] ++
          if(version.readiness, do: ["readiness:#{version.readiness}"], else: []) ++
          if(auth, do: ["auth:#{auth}"], else: []) ++ custom_labels(front["labels"])
      )

    search =
      [id, entry["title"], endpoint | labels]
      |> Kernel.++(Enum.map(cats, &get_in(categories, [&1, "title"])))
      |> Kernel.++(Enum.flat_map(version.operations, &[&1["name"], &1["path"]]))
      |> Enum.reject(&is_nil/1)
      |> Enum.join(" ")
      |> String.downcase()

    Manifest
    |> Ash.Changeset.for_create(:upsert, %{
      id: id,
      title: front["title"] || entry["title"],
      protocol: entry["protocol"],
      catalog: catalog,
      labels: labels,
      description: front["description"],
      endpoint: endpoint,
      logo: front["logo"],
      latest_version: entry["version"],
      latest_digest: entry["digest"],
      operation_count: length(version.operations),
      search_text: search,
      listed: true
    })
    |> Ash.create!()
  end

  defp unlist_missing(listed) do
    Manifest
    |> Ash.Query.filter_input(%{listed: %{eq: true}})
    |> Ash.read!()
    |> Enum.reject(&MapSet.member?(listed, &1.id))
    |> Enum.each(&(&1 |> Ash.Changeset.for_update(:unlist) |> Ash.update!()))
  end

  @doc "The decoded payload of a stored plain JSON bundle."
  def payload(%{bundle: bundle}) do
    with {:ok, payload} when is_map(payload) <- Jason.decode(bundle) do
      payload
    else
      _ -> %{}
    end
  end

  defp custom_labels(labels) when is_map(labels),
    do: Enum.map(labels, fn {k, v} -> "#{k}:#{v}" end)

  defp custom_labels(labels) when is_list(labels),
    do:
      for(l <- labels, is_binary(l), do: if(String.contains?(l, ":"), do: l, else: "label:#{l}"))

  defp custom_labels(_), do: []

  defp categories(source) do
    with {:ok, body} <- source.("categories.json"), {:ok, list} <- Jason.decode(body) do
      Map.new(list, &{&1["id"], &1})
    else
      _ -> %{}
    end
  end

  @doc "The `key: <json>` front matter of an application's MANIFEST.md."
  def front_matter(source, id) do
    case source.("apps/#{id}/MANIFEST.md") do
      {:ok, body} -> parse_front_matter(body)
      :error -> %{}
    end
  end

  def parse_front_matter("---\n" <> rest) do
    [head | _] = String.split(rest, "\n---", parts: 2)

    for line <- String.split(head, "\n"),
        [key, value] <- [String.split(line, ":", parts: 2)],
        into: %{} do
      value = String.trim(value)

      case Jason.decode(value) do
        {:ok, decoded} -> {String.trim(key), decoded}
        _ -> {String.trim(key), value}
      end
    end
  end

  def parse_front_matter(_), do: %{}
end
