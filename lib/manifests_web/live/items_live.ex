defmodule ManifestsWeb.ItemsLive do
  @moduledoc """
  The home page: everything that installs into Ragentic (agents, teams,
  workflows, streams, artifacts, apps, model providers), from the latest
  reviewed Git index.

  A person finds an entry by what they want to do (search), by kind (the
  tabs), by who it is for, by category and by what it needs from them. Every
  choice is in the URL (`q`, `kind`, `label[]`, `selector`, `page`), so any view
  can be linked and reloaded. The same filters back `/api/v1/items`.
  """
  use ManifestsWeb, :live_view

  alias Manifests.Registry.{LabelSelector, Lookup}
  alias ManifestsWeb.{ItemText, UI}

  @page_size 48
  # the application catalog's own parameters: an old `/?labels=…` link goes to /apps
  @app_params ~w(labels protocol catalog sort)

  @impl true
  def mount(_params, _session, socket) do
    {:ok, stream_configure(socket, :item_groups, dom_id: &"items-#{&1.kind}")}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    if Enum.any?(@app_params, &Map.has_key?(params, &1)) do
      {:noreply, push_navigate(socket, to: ~p"/apps?#{Map.take(params, @app_params ++ ~w(q))}")}
    else
      {:noreply, load(socket, params)}
    end
  end

  defp load(socket, params) do
    filters = Lookup.item_filters(params)
    selector = if is_binary(params["selector"]), do: params["selector"], else: ""
    pairs = Lookup.field_labels(params)
    page = page_number(params["page"])
    state = read(filters, params, page)
    all = Enum.reduce(state.facets.kinds, 0, fn {_, n}, sum -> sum + n end)

    socket
    |> assign(
      page_title: title(filters),
      filters: filters,
      pairs: pairs,
      selector: selector,
      page: page,
      pages: max(1, ceil(state.total / @page_size)),
      total: state.total,
      all: all,
      problem: state.problem,
      failed: state.failed,
      selector_form: to_form(%{"selector" => selector}),
      kinds: state.facets.kinds,
      facets: ItemText.facets(state.facets.labels, pairs),
      filtered?: filters != Lookup.item_filters(%{}) or pairs != [] or selector != ""
    )
    |> stream(:item_groups, state.groups, reset: true)
  end

  # The three ways a read ends: results (maybe none), a selector that cannot
  # be parsed, or a database that did not answer.
  defp read(filters, params, page) do
    facets = Lookup.item_facets(%{filters | kind: nil})

    case Lookup.label_filter(params) do
      {:ok, labels} ->
        results =
          filters
          |> Map.put(:label_requirements, labels)
          |> Lookup.item_query()
          |> Ash.read!(page: [limit: @page_size, offset: (page - 1) * @page_size, count: true])

        groups =
          results.results
          |> Enum.group_by(& &1.kind)
          |> Enum.sort()
          |> Enum.map(fn {kind, items} -> %{kind: kind, items: items} end)

        %{groups: groups, total: results.count, facets: facets, problem: nil, failed: false}

      {:error, reason} ->
        %{groups: [], total: 0, facets: facets, problem: reason, failed: false}
    end
  rescue
    _ -> %{groups: [], total: 0, facets: %{kinds: [], labels: %{}}, problem: nil, failed: true}
  end

  defp title(%{q: q}) when is_binary(q), do: "“#{q}”"
  defp title(%{kind: kind}) when is_binary(kind), do: UI.kind_plural(kind)
  defp title(_), do: "Ready to install"

  @impl true
  def handle_event("search", %{"q" => q}, socket) do
    filters = %{socket.assigns.filters | q: q}

    {:noreply,
     push_patch(socket,
       to: items_path(filters, socket.assigns.pairs, socket.assigns.selector),
       replace: true
     )}
  end

  def handle_event("selector", %{"selector" => selector}, socket) do
    %{filters: filters, pairs: pairs} = socket.assigns
    {:noreply, push_patch(socket, to: items_path(filters, pairs, String.trim(selector)))}
  end

  defp page_number(s) when is_binary(s) do
    case Integer.parse(s) do
      {page, ""} when page > 0 -> page
      _ -> 1
    end
  end

  defp page_number(_), do: 1

  defp items_path(filters, pairs, selector, page \\ 1) do
    query =
      filters
      |> Enum.into(%{label: pairs, selector: selector, page: if(page > 1, do: page)})
      |> Enum.reject(fn {_, value} -> value in [nil, "", []] end)

    ~p"/?#{query}"
  end

  defp toggle(pairs, pair) do
    if pair in pairs, do: List.delete(pairs, pair), else: pairs ++ [pair]
  end

  defp kind_options(assigns) do
    [
      %{
        label: "All",
        count: assigns.all,
        selected: is_nil(assigns.filters.kind),
        to: items_path(%{assigns.filters | kind: nil}, assigns.pairs, assigns.selector)
      }
      | for {kind, n} <- assigns.kinds do
          %{
            label: UI.kind_plural(kind),
            count: n,
            selected: assigns.filters.kind == kind,
            to: items_path(%{assigns.filters | kind: kind}, assigns.pairs, assigns.selector)
          }
        end
    ]
  end

  attr :facets, :list, required: true
  attr :filters, :map, required: true
  attr :pairs, :list, required: true
  attr :selector, :string, required: true
  attr :selector_form, :any, required: true
  attr :problem, :string, default: nil
  attr :prefix, :string, required: true

  defp filter_groups(assigns) do
    ~H"""
    <div class="space-y-6">
      <section :for={facet <- @facets} aria-labelledby={"#{@prefix}-#{facet.key}"}>
        <h3 id={"#{@prefix}-#{facet.key}"} class="text-small font-semibold text-ink">
          {facet.title}
        </h3>
        <ul class="mt-2 space-y-0.5">
          <li :for={option <- facet.options}>
            <.link
              patch={items_path(@filters, toggle(@pairs, option.pair), @selector)}
              aria-pressed={to_string(option.selected)}
              aria-label={"#{facet.title}: #{option.label}"}
              class={[
                "rg-press rg-touch flex items-center gap-2 rounded-control px-2 py-1.5 text-small transition-colors",
                option.selected && "bg-selected font-semibold text-ink",
                !option.selected && "text-ink-2 hover:bg-hover hover:text-ink"
              ]}
            >
              <span class={[
                "grid size-4 shrink-0 place-items-center rounded-[0.3rem] border",
                option.selected && "border-accent bg-accent text-on-accent",
                !option.selected && "border-ink-3"
              ]}>
                <.icon :if={option.selected} name="hero-check-micro" class="size-3" />
              </span>
              <span class="min-w-0 flex-1 truncate">{option.label}</span>
              <span class="text-caption tabular-nums text-ink-3">{option.count}</span>
            </.link>
          </li>
        </ul>
      </section>

      <details class="group" open={@selector != ""}>
        <summary class="flex cursor-pointer list-none items-center justify-between rounded-control py-1 text-small font-semibold text-ink">
          Label selector
          <.icon
            name="hero-chevron-down-micro"
            class="size-4 text-ink-2 transition group-open:rotate-180"
          />
        </summary>
        <.form
          for={@selector_form}
          id={"#{@prefix}-selector"}
          phx-submit="selector"
          class="mt-2 space-y-2"
        >
          <label for={"#{@prefix}-selector-input"} class="block text-caption text-ink-2">
            The same expression the API and <code class="font-mono">ragentic search</code> take.
          </label>
          <input
            id={"#{@prefix}-selector-input"}
            type="text"
            name="selector"
            value={@selector}
            placeholder="kind=agent,origin=ragentic"
            maxlength="1024"
            aria-invalid={to_string(@problem != nil)}
            class={[
              "h-10 w-full rounded-control border bg-paper px-3 font-mono text-[16px] text-ink placeholder:text-ink-3 focus:outline-2 focus:outline-offset-0 focus:outline-accent sm:text-small",
              @problem && "border-danger",
              !@problem && "border-line hover:border-ink-3"
            ]}
          />
          <p :if={@problem} role="alert" class="text-caption text-danger">{@problem}</p>
          <UI.button intent="secondary" size="sm" type="submit">Apply</UI.button>
        </.form>
      </details>
    </div>
    """
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, kind_options: kind_options(assigns))

    ~H"""
    <Layouts.app flash={@flash} current="browse">
      <UI.page_header title="Ready to install in Ragentic">
        <:description>
          Agents, teams, workflows, streams, artifacts and apps as manifests. Each entry says what it installs, what it needs from you and where to get it.
        </:description>
      </UI.page_header>

      <div class="mt-6 space-y-4">
        <UI.search
          id="items-search"
          value={@filters.q}
          label="Search what you want to do"
          placeholder="What do you want to do? Try “review code” or “weather”"
          phx-change="search"
          phx-submit="search"
        />
        <UI.segmented id="items-kinds" label="Kind" options={@kind_options} />
      </div>

      <div class="mt-6 grid gap-6 lg:grid-cols-[15rem_minmax(0,1fr)] lg:gap-8">
        <details id="items-filters-phone" class="group/filters min-w-0 lg:hidden">
          <summary class="rg-touch flex cursor-pointer list-none items-center justify-between rounded-control border border-line bg-paper px-3 py-2 text-small font-semibold text-ink">
            <span class="flex items-center gap-2">
              <.icon name="hero-adjustments-horizontal" class="size-5 text-ink-2" /> Filters
              <UI.chip :if={@pairs != []} tone="accent">{length(@pairs)} on</UI.chip>
            </span>
            <.icon
              name="hero-chevron-down-micro"
              class="size-4 text-ink-2 transition group-open/filters:rotate-180"
            />
          </summary>
          <div class="mt-4">
            <.filter_groups
              prefix="phone"
              facets={@facets}
              filters={@filters}
              pairs={@pairs}
              selector={@selector}
              selector_form={@selector_form}
              problem={@problem}
            />
          </div>
        </details>
        <aside id="items-filters" class="hidden min-w-0 lg:block" aria-label="Filters">
          <.filter_groups
            prefix="side"
            facets={@facets}
            filters={@filters}
            pairs={@pairs}
            selector={@selector}
            selector_form={@selector_form}
            problem={@problem}
          />
        </aside>

        <section class="rg-results min-w-0" aria-live="polite" aria-label="Results">
          <div class="mb-4 flex flex-wrap items-center justify-between gap-2">
            <p id="items-count" class="text-small text-ink-2">
              <span class="font-semibold text-ink">{@total}</span>
              {if @total == 1, do: "entry", else: "entries"}
              <span :if={@filters.q}>for “{@filters.q}”</span>
            </p>
            <UI.button :if={@filtered?} id="items-clear" size="sm" patch={~p"/"}>
              <.icon name="hero-x-mark-micro" class="size-4" /> Clear filters
            </UI.button>
          </div>

          <UI.error_state
            :if={@failed}
            id="items-error"
            title="The catalog could not be read"
            retry={~p"/"}
          >
            The registry's database did not answer. Nothing is wrong with your search.
          </UI.error_state>

          <UI.empty_state
            :if={@total == 0 and not @failed and is_nil(@problem)}
            id="items-empty"
            title="Nothing matches"
          >
            Try fewer words, or another kind. Every entry is also in the <a
              href="/api/v1/items"
              class="font-medium text-accent-strong underline underline-offset-2"
            >Items API</a>.
            <:action>
              <UI.button intent="secondary" size="sm" patch={~p"/"}>Clear filters</UI.button>
            </:action>
          </UI.empty_state>

          <UI.empty_state
            :if={@problem}
            id="items-problem"
            title="That label selector cannot be read"
            icon="hero-exclamation-circle"
          >
            {@problem}
          </UI.empty_state>

          <div id="item-groups" phx-update="stream" class="space-y-8">
            <section :for={{id, group} <- @streams.item_groups} id={id}>
              <h2 :if={is_nil(@filters.kind)} class="mb-3 text-title font-semibold text-ink">
                {UI.kind_plural(group.kind)}
              </h2>
              <ul class="grid gap-3 sm:grid-cols-2 xl:grid-cols-3">
                <li :for={item <- group.items} :key={item.item_id} class="min-w-0">
                  <.item_card item={item} />
                </li>
              </ul>
            </section>
          </div>

          <nav :if={@pages > 1} class="mt-8 flex items-center justify-center gap-2" aria-label="Pages">
            <UI.button
              :if={@page > 1}
              intent="secondary"
              size="sm"
              patch={items_path(@filters, @pairs, @selector, @page - 1)}
            >
              <.icon name="hero-chevron-left-micro" class="size-4" /> Previous
            </UI.button>
            <span class="px-2 text-small tabular-nums text-ink-2">Page {@page} of {@pages}</span>
            <UI.button
              :if={@page < @pages}
              intent="secondary"
              size="sm"
              patch={items_path(@filters, @pairs, @selector, @page + 1)}
            >
              Next <.icon name="hero-chevron-right-micro" class="size-4" />
            </UI.button>
          </nav>
        </section>
      </div>
    </Layouts.app>
    """
  end

  attr :item, :map, required: true

  # What a person scans for: what it is called, then what it does, then what it asks of them.
  defp item_card(assigns) do
    labels = LabelSelector.decode(assigns.item.labels)

    assigns =
      assign(assigns, needs: ItemText.needs_summary(labels), tested: ItemText.tested(labels))

    ~H"""
    <.link
      id={"item-#{@item.item_id}"}
      navigate={~p"/items/#{@item.item_id}"}
      class="rg-press group flex h-full flex-col gap-3 rounded-panel border border-line bg-paper p-4 transition hover:border-accent/50 hover:shadow-raised"
    >
      <div class="flex items-start gap-3">
        <UI.kind_tile kind={@item.kind} />
        <div class="min-w-0">
          <h3 class="text-body leading-snug font-semibold text-ink group-hover:text-accent-strong">
            {@item.title}
          </h3>
          <p class="text-caption text-ink-2">
            {UI.kind_name(@item.kind)}
            <span :if={@item.count > 1}>· {@item.count} manifests</span>
          </p>
        </div>
      </div>
      <p class="line-clamp-3 text-small text-ink-2">{@item.description}</p>
      <div class="mt-auto flex flex-wrap items-center gap-1.5 pt-1">
        <UI.chip :if={@needs} tone={@needs.tone} icon={@needs.icon}>{@needs.label}</UI.chip>
        <UI.chip :if={@tested} tone={@tested.tone} icon={@tested.icon}>{@tested.short}</UI.chip>
      </div>
    </.link>
    """
  end
end
