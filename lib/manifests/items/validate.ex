defmodule Manifests.Items.Validate do
  @moduledoc """
  The rules an item must meet before inclusion in the Git catalog, and checks
  for the plain items index and bundles.

  - `manifests` hold only kinds an item may install. A `ModelProvider` ships
    only as a standalone template for a reviewed public API or a CLI relay.
    No secret, credential or grant ever ships in an item.
  - An Agent never carries `spec.model` or `spec.fallback`; an Agent uses either a
    suggested tier in `models` or a per-turn `spec.modelAffinity` policy.
  - A suggested model has `tier` large | medium | small and optional `tools`,
    `vision` (booleans), `minContextTokens`, `why` and `examples`.
  - A Team's lead and members resolve inside the item (or the item names the
    items it requires).
  - No credential-like strings anywhere.
  - Setup parameters and outside dependencies are well formed and every
    `{{install.NAME}}` in a manifest is declared (`Manifests.Items.Setup`).
  """

  alias Manifests.CatalogTools.{Catalog, Json}
  alias Manifests.Items
  alias Manifests.Items.Setup
  alias Manifests.Registry.LabelSelector

  # the kinds of ragentic (Ragentic.Kind) and the old names apply still accepts
  @kinds ~w(Agent Asset BlockTemplate Board Capability CatalogSource ChatBinding ChatBot
            Component Connector ConnectorTemplate Controller Definition DesignSystem Diagram Extractor
            Artifact Glider Goal Index IndexProfile Model ModelProvider NeedleDataset NeedleModel Operator Package
            Page Persona Plat PlcSimulator Probe Repository Route Rule Runtime Schema Site Stream Team
            TeamSource Term Tool Unit Workflow Workspace App DataConnector Pipeline)
  @forbidden ~w(Credential Identity Authority Person Middleware)
  @dns_label ~r/\A[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\z/
  @reserved_suffixes ~w(local localhost internal invalid test example onion arpa)
  @provider_segment ~r/\A[A-Za-z0-9_~.-]+\z/
  @model_id ~r/\A[A-Za-z0-9][A-Za-z0-9._:-]{0,127}\z/
  @tiers ~w(large medium small)
  @id ~r/\A[a-z0-9][a-z0-9._-]{0,127}\z/
  @name ~r/\A[a-z0-9]([-a-z0-9.]{0,61}[a-z0-9])?\z/
  @semver ~r/\A\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?\z/
  @secret ~r/sk_live_[0-9A-Za-z]{16,}|sk-ant-[0-9A-Za-z_-]{20,}|sk-[A-Za-z0-9]{32,}|gh[pousr]_[0-9A-Za-z]{30,}|xox[abpr]-[0-9A-Za-z-]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----\s*[A-Za-z0-9+\/=]{64}/

  def kinds, do: @kinds
  def forbidden_kinds, do: ["ModelProvider" | @forbidden]
  def tiers, do: @tiers

  @doc "Problems with one item payload (empty when it may be published)."
  def check(payload, opts \\ []) do
    categories = Keyword.get(opts, :categories)
    app_ids = Keyword.get(opts, :app_ids, [])
    item = payload["item"]
    manifests = payload["manifests"]
    models = payload["models"] || %{}

    errors =
      [
        need(
          is_binary(payload["id"]) and Regex.match?(@id, payload["id"]),
          "id must match #{inspect(@id.source)}"
        ),
        need(payload["id"] not in app_ids, "id #{payload["id"]} is already an application's"),
        need(
          is_binary(payload["version"]) and Regex.match?(@semver, payload["version"]),
          "version must be semver (1.2.3)"
        ),
        need(is_map(item), "item must be an object"),
        need(
          is_list(manifests) and length(manifests) in 1..200,
          "manifests must hold 1 to 200 manifests"
        ),
        need(is_map(models), "models must be an object"),
        need(is_map(payload["provenance"] || %{}), "provenance must be an object"),
        need(
          is_map(payload["rights"]) and is_binary(payload["rights"]["license"]),
          "rights.license is required"
        )
      ] ++ item_errors(item, manifests, categories)

    errors =
      if is_list(manifests) and is_map(models),
        do: errors ++ manifest_errors(manifests, payload) ++ model_errors(manifests, models),
        else: errors

    errors =
      if is_map(item) and is_list(manifests) and is_map(models),
        do: errors ++ Setup.errors(payload),
        else: errors

    errors = errors ++ secrets(payload, "")
    Enum.reject(errors, &is_nil/1)
  end

  defp need(true, _), do: nil
  defp need(_, msg), do: msg

  defp item_errors(item, manifests, categories) when is_map(item) do
    kinds =
      if is_list(manifests), do: manifests |> Enum.map(& &1["kind"]) |> Enum.uniq(), else: []

    cats = item["categories"]

    [
      need(
        is_binary(item["kind"]) and Regex.match?(~r/\A[A-Z][A-Za-z0-9]{0,63}\z/, item["kind"]),
        "item.kind must be a kind name"
      ),
      need(
        item["kind"] == "Bundle" or item["kind"] in kinds,
        "item.kind #{item["kind"]} is none of its manifests' kinds (use Bundle for a mix)"
      ),
      need(
        item["kind"] != "Bundle" or length(kinds) > 1,
        "item.kind Bundle is for a mix of kinds"
      ),
      need(
        is_binary(item["title"]) and byte_size(item["title"]) in 1..256,
        "item.title is required (at most 256 bytes)"
      ),
      need(
        is_binary(item["description"]) and byte_size(item["description"]) in 1..2000,
        "item.description is required (at most 2000 bytes)"
      ),
      need(
        is_binary(item["publisher"]) and
          Regex.match?(~r/\A[a-z0-9][a-z0-9-]{0,63}\z/, item["publisher"]),
        "item.publisher is required"
      ),
      need(is_list(cats) and length(cats) in 1..4, "item.categories lists 1 to 4 ids"),
      need(
        strings?(item["keywords"] || [], 32, 64),
        "item.keywords: at most 32 strings of 64 bytes"
      ),
      need(
        labels?(item["labels"]),
        "item.labels must be a flat map of up to 32 Kubernetes labels"
      ),
      need(strings?(item["provides"] || [], 32, 256), "item.provides: at most 32 strings"),
      need(is_map(item["requires"] || %{}), "item.requires must be an object"),
      need(is_map(item["params"] || %{}), "item.params must be an object"),
      need(
        is_nil(item["logo"]) or
          (is_binary(item["logo"]) and String.starts_with?(item["logo"], "https://")),
        "item.logo must be an https URL"
      )
    ] ++
      if is_list(cats) and categories != nil do
        for c <- cats,
            c not in categories,
            do: "item.categories: unknown category #{inspect(c)} (categories.json)"
      else
        []
      end
  end

  defp item_errors(_, _, _), do: []

  defp strings?(list, max, size),
    do:
      is_list(list) and length(list) <= max and
        Enum.all?(list, &(is_binary(&1) and byte_size(&1) in 1..size))

  defp labels?(nil), do: true

  defp labels?(labels) when is_map(labels) and map_size(labels) <= 32 do
    Enum.all?(labels, fn {key, value} ->
      LabelSelector.key?(key) and LabelSelector.value?(value)
    end)
  end

  defp labels?(_), do: false

  defp manifest_errors([%{"kind" => "ModelProvider"} = provider], %{
         "item" => %{"kind" => "ModelProvider"}
       }) do
    metadata = provider["metadata"]

    [
      need(
        Enum.all?(Map.keys(provider), &(&1 in ~w(apiVersion kind metadata spec))) and
          Map.get(provider, "apiVersion", "ragentic.io/v1") == "ragentic.io/v1",
        "manifests[0]: ModelProvider must be a ragentic.io/v1 manifest"
      ),
      need(
        is_map(metadata) and map_size(metadata) == 1 and is_binary(metadata["name"]) and
          Regex.match?(@name, metadata["name"]),
        "manifests[0]: ModelProvider metadata may only specify its name"
      ),
      need(
        provider_spec?(provider["spec"]),
        "manifests[0]: ModelProvider spec must be a reviewed public API or a CLI relay template"
      )
    ]
  end

  defp manifest_errors(manifests, payload) do
    refs = Enum.map(manifests, &ref/1)

    dupes =
      refs
      |> Enum.frequencies()
      |> Enum.filter(fn {_, n} -> n > 1 end)
      |> Enum.map(fn {r, _} -> "manifests: #{r} appears twice" end)

    agent_names =
      payload["manifests"] |> Items.agents() |> MapSet.new(&get_in(&1, ["metadata", "name"]))

    requires_items? = (get_in(payload, ["item", "requires", "items"]) || []) != []

    dupes ++
      Enum.flat_map(Enum.with_index(manifests), fn {doc, i} ->
        doc_errors(doc, "manifests[#{i}]", agent_names, requires_items?)
      end)
  end

  defp provider_spec?(%{"api" => "agent-cli", "relay" => true} = spec), do: map_size(spec) == 2

  defp provider_spec?(%{"api" => "openai", "baseUrl" => base, "default" => default} = spec) do
    Enum.all?(Map.keys(spec), &(&1 in ~w(api baseUrl default models))) and
      provider_base?(base) and model_id?(default) and
      provider_models?(Map.get(spec, "models", [default]), default)
  end

  defp provider_spec?(_), do: false

  # Publication checks syntax offline. Ragentic approves and resolves destinations at runtime.
  defp provider_base?(base) when is_binary(base) and byte_size(base) <= 2_048 do
    case URI.new(base) do
      {:ok,
       %URI{
         scheme: "https",
         host: host,
         userinfo: nil,
         query: nil,
         fragment: nil,
         path: path
       }}
      when is_binary(host) and byte_size(host) <= 253 ->
        base == "https://" <> host <> (path || "") and
          provider_host?(host) and provider_path?(path)

      _ ->
        false
    end
  end

  defp provider_base?(_), do: false

  defp provider_host?(host) do
    labels = String.split(host, ".")

    length(labels) >= 2 and Enum.all?(labels, &Regex.match?(@dns_label, &1)) and
      not String.contains?(host, "--") and List.last(labels) not in @reserved_suffixes and
      :inet.parse_address(String.to_charlist(host)) == {:error, :einval}
  end

  defp provider_path?(path) when path in [nil, ""], do: true

  defp provider_path?("/" <> path) do
    path
    |> String.split("/")
    |> Enum.all?(&(&1 not in [".", ".."] and Regex.match?(@provider_segment, &1)))
  end

  defp provider_path?(_), do: false

  defp provider_models?(models, default) when is_list(models) and length(models) in 1..32 do
    default in models and Enum.all?(models, &model_id?/1) and Enum.uniq(models) == models
  end

  defp provider_models?(_, _), do: false

  defp model_id?(model), do: is_binary(model) and Regex.match?(@model_id, model)

  defp doc_errors(doc, where, agent_names, requires_items?) when is_map(doc) do
    kind = doc["kind"]
    meta = doc["metadata"]
    spec = doc["spec"] || %{}

    base = [
      need(is_binary(kind), "#{where}: kind is required"),
      need(
        kind not in @forbidden,
        "#{where}: kind #{kind} never ships in an item"
      ),
      need(kind in @forbidden or kind in @kinds, "#{where}: unknown kind #{inspect(kind)}"),
      need(
        is_map(meta) and is_binary(meta["name"]) and Regex.match?(@name, meta["name"]),
        "#{where}: metadata.name must be a manifest name"
      ),
      need(is_map(spec), "#{where}: spec must be an object")
    ]

    kind_errors =
      case kind do
        "ModelProvider" ->
          ["#{where}: ModelProvider may only ship as a standalone ModelProvider item"]

        "Agent" when is_map(spec) ->
          [
            need(
              not Map.has_key?(spec, "modelAffinity") or valid_affinity?(spec["modelAffinity"]),
              "#{where}: invalid spec.modelAffinity selector, preferences or price ceiling"
            ),
            need(
              not is_map(spec["modelAffinity"]) or not is_map(spec["ask"]) or
                Enum.all?(~w(model fallback), &is_nil(spec["ask"][&1])),
              "#{where}: modelAffinity conflicts with an ask model or fallback"
            ),
            need(
              not Map.has_key?(spec, "model"),
              "#{where}: an Agent carries no spec.model (install maps its suggested tier)"
            ),
            need(
              not Map.has_key?(spec, "fallback"),
              "#{where}: an Agent carries no spec.fallback"
            )
          ]

        "Team" when not requires_items? ->
          names = [spec["lead"] | List.wrap(spec["members"])] |> Enum.filter(&is_binary/1)

          for n <- names,
              not MapSet.member?(agent_names, n),
              do: "#{where}: Team #{meta["name"]} names #{n}, which is not an Agent of the item"

        "Package" ->
          inner = spec["manifests"] || []

          Enum.flat_map(Enum.with_index(inner), fn {d, j} ->
            if d["kind"] == "Package",
              do: ["#{where}.spec.manifests[#{j}]: no Package inside a Package"],
              else: doc_errors(d, "#{where}.spec.manifests[#{j}]", agent_names, requires_items?)
          end)

        _ ->
          []
      end

    base ++ kind_errors
  end

  defp doc_errors(_, where, _, _), do: ["#{where}: not a manifest"]

  defp ref(doc) when is_map(doc) do
    meta = doc["metadata"] || %{}
    "#{doc["kind"]}/#{meta["namespace"] || "-"}/#{meta["name"]}"
  end

  defp ref(_), do: "?"

  defp valid_affinity?(%{} = policy) do
    selector? = fn value -> is_binary(value) and byte_size(value) in 1..1024 end
    preferred = Map.get(policy, "preferred", [])
    cap = policy["maxUsdPerMillion"]

    map_size(policy) > 0 and
      Enum.all?(Map.keys(policy), &(&1 in ~w(required preferred maxUsdPerMillion))) and
      (not Map.has_key?(policy, "required") or selector?.(policy["required"])) and
      is_list(preferred) and length(preferred) <= 16 and Enum.all?(preferred, selector?) and
      (not Map.has_key?(policy, "maxUsdPerMillion") or (is_number(cap) and cap > 0))
  end

  defp valid_affinity?(_), do: false

  defp model_errors(manifests, models) do
    docs = Items.agents(manifests)
    agents = Enum.map(docs, &get_in(&1, ["metadata", "name"]))

    missing =
      for doc <- docs,
          name = get_in(doc, ["metadata", "name"]),
          not match?(%{"spec" => %{"modelAffinity" => %{}}}, doc),
          not Map.has_key?(models, name),
          do: "models: Agent #{name} has no suggested model"

    conflicts =
      for doc <- docs,
          name = get_in(doc, ["metadata", "name"]),
          match?(%{"spec" => %{"modelAffinity" => %{}}}, doc),
          Map.has_key?(models, name),
          do: "models: Agent #{name} already declares modelAffinity"

    extra = for {k, _} <- models, k not in agents, do: "models: #{k} is not an Agent of the item"

    shape =
      Enum.flat_map(models, fn {k, m} ->
        if is_map(m) do
          [
            need(m["tier"] in @tiers, "models.#{k}.tier must be large, medium or small"),
            need(
              is_nil(m["tools"]) or is_boolean(m["tools"]),
              "models.#{k}.tools must be true or false"
            ),
            need(
              is_nil(m["vision"]) or is_boolean(m["vision"]),
              "models.#{k}.vision must be true or false"
            ),
            need(
              is_nil(m["minContextTokens"]) or
                (is_integer(m["minContextTokens"]) and m["minContextTokens"] > 0),
              "models.#{k}.minContextTokens must be a positive integer"
            ),
            need(is_nil(m["why"]) or is_binary(m["why"]), "models.#{k}.why must be text"),
            need(examples?(m["examples"]), "models.#{k}.examples maps a vendor to model names")
          ]
        else
          ["models.#{k} must be an object"]
        end
      end)

    missing ++ conflicts ++ extra ++ shape
  end

  defp examples?(nil), do: true

  defp examples?(m) when is_map(m),
    do: Enum.all?(m, fn {k, v} -> is_binary(k) and strings?(v, 16, 128) end)

  defp examples?(_), do: false

  defp secrets(v, where) when is_map(v),
    do: Enum.flat_map(v, fn {k, x} -> secrets(x, "#{where}.#{k}") end)

  defp secrets(v, where) when is_list(v),
    do: v |> Enum.with_index() |> Enum.flat_map(fn {x, i} -> secrets(x, "#{where}[#{i}]") end)

  defp secrets(v, where) when is_binary(v) do
    if Regex.match?(@secret, v),
      do: ["#{String.trim_leading(where, ".")} looks like a real credential"],
      else: []
  end

  defp secrets(_, _), do: []

  ## The catalog

  @doc "Check curated item sources against plain JSON Git objects."
  def run(c, _opts \\ []) do
    categories = c |> Catalog.categories() |> Json.keys()
    app_ids = Catalog.app_ids(c)
    {object_errors, built} = check_objects(c)

    results =
      for id <- Items.ids(c) do
        try do
          payload = Items.load(c, id)
          errors = check(payload, categories: categories, app_ids: app_ids)

          errors =
            if payload["id"] == id, do: errors, else: errors ++ ["id differs from its folder"]

          listing = Path.join(Items.item_dir(c, id), "ITEM.md")

          stale =
            if File.read(listing) == {:ok, Items.render_listing(payload)},
              do: [],
              else: ["items/#{id}/ITEM.md"]

          {id, Enum.map(errors, &"items/#{id}: #{&1}"), pending(payload, Map.get(built, id)),
           stale}
        rescue
          e -> {id, ["items/#{id}: unreadable sources (#{Exception.message(e)})"], [], []}
        end
      end

    ids = Items.ids(c)
    removed = for {id, _} <- built, id not in ids, into: %{}, do: {id, ["removed from items/"]}

    %{
      errors: object_errors ++ Enum.flat_map(results, &elem(&1, 1)),
      waiting:
        results
        |> Enum.reject(fn {_, _, reasons, _} -> reasons == [] end)
        |> Map.new(fn {id, _, reasons, _} -> {id, reasons} end)
        |> Map.merge(removed),
      stale: Enum.flat_map(results, &elem(&1, 3))
    }
  end

  @doc "Print item validation results; return :ok or {:error, 1}."
  def report(c, opts \\ []) do
    %{errors: errors, waiting: waiting, stale: stale} = run(c, opts)
    errors = errors ++ Enum.map(stale, &"stale listing: #{&1}")
    errors = errors ++ Enum.map(Map.keys(waiting), &"item differs from built catalog: #{&1}")
    Enum.each(errors, &IO.puts("ERROR #{&1}"))
    if errors == [], do: :ok, else: {:error, 1}
  end

  @doc "Why an item's generated object differs from its sources."
  def pending(_payload, nil), do: ["not built yet"]

  def pending(payload, %{entry: entry, payload: built}) do
    cond do
      built == nil -> ["bundle missing or invalid"]
      not Items.same?(built, payload) -> ["sources changed"]
      Items.index_entry(payload, entry["digest"]) != entry -> ["listing changed"]
      true -> []
    end
  end

  defp check_objects(c) do
    path = Catalog.path(c, Items.index_file())

    with {:ok, bytes} <- File.read(path),
         {:ok, index} <- Manifests.Catalog.Content.index(bytes, "items_index") do
      Enum.reduce(index["entries"], {[], %{}}, fn entry, {errors, built} ->
        result =
          with {:ok, body} <- File.read(Items.bundle_path(c, entry["digest"])),
               {:ok, payload} <- Manifests.Catalog.Content.bundle(body, entry, "item", "id"),
               true <- Items.index_entry(payload, entry["digest"]) == entry do
            {:ok, payload}
          else
            _ -> {:error, :invalid_bundle}
          end

        case result do
          {:ok, payload} ->
            {errors, Map.put(built, entry["id"], %{entry: entry, payload: payload})}

          {:error, _} ->
            {errors ++
               ["items-index.json: #{entry["id"]}@#{entry["version"]} has an invalid bundle"],
             Map.put(built, entry["id"], %{entry: entry, payload: nil})}
        end
      end)
    else
      _ -> {["items-index.json: missing or invalid"], %{}}
    end
  end
end
