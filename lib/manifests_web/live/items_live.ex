defmodule ManifestsWeb.ItemsLive do
  @moduledoc "Browse and filter installable items from the latest reviewed Git index."
  use ManifestsWeb, :live_view

  alias Manifests.Registry.{LabelSelector, Lookup}

  @page_size 48

  @impl true
  def mount(_params, _session, socket) do
    {:ok, stream_configure(socket, :item_groups, dom_id: &"items-#{&1.kind}")}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    filters = Lookup.item_filters(params)
    selector = if is_binary(params["selector"]), do: params["selector"], else: ""
    pairs = Lookup.field_labels(params)
    page = page_number(params["page"])
    facets = Lookup.item_facets(%{filters | kind: nil})

    {groups, total, error} =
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

          {groups, results.count, nil}

        {:error, reason} ->
          {[], 0, reason}
      end

    {:noreply,
     socket
     |> assign(
       page_title: "Items",
       filters: filters,
       pairs: pairs,
       selector: selector,
       page: page,
       pages: max(1, ceil(total / @page_size)),
       total: total,
       error: error,
       search_form: to_form(%{"q" => filters.q}),
       selector_form: to_form(%{"selector" => selector}),
       kinds: facets.kinds,
       facets: Enum.sort(facets.labels)
     )
     |> stream(:item_groups, groups, reset: true)}
  end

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

    ~p"/items?#{query}"
  end

  defp toggle(pairs, pair) do
    if pair in pairs, do: List.delete(pairs, pair), else: pairs ++ [pair]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="mx-auto max-w-6xl space-y-6 px-4 py-8">
        <header class="space-y-2">
          <h1 class="text-2xl font-semibold">Items</h1>
          <p class="text-sm opacity-70">
            Preconfigured agents, teams, workflows, sites and packages: anything that is a ragentic manifest.
            Install one with <code class="font-mono">ragentic install &lt;id&gt;</code>
            or Install in ragentic's registry page; each agent's suggested model maps to one of your providers.
          </p>
        </header>

        <div class="grid items-end gap-3 sm:grid-cols-2">
          <.form for={@search_form} id="items-search" phx-change="search" phx-submit="search">
            <.input type="search" field={@search_form[:q]} label="Search items" phx-debounce="250" />
          </.form>
          <.form
            for={@selector_form}
            id="items-selector"
            phx-submit="selector"
            class="flex items-end gap-2"
          >
            <.input
              type="text"
              field={@selector_form[:selector]}
              label="Label selector"
              placeholder="key=value,other in (a,b)"
              maxlength="1024"
            />
            <.button>Filter</.button>
          </.form>
        </div>

        <nav id="items-kinds" class="flex flex-wrap gap-2" aria-label="Item kinds">
          <.link
            patch={items_path(%{@filters | kind: nil}, @pairs, @selector)}
            class={[
              "rounded-full border px-3 py-1 text-sm",
              is_nil(@filters.kind) && "bg-base-content text-base-100"
            ]}
          >
            All
          </.link>
          <.link
            :for={{kind, n} <- @kinds}
            :key={kind}
            id={"kind-#{kind}"}
            patch={items_path(%{@filters | kind: kind}, @pairs, @selector)}
            class={[
              "rounded-full border px-3 py-1 text-sm",
              @filters.kind == kind && "bg-base-content text-base-100"
            ]}
          >
            {kind} <span class="opacity-60">{n}</span>
          </.link>
        </nav>

        <div
          :if={@facets != [] or @pairs != [] or @selector != ""}
          id="items-labels"
          class="space-y-3"
        >
          <div class="flex flex-wrap gap-2">
            <.link
              :for={pair <- @pairs}
              :key={pair}
              patch={items_path(@filters, toggle(@pairs, pair), @selector)}
              aria-label={"Remove #{pair}"}
              class="rounded border border-primary px-2 py-1 text-sm"
            >
              {pair} <.icon name="hero-x-mark-micro" class="size-3" />
            </.link>
            <.link
              :if={@pairs != [] or @selector != ""}
              patch={items_path(@filters, [], "")}
              class="rounded px-2 py-1 text-sm underline"
            >
              Clear labels
            </.link>
          </div>
          <div :for={{key, values} <- @facets} :key={key} class="flex flex-wrap items-baseline gap-2">
            <span class="text-sm font-medium">{String.capitalize(key)}</span>
            <.link
              :for={{value, count} <- Enum.sort(values)}
              :key={value}
              patch={items_path(@filters, toggle(@pairs, "#{key}=#{value}"), @selector)}
              aria-label={"#{key}=#{value}"}
              class={[
                "rounded-full border px-2 py-0.5 text-sm",
                "#{key}=#{value}" in @pairs && "border-primary bg-primary/10 text-primary"
              ]}
            >
              {if(value == "", do: "Empty", else: value)} <span class="opacity-60">{count}</span>
            </.link>
          </div>
        </div>

        <p :if={@error} role="alert" class="text-error">{@error}</p>
        <p :if={@total == 0 and !@error} id="items-empty" class="opacity-70">No items match.</p>

        <div id="item-groups" phx-update="stream" class="space-y-6">
          <section :for={{id, group} <- @streams.item_groups} id={id} class="space-y-3">
            <h2 class="text-lg font-semibold">{group.kind}</h2>
            <ul class="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
              <li
                :for={item <- group.items}
                :key={item.item_id}
                id={"item-#{item.item_id}"}
                class="rounded-xl border border-base-300 p-4 transition hover:shadow-md"
              >
                <div class="flex items-baseline justify-between gap-2">
                  <h3 class="font-medium">{item.title}</h3>
                  <span class="font-mono text-xs opacity-60">{item.version}</span>
                </div>
                <p class="mt-1 line-clamp-3 text-sm opacity-80">{item.description}</p>
                <div class="mt-2 flex flex-wrap gap-1">
                  <span
                    :for={tier <- item.tiers}
                    :key={tier}
                    class="rounded bg-base-200 px-1.5 py-0.5 font-mono text-xs"
                  >
                    {String.replace(tier, "+", " · ")}
                  </span>
                  <span
                    :for={category <- item.categories}
                    :key={category}
                    class="rounded border px-1.5 py-0.5 text-xs opacity-70"
                  >
                    {category}
                  </span>
                  <span
                    :for={{key, value} <- item.labels |> LabelSelector.decode() |> Enum.sort()}
                    :key={key}
                    class="rounded border px-1.5 py-0.5 text-xs"
                  >
                    {key}={value}
                  </span>
                </div>
                <code class="mt-3 block font-mono text-xs opacity-80">ragentic install {item.item_id}</code>
              </li>
            </ul>
          </section>
        </div>

        <nav :if={@pages > 1} class="flex justify-center gap-4 text-sm" aria-label="Pages">
          <.link
            :if={@page > 1}
            patch={items_path(@filters, @pairs, @selector, @page - 1)}
            class="underline"
          >
            Previous
          </.link>
          <span>Page {@page} of {@pages}</span>
          <.link
            :if={@page < @pages}
            patch={items_path(@filters, @pairs, @selector, @page + 1)}
            class="underline"
          >
            Next
          </.link>
        </nav>
      </div>
    </Layouts.app>
    """
  end
end
