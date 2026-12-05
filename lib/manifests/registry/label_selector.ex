defmodule Manifests.Registry.LabelSelector do
  @moduledoc """
  Kubernetes label selectors over catalog entry labels (catalog/labels/TAXONOMY.md,
  "Labels and filters").

      category=social-media,auth in (oauth2,bearer),!deprecated

  Requirements are ANDed. Supported: `key=value`, `key==value`, `key!=value`,
  `key in (a,b)`, `key notin (a,b)`, `key` (exists) and `!key` (absent). As in
  Kubernetes, `!=` and `notin` also match entries without the key.

  Filter chips use `from_pairs/1`: `["category=social", "auth=oauth2", "auth=bearer"]`
  becomes `category in (social), auth in (oauth2,bearer)` (OR within a key, AND across
  keys).
  """

  @type requirement ::
          {:in, String.t(), [String.t()]}
          | {:notin, String.t(), [String.t()]}
          | {:exists, String.t()}
          | {:absent, String.t()}
  @type t :: [requirement]

  # Kubernetes: optional DNS-subdomain prefix + "/" + name of at most 63 characters
  @name ~r/\A[A-Za-z0-9]([-A-Za-z0-9_.]{0,61}[A-Za-z0-9])?\z/
  @prefix ~r/\A[a-z0-9]([-a-z0-9.]{0,251}[a-z0-9])?\z/
  @value ~r/\A([A-Za-z0-9]([-A-Za-z0-9_.]{0,61}[A-Za-z0-9])?)?\z/

  @doc "Parse a selector string. An empty string selects everything."
  @spec parse(String.t() | nil) :: {:ok, t} | {:error, String.t()}
  def parse(nil), do: {:ok, []}

  def parse(selector) when is_binary(selector) do
    selector
    |> split_top_level()
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.reduce_while({:ok, []}, fn part, {:ok, acc} ->
      case requirement(part) do
        {:ok, req} -> {:cont, {:ok, [req | acc]}}
        {:error, _} = error -> {:halt, error}
      end
    end)
    |> case do
      {:ok, reqs} -> {:ok, Enum.reverse(reqs)}
      error -> error
    end
  end

  def parse(_), do: {:error, "a selector is a string"}

  @doc "Parse a browse URL's selector and optional `label[]` facet pairs."
  def filters(%{"selector" => selector}) when is_binary(selector) and byte_size(selector) > 1024,
    do: {:error, "Label selectors can be at most 1024 bytes."}

  def filters(params) do
    with {:ok, requirements} <- parse(params["selector"]) do
      {:ok, requirements ++ from_pairs(params["label"] |> List.wrap() |> Enum.take(32))}
    end
  end

  @doc """
  Requirements from `key=value` pairs (the `?label=` URL parameters and filter chips):
  OR within a key, AND across keys. Invalid pairs are dropped.
  """
  @spec from_pairs([String.t()]) :: t
  def from_pairs(pairs) do
    pairs
    |> Enum.flat_map(fn pair ->
      case pair(pair) do
        {:ok, kv} -> [kv]
        :error -> []
      end
    end)
    |> Enum.uniq()
    |> Enum.group_by(&elem(&1, 0), &elem(&1, 1))
    |> Enum.sort()
    |> Enum.map(fn {key, values} -> {:in, key, values} end)
  end

  @doc "Split a `key=value` pair, validating both parts."
  @spec pair(term) :: {:ok, {String.t(), String.t()}} | :error
  def pair(pair) when is_binary(pair) do
    with [key, value] <- String.split(pair, "=", parts: 2),
         key = String.trim(key),
         value = String.trim(value),
         true <- key?(key) and value?(value) do
      {:ok, {key, value}}
    else
      _ -> :error
    end
  end

  def pair(_), do: :error

  @doc "Keep the catalog's valid flat string labels."
  def sanitize(labels) when is_map(labels) do
    labels
    |> Enum.filter(fn {key, value} -> key?(key) and value?(value) end)
    |> Enum.sort()
    |> Enum.take(32)
    |> Map.new()
  end

  def sanitize(_), do: %{}

  @doc "Encode a label map for the PostgreSQL label array."
  def encode(labels), do: for({key, value} <- Enum.sort(labels), do: key <> ":" <> value)

  @doc "Decode labels stored in a PostgreSQL label array."
  def decode(labels) do
    for label <- labels,
        [key, value] <- [String.split(label, ":", parts: 2)],
        into: %{},
        do: {key, value}
  end

  @doc "Narrow the catalog query by the selector's requirements."
  def filter(query, requirements) do
    Enum.reduce(requirements || [], query, &filter_requirement/2)
  end

  require Ash.Query

  defp filter_requirement({:in, key, values}, query) do
    labels = Enum.map(values, &(key <> ":" <> &1))
    Ash.Query.filter(query, fragment("? && ?", labels, ^labels))
  end

  defp filter_requirement({:notin, key, values}, query) do
    labels = Enum.map(values, &(key <> ":" <> &1))
    Ash.Query.filter(query, not fragment("? && ?", labels, ^labels))
  end

  defp filter_requirement({:exists, key}, query) do
    Ash.Query.filter(
      query,
      fragment(
        "EXISTS (SELECT 1 FROM unnest(?) AS entry(label) WHERE split_part(entry.label, ':', 1) = ?)",
        labels,
        ^key
      )
    )
  end

  defp filter_requirement({:absent, key}, query) do
    Ash.Query.filter(
      query,
      not fragment(
        "EXISTS (SELECT 1 FROM unnest(?) AS entry(label) WHERE split_part(entry.label, ':', 1) = ?)",
        labels,
        ^key
      )
    )
  end

  @doc "Is this a valid label key (`[prefix/]name`)?"
  def key?(key) when is_binary(key) do
    case String.split(key, "/") do
      [name] -> Regex.match?(@name, name)
      [prefix, name] -> Regex.match?(@prefix, prefix) and Regex.match?(@name, name)
      _ -> false
    end
  end

  def key?(_), do: false

  @doc "Is this a valid label value (empty, or at most 63 label characters)?"
  def value?(value) when is_binary(value), do: Regex.match?(@value, value)
  def value?(_), do: false

  # --- parsing ---------------------------------------------------------------

  defp requirement(part) do
    cond do
      m = Regex.run(~r/\A(\S+)\s+(in|notin)\s*\((.*)\)\z/s, part) ->
        [_, key, op, list] = m
        set(key, op, list)

      m = Regex.run(~r/\A([^=!\s]+)\s*(==|=|!=)\s*(\S*)\z/, part) ->
        [_, key, op, value] = m

        with :ok <- valid_key(key), :ok <- valid_value(value) do
          {:ok, if(op == "!=", do: {:notin, key, [value]}, else: {:in, key, [value]})}
        end

      m = Regex.run(~r/\A!\s*(\S+)\z/, part) ->
        [_, key] = m
        with :ok <- valid_key(key), do: {:ok, {:absent, key}}

      Regex.match?(~r/\A\S+\z/, part) ->
        with :ok <- valid_key(part), do: {:ok, {:exists, part}}

      true ->
        {:error, "cannot parse #{inspect(part)}"}
    end
  end

  defp set(key, op, list) do
    values = list |> String.split(",") |> Enum.map(&String.trim/1)

    with :ok <- valid_key(key),
         :ok <- if(values == [""], do: {:error, "#{key} #{op} () needs values"}, else: :ok),
         :ok <- Enum.reduce_while(values, :ok, fn v, :ok -> {:cont, valid_value(v)} end) do
      {:ok, {if(op == "in", do: :in, else: :notin), key, Enum.uniq(values)}}
    end
  end

  defp valid_key(key),
    do: if(key?(key), do: :ok, else: {:error, "invalid label key #{inspect(key)}"})

  defp valid_value(value),
    do: if(value?(value), do: :ok, else: {:error, "invalid label value #{inspect(value)}"})

  # commas inside "( … )" belong to a set, not to the requirement list
  defp split_top_level(string) do
    {parts, current, _depth} =
      string
      |> String.graphemes()
      |> Enum.reduce({[], "", 0}, fn
        "(", {parts, cur, d} -> {parts, cur <> "(", d + 1}
        ")", {parts, cur, d} -> {parts, cur <> ")", max(d - 1, 0)}
        ",", {parts, cur, 0} -> {[cur | parts], "", 0}
        c, {parts, cur, d} -> {parts, cur <> c, d}
      end)

    Enum.reverse([current | parts])
  end
end
