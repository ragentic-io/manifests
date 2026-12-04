defmodule Mix.Tasks.Catalog.Build do
  @shortdoc "Build deterministic plain JSON catalog objects from reviewed sources"
  @moduledoc """
  Build `catalog/index.json`, `browse-index.json`, `items-index.json` and their
  content-addressed plain JSON objects without keys or network access.

      mix catalog.build [--check] [--root DIR]

  `--check` verifies generated files without writing them.
  """
  use Mix.Task

  alias Manifests.CatalogTools.{Build, CLI}

  @usage "mix catalog.build [--check] [--root DIR]"

  @impl Mix.Task
  def run(args) do
    {opts, positional, catalog} = CLI.parse!(args, [check: :boolean], @usage)

    if positional != [],
      do: CLI.usage_error!(@usage, "unrecognized arguments: #{Enum.join(positional, " ")}")

    CLI.run(fn -> if opts[:check], do: Build.check(catalog), else: Build.run(catalog) end)
  end
end
