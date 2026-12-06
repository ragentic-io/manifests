defmodule ManifestsWeb.Categories do
  @moduledoc """
  Category titles from the catalog's `categories.json`, read once per catalog
  directory and cached, so pages show "Finance & payments" instead of `finance`.
  """

  @doc "The title for category `id`, or the id as words when it is not listed."
  def title(id) when is_binary(id) do
    case Map.fetch(titles(), id) do
      {:ok, title} -> title
      :error -> id |> String.replace(["-", "_"], " ") |> String.capitalize()
    end
  end

  defp titles do
    dir = Manifests.Catalog.config()[:catalog_dir]
    key = {__MODULE__, dir}

    case :persistent_term.get(key, nil) do
      nil ->
        titles = read(dir)
        :persistent_term.put(key, titles)
        titles

      titles ->
        titles
    end
  end

  defp read(dir) do
    with {:ok, body} <- File.read(Path.join(to_string(dir), "categories.json")),
         {:ok, list} when is_list(list) <- Jason.decode(body) do
      for %{"id" => id, "title" => title} <- list, into: %{}, do: {id, title}
    else
      _ -> %{}
    end
  end
end
