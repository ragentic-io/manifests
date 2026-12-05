defmodule Manifests.Registry.Lookup do
  @moduledoc """
  Resolves the `version` every manifest request must name: `latest`, a version
  string (its newest reviewed content), or `sha256:<digest>` for one exact Git bundle.
  """
  require Ash.Query
  alias Manifests.Registry
  alias Manifests.Registry.{Item, LabelSelector, Manifest, Version}

  @digest ~r/\Asha256:([0-9a-f]{64})\z/

  @type error :: :version_required | :not_found | :version_not_found | :retired

  @spec resolve(String.t(), String.t() | nil) ::
          {:ok, Manifest.t(), Version.t()} | {:error, error}
  def resolve(id, version) when version in [nil, ""] do
    case Registry.get_manifest(id) do
      {:ok, %Manifest{listed: false}} -> {:error, :retired}
      _ -> {:error, :version_required}
    end
  end

  def resolve(id, version) do
    with {:ok, manifest} <- fetch_manifest(id),
         {:ok, v} <- fetch_version(manifest, version) do
      {:ok, manifest, v}
    end
  end

  defp fetch_manifest(id) do
    case Registry.get_manifest(id) do
      {:ok, m} -> {:ok, m}
      _ -> {:error, :not_found}
    end
  end

  defp fetch_version(%Manifest{listed: false}, "latest"), do: {:error, :retired}
  defp fetch_version(manifest, "latest"), do: by_digest(manifest, manifest.latest_digest)

  defp fetch_version(manifest, version) do
    case Regex.run(@digest, version) do
      [_, digest] ->
        by_digest(manifest, digest)

      nil ->
        Version
        |> Ash.Query.filter(manifest_id == ^manifest.id and version == ^version)
        |> Ash.Query.sort(last_sequence: :desc, inserted_at: :desc)
        |> Ash.Query.limit(1)
        |> Ash.read_one()
        |> found()
    end
  end

  defp by_digest(manifest, digest) do
    Version
    |> Ash.Query.filter(manifest_id == ^manifest.id and digest == ^digest)
    |> Ash.read_one()
    |> found()
  end

  defp found({:ok, %Version{} = v}), do: {:ok, v}
  defp found(_), do: {:error, :version_not_found}

  @doc "Version history, newest import first, without the bundle bodies."
  def versions(id), do: Registry.versions_of!(id)

  @doc """
  Label counts among listed manifests matching the filters.
  Include selected legacy labels with a zero count so they can still be removed.
  """
  def facets(filters) do
    Manifest
    |> Ash.Query.for_read(:search, %{filters: filters})
    |> Ash.Query.select([:labels])
    |> Ash.read!(page: false)
    |> label_counts(filters[:labels] || [])
  end

  @doc "Facet counts for listed items matching the search and kind."
  def item_facets(filters) do
    Item
    |> item_query(Map.delete(filters, :label_requirements))
    |> Ash.Query.select([:kind, :labels], replace?: true)
    |> Ash.read!(page: false)
    |> then(fn rows ->
      kinds = rows |> Enum.frequencies_by(& &1.kind) |> Enum.sort()

      labels =
        rows
        |> label_counts([])
        |> Map.new(fn {key, pairs} ->
          {key,
           Map.new(pairs, fn {label, count} ->
             {label |> String.split(":", parts: 2) |> List.last(), count}
           end)}
        end)

      %{kinds: kinds, labels: labels}
    end)
  end

  @doc "An item search query shared by the site and API."
  def item_query(filters), do: item_query(Item, filters)

  defp item_query(query, filters) do
    query
    |> Ash.Query.for_read(:search, %{
      q: filters[:q],
      kind: filters[:kind],
      category: filters[:category],
      publisher: filters[:publisher],
      tier: filters[:tier],
      filters: Map.take(filters, [:label_requirements])
    })
  end

  def item_filters(params) do
    Map.new([:q, :kind, :category, :publisher, :tier], &{&1, blank(params[to_string(&1)])})
  end

  defp label_counts(rows, selected) do
    rows
    |> Enum.flat_map(& &1.labels)
    |> Enum.frequencies()
    |> then(fn counts -> Enum.reduce(selected, counts, &Map.put_new(&2, &1, 0)) end)
    |> Enum.group_by(fn {label, _} -> label |> String.split(":", parts: 2) |> hd() end)
    |> Map.new(fn {key, pairs} ->
      {key, Enum.sort_by(pairs, fn {label, n} -> {-n, label} end)}
    end)
  end

  @doc "Parse the filters shared by the API and the catalog page from query params."
  def filters(params) do
    %{
      q: blank(params["q"]),
      selector: blank(params["selector"]),
      field_labels: field_labels(params),
      labels:
        [params["labels"], params["label"]]
        |> List.flatten()
        |> Enum.filter(&is_binary/1)
        |> Enum.flat_map(&String.split(&1, ","))
        |> Enum.reject(&String.contains?(&1, "="))
        |> Enum.map(&String.trim/1)
        |> Enum.reject(&(&1 == ""))
        |> Enum.uniq(),
      protocol: blank(params["protocol"]),
      catalog: blank(params["catalog"]),
      sort: blank(params["sort"])
    }
  end

  @doc "All explicit selectors and fielded facet pairs from query params."
  def label_filter(params) do
    LabelSelector.filters(Map.put(params, "label", field_labels(params)))
  end

  def field_labels(params) do
    [params["label"], params["labels"]]
    |> List.flatten()
    |> Enum.filter(&is_binary/1)
    |> Enum.flat_map(&String.split(&1, ","))
    |> Enum.flat_map(fn pair ->
      case LabelSelector.pair(pair) do
        {:ok, {key, value}} -> [key <> "=" <> value]
        :error -> []
      end
    end)
    |> Enum.uniq()
  end

  defp blank(nil), do: nil
  defp blank(s) when is_binary(s), do: if(String.trim(s) == "", do: nil, else: String.trim(s))
  defp blank(_), do: nil

  @doc "Decoded bundle payload (manifest, graph, setup, provenance, ...)."
  def payload(%Version{bundle: bundle} = v) when is_binary(bundle) and bundle != "",
    do: Manifests.Catalog.Import.payload(v)

  def payload(%Version{id: id}),
    do: Version |> Ash.Query.filter(id == ^id) |> Ash.read_one!() |> payload()
end
