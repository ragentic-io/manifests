defmodule Manifests.CatalogContentTest do
  use ExUnit.Case, async: true

  alias Manifests.Catalog.Content

  test "the index and object use plain JSON and hash exact file bytes" do
    payload = %{"kind" => "bundle", "app" => "acme", "version" => "1.0.0"}
    bytes = Content.encode(payload)
    assert String.ends_with?(bytes, "\n")
    digest = Content.digest(bytes)
    assert digest != Content.digest(String.trim_trailing(bytes, "\n"))

    entry = %{
      "id" => "acme",
      "version" => "1.0.0",
      "digest" => digest,
      "title" => "Acme",
      "protocol" => "openapi"
    }

    index = Content.encode(%{"kind" => "index", "entries" => [entry]})
    assert {:ok, %{"entries" => [^entry]}} = Content.index(index, "index")
    assert {:ok, ^payload} = Content.bundle(bytes, entry, "bundle", "app")
    assert {:error, :invalid_bundle} = Content.bundle(bytes <> "\n", entry, "bundle", "app")

    assert {:error, :invalid_bundle} =
             Content.bundle(Content.encode(%{payload | "app" => "other"}), entry, "bundle", "app")
  end

  test "a browse index cannot be used as a published index" do
    index = Content.encode(%{"kind" => "browse_index", "entries" => []})
    assert {:error, :invalid_index} = Content.index(index, "index")
    assert {:ok, _} = Content.index(index, "browse_index")
  end
end
