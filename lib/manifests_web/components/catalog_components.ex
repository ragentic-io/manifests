defmodule ManifestsWeb.CatalogComponents do
  @moduledoc "Small pieces shared by the catalog and manifest pages."
  use Phoenix.Component

  attr :manifest, :map, required: true
  attr :class, :string, default: "size-10"

  def app_logo(assigns) do
    ~H"""
    <div class={[
      @class,
      "grid shrink-0 place-items-center overflow-hidden rounded-control border border-line bg-page"
    ]}>
      <img
        :if={@manifest.logo}
        src={@manifest.logo}
        alt=""
        loading="lazy"
        referrerpolicy="no-referrer"
        class="size-full object-contain p-1"
        onerror="this.remove()"
      />
      <span
        :if={!@manifest.logo}
        class="text-body font-semibold text-ink-2"
        aria-hidden="true"
      >
        {@manifest.title
        |> String.replace(~r/^Connection to /, "")
        |> String.first()
        |> String.upcase()}
      </span>
    </div>
    """
  end

  attr :protocol, :string, required: true

  def protocol_badge(assigns) do
    ~H"""
    <span class="inline-flex items-center rounded-full bg-track px-2 py-0.5 font-mono text-caption font-medium text-ink-2">
      {@protocol}
    </span>
    """
  end

  attr :method, :string, required: true

  def method_badge(assigns) do
    ~H"""
    <span class={[
      "inline-block w-16 shrink-0 rounded-[0.375rem] px-1.5 py-0.5 text-center font-mono text-caption font-semibold uppercase",
      case @method do
        "get" -> "bg-note/10 text-note"
        "post" -> "bg-ok/10 text-ok"
        "put" -> "bg-warn/10 text-warn"
        "patch" -> "bg-warn/10 text-warn"
        "delete" -> "bg-danger/10 text-danger"
        _ -> "bg-track text-ink-2"
      end
    ]}>{@method || "op"}</span>
    """
  end

  attr :id, :string, required: true
  attr :value, :string, required: true
  attr :label, :string, default: "Copy"

  def copy_button(assigns) do
    ~H"""
    <ManifestsWeb.UI.copy id={@id} value={@value} label={@label} />
    """
  end

  @doc "The value half of a `key:value` label."
  def label_value(label) do
    case String.split(label, ":", parts: 2) do
      ["category", id] -> ManifestsWeb.Categories.title(id)
      parts -> parts |> List.last() |> humanize()
    end
  end

  @doc "`1 operation`, `2 operations`."
  def operations_count(1), do: "1 operation"
  def operations_count(n), do: "#{n} operations"

  defp humanize(value), do: String.replace(value, ["_", "-"], " ")

  @doc """
  A bar chart of `[{period_start, count}]`, drawn as SVG on the server so it
  updates over the LiveView socket like any other markup. Short series are
  right-aligned against a minimum number of slots so one bar isn't page-wide.
  """
  attr :id, :string, required: true
  attr :title, :string, required: true
  attr :series, :list, required: true
  attr :label, :any, required: true, doc: "period start -> label"
  attr :slots, :integer, default: 12

  def bar_chart(assigns) do
    counts = Enum.map(assigns.series, &elem(&1, 1))
    peak = Enum.max([1 | counts])
    slots = max(length(assigns.series), assigns.slots)
    offset = slots - length(assigns.series)

    bars =
      assigns.series
      |> Enum.with_index()
      |> Enum.map(fn {{start, n}, i} ->
        h = if n == 0, do: 0, else: max(n / peak * 96, 2)

        %{
          x: (offset + i) * 10 + 1,
          y: 100 - h,
          h: h,
          title: "#{assigns.label.(start)}: #{number(n)}"
        }
      end)

    {first, _} = List.first(assigns.series)
    {last, _} = List.last(assigns.series)

    assigns =
      assign(assigns,
        bars: bars,
        width: slots * 10,
        pad: Float.round(offset / slots * 100, 2),
        peak: Enum.max([0 | counts]),
        total: Enum.sum(counts),
        first: assigns.label.(first),
        last: assigns.label.(last)
      )

    ~H"""
    <figure id={@id} class="min-w-0 rounded-panel border border-line bg-paper p-4">
      <figcaption class="mb-2 flex items-baseline justify-between gap-2 text-caption">
        <span class="font-semibold text-ink">{@title}</span>
        <span class="text-ink-2">
          {number(@total)} total · peak {number(@peak)}
        </span>
      </figcaption>
      <svg
        viewBox={"0 0 #{@width} 100"}
        preserveAspectRatio="none"
        class="h-24 w-full"
        role="img"
        aria-label={"#{@title}: #{number(@total)} downloads from #{@first} to #{@last}, peak #{number(@peak)}"}
      >
        <line x1="0" y1="99.5" x2={@width} y2="99.5" class="stroke-line" stroke-width="1" />
        <rect
          :for={bar <- @bars}
          x={bar.x}
          y={bar.y}
          width="8"
          height={bar.h}
          rx="1"
          class="fill-accent"
        >
          <title>{bar.title}</title>
        </rect>
      </svg>
      <div
        class="mt-1 flex justify-between text-caption text-ink-3"
        style={"padding-left: #{@pad}%"}
      >
        <span>{@first}</span>
        <span :if={@last != @first}>{@last}</span>
      </div>
    </figure>
    """
  end

  @doc "An integer with thousands separators."
  def number(n) when is_integer(n) do
    n
    |> Integer.to_string()
    |> String.reverse()
    |> String.replace(~r/(\d{3})(?=\d)/, "\\1,")
    |> String.reverse()
  end
end
