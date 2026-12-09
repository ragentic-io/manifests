defmodule Manifests.ItemsTest do
  use ExUnit.Case, async: true

  alias Manifests.{CatalogFixture, Items}
  alias Manifests.CatalogTools.Catalog
  alias Manifests.Items.{AgencyAgents, AgencyRoles, Importer, RagenticExamples, Validate}
  alias Manifests.CatalogTools.Build

  @moduletag :tmp_dir
  @fixture Path.expand("../fixtures/agency-mini", __DIR__)

  defp payload(overrides \\ %{}) do
    CatalogFixture.item_payload(%{id: "designer", version: "1.0.0"}, 0)
    |> Map.drop(~w(not_before expires))
    |> Map.merge(overrides)
  end

  describe "validate" do
    test "a well-formed item passes" do
      assert Validate.check(payload(), categories: ["ai"]) == []
    end

    test "an Agent can publish a per-turn policy without a tier suggestion" do
      source = payload()
      [agent] = source["manifests"]
      policy = %{"required" => "tools=true", "maxUsdPerMillion" => 0.06}
      agent = put_in(agent, ["spec", "modelAffinity"], policy)
      item = %{source | "manifests" => [agent], "models" => %{}}
      assert Validate.check(item, categories: ["ai"]) == []

      assert Enum.any?(
               Validate.check(%{item | "models" => source["models"]}),
               &String.contains?(&1, "already declares modelAffinity")
             )

      invalid = put_in(agent, ["spec", "modelAffinity", "maxUsdPerMillion"], 0)

      assert Enum.any?(
               Validate.check(%{item | "manifests" => [invalid]}),
               &String.contains?(&1, "invalid spec.modelAffinity")
             )
    end

    test "an Agent with spec.model, a forbidden kind, a missing models entry and a secret are refused" do
      [agent] = payload()["manifests"]

      bad =
        payload(%{
          "manifests" => [
            put_in(agent, ["spec", "model"], "eng-1/opus"),
            %{"kind" => "Credential", "metadata" => %{"name" => "key"}, "spec" => %{}},
            %{
              "kind" => "Agent",
              "metadata" => %{"name" => "other"},
              "spec" => %{"system" => "ghp_" <> String.duplicate("a", 36)}
            }
          ]
        })

      errors = Enum.join(Validate.check(bad, categories: ["ai"]), "\n")
      assert errors =~ "an Agent carries no spec.model"
      assert errors =~ "kind Credential never ships in an item"
      assert errors =~ "Agent other has no suggested model"
      assert errors =~ "looks like a real credential"
    end

    test "tiers, categories, kinds and Team references are checked" do
      bad =
        payload(%{
          "models" => %{"designer" => %{"tier" => "huge"}},
          "item" =>
            Map.merge(payload()["item"], %{"kind" => "Workflow", "categories" => ["nope"]})
        })

      errors = Enum.join(Validate.check(bad, categories: ["ai"]), "\n")
      assert errors =~ "tier must be large, medium or small"
      assert errors =~ "unknown category \"nope\""
      assert errors =~ "item.kind Workflow is none of its manifests' kinds"

      team = %{
        "kind" => "Team",
        "metadata" => %{"name" => "t"},
        "spec" => %{"lead" => "ghost", "members" => ["designer"]}
      }

      bad =
        payload(%{
          "manifests" => payload()["manifests"] ++ [team],
          "item" => Map.put(payload()["item"], "kind", "Team")
        })

      assert Enum.join(Validate.check(bad, categories: ["ai"]), "\n") =~
               "names ghost, which is not an Agent"
    end

    test "an id taken by an application is refused" do
      assert Enum.join(Validate.check(payload(), app_ids: ["designer"]), "\n") =~
               "already an application's"
    end

    test "item labels use a flat string map" do
      source = put_in(payload(), ["item", "labels"], %{"ragentic.io/domain" => "system-health"})
      assert Validate.check(source) == []

      invalid = put_in(source, ["item", "labels", "kind"], ["agent"])

      assert "item.labels must be a flat map of up to 32 Kubernetes labels" in Validate.check(
               invalid
             )

      overflow = Map.new(1..33, &{"label-#{&1}", "valid"})
      invalid = put_in(source, ["item", "labels"], overflow)

      assert "item.labels must be a flat map of up to 32 Kubernetes labels" in Validate.check(
               invalid
             )
    end

    test "provider templates accept only reviewed standalone provider definitions" do
      c = Catalog.new(Path.expand("../../catalog", __DIR__))

      for id <- ~w(openai-direct opencode-zen opencode-relay) do
        template = Items.load(c, id)
        assert Validate.check(template) == []

        [provider] = template["manifests"]
        assert provider["metadata"] == %{"name" => id}

        for field <- ~w(credential headers command sandbox) do
          modified = put_in(provider, ["spec", field], "unreviewed")

          assert Enum.any?(
                   Validate.check(%{template | "manifests" => [modified]}),
                   &String.contains?(&1, "ModelProvider spec")
                 )
        end

        bundled = put_in(payload(), ["manifests"], [hd(payload()["manifests"]), provider])

        assert Enum.any?(
                 Validate.check(bundled),
                 &String.contains?(&1, "standalone ModelProvider item")
               )
      end

      template = Items.load(c, "openai-direct")
      [provider] = template["manifests"]

      package = %{
        "kind" => "Package",
        "metadata" => %{"name" => "embedded-provider"},
        "spec" => %{"manifests" => [provider]}
      }

      embedded =
        template
        |> put_in(["item", "kind"], "Package")
        |> put_in(["manifests"], [package])

      assert Enum.any?(
               Validate.check(embedded),
               &String.contains?(&1, "standalone ModelProvider item")
             )
    end

    test "direct provider bases are canonical public HTTPS URLs" do
      template = Items.load(Catalog.new(Path.expand("../../catalog", __DIR__)), "openai-direct")
      [provider] = template["manifests"]

      for endpoint <- [
            "http://api.openai.com/v1",
            "https://api.openai.com/v1/",
            "https://api.openai.com:443/v1",
            "https://api.openai.com./v1",
            "https://Api.openai.com/v1",
            "https://api.openai.com/v1?version=2",
            "https://api.openai.com/v1#section",
            "https://user@api.openai.com/v1",
            "https://api.openai.com//v1",
            "https://api.openai.com/root/./v1",
            "https://api.openai.com/root/../v1",
            "https://api.openai.com/root/%2e%2e/v1",
            "https://localhost/v1",
            "https://provider.localhost/v1",
            "https://provider.internal/v1",
            "https://other.example/v1",
            "https://127.0.0.1/v1",
            "https://10.0.0.10/v1",
            "https://[::1]/v1"
          ] do
        modified = put_in(provider, ["spec", "baseUrl"], endpoint)

        assert Enum.any?(
                 Validate.check(%{template | "manifests" => [modified]}),
                 &String.contains?(&1, "ModelProvider spec")
               ),
               "#{endpoint} should be rejected"
      end

      modified = put_in(provider, ["spec", "default"], "../model")

      assert Enum.any?(
               Validate.check(%{template | "manifests" => [modified]}),
               &String.contains?(&1, "ModelProvider spec")
             )
    end
  end

  describe "build" do
    setup %{tmp_dir: tmp} do
      File.write!(Path.join(tmp, "categories.json"), ~s([{"id": "ai", "title": "AI"}]))
      Items.write!(Catalog.new(tmp), Map.put(payload(), "version", "1.0.0"))
      %{c: Catalog.new(tmp)}
    end

    test "builds a plain item object and index with an exact byte digest", %{c: c} do
      assert %{"designer" => ["not built yet"]} = Validate.run(c).waiting
      assert :ok = Build.run(c)

      index_bytes = c |> Catalog.path("items-index.json") |> File.read!()

      assert {:ok, %{"entries" => [entry]}} =
               Manifests.Catalog.Content.index(index_bytes, "items_index")

      assert %{"id" => "designer", "kind" => "Agent", "tiers" => ["large+tools"], "count" => 1} =
               entry

      bytes = c |> Items.bundle_path(entry["digest"]) |> File.read!()
      assert Manifests.Catalog.Content.digest(bytes) == entry["digest"]

      assert {:ok, %{"kind" => "item", "manifests" => [_]}} =
               Manifests.Catalog.Content.bundle(bytes, entry, "item", "id")

      assert %{errors: [], waiting: %{}} = Validate.run(c)

      assert :ok = Build.run(c)
      assert File.read!(Catalog.path(c, "items-index.json")) == index_bytes
      assert File.read!(Items.bundle_path(c, entry["digest"])) == bytes
    end

    test "publishes an additional public provider as an ordinary Git item", %{c: c} do
      doc = %{
        "apiVersion" => "ragentic.io/v1",
        "kind" => "ModelProvider",
        "metadata" => %{"name" => "groq-direct"},
        "spec" => %{
          "api" => "openai",
          "baseUrl" => "https://api.groq.com/openai/v1",
          "default" => "llama-3.3-70b-versatile"
        }
      }

      template =
        payload(%{
          "id" => "groq-direct",
          "version" => "1.0.0",
          "item" => %{
            "title" => "Groq API",
            "kind" => "ModelProvider",
            "description" => "A direct Groq API provider.",
            "categories" => ["ai"],
            "publisher" => "ragentic"
          },
          "manifests" => [doc],
          "models" => %{}
        })

      Items.write!(c, template)
      assert :ok = Build.run(c)
      entry = Enum.find(Items.read_index(c)["entries"], &(&1["id"] == "groq-direct"))
      assert entry["kind"] == "ModelProvider"
      assert %{"manifests" => [^doc]} = Items.bundle_payload(c, entry["digest"])
    end
  end

  describe "versions" do
    test "bump by what changed" do
      old = Map.put(payload(), "version", "1.2.3")
      [agent] = old["manifests"]

      assert Importer.version(nil, payload()) == "1.0.0"
      assert Importer.version(old, payload()) == "1.2.3"

      assert Importer.version(
               old,
               payload(%{"manifests" => [put_in(agent, ["spec", "system"], "new prompt")]})
             ) == "1.2.4"

      assert Importer.version(
               old,
               payload(%{"models" => %{"designer" => %{"tier" => "medium", "tools" => true}}})
             ) == "1.3.0"

      extra = %{agent | "metadata" => %{"name" => "two"}}
      assert Importer.version(old, payload(%{"manifests" => [agent, extra]})) == "1.3.0"
      assert Importer.version(old, payload(%{"manifests" => [extra]})) == "2.0.0"
    end
  end

  describe "agency-agents" do
    defp fixture_files do
      dir = Path.join(@fixture, "roles")

      for p <- Path.wildcard(Path.join(dir, "**/*.md")),
          do: {Path.relative_to(p, dir), File.read!(p)}
    end

    test "the conversion equals the shared fixture (kept equal to ragentic's TeamSource)" do
      roles =
        for {path, bytes} <- Enum.sort(fixture_files()),
            {:ok, r} <- [AgencyRoles.parse(path, bytes)],
            do: r

      cfg = %{"leads" => %{"engineering" => "engineering-software-architect"}}
      plan = AgencyAgents.plan(roles, cfg, "agency")
      expected = @fixture |> Path.join("expected.json") |> File.read!() |> JSON.decode!()
      assert %{"agents" => plan.agents, "teams" => plan.teams} == expected
    end

    test "imports only selected roles and constructs a team from those roles" do
      cfg = AgencyAgents.config(Catalog.new(Path.expand("../../catalog", __DIR__)))

      cfg =
        put_in(cfg, ["roles"], %{
          "engineering/engineering-frontend-developer.md" => %{"role" => "developer"},
          "engineering/engineering-software-architect.md" => %{
            "role" => "architect",
            "tier" => "large"
          }
        })
        |> put_in(["teams"], %{
          "engineering" => %{
            "title" => "Agency software delivery team",
            "description" => "Plans a change and builds its interface.",
            "lead" => "engineering/engineering-software-architect.md",
            "members" => ["engineering/engineering-frontend-developer.md"]
          }
        })

      examples = Importer.model_examples(Catalog.new(Path.expand("../../catalog", __DIR__)))
      items = AgencyAgents.payloads(fixture_files(), cfg, examples, String.duplicate("a", 40))

      assert Enum.map(items, & &1["id"]) == [
               "agency-engineering-frontend-developer",
               "agency-engineering-software-architect",
               "agency-team-engineering"
             ]

      by_id = Map.new(items, &{&1["id"], &1})

      assert %{"tier" => "large", "tools" => true} =
               by_id["agency-engineering-software-architect"]["models"][
                 "engineering-software-architect"
               ]

      frontend = by_id["agency-engineering-frontend-developer"]
      assert frontend["item"]["labels"]["role"] == "developer"
      assert [%{"spec" => spec}] = frontend["manifests"]
      assert spec["tools"] == ["platform.code_context"]
      refute spec["system"] =~ "on team engineering"

      team = by_id["agency-team-engineering"]
      assert team["item"]["kind"] == "Team"
      assert [lead, developer, %{"kind" => "Team"} = doc] = team["manifests"]
      assert doc["spec"]["lead"] == lead["metadata"]["name"]
      assert doc["spec"]["members"] == [developer["metadata"]["name"]]
      assert team["rights"]["license"] == "MIT"
      assert team["rights"]["notice"] =~ "Copyright (c) 2025 AgentLand Contributors"
      assert Enum.all?(items, &(Validate.check(Map.put(&1, "version", "1.0.0")) == []))

      assert_raise RuntimeError, ~r/selected role.*engineering-frontend-developer/, fn ->
        files = Enum.reject(fixture_files(), fn {path, _} -> path =~ "frontend-developer" end)
        AgencyAgents.payloads(files, cfg, examples, String.duplicate("a", 40))
      end
    end
  end

  describe "ragentic examples" do
    test "health checks are available as standalone agents and match their team members" do
      c = Catalog.new(Path.expand("../../catalog", __DIR__))
      team = Items.load(c, "ragentic-system-health")
      assert Validate.check(team) == []
      agents = Items.agents(team["manifests"])
      assert length(agents) == 4

      for agent <- agents do
        name = agent["metadata"]["name"]
        standalone = Items.load(c, "ragentic-#{name}")
        assert standalone["manifests"] == [agent]
        assert standalone["provenance"] == team["provenance"]
        assert standalone["models"] == Map.take(team["models"], [name])
        assert standalone["item"]["labels"]["role"] == name
        assert Validate.check(standalone) == []
      end
    end

    test "drops the example's model, strips listed kinds and refuses unlisted forbidden ones" do
      yaml = """
      kind: ModelProvider
      metadata: {name: claude-max}
      spec: {api: claude-code}
      ---
      kind: Agent
      metadata: {name: designer, namespace: ops}
      spec: {model: claude-max/opus, fallback: [x/y], system: hi}
      """

      entry = %{
        "path" => "examples/x.yaml",
        "id" => "designer",
        "title" => "Designer",
        "description" => "d",
        "categories" => ["ai"],
        "strip" => ["ModelProvider"],
        "models" => %{"designer" => %{"tier" => "large", "tools" => true}}
      }

      cfg = %{"repository" => "ragentic-io/ragentic", "license" => "PolyForm-Noncommercial-1.0.0"}
      examples = %{"tiers" => %{"large" => %{"anthropic" => ["claude-opus-5-5"]}}}
      p = RagenticExamples.payload(entry, yaml, cfg, examples, "abc")

      assert [%{"kind" => "Agent", "spec" => %{"system" => "hi"} = spec}] = p["manifests"]
      refute Map.has_key?(spec, "model") or Map.has_key?(spec, "fallback")
      assert p["item"]["kind"] == "Agent"
      assert p["models"]["designer"]["examples"] == %{"anthropic" => ["claude-opus-5-5"]}

      policy_yaml =
        String.replace(
          yaml,
          "model: claude-max/opus, fallback: [x/y]",
          "modelAffinity: {maxUsdPerMillion: 0.06}"
        )

      policy_item =
        RagenticExamples.payload(
          Map.delete(entry, "models"),
          policy_yaml,
          cfg,
          examples,
          String.duplicate("a", 40)
        )

      assert policy_item["models"] == %{}

      assert [%{"spec" => %{"modelAffinity" => %{"maxUsdPerMillion" => 0.06}}}] =
               policy_item["manifests"]

      assert Validate.check(Map.put(policy_item, "version", "1.0.0"), categories: ["ai"]) == []

      assert p["item"]["params"]["workspace"]["default"] == "ops"

      assert_raise RuntimeError, ~r/holds ModelProvider/, fn ->
        RagenticExamples.payload(Map.delete(entry, "strip"), yaml, cfg, examples, "abc")
      end
    end

    test "the diagram designer is an Agent without a model that provides the designer label" do
      c = Catalog.new(Path.expand("../../catalog", __DIR__))
      item = Items.load(c, "diagram-designer")
      assert Validate.check(item) == []
      assert item["item"]["kind"] == "Agent"
      assert item["item"]["provides"] == ["agent-label:diagrams.ragentic.io/designer"]
      assert item["models"]["diagram-designer"]["tier"] == "large"
      assert item["models"]["diagram-designer"]["tools"] == true

      assert [agent] = Items.agents(item["manifests"])
      refute Map.has_key?(agent["spec"], "model")
      refute Map.has_key?(agent["spec"], "fallback")
      assert agent["metadata"]["labels"]["diagrams.ragentic.io/designer"] == "true"
    end
  end

  describe "ragentic design system" do
    test "is one DesignSystem whose files are all in the assets bucket, none inline" do
      c = Catalog.new(Path.expand("../../catalog", __DIR__))
      item = Items.load(c, "ragentic-design-system")
      assert Validate.check(item) == []
      assert item["item"]["kind"] == "DesignSystem"
      assert item["models"] == %{}

      assert [%{"kind" => "DesignSystem", "metadata" => %{"name" => "ragentic"}, "spec" => spec}] =
               item["manifests"]

      files =
        [spec["fonts"]["body"]["src"]] ++
          Map.values(spec["logos"]) ++ Map.values(spec["icons"])

      assert length(files) == 5

      for url <- files do
        assert String.starts_with?(
                 url,
                 "https://assets.ragentic.io/buckets/ragentic-assets/design/ragentic/"
               ),
               url
      end

      # light and dark name the same colours
      colours = ~w(bg surface line fg muted accent accentStrong onAccent ok warn info bad)
      assert colours -- Map.keys(spec["tokens"]) == []
      assert colours -- Map.keys(spec["dark"]) == []
    end
  end
end
