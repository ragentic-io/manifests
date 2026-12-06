defmodule ManifestsWeb.CatalogLive do
  @moduledoc """
  The application catalog at `/apps`: search plus label filters. Every bit of state lives in the URL
  (`q`, `labels`, `protocol`, `catalog`, `sort`, `page`), so any view can be
  linked to and reloaded.
  """
  use ManifestsWeb, :live_view
  alias Manifests.Registry
  alias Manifests.Registry.Lookup
  alias ManifestsWeb.UI
  import ManifestsWeb.CatalogComponents

  @per_page 48
  @facet_order ~w(category protocol catalog auth readiness)

  @impl true
  def mount(_params, _session, socket), do: {:ok, socket}

  @impl true
  def handle_params(params, _uri, socket) do
    filters = Lookup.filters(params)

    page =
      params
      |> Map.get("page", "1")
      |> then(&if(is_binary(&1), do: Integer.parse(&1), else: :error))
      |> case(
        do: (
          {n, _} when n > 0 -> n
          _ -> 1
        )
      )

    {results, total, facets, label_error, failed} = read(filters, params, page)

    {:noreply,
     socket
     |> assign(
       page_title: title(filters),
       filters: filters,
       page: page,
       pages: max(1, ceil(total / @per_page)),
       total: total,
       results: results,
       facets: facets,
       label_error: label_error,
       failed: failed
     )}
  end

  # Results (maybe none), a selector that cannot be parsed, or a database that did not answer.
  defp read(filters, params, page) do
    case Lookup.label_filter(params) do
      {:ok, labels} ->
        filters = Map.put(filters, :label_requirements, labels)

        result =
          Registry.search_manifests!(filters,
            page: [limit: @per_page, offset: (page - 1) * @per_page, count: true]
          )

        {result.results, result.count, order(Lookup.facets(filters)), nil, false}

      {:error, reason} ->
        {[], 0, [], reason, false}
    end
  rescue
    _ -> {[], 0, [], nil, true}
  end

  @impl true
  def handle_event("search", %{"q" => q}, socket) do
    {:noreply,
     push_patch(socket, to: catalog_path(%{socket.assigns.filters | q: q}), replace: true)}
  end

  def handle_event("label-selector", %{"selector" => selector}, socket) do
    {:noreply,
     push_patch(socket, to: catalog_path(%{socket.assigns.filters | selector: selector}))}
  end

  def handle_event("sort", %{"sort" => sort}, socket) do
    {:noreply, push_patch(socket, to: catalog_path(%{socket.assigns.filters | sort: sort}))}
  end

  defp order(facets) do
    known = for k <- @facet_order, Map.has_key?(facets, k), do: {k, facets[k]}
    known ++ Enum.sort(Map.drop(facets, @facet_order))
  end

  defp title(%{q: nil, labels: []}), do: "API definitions"
  defp title(%{q: q, labels: labels}), do: Enum.join(Enum.reject([q | labels], &is_nil/1), " · ")

  @doc "The catalog URL for `filters`, dropping empty ones so links stay short."
  def catalog_path(filters, page \\ 1) do
    query =
      [
        q: filters[:q],
        labels: Enum.join(filters[:labels] || [], ","),
        label: filters[:field_labels],
        selector: filters[:selector],
        protocol: filters[:protocol],
        catalog: filters[:catalog],
        sort: filters[:sort],
        page: if(page > 1, do: page)
      ]
      |> Enum.reject(fn {_, v} -> v in [nil, "", []] end)

    ~p"/apps?#{query}"
  end

  defp toggle(filters, label) do
    labels = filters.labels

    %{
      filters
      | labels: if(label in labels, do: List.delete(labels, label), else: labels ++ [label])
    }
  end

  defp facet_title("category"), do: "Category"
  defp facet_title("protocol"), do: "Protocol"
  defp facet_title("catalog"), do: "Status"
  defp facet_title("auth"), do: "Authentication"
  defp facet_title("readiness"), do: "Readiness"
  defp facet_title(other), do: String.capitalize(other)

  attr :facets, :list, required: true
  attr :filters, :map, required: true
  attr :prefix, :string, required: true

  defp facet_list(assigns) do
    ~H"""
    <div class="space-y-5">
      <div :if={@filters.labels != []} class="flex flex-wrap gap-1.5">
        <.link
          :for={label <- @filters.labels}
          patch={catalog_path(toggle(@filters, label))}
          class="rg-press inline-flex items-center gap-1 rounded-full bg-accent/10 px-2 py-0.5 text-caption font-medium text-accent-strong hover:bg-accent/20"
          aria-label={"Remove #{label}"}
        >
          {label_value(label)} <.icon name="hero-x-mark-micro" class="size-3.5" />
        </.link>
        <.link
          patch={catalog_path(%{@filters | labels: []})}
          class="rounded-full px-2 py-0.5 text-caption font-medium text-ink-2 hover:bg-hover hover:text-ink"
        >
          Clear
        </.link>
      </div>

      <details
        :for={{key, pairs} <- @facets}
        open={key in ~w(category protocol catalog)}
        class="group"
      >
        <summary class="flex cursor-pointer list-none items-center justify-between rounded-control py-1 text-small font-semibold text-ink">
          {facet_title(key)}
          <.icon
            name="hero-chevron-down-micro"
            class="size-4 text-ink-2 transition group-open:rotate-180"
          />
        </summary>
        <ul class="mt-1 space-y-0.5">
          <li :for={{label, count} <- pairs}>
            <.link
              patch={catalog_path(toggle(@filters, label))}
              class={[
                "rg-press rg-touch flex items-center gap-2 rounded-control px-2 py-1.5 text-small transition-colors",
                label in @filters.labels && "bg-selected font-semibold text-ink",
                label not in @filters.labels && "text-ink-2 hover:bg-hover hover:text-ink"
              ]}
              aria-pressed={to_string(label in @filters.labels)}
            >
              <span class={[
                "grid size-4 shrink-0 place-items-center rounded-[0.3rem] border",
                label in @filters.labels && "border-accent bg-accent text-on-accent",
                label not in @filters.labels && "border-ink-3"
              ]}>
                <.icon :if={label in @filters.labels} name="hero-check-micro" class="size-3" />
              </span>
              <span class="min-w-0 flex-1 truncate">{label_value(label)}</span>
              <span class="text-caption tabular-nums text-ink-3">{count}</span>
            </.link>
          </li>
        </ul>
      </details>

      <details class="group" open={@filters.selector != nil}>
        <summary class="flex cursor-pointer list-none items-center justify-between rounded-control py-1 text-small font-semibold text-ink">
          Label selector
          <.icon
            name="hero-chevron-down-micro"
            class="size-4 text-ink-2 transition group-open:rotate-180"
          />
        </summary>
        <form id={"#{@prefix}-label-selector"} phx-submit="label-selector" class="mt-2 space-y-2">
          <label for={"#{@prefix}-label-selector-input"} class="block text-caption text-ink-2">
            The same expression the API takes.
          </label>
          <input
            id={"#{@prefix}-label-selector-input"}
            type="text"
            name="selector"
            value={@filters.selector}
            placeholder="category=finance,auth=bearer"
            maxlength="1024"
            class="h-10 w-full rounded-control border border-line bg-paper px-3 font-mono text-[16px] text-ink placeholder:text-ink-3 hover:border-ink-3 focus:outline-2 focus:outline-offset-0 focus:outline-accent sm:text-small"
          />
          <div class="flex items-center gap-2">
            <UI.button intent="secondary" size="sm" type="submit">Apply</UI.button>
            <UI.button
              :if={@filters.selector || @filters.field_labels != []}
              size="sm"
              patch={catalog_path(%{@filters | selector: nil, field_labels: []})}
            >
              Clear selector
            </UI.button>
          </div>
        </form>
      </details>
    </div>
    """
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current="apps">
      <UI.page_header title="API definitions">
        <:description>
          Connector definitions for outside services: their operations, the credential they take and how a connection is tested. Published apps offer connection setup in Ragentic. Drafts are previews.
        </:description>
      </UI.page_header>

      <div class="mt-6">
        <UI.search
          id="search"
          value={@filters.q}
          label="Search apps"
          placeholder="Search apps, endpoints and operations"
          phx-change="search"
          phx-submit="search"
        />
      </div>

      <div class="mt-6 grid gap-6 lg:grid-cols-[15rem_minmax(0,1fr)] lg:gap-8">
        <details id="filters" class="group/filters min-w-0 lg:hidden">
          <summary class="rg-touch flex cursor-pointer list-none items-center justify-between rounded-control border border-line bg-paper px-3 py-2 text-small font-semibold text-ink">
            <span class="flex items-center gap-2">
              <.icon name="hero-adjustments-horizontal" class="size-5 text-ink-2" /> Filters
              <UI.chip :if={@filters.labels != []} tone="accent">
                {length(@filters.labels)} on
              </UI.chip>
            </span>
            <.icon
              name="hero-chevron-down-micro"
              class="size-4 text-ink-2 transition group-open/filters:rotate-180"
            />
          </summary>
          <div class="mt-4"><.facet_list prefix="phone" facets={@facets} filters={@filters} /></div>
        </details>
        <aside class="hidden min-w-0 lg:block" aria-label="Filters">
          <.facet_list prefix="catalog" facets={@facets} filters={@filters} />
        </aside>

        <section class="rg-results min-w-0" aria-live="polite" aria-label="Results">
          <div class="mb-4 flex flex-wrap items-center justify-between gap-3">
            <p id="catalog-count" class="text-small text-ink-2">
              <span class="font-semibold text-ink">{@total}</span>
              {if @total == 1, do: "application", else: "applications"}
              <span :if={@filters.q}>matching “{@filters.q}”</span>
            </p>
            <form id="sort-form" phx-change="sort" class="flex items-center gap-2 text-small">
              <label for="sort" class="text-ink-2">Sort by</label>
              <select
                id="sort"
                name="sort"
                class="h-9 rounded-control border border-line bg-paper py-0 pr-8 pl-3 text-small text-ink hover:border-ink-3 focus:outline-2 focus:outline-offset-0 focus:outline-accent"
              >
                {Phoenix.HTML.Form.options_for_select(
                  [
                    {"Name", "name"},
                    {"Recently imported", "updated"},
                    {"Most operations", "operations"}
                  ],
                  @filters.sort || "name"
                )}
              </select>
            </form>
          </div>

          <UI.empty_state
            :if={@label_error}
            id="catalog-problem"
            title="That label selector cannot be read"
            icon="hero-exclamation-circle"
          >
            <span role="alert">{@label_error}</span>
          </UI.empty_state>

          <UI.error_state
            :if={@failed}
            id="catalog-error"
            title="The catalog could not be read"
            retry={~p"/apps"}
          >
            The registry's database did not answer. Nothing is wrong with your search.
          </UI.error_state>

          <UI.empty_state
            :if={@results == [] and is_nil(@label_error) and not @failed}
            id="catalog-empty"
            title="Nothing matches"
          >
            Try fewer words.
            <:action>
              <UI.button intent="secondary" size="sm" patch={~p"/apps"}>Clear every filter</UI.button>
            </:action>
          </UI.empty_state>

          <ul class="grid grid-cols-1 gap-3 sm:grid-cols-2 xl:grid-cols-3">
            <li :for={m <- @results} class="min-w-0">
              <.link
                navigate={~p"/apps/#{m.id}?#{[version: "latest"]}"}
                class="rg-press group flex h-full flex-col gap-3 rounded-panel border border-line bg-paper p-4 transition hover:border-accent/50 hover:shadow-raised"
              >
                <div class="flex items-start gap-3">
                  <.app_logo manifest={m} />
                  <div class="min-w-0">
                    <h2 class="truncate text-body leading-snug font-semibold text-ink group-hover:text-accent-strong">
                      {m.title}
                    </h2>
                    <p class="truncate font-mono text-caption text-ink-2">{m.id}</p>
                  </div>
                </div>
                <p :if={m.endpoint} class="truncate font-mono text-caption text-ink-2">
                  {m.endpoint}
                </p>
                <div class="mt-auto flex flex-wrap items-center gap-1.5">
                  <.protocol_badge protocol={m.protocol} />
                  <UI.chip :if={m.catalog == "draft"} tone="warn" icon="hero-eye-micro">
                    Draft: preview only
                  </UI.chip>
                  <UI.chip :if={m.catalog != "draft"} tone="ok" icon="hero-check-circle-micro">
                    Connects
                  </UI.chip>
                  <span class="ml-auto text-caption tabular-nums text-ink-2">
                    {operations_count(m.operation_count)}
                  </span>
                </div>
              </.link>
            </li>
          </ul>

          <nav :if={@pages > 1} class="mt-8 flex items-center justify-center gap-2" aria-label="Pages">
            <UI.button
              :if={@page > 1}
              intent="secondary"
              size="sm"
              patch={catalog_path(@filters, @page - 1)}
            >
              <.icon name="hero-chevron-left-micro" class="size-4" /> Previous
            </UI.button>
            <span class="px-2 text-small tabular-nums text-ink-2">Page {@page} of {@pages}</span>
            <UI.button
              :if={@page < @pages}
              intent="secondary"
              size="sm"
              patch={catalog_path(@filters, @page + 1)}
            >
              Next <.icon name="hero-chevron-right-micro" class="size-4" />
            </UI.button>
          </nav>
        </section>
      </div>
    </Layouts.app>
    """
  end
end
