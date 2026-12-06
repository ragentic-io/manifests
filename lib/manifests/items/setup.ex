defmodule Manifests.Items.Setup do
  @moduledoc """
  What an item asks of the person installing it, and where they get it.

  An item declares its setup in two places of `item.json`, both read by
  Ragentic's install form and by the item's page here:

    * `item.params` — one object per parameter name. `workspace` is the
      install's own field (`default`, `description`). Every other parameter is
      a form field: `label`, `kind` (text, url, email, integer, boolean, enum
      or secret), `help`, `default`, `required`, `options` (enum), `pattern`,
      `placeholder`, `order` and `link` (`{label, url}`: where the person gets
      the value). A manifest uses it as `{{install.NAME}}`.

      A `secret` parameter never has a default. Ragentic stores what the
      person types as a Credential in their vault and substitutes the
      Credential's **name**, so the item says what kind of Credential it is
      (`credential: {type: static_bearer | api_key_header | basic, header?,
      prefix?}`) and must link to the page that issues it.

    * `item.requires` — what must exist besides the answers: `connectors`
      (`[{kind, title?, why?, link?}]`, a connection the person makes in
      Ragentic), `services` (`[{title, url, why?}]`, an outside service the
      manifests talk to, with the page where it is obtained or documented),
      `items` and `ragentic`.

  `errors/2` is the validation; `fields/1`, `needs/1` and `needs_labels/1`
  are what the pages and the index read.
  """

  @kinds ~w(text url email integer boolean enum secret)
  @credential_types ~w(static_bearer api_key_header basic)
  @param ~r/\A[a-z][a-z0-9_]{0,39}\z/
  @placeholder ~r/\{\{\s*install\.([A-Za-z0-9_.-]*)\s*\}\}/
  @param_keys ~w(label kind help description default required options pattern placeholder example order link credential)
  @connector_kind ~r/\A[a-z0-9][a-z0-9._-]{0,63}\z/

  def kinds, do: @kinds

  @doc "The setup fields of an item, in form order (the workspace is not one)."
  def fields(item) when is_map(item) do
    (item["params"] || %{})
    |> Enum.filter(fn {name, decl} -> name != "workspace" and is_map(decl) end)
    |> Enum.map(fn {name, decl} ->
      kind = if decl["kind"] in @kinds, do: decl["kind"], else: "text"

      %{
        name: name,
        label: decl["label"] || humanize(name),
        kind: kind,
        help: decl["help"] || decl["description"],
        default: if(kind == "secret", do: nil, else: scalar(decl["default"])),
        required: decl["required"] == true,
        secret: kind == "secret",
        options: options(decl["options"]),
        link: link(decl["link"]),
        credential: decl["credential"],
        order: if(is_integer(decl["order"]), do: decl["order"], else: 1000)
      }
    end)
    |> Enum.sort_by(&{&1.order, &1.name})
  end

  def fields(_), do: []

  defp humanize(name), do: name |> String.replace("_", " ") |> String.capitalize()
  defp scalar(v) when is_binary(v), do: v
  defp scalar(v) when is_integer(v) or is_boolean(v), do: to_string(v)
  defp scalar(_), do: nil

  defp options(list) when is_list(list) do
    Enum.flat_map(list, fn
      v when is_binary(v) -> [%{value: v, label: v}]
      %{"value" => v} = o when is_binary(v) -> [%{value: v, label: o["label"] || v}]
      _ -> []
    end)
  end

  defp options(_), do: []

  defp link(%{"url" => "https://" <> _ = url} = link),
    do: %{label: link["label"] || "Get one", url: url}

  defp link(_), do: nil

  @doc """
  Everything an item needs from the person, as rows a page can list:
  `%{type, title, detail, link}` with `type` one of `:model`, `:secret`,
  `:answer`, `:connection`, `:service`.
  """
  def needs(payload) do
    item = payload["item"] || %{}
    requires = item["requires"] || %{}

    # one row per kind of model, however many agents ask for it
    models =
      (payload["models"] || %{})
      |> Enum.filter(fn {_, m} -> is_map(m) and is_binary(m["tier"]) end)
      |> Enum.group_by(
        fn {_, m} -> {m["tier"], m["tools"] == true, m["vision"] == true} end,
        fn {agent, _} -> agent end
      )
      |> Enum.sort_by(fn {{tier, _, _}, _} ->
        Enum.find_index(~w(large medium small), &(&1 == tier))
      end)
      |> Enum.map(fn {{tier, tools?, vision?}, agents} ->
        can =
          [if(tools?, do: "call tools"), if(vision?, do: "read images")]
          |> Enum.reject(&is_nil/1)
          |> Enum.join(" and ")

        who =
          case Enum.sort(agents) do
            [one] -> "For #{one}."
            many when length(many) <= 4 -> "For #{Enum.join(many, ", ")}."
            many -> "For #{length(many)} agents."
          end

        %{
          type: :model,
          title: "A #{tier} model" <> if(can == "", do: "", else: " that can #{can}"),
          detail:
            who <> " Ragentic maps it to one of your model providers and lets you choose another.",
          link: nil
        }
      end)

    answers =
      for f <- fields(item) do
        %{
          type: if(f.secret, do: :secret, else: :answer),
          title: f.label,
          detail:
            [f.help, if(f.default, do: "Default: #{f.default}")]
            |> Enum.reject(&is_nil/1)
            |> Enum.join(" "),
          link: f.link,
          required: f.required
        }
      end

    connections =
      for %{"kind" => kind} = c <- List.wrap(requires["connectors"]) do
        %{
          type: :connection,
          title: c["title"] || "A #{kind} connection",
          detail: c["why"] || "",
          link: link(c["link"])
        }
      end

    services =
      for %{"title" => title} = s <- List.wrap(requires["services"]) do
        %{type: :service, title: title, detail: s["why"] || "", link: link_to(s["url"])}
      end

    models ++ answers ++ connections ++ services
  end

  defp link_to("https://" <> _ = url), do: %{label: URI.parse(url).host, url: url}
  defp link_to(_), do: nil

  @doc """
  The `needs.<what>` labels an item's declarations imply, so a person can
  filter by what an entry needs before opening it: `model`, `api-key`,
  `connection`, `service`, or `nothing` when it runs as installed.
  """
  def needs_labels(payload) do
    item = payload["item"] || %{}
    requires = item["requires"] || %{}

    found =
      [
        if(map_size(payload["models"] || %{}) > 0 or affinity?(payload["manifests"]),
          do: "model"
        ),
        if(Enum.any?(fields(item), & &1.secret), do: "api-key"),
        if(List.wrap(requires["connectors"]) != [], do: "connection"),
        if(List.wrap(requires["services"]) != [], do: "service")
      ]
      |> Enum.reject(&is_nil/1)

    found = if found == [], do: ["nothing"], else: found
    Map.new(found, &{"needs.#{&1}", "true"})
  end

  defp affinity?(manifests) when is_list(manifests),
    do: Enum.any?(manifests, &match?(%{"spec" => %{"modelAffinity" => %{}}}, &1))

  defp affinity?(_), do: false

  # ------------------------------------------------------------- validation

  @doc "Problems with an item payload's params, requires, placeholders and needs labels."
  def errors(payload) do
    item = payload["item"] || %{}
    manifests = payload["manifests"] || []
    params = if is_map(item["params"]), do: item["params"], else: %{}
    declared = params |> Map.keys() |> MapSet.new()
    used = placeholders(manifests)

    labels = if is_map(item["labels"]), do: item["labels"], else: %{}
    have = for {"needs." <> _ = k, v} <- labels, into: %{}, do: {k, v}
    want = needs_labels(payload)

    param_errors(params) ++
      requires_errors(item["requires"]) ++
      for(
        name <- Enum.sort(used),
        not MapSet.member?(declared, name) and name != "workspace",
        do: "manifests use {{install.#{name}}}, which item.params does not declare"
      ) ++
      for(
        name <- Enum.sort(declared),
        name != "workspace",
        not MapSet.member?(used, name),
        do: "item.params.#{name} is never used as {{install.#{name}}}"
      ) ++
      if have == want or (have == %{} and not Map.has_key?(labels, "tested")) do
        []
      else
        [
          "item.labels: the needs.* labels must be #{inspect(want)} for what the item declares (found #{inspect(have)})"
        ]
      end
  end

  defp param_errors(params) do
    Enum.flat_map(Enum.sort(params), fn
      {"workspace", decl} ->
        if is_map(decl) and is_binary(decl["default"]) and
             Regex.match?(~r/\A[a-z0-9]([-a-z0-9]{0,61}[a-z0-9])?\z/, decl["default"]),
           do: [],
           else: ["item.params.workspace.default must be a workspace name"]

      {name, decl} when is_map(decl) ->
        where = "item.params.#{name}"
        kind = Map.get(decl, "kind", "text")

        [
          need(Regex.match?(@param, name), "#{where}: a parameter name is a-z, 0-9 and _"),
          need(
            Enum.all?(Map.keys(decl), &(&1 in @param_keys)),
            "#{where}: unknown key (allowed: #{Enum.join(@param_keys, ", ")})"
          ),
          need(kind in @kinds, "#{where}.kind must be one of #{Enum.join(@kinds, ", ")}"),
          need(
            is_binary(decl["label"]) and byte_size(decl["label"]) in 1..80,
            "#{where}.label is required (at most 80 bytes): what the form calls it"
          ),
          need(
            is_binary(decl["help"] || decl["description"]) and
              byte_size(decl["help"] || decl["description"]) in 1..400,
            "#{where}.help is required (at most 400 bytes): one plain sentence"
          ),
          need(
            is_nil(decl["default"]) or is_binary(decl["default"]) or is_integer(decl["default"]) or
              is_boolean(decl["default"]),
            "#{where}.default must be text, a whole number or true/false"
          ),
          need(
            is_nil(decl["required"]) or is_boolean(decl["required"]),
            "#{where}.required must be true or false"
          ),
          need(
            (decl["required"] == true and (scalar(decl["example"]) != nil or kind == "secret")) or
              not is_nil(decl["default"]),
            "#{where}: give a default, or mark it required with an example, so an install never substitutes nothing and can be tried"
          ),
          need(is_nil(decl["order"]) or is_integer(decl["order"]), "#{where}.order: a number"),
          need(
            is_nil(decl["pattern"]) or
              (is_binary(decl["pattern"]) and match?({:ok, _}, Regex.compile(decl["pattern"]))),
            "#{where}.pattern must be a regular expression"
          ),
          need(
            kind != "enum" or (options(decl["options"]) != [] and default_in?(decl)),
            "#{where}: an enum lists options, and its default is one of them"
          ),
          need(
            is_nil(decl["link"]) or link(decl["link"]) != nil,
            "#{where}.link must be {label, url} with an https url"
          )
        ] ++ secret_errors(where, kind, decl)

      {name, _} ->
        ["item.params.#{name} must be an object"]
    end)
    |> Enum.reject(&is_nil/1)
  end

  defp default_in?(%{"default" => nil}), do: true

  defp default_in?(decl),
    do:
      not Map.has_key?(decl, "default") or
        Enum.any?(options(decl["options"]), &(&1.value == to_string(decl["default"])))

  defp secret_errors(where, "secret", decl) do
    credential = decl["credential"]

    [
      need(is_nil(decl["default"]), "#{where}: a secret has no default"),
      need(
        link(decl["link"]) != nil,
        "#{where}.link is required for a secret: the https page that issues it"
      ),
      need(
        is_map(credential) and credential["type"] in @credential_types,
        "#{where}.credential.type must be one of #{Enum.join(@credential_types, ", ")}"
      ),
      need(
        not is_map(credential) or credential["type"] != "api_key_header" or
          (is_binary(credential["header"]) and
             Regex.match?(~r/\A[A-Za-z0-9-]{1,64}\z/, credential["header"])),
        "#{where}.credential.header is required for api_key_header"
      ),
      need(
        not is_map(credential) or
          Enum.all?(Map.keys(credential), &(&1 in ~w(type header prefix usernameLabel name))),
        "#{where}.credential: unknown key"
      )
    ]
  end

  defp secret_errors(where, _kind, decl),
    do: [need(is_nil(decl["credential"]), "#{where}.credential is for a secret parameter")]

  defp requires_errors(nil), do: []

  defp requires_errors(requires) when is_map(requires) do
    connectors =
      case requires["connectors"] do
        nil ->
          []

        list when is_list(list) ->
          for {c, i} <- Enum.with_index(list) do
            need(
              is_map(c) and is_binary(c["kind"]) and Regex.match?(@connector_kind, c["kind"]) and
                Enum.all?(Map.keys(c), &(&1 in ~w(kind title why link))) and
                (is_nil(c["link"]) or link(c["link"]) != nil),
              "item.requires.connectors[#{i}] must be {kind, title?, why?, link?: {label, url}}"
            )
          end

        _ ->
          ["item.requires.connectors must be a list"]
      end

    services =
      case requires["services"] do
        nil ->
          []

        list when is_list(list) ->
          for {s, i} <- Enum.with_index(list) do
            need(
              is_map(s) and is_binary(s["title"]) and byte_size(s["title"]) in 1..80 and
                link_to(s["url"]) != nil and
                (is_nil(s["why"]) or is_binary(s["why"])) and
                Enum.all?(Map.keys(s), &(&1 in ~w(title url why))),
              "item.requires.services[#{i}] must be {title, url (https), why?}"
            )
          end

        _ ->
          ["item.requires.services must be a list"]
      end

    Enum.reject(connectors ++ services, &is_nil/1)
  end

  defp requires_errors(_), do: []

  defp need(true, _), do: nil
  defp need(_, msg), do: msg

  @doc "Every `{{install.NAME}}` name used anywhere in the manifests."
  def placeholders(v), do: v |> collect(MapSet.new())

  defp collect(v, acc) when is_binary(v) do
    @placeholder
    |> Regex.scan(v)
    |> Enum.reduce(acc, fn [_, name], acc -> MapSet.put(acc, name) end)
  end

  defp collect(v, acc) when is_list(v), do: Enum.reduce(v, acc, &collect/2)

  defp collect(v, acc) when is_map(v),
    do: Enum.reduce(v, acc, fn {_, x}, acc -> collect(x, acc) end)

  defp collect(_, acc), do: acc
end
