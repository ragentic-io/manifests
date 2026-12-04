defmodule Manifests.Catalog do
  @moduledoc "Entry points for loading one reviewed Git catalog revision."
  alias Manifests.Catalog.Import

  def config, do: Application.fetch_env!(:manifests, :registry)

  @doc "Import the plain catalog in `dir` (default: the configured, baked-in one)."
  def import_dir(dir \\ config()[:catalog_dir], opts \\ []) do
    Import.run(
      Import.dir(dir),
      Keyword.merge([commit: config()[:catalog_commit]], opts)
    )
  end

  @doc "Import a full commit from a local checkout of a GitHub catalog repository."
  def import_git(repo, commit, prefix \\ "catalog", opts \\ []) do
    cond do
      !is_binary(commit) or !Regex.match?(~r/\A[0-9a-f]{40}\z/, commit) ->
        {:error, :invalid_commit}

      !is_binary(prefix) or String.contains?(prefix, "..") ->
        {:error, :invalid_prefix}

      true ->
        {_, exists?} =
          System.cmd("git", ["-C", repo, "cat-file", "-e", "#{commit}^{commit}"],
            stderr_to_stdout: true
          )

        if exists? != 0 do
          {:error, :unknown_commit}
        else
          at = prefix |> String.trim("/") |> then(&if(&1 == "", do: "", else: &1 <> "/"))
          source = Import.git(repo, commit)
          Import.run(fn rel -> source.(at <> rel) end, Keyword.put(opts, :commit, commit))
        end
    end
  end

  @doc """
  Replay the catalog's Git history oldest first, retaining every published
  version. `prefix` is the catalog's path inside the repository.
  """
  def backfill(repo, prefix \\ "catalog", log \\ &IO.puts/1) do
    prefix = String.trim_trailing(prefix, "/")

    # Commits from before the catalog moved under `prefix` have it at the root.
    {out, 0} =
      System.cmd("git", [
        "-C",
        repo,
        "log",
        "--reverse",
        "--topo-order",
        "--format=%H",
        "--",
        "#{prefix}/index.json",
        "#{prefix}/browse-index.json",
        "#{prefix}/items-index.json",
        "index.json",
        "browse-index.json",
        "items-index.json"
      ])

    commits = String.split(out, "\n", trim: true)

    for {commit, n} <- Enum.with_index(commits, 1) do
      git = Import.git(repo, commit)
      at = if git.("#{prefix}/index.json") != :error, do: "#{prefix}/", else: ""
      source = fn rel -> git.(at <> rel) end
      {:ok, results} = Import.run(source, commit: commit, sequence: n)

      log.("[#{n}/#{length(commits)}] #{String.slice(commit, 0, 7)} #{inspect(results)}")
    end

    :ok
  end
end

defmodule Manifests.Catalog.Loader do
  @moduledoc "Imports the baked-in Git catalog once the repo is up, without blocking boot."
  use Task, restart: :transient
  require Logger

  def start_link(_), do: Task.start_link(&run/0)

  def run do
    if Manifests.Catalog.config()[:import_on_boot] do
      dir = Manifests.Catalog.config()[:catalog_dir]

      if File.exists?(Path.join(dir, "index.json")) do
        {micros, {:ok, result}} = :timer.tc(fn -> Manifests.Catalog.import_dir(dir) end)
        Logger.info("catalog imported from #{dir} in #{div(micros, 1000)}ms: #{inspect(result)}")
      else
        Logger.warning("no Git catalog at #{dir}; serving what the database already has")
      end
    end
  end
end
