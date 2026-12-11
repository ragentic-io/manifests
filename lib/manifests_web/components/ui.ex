defmodule ManifestsWeb.UI do
  @moduledoc """
  The site's own components, in the shapes of Ragentic's runtime UI kit
  (`runtime-ui/src/ui/` there): Button, Chip, Panel, Segmented, PageHeader and
  the three states of a data region (loading, empty, error).

  They are written with the tokens of `assets/css/app.css` (`bg-paper`,
  `text-ink-2`, `border-line`, `text-small`), never a hex value, so both color
  schemes follow from one place. One primary button per view; a status chip
  always carries its word, never color alone.
  """
  use Phoenix.Component
  import ManifestsWeb.CoreComponents, only: [icon: 1]
  alias Phoenix.LiveView.JS

  @doc """
  A button or a link that looks like one. `intent`: `primary` (one per view),
  `secondary` (outlined) or `ghost` (no surface until hovered).
  """
  attr :intent, :string, default: "ghost", values: ~w(primary secondary ghost)
  attr :size, :string, default: "md", values: ~w(sm md)
  attr :class, :any, default: nil
  attr :rest, :global, include: ~w(href navigate patch target rel type disabled name value form)
  slot :inner_block, required: true

  def button(assigns) do
    assigns =
      assign(assigns,
        classes: [
          "rg-press rg-touch inline-flex shrink-0 items-center justify-center gap-1.5 rounded-control font-semibold whitespace-nowrap transition-colors",
          "disabled:cursor-not-allowed disabled:opacity-50",
          assigns.size == "md" && "px-4 py-2 text-small",
          assigns.size == "sm" && "px-3 py-1.5 text-small",
          assigns.intent == "primary" && "bg-accent text-on-accent hover:bg-accent-strong",
          assigns.intent == "secondary" &&
            "border border-line bg-paper text-ink hover:bg-hover",
          assigns.intent == "ghost" && "text-ink-2 hover:bg-hover hover:text-ink",
          assigns.class
        ]
      )

    if assigns.rest[:href] || assigns.rest[:navigate] || assigns.rest[:patch] do
      ~H"""
      <.link class={@classes} {@rest}>{render_slot(@inner_block)}</.link>
      """
    else
      ~H"""
      <button class={@classes} {@rest}>{render_slot(@inner_block)}</button>
      """
    end
  end

  @doc """
  A small label. `tone` colors it for a status and the word says the same
  thing, so it never depends on color vision.
  """
  attr :tone, :string, default: "neutral", values: ~w(neutral accent ok warn note danger)
  attr :icon, :string, default: nil
  attr :class, :any, default: nil
  attr :rest, :global
  slot :inner_block, required: true

  def chip(assigns) do
    ~H"""
    <span
      class={[
        "inline-flex max-w-full items-center gap-1 rounded-full px-2 py-0.5 text-caption font-medium whitespace-nowrap",
        tone_class(@tone),
        @class
      ]}
      {@rest}
    >
      <.icon :if={@icon} name={@icon} class="size-3.5 shrink-0" />
      <span class="truncate">{render_slot(@inner_block)}</span>
    </span>
    """
  end

  defp tone_class("neutral"), do: "bg-track text-ink-2"
  defp tone_class("accent"), do: "bg-accent/10 text-accent-strong"
  defp tone_class("ok"), do: "bg-ok/10 text-ok"
  defp tone_class("warn"), do: "bg-warn/10 text-warn"
  defp tone_class("note"), do: "bg-note/10 text-note"
  defp tone_class("danger"), do: "bg-danger/10 text-danger"

  @doc "A surface resting on the page: a border, no shadow."
  attr :id, :string, default: nil
  attr :title, :string, default: nil
  attr :class, :any, default: nil
  attr :padded, :boolean, default: true
  slot :actions
  slot :inner_block, required: true

  def panel(assigns) do
    ~H"""
    <section id={@id} class={["min-w-0 rounded-panel border border-line bg-paper", @class]}>
      <header
        :if={@title}
        class="flex items-center justify-between gap-3 border-b border-line px-4 py-3 sm:px-5"
      >
        <h2 class="text-body font-semibold text-ink">{@title}</h2>
        <div :if={@actions != []} class="flex items-center gap-2">{render_slot(@actions)}</div>
      </header>
      <div class={[@padded && "p-4 sm:p-5"]}>{render_slot(@inner_block)}</div>
    </section>
    """
  end

  @doc """
  One choice among a few: a quiet track, the selected one a raised surface
  (selection never rests on color alone). Each option is a link, so the choice
  lives in the URL. On a phone the track scrolls sideways inside itself.
  """
  attr :id, :string, required: true
  attr :label, :string, required: true
  attr :options, :list, required: true, doc: "[%{label, to, selected, count?}]"

  def segmented(assigns) do
    ~H"""
    <nav id={@id} aria-label={@label} class="max-w-full overflow-x-auto">
      <ul class="inline-flex gap-0.5 rounded-control bg-track p-[3px]">
        <li :for={option <- @options}>
          <.link
            patch={option.to}
            aria-current={option.selected && "true"}
            class={[
              "rg-press rg-touch inline-flex items-center gap-1.5 rounded-[0.4375rem] px-3 py-1.5 text-small whitespace-nowrap transition-colors",
              option.selected && "bg-paper font-semibold text-ink shadow-resting",
              !option.selected && "font-medium text-ink-2 hover:text-ink"
            ]}
          >
            {option.label}
            <span :if={option[:count]} class="text-caption tabular-nums text-ink-3">
              {option.count}
            </span>
          </.link>
        </li>
      </ul>
    </nav>
    """
  end

  @doc "The head of a page: what it is, in one line, and its one action."
  attr :title, :string, required: true
  attr :class, :any, default: nil
  slot :description
  slot :action
  slot :eyebrow

  def page_header(assigns) do
    ~H"""
    <header class={["flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between", @class]}>
      <div class="min-w-0 space-y-2">
        <div :if={@eyebrow != []} class="flex flex-wrap items-center gap-2 text-small text-ink-2">
          {render_slot(@eyebrow)}
        </div>
        <h1 class="text-heading font-semibold text-ink sm:text-display">{@title}</h1>
        <p :if={@description != []} class="max-w-2xl text-body text-ink-2">
          {render_slot(@description)}
        </p>
      </div>
      <div :if={@action != []} class="flex shrink-0 items-center gap-2">
        {render_slot(@action)}
      </div>
    </header>
    """
  end

  @doc "Nothing here, and what to do about it."
  attr :id, :string, default: nil
  attr :title, :string, required: true
  attr :icon, :string, default: "hero-magnifying-glass"
  slot :inner_block
  slot :action

  def empty_state(assigns) do
    ~H"""
    <div
      id={@id}
      class="flex flex-col items-center gap-3 rounded-panel border border-dashed border-line px-6 py-12 text-center"
    >
      <span class="grid size-10 place-items-center rounded-full bg-track text-ink-2">
        <.icon name={@icon} class="size-5" />
      </span>
      <p class="text-body font-semibold text-ink">{@title}</p>
      <p :if={@inner_block != []} class="max-w-md text-small text-ink-2">
        {render_slot(@inner_block)}
      </p>
      <div :if={@action != []} class="pt-1">{render_slot(@action)}</div>
    </div>
    """
  end

  @doc "It could not be loaded: what happened, in words, and a way to try again."
  attr :id, :string, default: nil
  attr :title, :string, default: "This could not be loaded"
  attr :retry, :string, default: nil, doc: "a path to load again"
  slot :inner_block

  def error_state(assigns) do
    ~H"""
    <div
      id={@id}
      role="alert"
      class="flex flex-col items-center gap-3 rounded-panel border border-danger/30 bg-danger/5 px-6 py-10 text-center"
    >
      <span class="grid size-10 place-items-center rounded-full bg-danger/10 text-danger">
        <.icon name="hero-exclamation-triangle" class="size-5" />
      </span>
      <p class="text-body font-semibold text-ink">{@title}</p>
      <p :if={@inner_block != []} class="max-w-md text-small text-ink-2">
        {render_slot(@inner_block)}
      </p>
      <.button :if={@retry} intent="secondary" size="sm" href={@retry}>
        <.icon name="hero-arrow-path" class="size-4" /> Try again
      </.button>
    </div>
    """
  end

  @doc "Placeholder cards while a list loads."
  attr :id, :string, default: nil
  attr :count, :integer, default: 6
  attr :label, :string, default: "Loading"

  def loading_cards(assigns) do
    ~H"""
    <div id={@id} role="status" aria-label={@label} class="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
      <div :for={_ <- 1..@count} class="space-y-3 rounded-panel border border-line bg-paper p-4">
        <div class="rg-skeleton h-4 w-2/3"></div>
        <div class="rg-skeleton h-3 w-full"></div>
        <div class="rg-skeleton h-3 w-5/6"></div>
        <div class="rg-skeleton h-5 w-1/3"></div>
      </div>
      <span class="sr-only">{@label}</span>
    </div>
    """
  end

  @doc """
  A search box. The form reports `phx-change`, so results follow typing; a
  spinner shows while the server answers.
  """
  attr :id, :string, required: true
  attr :name, :string, default: "q"
  attr :value, :string, default: nil
  attr :placeholder, :string, required: true
  attr :label, :string, required: true
  attr :rest, :global, include: ~w(phx-change phx-submit action method)

  def search(assigns) do
    ~H"""
    <form id={@id} role="search" class="group relative w-full" {@rest}>
      <label for={"#{@id}-input"} class="sr-only">{@label}</label>
      <.icon
        name="hero-magnifying-glass"
        class="pointer-events-none absolute top-1/2 left-3 size-5 -translate-y-1/2 text-ink-3"
      />
      <input
        id={"#{@id}-input"}
        type="search"
        name={@name}
        value={@value}
        placeholder={@placeholder}
        phx-debounce="200"
        autocomplete="off"
        class="h-11 w-full rounded-control border border-line bg-paper pr-10 pl-10 text-[16px] text-ink placeholder:text-ink-3 hover:border-ink-3 focus:border-accent focus:ring-0 focus:outline-2 focus:outline-offset-0 focus:outline-accent sm:text-body"
      />
      <span
        class="rg-searching absolute top-1/2 right-3 -translate-y-1/2 items-center text-ink-3"
        role="status"
      >
        <.icon name="hero-arrow-path" class="size-4 motion-safe:animate-spin" />
        <span class="sr-only">Searching</span>
      </span>
    </form>
    """
  end

  @doc """
  A line to copy, with its button. "Copied" rises from the button, because
  nothing else on the page shows that the clipboard changed.
  """
  attr :id, :string, required: true
  attr :value, :string, required: true
  attr :label, :string, default: "Copy"

  def copy_line(assigns) do
    ~H"""
    <div class="flex min-w-0 items-center gap-1 rounded-control border border-line bg-page py-1 pr-1 pl-3">
      <code class="min-w-0 flex-1 truncate font-mono text-small text-ink">{@value}</code>
      <.copy id={@id} value={@value} label={@label} />
    </div>
    """
  end

  attr :id, :string, required: true
  attr :value, :string, required: true
  attr :label, :string, default: "Copy"

  def copy(assigns) do
    ~H"""
    <button
      type="button"
      id={@id}
      data-copy={@value}
      phx-click={JS.dispatch("manifests:copy")}
      aria-label={@label}
      title={@label}
      class="rg-press relative grid size-9 shrink-0 place-items-center rounded-control text-ink-2 hover:bg-hover hover:text-ink"
    >
      <.icon name="hero-clipboard-document" class="size-5" />
      <span
        class="rg-copied absolute -top-7 right-0 rounded-full bg-ink px-2 py-0.5 text-caption font-medium text-paper"
        aria-hidden="true"
      >
        Copied
      </span>
      <span class="sr-only" aria-live="polite" data-copied-status></span>
    </button>
    """
  end

  @doc "The icon of a manifest kind, in a tile: what an entry is, before its title is read."
  attr :kind, :string, required: true
  attr :logo, :string, default: nil
  attr :class, :any, default: "size-10"

  def kind_tile(assigns) do
    ~H"""
    <span
      class={[
        "relative grid shrink-0 place-items-center overflow-hidden rounded-control bg-accent/10 text-accent-strong",
        @class
      ]}
      aria-hidden="true"
    >
      <.icon name={kind_icon(@kind)} class="size-5" />
      <img
        :if={@logo}
        src={@logo}
        alt=""
        loading="lazy"
        referrerpolicy="no-referrer"
        class="absolute inset-0 size-full bg-white object-contain p-1"
        onerror="this.remove()"
      />
    </span>
    """
  end

  @doc "The hero icon that stands for a manifest kind."
  def kind_icon("Agent"), do: "hero-user"
  def kind_icon("Team"), do: "hero-user-group"
  def kind_icon("TeamSource"), do: "hero-user-group"
  def kind_icon("Workflow"), do: "hero-arrows-right-left"
  def kind_icon("Stream"), do: "hero-signal"
  def kind_icon("Artifact"), do: "hero-photo"
  def kind_icon("Page"), do: "hero-window"
  def kind_icon("Site"), do: "hero-window"
  def kind_icon("Connector"), do: "hero-puzzle-piece"
  def kind_icon("ModelProvider"), do: "hero-cpu-chip"
  def kind_icon("Rule"), do: "hero-scale"
  def kind_icon("Tool"), do: "hero-wrench"
  def kind_icon("Diagram"), do: "hero-share"
  def kind_icon("application"), do: "hero-puzzle-piece"
  def kind_icon(_), do: "hero-cube"

  @doc "A manifest kind in the words a person uses: `ModelProvider` is a model provider."
  def kind_name("ModelProvider"), do: "Model provider"
  def kind_name("TeamSource"), do: "Team source"
  def kind_name("Connector"), do: "App"
  def kind_name("ConnectorTemplate"), do: "App template"
  def kind_name("Bundle"), do: "Bundle"
  def kind_name(kind) when is_binary(kind), do: kind
  def kind_name(_), do: "Item"

  @doc "The plural, for a tab or a heading."
  def kind_plural("Workflow"), do: "Workflows"
  def kind_plural("ModelProvider"), do: "Model providers"
  def kind_plural("TeamSource"), do: "Team sources"
  def kind_plural("Connector"), do: "Apps"
  def kind_plural(kind), do: kind_name(kind) <> "s"
end
