defmodule ManifestsWeb.ItemText do
  @moduledoc """
  The words the pages use for an item's labels: who it is for, what it needs
  from the person and how far it was tried. Labels are short machine values
  (`needs.api-key=true`, `tested=exercised`); a person reads sentences.
  """

  @audiences %{
    "developer" => "Software teams",
    "small-business" => "Small businesses",
    "plant" => "Plants and workshops",
    "household" => "Households",
    "operations" => "Operations",
    "marketing" => "Marketing",
    "sales" => "Sales",
    "support" => "Support",
    "finance" => "Finance",
    "data" => "Data",
    "security" => "Security",
    "general" => "Anyone"
  }

  @needs [
    {"nothing", "Nothing: runs as installed", "Runs as installed", "ok",
     "hero-check-circle-micro"},
    {"model", "A model", "Needs a model", "neutral", "hero-cpu-chip-micro"},
    {"api-key", "An API key", "Needs an API key", "note", "hero-key-micro"},
    {"connection", "A connection", "Needs a connection", "note", "hero-link-micro"},
    {"service", "An outside service", "Uses an outside service", "neutral",
     "hero-globe-alt-micro"}
  ]

  @tested %{
    "exercised" => %{
      short: "Installed and run",
      long:
        "Installed into a fresh Ragentic organization in a test, where everything it installs became ready and ran once: a workflow to its end, a stream on one message, a page rendered, an agent answering one message from a stand-in model. Calls to an outside service were answered with responses recorded from that service.",
      tone: "ok",
      icon: "hero-check-badge-micro"
    },
    "installed" => %{
      short: "Installed, not run live",
      long:
        "Installed into a fresh Ragentic organization in a test: its manifests apply. It was not run against the live service it talks to, because that takes your own account, key or connection.",
      tone: "warn",
      icon: "hero-exclamation-triangle-micro"
    },
    "validated" => %{
      short: "Checked, not installed",
      long:
        "Its sources pass the catalog's checks. Nobody has installed it in a test, so treat it as untested.",
      tone: "warn",
      icon: "hero-exclamation-triangle-micro"
    }
  }

  @facet_order ~w(audience needs category tested origin)

  @doc "The filter groups of the browse page, in the order a person narrows by."
  def facets(labels, pairs) when is_map(labels) do
    needs =
      for {value, label, _, _, _} <- @needs,
          count = get_in(labels, ["needs.#{value}", "true"]),
          pair = "needs.#{value}=true" do
        %{pair: pair, label: label, count: count, selected: pair in pairs}
      end

    groups = %{
      "audience" => {"For", options(labels["audience"], "audience", pairs, &audience/1)},
      "needs" => {"What it needs", needs},
      "category" => {"Category", options(labels["category"], "category", pairs, &humanize/1)},
      "tested" => {"How far it was tried", options(labels["tested"], "tested", pairs, &tried/1)},
      "origin" => {"From", options(labels["origin"], "origin", pairs, &origin/1)}
    }

    for key <- @facet_order, {title, [_ | _] = options} <- [groups[key]] do
      %{key: key, title: title, options: options}
    end
  end

  defp options(nil, _key, _pairs, _name), do: []

  defp options(values, key, pairs, name) do
    values
    |> Enum.reject(fn {value, _} -> value == "" end)
    |> Enum.sort_by(fn {value, count} -> {-count, value} end)
    |> Enum.map(fn {value, count} ->
      pair = "#{key}=#{value}"
      %{pair: pair, label: name.(value), count: count, selected: pair in pairs}
    end)
  end

  @doc "Who an entry is for, in words."
  def audience(value), do: Map.get(@audiences, value, humanize(value))

  defp tried(value), do: get_in(@tested, [value, :short]) || humanize(value)

  @doc "Where an entry's definition comes from, in words."
  def origin("ragentic"), do: "Ragentic"
  def origin("agency-agents"), do: "The Agency"
  def origin(value), do: humanize(value)

  @doc """
  Manifest text as a person reads it: each `{{install.NAME}}` placeholder (spaces
  inside the braces allowed) becomes the parameter's declared default, else its
  label in angle quotes (`‹Place›`), else the name in angle quotes. `params` is
  the item's `params` map; `{{install.workspace}}` uses its workspace default.
  Not for the published YAML, which stays exactly as written.
  """
  def fill(text, params) when is_binary(text) do
    params = if is_map(params), do: params, else: %{}

    Regex.replace(~r/\{\{\s*install\.([\w.-]+)\s*\}\}/, text, fn _, name ->
      case params[name] do
        %{"default" => d} when is_binary(d) and d != "" -> d
        %{"default" => d} when is_number(d) or is_boolean(d) -> to_string(d)
        %{"label" => l} when is_binary(l) and l != "" -> "‹#{l}›"
        _ -> "‹#{name}›"
      end
    end)
  end

  def fill(text, _params), do: text

  @doc "A slug as words: `software-development` is Software development."
  def humanize(value) when is_binary(value) do
    value |> String.replace(["-", "_"], " ") |> String.capitalize()
  end

  def humanize(_), do: ""

  @doc """
  The one chip a card shows for what an entry needs: the most demanding
  thing (a key before a connection before a model), or that it needs nothing.
  Nil when the entry carries no needs labels.
  """
  def needs_summary(labels) when is_map(labels) do
    present = for {value, _, _, _, _} <- @needs, labels["needs.#{value}"] == "true", do: value
    order = ~w(api-key connection model service nothing)

    with value when is_binary(value) <- Enum.find(order, &(&1 in present)),
         {_, _, short, tone, icon} <- List.keyfind(@needs, value, 0) do
      more = length(present) - 1

      %{
        label: if(more > 0, do: "#{short} +#{more}", else: short),
        tone: tone,
        icon: icon
      }
    else
      _ -> nil
    end
  end

  @doc "How far an entry was tried (`%{short, long, tone, icon}`), or nil when it does not say."
  def tested(labels) when is_map(labels), do: Map.get(@tested, labels["tested"])
end
