defmodule Manifests.CatalogFixture do
  @moduledoc "Writes a small plain JSON catalog with exact byte digests for tests."

  alias Manifests.Catalog.Content

  @doc "Write app indexes, bundles and listing front matter."
  def write!(dir, apps, _opts \\ []) do
    File.mkdir_p!(Path.join(dir, "bundles"))
    File.mkdir_p!(Path.join(dir, "browse-bundles"))

    File.write!(
      Path.join(dir, "categories.json"),
      ~s([{"id": "finance", "title": "Finance & payments"}, {"id": "media", "title": "Media"}])
    )

    entries =
      for app <- apps do
        catalog = app[:catalog] || "published"
        payload = bundle_payload(app)
        bytes = Content.encode(payload)
        digest = Content.digest(bytes)
        folder = if catalog == "published", do: "bundles", else: "browse-bundles"
        File.write!(Path.join([dir, folder, "#{digest}.json"]), bytes)
        File.mkdir_p!(Path.join([dir, "apps", app.id]))

        logo = if app[:logo], do: "\nlogo: #{Jason.encode!(app.logo)}", else: ""

        File.write!(Path.join([dir, "apps", app.id, "MANIFEST.md"]), """
        ---
        title: #{Jason.encode!(app[:title] || "App #{app.id}")}
        catalog: "#{catalog}"
        categories: #{Jason.encode!(app[:categories] || [])}#{logo}
        ---
        # #{app.id}
        """)

        entry = %{
          "id" => app.id,
          "version" => app.version,
          "digest" => digest,
          "title" => app[:title] || "App #{app.id}",
          "protocol" => "openapi"
        }

        entry =
          if catalog == "draft" do
            Map.merge(entry, %{
              "readiness" => payload["readiness"],
              "setup_verification" => "unverified"
            })
          else
            entry
          end

        entry = if app[:labels], do: Map.put(entry, "labels", app.labels), else: entry
        entry = if app[:logo], do: Map.put(entry, "logo", app.logo), else: entry
        {catalog, entry}
      end

    for {kind, file, catalog} <- [
          {"index", "index.json", "published"},
          {"browse_index", "browse-index.json", "draft"}
        ] do
      index = %{"kind" => kind, "entries" => for({^catalog, e} <- entries, do: e)}
      File.write!(Path.join(dir, file), Content.encode(index))
    end

    dir
  end

  defp bundle_payload(app) do
    ops = app[:operations] || [{"get", "/things", "ListThings"}]

    %{
      "kind" => "bundle",
      "app" => app.id,
      "version" => app.version,
      "protocol" => "openapi",
      "readiness" => if(app[:catalog] == "draft", do: "discovered", else: "definition_imported"),
      "manifest" => %{
        "apiVersion" => "ragentic.io/v1",
        "kind" => "ConnectorTemplate",
        "metadata" => %{"name" => app.id, "labels" => app[:labels] || %{}},
        "spec" => %{
          "base" => %{"endpoint" => "https://api.#{app.id}.example", "protocol" => "openapi"}
        }
      },
      "graph" => %{
        "nodes" =>
          [%{"id" => app.id, "kind" => "application"}] ++
            for {method, path, name} <- ops do
              %{
                "id" => "operation:#{method}:#{path}",
                "kind" => "operation",
                "method" => method,
                "path" => path,
                "name" => name,
                "summary" => "#{name} summary",
                "safe" => method == "get"
              }
            end,
        "edges" => []
      },
      "setup" => %{"credential" => %{"type" => "static_bearer"}},
      "a2ui" => %{},
      "provenance" => %{},
      "rights" => %{},
      "review_required" => %{"authentication" => true}
    }
  end

  @doc "Write plain items-index.json and item-bundles/."
  def write_items!(dir, items, _opts \\ []) do
    File.mkdir_p!(Path.join(dir, "item-bundles"))

    entries =
      for item <- items do
        payload = item_payload(item, 0)
        bytes = Content.encode(payload)
        digest = Content.digest(bytes)
        File.write!(Path.join([dir, "item-bundles", "#{digest}.json"]), bytes)
        Manifests.Items.index_entry(payload, digest)
      end

    File.write!(
      Path.join(dir, "items-index.json"),
      Content.encode(%{"kind" => "items_index", "entries" => entries})
    )

    dir
  end

  @doc "An item payload for tests. The second argument is retained for fixture callers."
  def item_payload(item, _unused) do
    tiers = item[:tiers] || %{item.id => %{"tier" => "large", "tools" => true}}

    agents =
      for {name, _} <- tiers do
        %{
          "apiVersion" => "ragentic.io/v1",
          "kind" => "Agent",
          "metadata" => %{"name" => name, "namespace" => "ops"},
          "spec" => %{"system" => "You are #{name}."}
        }
      end

    %{
      "kind" => "item",
      "id" => item.id,
      "version" => item.version,
      "item" => %{
        "kind" => item[:kind] || "Agent",
        "title" => item[:title] || "Item #{item.id}",
        "description" => "The #{item.id} item.",
        "categories" => item[:categories] || ["ai"],
        "keywords" => ["test"],
        "publisher" => item[:publisher] || "ragentic",
        "provides" => item[:provides] || []
      },
      "manifests" => item[:manifests] || agents,
      "models" => tiers,
      "provenance" => %{},
      "rights" => %{"license" => "MIT"}
    }
    |> then(&if(item[:logo], do: put_in(&1, ["item", "logo"], item.logo), else: &1))
    |> then(&if(item[:labels], do: put_in(&1, ["item", "labels"], item.labels), else: &1))
  end
end
