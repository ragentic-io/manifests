defmodule Mix.Tasks.Catalog.Import do
  @shortdoc "Rebuild catalog apps/ from Git catalog objects"
  @moduledoc """
  Rebuild `apps/` from the Git indexes and bundles (keeping each application's
  categories from its current `MANIFEST.md`), then `CATALOG.md`.

      mix catalog.import [--root DIR]

  With a source, refresh the reviewed items listed under `catalog/sources/`:

      mix catalog.import ragentic
      mix catalog.import agency-agents [--from DIR] [--commit SHA]
      mix catalog.import ragentic-examples --from DIR [--commit SHA]

  `ragentic` reads the items authored here, one YAML file each under
  `catalog/sources/ragentic/` (`Manifests.Items.RagenticSources`).

  `agency-agents` downloads the pinned upstream commit or reads it from a
  checkout (`--from`). `ragentic-examples` reads a pinned commit from a Ragentic
  checkout. Use `--commit` with a full SHA to review a different revision.
  Both write `catalog/items/<id>/` and bump versions based on what changed.
  """
  use Mix.Task

  alias Manifests.CatalogTools.{Catalog, CLI, Docs, Json, Py}

  @usage "mix catalog.import [ragentic | agency-agents | ragentic-examples] [--from DIR] [--commit SHA] [--root DIR]"

  @impl Mix.Task
  def run(args) do
    {opts, positional, c} = CLI.parse!(args, [from: :string, commit: :string], @usage)

    case positional do
      [] -> import_apps(c)
      ["agency-agents"] -> import_items(c, Manifests.Items.AgencyAgents, opts)
      ["ragentic-examples"] -> import_items(c, Manifests.Items.RagenticExamples, opts)
      ["ragentic"] -> import_items(c, Manifests.Items.RagenticSources, opts)
      other -> CLI.usage_error!(@usage, "unrecognized arguments: #{Enum.join(other, " ")}")
    end
  end

  defp import_items(c, importer, opts) do
    if importer == Manifests.Items.RagenticExamples and is_nil(opts[:from]),
      do: CLI.usage_error!(@usage, "ragentic-examples needs --from DIR (a ragentic checkout)")

    Application.ensure_all_started(:req)

    CLI.run(fn ->
      r = importer.run(c, Keyword.take(opts, [:from, :commit]))

      IO.puts(
        "#{r.written} items written, #{r.unchanged} unchanged, #{length(r.removed)} removed (commit #{r.commit})"
      )

      Enum.each(r.removed, &IO.puts("  removed #{&1}"))
      :ok
    end)
  end

  defp import_apps(c) do
    CLI.run(fn ->
      {built, order} = Catalog.built_state(c)

      # Python iterates the state dict in insertion order: published, then drafts.
      ids = Enum.uniq(Map.get(order, "published", []) ++ Map.get(order, "drafts", []))

      for app_id <- ids do
        s = Map.fetch!(built, app_id)
        entry = s.entry
        current = Path.join([Catalog.apps_dir(c), app_id, "MANIFEST.md"])

        kept =
          if File.exists?(current) do
            {meta, _} = current |> Catalog.read_text!() |> Catalog.parse_front_matter()
            Json.get(meta, "categories", [])
          else
            []
          end

        pairs = [
          {"title", Json.fetch!(entry, "title")},
          {"catalog", s.catalog},
          {"categories", kept}
        ]

        logo = Json.get(entry, "logo")
        pairs = if Py.truthy?(logo), do: pairs ++ [{"logo", logo}], else: pairs
        Catalog.write_app(c, app_id, Catalog.built_payload(s), {:o, pairs}, built)
      end

      Catalog.write!(Catalog.path(c, "CATALOG.md"), Docs.render_catalog(c, built))
      IO.puts("imported #{map_size(built)} applications into apps/")
    end)
  end
end
