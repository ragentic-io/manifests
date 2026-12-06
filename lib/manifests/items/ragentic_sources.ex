defmodule Manifests.Items.RagenticSources do
  @moduledoc """
  Ragentic's own items, authored in this repository: one YAML file per item
  under `catalog/sources/ragentic/`, in a folder per group.

      id: weather-brief
      kind: Workflow
      title: Morning weather brief
      description: Fetches tomorrow's forecast for your town and keeps it in the graph.
      categories: [home]
      audience: household
      domain: home-automation
      keywords: [weather, forecast]
      workspace: home
      params:
        latitude: {label: Latitude, kind: text, default: "-41.29", help: "…", order: 1}
      requires:
        services:
          - {title: Open-Meteo, url: "https://open-meteo.com/en/docs", why: "The forecast comes from its free API."}
      models:
        briefer: {tier: small, tools: false, why: "Writes three sentences"}
      manifests:
        - kind: Workflow
          metadata: {name: weather-brief}
          spec: {…}

  `mix catalog.import ragentic` turns each into `catalog/items/<id>/` and
  fills in what every item shares, so a source holds only what is its own:

    * each manifest's `apiVersion` and `metadata.namespace` (the item's
      `workspace`), unless the kind is not namespaced;
    * the workspace parameter, the Ragentic version it requires, the
      publisher, the licence and the provenance (this repository, the source's
      path and SHA-256);
    * the labels: `kind`, `origin`, `category`, `audience`, `domain`, the
      `needs.*` labels its declarations imply and `tested`, read from the
      install report (`catalog/sources/install-report.json`). An item the
      report does not name is `validated`: nobody has installed it;
    * the example models of each Agent's tier.

  A source's `labels` adds to these (a `vendor`, a `role`). Versions are bumped
  by what changed (`Manifests.Items.Importer`).
  """

  alias Manifests.CatalogTools.Catalog
  alias Manifests.Items
  alias Manifests.Items.{Importer, Setup}

  @not_namespaced ~w(Workspace Runtime ModelProvider Package Plat Unit Person Term Extractor
                     IndexProfile Improvement)
  @keys ~w(id kind title description categories audience domain keywords workspace params
           requires models manifests labels provides notes logo)
  @path "sources/ragentic"

  def dir(c), do: Catalog.path(c, @path)
  def report_path(c), do: Catalog.path(c, "sources/install-report.json")

  @doc "Every source file, sorted."
  def files(c) do
    c |> dir() |> Path.join("**/*.yaml") |> Path.wildcard() |> Enum.sort()
  end

  @doc "How far each item was tried: `%{id => \"exercised\" | \"installed\"}` from the install report."
  def report(c) do
    case File.read(report_path(c)) do
      {:ok, bytes} ->
        bytes
        |> JSON.decode!()
        |> Map.get("items", %{})
        |> Map.new(fn {id, result} -> {id, result["tested"]} end)

      _ ->
        %{}
    end
  end

  @doc """
  An item payload with the labels every importer derives the same way: the
  `needs.*` labels its declarations imply and `tested` from the install report
  (`validated` for an item the report does not name).
  """
  def tried(payload, report) do
    labels =
      (get_in(payload, ["item", "labels"]) || %{})
      |> Map.reject(fn {key, _} -> String.starts_with?(key, "needs.") end)
      |> Map.merge(Setup.needs_labels(payload))
      |> Map.put("tested", Map.get(report, payload["id"]) || "validated")

    put_in(payload, ["item", "labels"], labels)
  end

  @doc "Write the items of every source. Answers `Importer.write_all/3`'s counts."
  def run(c, _opts \\ []) do
    examples = Importer.model_examples(c)
    report = report(c)

    payloads =
      for file <- files(c) do
        bytes = File.read!(file)
        rel = Path.relative_to(file, Catalog.path(c, ""))
        payload(bytes, "catalog/" <> rel, examples, report)
      end

    ids = Enum.map(payloads, & &1["id"])
    dupes = ids -- Enum.uniq(ids)
    if dupes != [], do: raise("sources/ragentic: #{Enum.join(Enum.uniq(dupes), ", ")} twice")

    c
    |> Importer.write_all(payloads, &owned?(c, &1))
    |> Map.put(:commit, "this repository")
  end

  # an item this importer wrote before: its provenance points into sources/ragentic
  defp owned?(c, id) do
    case File.read(Path.join(Items.item_dir(c, id), "item.json")) do
      {:ok, bytes} ->
        path = bytes |> JSON.decode!() |> get_in(["provenance", "path"])
        is_binary(path) and String.starts_with?(path, "catalog/#{@path}/")

      _ ->
        false
    end
  end

  @doc "One item from a source's bytes, without its version."
  def payload(bytes, path, examples, report \\ %{}) do
    {:ok, source} = YamlElixir.read_from_string(bytes)
    id = source["id"] || raise("#{path}: id is required")

    unknown = Map.keys(source) -- @keys
    if unknown != [], do: raise("#{path}: unknown key #{Enum.join(unknown, ", ")}")

    for key <- ~w(kind title description categories audience domain manifests),
        source[key] in [nil, "", []],
        do: raise("#{path}: #{key} is required")

    workspace = source["workspace"] || "default"
    manifests = Enum.map(source["manifests"], &manifest(&1, workspace))

    models =
      Map.new(source["models"] || %{}, fn {agent, need} ->
        {agent, Importer.model(need, examples)}
      end)

    item = %{
      "kind" => source["kind"],
      "title" => source["title"],
      "description" => String.trim(source["description"]),
      "categories" => source["categories"],
      "keywords" => source["keywords"] || [],
      "publisher" => "ragentic",
      "provides" => source["provides"] || [],
      "requires" =>
        Map.merge(
          %{"ragentic" => ">= 2026.12.0", "items" => [], "connectors" => []},
          source["requires"] || %{}
        ),
      "params" =>
        Map.put(source["params"] || %{}, "workspace", %{
          "default" => workspace,
          "description" => "the workspace its manifests live in"
        })
    }

    item = if source["logo"], do: Map.put(item, "logo", source["logo"]), else: item

    payload = %{
      "kind" => "item",
      "id" => id,
      "item" => item,
      "manifests" => manifests,
      "models" => models,
      "provenance" => %{
        "repository" => "ragentic-io/manifests",
        "path" => path,
        "sha256" => Importer.sha256(bytes)
      },
      "rights" => %{
        "license" => "PolyForm-Noncommercial-1.0.0",
        "licenseUrl" => "https://polyformproject.org/licenses/noncommercial/1.0.0",
        "attribution" => "Ragentic",
        "notice" =>
          "Required Notice: Copyright 2026 Ragentic.\nRequired Notice: For a commercial license, contact licenses@openbot.run."
      }
    }

    labels =
      %{
        "kind" => kebab(source["kind"]),
        "origin" => "ragentic",
        "category" => hd(source["categories"]),
        "audience" => source["audience"],
        "domain" => source["domain"],
        "tested" => Map.get(report, id) || "validated"
      }
      |> Map.merge(Setup.needs_labels(payload))
      |> Map.merge(source["labels"] || %{})

    put_in(payload, ["item", "labels"], labels)
  end

  defp manifest(doc, workspace) do
    kind = doc["kind"]
    meta = doc["metadata"] || %{}

    meta =
      if kind in @not_namespaced or Map.has_key?(meta, "namespace"),
        do: meta,
        else: Map.put(meta, "namespace", workspace)

    doc
    |> Map.put_new("apiVersion", "ragentic.io/v1")
    |> Map.put("metadata", meta)
  end

  defp kebab(kind),
    do: ~r/(?<=[a-z0-9])(?=[A-Z])/ |> Regex.replace(kind, "-") |> String.downcase()
end
