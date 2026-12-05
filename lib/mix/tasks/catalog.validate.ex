defmodule Mix.Tasks.Catalog.Validate do
  @shortdoc "Validate curated sources and deterministic Git catalog files"
  @moduledoc """
  Check source schemas, generated indexes, exact object bytes and listings.

      mix catalog.validate [--root DIR]
  """
  use Mix.Task

  alias Manifests.CatalogTools.{CLI, Validate}

  @usage "mix catalog.validate [--root DIR]"

  @impl Mix.Task
  def run(args) do
    {_, positional, c} = CLI.parse!(args, [], @usage)

    if positional != [],
      do: CLI.usage_error!(@usage, "unrecognized arguments: #{Enum.join(positional, " ")}")

    CLI.run(fn -> Validate.run(c) end)
  end
end
