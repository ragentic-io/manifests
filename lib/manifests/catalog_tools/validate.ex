defmodule Manifests.CatalogTools.Validate do
  @moduledoc """
  Check an application's curated source and the deterministic Git catalog build.
  """

  alias Manifests.CatalogTools.{Catalog, Graph, Json, Py}

  @id_re ~S"\A[a-z0-9][a-z0-9._-]{0,127}\z"
  @secret_re ~S"sk_live_[0-9A-Za-z]{16,}|gh[pousr]_[0-9A-Za-z]{30,}|xox[abpr]-[0-9A-Za-z-]{20,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----"
  @secret_ok_re ~S"EXAMPLE|example|\.\.\.|…"

  @doc "Whether `id` is a valid application id."
  def valid_id?(id), do: is_binary(id) and Regex.match?(regex(:id), id)

  defp regex(name) do
    key = {__MODULE__, name}

    case :persistent_term.get(key, nil) do
      nil ->
        source =
          case name do
            :id -> @id_re
            :secret -> @secret_re
            :secret_ok -> @secret_ok_re
          end

        r = Regex.compile!(source, "u")
        :persistent_term.put(key, r)
        r

      r ->
        r
    end
  end

  # --- Applications -----------------------------------------------------------

  @doc "Problems with one application's sources, in the Python tool's order."
  def check_app(c, app_id, payload, listing) do
    # `_need(errors, cond, msg)` appends to a list in Python; keep that shape with a
    # per-call accumulator in the process dictionary.
    key = {__MODULE__, make_ref()}
    Process.put(key, [])

    try do
      do_check_app(c, app_id, payload, listing, fn cond, msg ->
        unless cond, do: Process.put(key, [resolve_msg(msg) | Process.get(key)])
        cond
      end)

      key |> Process.get() |> Enum.reverse()
    after
      Process.delete(key)
    end
  end

  defp resolve_msg(f) when is_function(f, 0), do: f.()
  defp resolve_msg(msg), do: msg

  defp do_check_app(c, app_id, payload, listing, need) do
    need.(valid_id?(app_id), "directory name must match [a-z0-9][a-z0-9._-]{0,127}")

    if need.(Json.dict?(payload), "manifest.json must be a JSON object") do
      check_payload(c, app_id, payload, listing, need)
    end
  end

  defp check_payload(c, app_id, payload, listing, need) do
    get = &Json.get(payload, &1)
    need.(Json.get(payload, "app", app_id) == app_id, "`app` must equal the directory name")
    need.(Json.get(payload, "kind", "bundle") == "bundle", "`kind` must be \"bundle\"")

    protocol = get.("protocol")
    protocols = Catalog.protocols()
    need.(protocol in protocols, "`protocol` must be one of #{Enum.join(protocols, ", ")}")
    v = get.("version")
    need.(is_binary(v) and byte_size(v) in 1..128, "`version` must be 1-128 bytes")
    need.(is_binary(get.("readiness")), "`readiness` is required")
    need.(Json.dict?(get.("review_required")), "`review_required` is required")
    prov = get.("provenance")

    if need.(Json.dict?(prov), "`provenance` is required") do
      need.(is_binary(Json.get(prov, "url")), "`provenance.url` must name the source definition")

      need.(
        Regex.match?(~r/\A[0-9a-f]{64}\z/, Py.str(Json.get(prov, "sha256"))),
        "`provenance.sha256` must be hex"
      )
    end

    m = get.("manifest")

    document =
      if need.(Json.dict?(m), "`manifest` is required") do
        need.(
          Json.get(m, "apiVersion") == "ragentic.dev/v1",
          "`manifest.apiVersion` must be ragentic.dev/v1"
        )

        need.(
          Json.get(m, "kind") == "ConnectorTemplate",
          "`manifest.kind` must be ConnectorTemplate"
        )

        need.(
          m |> Json.get("metadata") |> Py.py_or(%{}) |> Json.get("name") == app_id,
          "`manifest.metadata.name` must equal the id"
        )

        spec = m |> Json.get("spec") |> Py.py_or(%{})
        need.(is_binary(Json.get(spec, "title")), "`manifest.spec.title` is required")
        base = spec |> Json.get("base") |> Py.py_or(%{})

        need.(
          Json.get(base, "protocol") == protocol,
          "`manifest.spec.base.protocol` must equal `protocol`"
        )

        specification = base |> Json.get("specification") |> Py.py_or(%{})
        document = Json.get(specification, "document")

        need.(
          Json.dict?(document) or
            (protocol == "graphql" and is_binary(Json.get(specification, "text"))),
          "`manifest.spec.base.specification` needs a `document` object (or SDL `text` for GraphQL)"
        )

        if Json.has?(base, "endpoint") do
          need.(
            String.starts_with?(Py.str(Json.get(base, "endpoint")), "https://"),
            "`manifest.spec.base.endpoint` must be https"
          )
        end

        secrets(Json.get(base, "headers", %{}), "manifest.spec.base.headers", need)
        document
      end

    graph = get.("graph")

    if need.(Json.dict?(graph), "`graph` is required") do
      nodes = Json.get(graph, "nodes")
      edges = Json.get(graph, "edges")

      if need.(is_list(nodes) and is_list(edges), "`graph` needs nodes and edges") do
        ids = for n <- nodes, Json.dict?(n), into: MapSet.new(), do: Json.plain(Json.get(n, "id"))

        need.(
          Enum.all?(nodes, &(Json.dict?(&1) and Json.has?(&1, "id") and Json.has?(&1, "kind"))),
          "graph nodes need id and kind"
        )

        need.(
          Enum.all?(edges, fn x ->
            MapSet.member?(ids, Json.plain(Json.get(x, "from"))) and
              MapSet.member?(ids, Json.plain(Json.get(x, "to")))
          end),
          "graph edges must join known nodes"
        )

        if protocol == "openapi" and Json.dict?(document) do
          need.(
            Graph.sorted_graph(graph) == Graph.sorted_graph(Graph.openapi_graph(app_id, document)),
            "`graph` is out of date; run `python tools/catalog.py graph #{app_id}`"
          )
        end
      end
    end

    check_listing(c, listing, need)
    check_catalog(payload, listing, m, need)

    for k <- ~w(setup a2ui), do: secrets(Json.get(payload, k, %{}), k, need)

    need.(
      byte_size(Json.canonical(payload)) <= Catalog.max_payload(),
      "payload is larger than 16 MiB"
    )
  end

  defp check_listing(c, listing, need) do
    title = Json.get(listing, "title")

    need.(
      is_binary(title) and byte_size(title) in 1..256,
      "front matter `title` must be 1-256 bytes"
    )

    need.(
      Json.get(listing, "catalog") in Catalog.catalog_names(),
      "front matter `catalog` must be \"published\" or \"drafts\""
    )

    if Json.has?(listing, "logo") do
      need.(
        String.starts_with?(Py.str(Json.get(listing, "logo")), "https://"),
        "front matter `logo` must be an https URL"
      )
    end

    cats = Json.get(listing, "categories")
    known = Catalog.categories(c)
    max = Catalog.max_categories()

    if need.(
         is_list(cats) and length(cats) in 1..max and
           length(Enum.uniq_by(cats, &Json.plain/1)) == length(cats),
         "front matter `categories` must list 1-#{max} distinct ids from categories.json"
       ) do
      unknown = Enum.reject(cats, &Json.has?(known, &1))

      need.(
        unknown == [],
        fn ->
          "front matter `categories` has unknown ids #{Py.repr(unknown)}; see categories.json"
        end
      )
    end

    need.(
      Enum.all?(Json.keys(listing), &(&1 in ~w(title catalog categories logo))),
      "front matter allows only title, catalog, categories and logo"
    )
  end

  defp check_catalog(payload, listing, m, need) do
    catalog = Json.get(listing, "catalog")

    if catalog == "drafts" do
      need.(
        is_binary(Json.get(payload, "setup_verification")),
        "drafts need `setup_verification`"
      )

      need.(
        Json.get(payload, "readiness") in Catalog.draft_readiness(),
        "drafts need `readiness` #{Enum.join(Catalog.draft_readiness(), " or ")}"
      )
    end

    if catalog in Catalog.catalog_names() and Json.dict?(m) do
      status = if catalog == "drafts", do: "draft", else: "published"

      need.(
        m |> Json.get("spec") |> Py.py_or(%{}) |> Json.get("status") == status,
        "#{catalog} need `manifest.spec.status` \"#{status}\""
      )
    end

    if catalog == "published" do
      need.(
        Json.get(payload, "readiness") not in Catalog.not_connectable(),
        "published apps cannot have readiness discovered/preview_only"
      )

      setup = payload |> Json.get("setup") |> Py.py_or(%{})
      need.(Json.dict?(Json.get(setup, "credential")), "published apps need `setup.credential`")

      need.(
        Json.dict?(Json.get(setup, "probe")),
        "published apps need a `setup.probe` connection test"
      )

      rights = payload |> Json.get("rights") |> Py.py_or(%{})

      need.(
        Json.dict?(Json.get(rights, "source")),
        "published apps need `rights.source` (license)"
      )

      need.(
        Json.dict?(Json.get(rights, "brand")),
        "published apps need `rights.brand` (attribution)"
      )

      need.(
        payload |> Json.get("a2ui") |> Py.py_or(%{}) |> Json.get("messages") |> Py.truthy?(),
        "published apps need an `a2ui` setup form"
      )
    end
  end

  defp secrets(obj, where, need) do
    cond do
      Json.dict?(obj) ->
        for {k, v} <- Json.items(obj), do: secrets(v, "#{where}.#{Py.str(k)}", need)

      is_list(obj) ->
        obj |> Enum.with_index() |> Enum.each(fn {v, i} -> secrets(v, "#{where}[#{i}]", need) end)

      is_binary(obj) ->
        need.(
          not (Regex.match?(regex(:secret), obj) and not Regex.match?(regex(:secret_ok), obj)),
          "#{where} looks like a real credential"
        )

      true ->
        :ok
    end
  end

  # --- Generated objects ---------------------------------------------------------

  @doc "Check that source files, plain JSON objects and generated listings agree."
  def run(c, _opts \\ []) do
    Manifests.CatalogTools.Build.check(c)
  end
end
