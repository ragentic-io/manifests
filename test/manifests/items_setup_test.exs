defmodule Manifests.ItemsSetupTest do
  @moduledoc """
  What an item asks of the person installing it: the setup declarations are
  checked, every placeholder is declared, and Ragentic's own sources import
  with the labels their declarations imply.
  """
  use ExUnit.Case, async: true

  alias Manifests.Items.{RagenticSources, Setup, Validate}

  @examples %{"tiers" => %{"small" => %{"anthropic" => ["claude-haiku-5-5"]}}}

  defp source(extra \\ "") do
    """
    id: weather-note
    kind: Workflow
    title: Weather note
    description: Fetches the weather for a town.
    categories: [home]
    audience: household
    domain: weather
    workspace: home
    params:
      place: {label: Place, help: The town to check., default: Wellington, order: 1}
      api_key:
        label: Weather key
        kind: secret
        required: true
        help: A key from the weather service.
        credential: {type: api_key_header, header: X-Api-Key}
        link: {label: Get one, url: "https://weather.example.com/keys"}
        order: 2
    requires:
      services:
        - {title: Weather service, url: "https://weather.example.com/docs", why: The forecast comes from it.}
    manifests:
      - kind: Workflow
        metadata: {name: weather-note}
        spec:
          description: "Weather for {{install.place}}"
          triggers: [{type: manual}]
          nodes:
            - {id: start, type: trigger}
            - id: fetch
              type: http
              config: {url: "https://weather.example.com/v1?q={{install.place}}", credential: "{{install.api_key}}"}
          edges: [{from: start, to: fetch}]
    #{extra}
    """
  end

  defp payload(text \\ source(), report \\ %{}) do
    text
    |> RagenticSources.payload(
      "catalog/sources/ragentic/home/weather-note.yaml",
      @examples,
      report
    )
    |> Map.put("version", "1.0.0")
  end

  test "a source becomes an item with what every item shares filled in" do
    item = payload()

    assert Validate.check(item, categories: ["home"]) == []
    assert [%{"apiVersion" => "ragentic.io/v1", "metadata" => meta}] = item["manifests"]
    assert meta["namespace"] == "home"
    assert item["item"]["params"]["workspace"]["default"] == "home"
    assert item["rights"]["license"] == "PolyForm-Noncommercial-1.0.0"
    assert item["provenance"]["path"] == "catalog/sources/ragentic/home/weather-note.yaml"

    assert item["item"]["labels"] == %{
             "kind" => "workflow",
             "origin" => "ragentic",
             "category" => "home",
             "audience" => "household",
             "domain" => "weather",
             "needs.api-key" => "true",
             "needs.service" => "true",
             "tested" => "validated"
           }
  end

  test "tested comes from the install report, never from the source" do
    assert payload(source(), %{"weather-note" => "installed"})["item"]["labels"]["tested"] ==
             "installed"
  end

  test "the page's needs name each outside dependency with where it is obtained" do
    needs = Setup.needs(payload())

    assert %{type: :secret, title: "Weather key", required: true, link: %{label: "Get one"}} =
             Enum.find(needs, &(&1.type == :secret))

    assert %{type: :service, link: %{url: "https://weather.example.com/docs"}} =
             Enum.find(needs, &(&1.type == :service))

    assert %{type: :answer, title: "Place", detail: detail} =
             Enum.find(needs, &(&1.type == :answer))

    assert detail =~ "Default: Wellington"
  end

  test "agents of one need are one row" do
    models = %{
      "a" => %{"tier" => "medium", "tools" => true},
      "b" => %{"tier" => "medium", "tools" => true},
      "c" => %{"tier" => "large", "tools" => true}
    }

    assert [%{title: "A large model that can call tools"}, %{title: medium, detail: detail}] =
             Setup.needs(%{"item" => %{}, "models" => models})

    assert medium == "A medium model that can call tools"
    assert detail =~ "For a, b."
  end

  test "a placeholder must be declared and a parameter used" do
    undeclared = String.replace(source(), "Weather for {{install.place}}", "For {{install.town}}")
    errors = Validate.check(payload(undeclared), categories: ["home"])
    assert "manifests use {{install.town}}, which item.params does not declare" in errors

    unused =
      String.replace(
        source(),
        "  place: {label",
        "  spare: {label: Spare, help: Not used., default: x}\n  place: {label"
      )

    errors = Validate.check(payload(unused), categories: ["home"])
    assert "item.params.spare is never used as {{install.spare}}" in errors
  end

  test "a secret needs the page that issues it and the kind of credential it is" do
    item = payload()

    no_link = update_in(item, ["item", "params", "api_key"], &Map.delete(&1, "link"))
    assert Enum.any?(Validate.check(no_link, categories: ["home"]), &(&1 =~ "link is required"))

    http =
      put_in(item, ["item", "params", "api_key", "link", "url"], "http://weather.example.com")

    assert Enum.any?(Validate.check(http, categories: ["home"]), &(&1 =~ "https url"))

    no_type = put_in(item, ["item", "params", "api_key", "credential"], %{})
    assert Enum.any?(Validate.check(no_type, categories: ["home"]), &(&1 =~ "credential.type"))

    defaulted = put_in(item, ["item", "params", "api_key", "default"], "abc")
    assert Enum.any?(Validate.check(defaulted, categories: ["home"]), &(&1 =~ "no default"))
  end

  test "a field has a label and help, and a default or an example" do
    item = payload()

    bare = put_in(item, ["item", "params", "place"], %{"default" => "x"})
    errors = Validate.check(bare, categories: ["home"])
    assert Enum.any?(errors, &(&1 =~ "place.label is required"))
    assert Enum.any?(errors, &(&1 =~ "place.help is required"))

    nothing =
      put_in(item, ["item", "params", "place"], %{"label" => "Place", "help" => "A town."})

    assert Enum.any?(Validate.check(nothing, categories: ["home"]), &(&1 =~ "give a default"))

    required =
      put_in(item, ["item", "params", "place"], %{
        "label" => "Place",
        "help" => "A town.",
        "required" => true,
        "example" => "Wellington"
      })

    assert Validate.check(required, categories: ["home"]) == []
  end

  test "the needs labels cannot drift from what the item declares" do
    item = payload()
    wrong = update_in(item, ["item", "labels"], &Map.delete(&1, "needs.api-key"))

    assert Enum.any?(
             Validate.check(wrong, categories: ["home"]),
             &(&1 =~ "needs.* labels must be")
           )
  end

  test "an outside service gives an https page" do
    item =
      put_in(payload(), ["item", "requires", "services"], [%{"title" => "X", "url" => "ftp://x"}])

    assert Enum.any?(Validate.check(item, categories: ["home"]), &(&1 =~ "requires.services[0]"))
  end
end
