defmodule Manifests.Catalog.Content do
  @moduledoc """
  The Git catalog wire format. A reviewed commit contains plain JSON indexes and
  plain JSON objects. An object's name is the SHA-256 of its exact UTF-8 bytes.
  """

  alias Manifests.CatalogTools.Json

  @max_bytes 16_777_216
  @digest ~r/\A[0-9a-f]{64}\z/
  @id ~r/\A[a-z0-9][a-z0-9._-]{0,127}\z/
  @kinds ~w(index browse_index items_index)

  def digest(bytes), do: :crypto.hash(:sha256, bytes) |> Base.encode16(case: :lower)
  def encode(payload), do: Json.canonical(payload) <> "\n"

  @doc "Decode and check an index without requiring a signing key or checkpoint."
  def index(bytes, kind) when kind in @kinds do
    with true <- is_binary(bytes) and byte_size(bytes) <= @max_bytes,
         {:ok, %{"kind" => ^kind, "entries" => entries} = index} <- Jason.decode(bytes),
         true <- is_list(entries) and length(entries) <= 10_000,
         true <- Enum.all?(entries, &valid_entry?(kind, &1)),
         ids = Enum.map(entries, & &1["id"]),
         true <- length(ids) == length(Enum.uniq(ids)) do
      {:ok, index}
    else
      _ -> {:error, :invalid_index}
    end
  end

  @doc "Check the exact object bytes, identity and version named by an index entry."
  def bundle(bytes, entry, kind, id_key) do
    with true <- is_binary(bytes) and byte_size(bytes) <= @max_bytes,
         true <- digest(bytes) == entry["digest"],
         {:ok, %{"kind" => ^kind, ^id_key => id, "version" => version} = payload} <-
           Jason.decode(bytes),
         true <- id == entry["id"] and version == entry["version"] do
      {:ok, payload}
    else
      _ -> {:error, :invalid_bundle}
    end
  end

  defp valid_entry?("items_index", %{
         "id" => id,
         "version" => version,
         "digest" => digest,
         "title" => title,
         "kind" => kind
       }),
       do: valid_identity?(id, version, digest, title) and is_binary(kind)

  defp valid_entry?(kind, %{
         "id" => id,
         "version" => version,
         "digest" => digest,
         "title" => title,
         "protocol" => protocol
       })
       when kind in ["index", "browse_index"],
       do:
         valid_identity?(id, version, digest, title) and protocol in ~w(openapi graphql asyncapi)

  defp valid_entry?(_, _), do: false

  defp valid_identity?(id, version, digest, title) do
    is_binary(id) and Regex.match?(@id, id) and is_binary(version) and
      byte_size(version) in 1..128 and is_binary(digest) and Regex.match?(@digest, digest) and
      is_binary(title) and byte_size(title) in 1..256
  end
end
