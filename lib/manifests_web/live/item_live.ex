defmodule ManifestsWeb.ItemLive do
  @moduledoc """
  One installable entry, in the order a person asks about it: what it is,
  what it installs, what it needs from them (each outside dependency with the
  link to where it is obtained), who published it under what licence, and how
  to install it into their Ragentic.

  Everything shown is read from the entry's verified bundle: the page adds
  no claim of its own.
  """
  use ManifestsWeb, :live_view

  alias Manifests.Catalog.Import
  alias Manifests.Items
  alias Manifests.Items.Setup
  alias Manifests.Registry
  alias Manifests.Registry.LabelSelector
  alias ManifestsWeb.{ItemText, UI}

  @impl true
  def mount(_params, _session, socket), do: {:ok, socket}

  @impl true
  def handle_params(%{"id" => id}, _uri, socket) do
    {:noreply, load(socket, id)}
  end

  defp load(socket, id) do
    case Registry.listed_item(id) do
      {:ok, %{} = item} ->
        payload = Import.payload(item)
        labels = LabelSelector.decode(item.labels)
        meta = payload["item"] || %{}

        assign(socket,
          state: :loaded,
          id: id,
          page_title: item.title,
          item: item,
          meta: meta,
          labels: labels,
          manifests: payload["manifests"] || [],
          needs: Setup.needs(payload),
          workspace: get_in(meta, ["params", "workspace", "default"]),
          rights: payload["rights"] || %{},
          provenance: payload["provenance"] || %{},
          tested: ItemText.tested(labels),
          yaml: yaml(payload["manifests"]),
          versions: Registry.item_versions!(id)
        )

      _ ->
        assign(socket, state: :missing, id: id, page_title: "Not in the catalog")
    end
  rescue
    _ -> assign(socket, state: :failed, id: id, page_title: "Could not be loaded")
  end

  defp yaml(manifests) when is_list(manifests) do
    Items.to_yaml(manifests)
  rescue
    _ -> Jason.encode!(manifests, pretty: true)
  end

  defp yaml(_), do: ""

  defp manifest_line(doc, meta) do
    spec = doc["spec"] || %{}

    case spec["description"] || spec["title"] do
      text when is_binary(text) and text != "" -> ItemText.fill(text, meta["params"])
      _ -> nil
    end
  end

  defp need_chip(:model), do: {"neutral", "hero-cpu-chip-micro", "Model"}
  defp need_chip(:secret), do: {"note", "hero-key-micro", "Secret"}
  defp need_chip(:answer), do: {"neutral", "hero-pencil-square-micro", "Your answer"}
  defp need_chip(:connection), do: {"note", "hero-link-micro", "Connection"}
  defp need_chip(:service), do: {"neutral", "hero-globe-alt-micro", "Outside service"}

  defp source_url(%{"repository" => repo, "commit" => commit, "path" => path})
       when is_binary(repo) and is_binary(commit) and is_binary(path) do
    if Regex.match?(~r/\A[\w.-]+\/[\w.-]+\z/, repo) and Regex.match?(~r/\A[0-9a-f]{40}\z/, commit),
      do: "https://github.com/#{repo}/blob/#{commit}/#{path}"
  end

  defp source_url(_), do: nil

  @impl true
  def render(%{state: :missing} = assigns) do
    ~H"""
    <Layouts.app flash={@flash} current="browse">
      <UI.empty_state id="item-missing" title={"No entry called “#{@id}”"}>
        It may have been renamed or retired.
        <:action>
          <UI.button intent="primary" navigate={~p"/?#{[q: @id]}"}>Search the catalog</UI.button>
        </:action>
      </UI.empty_state>
    </Layouts.app>
    """
  end

  def render(%{state: :failed} = assigns) do
    ~H"""
    <Layouts.app flash={@flash} current="browse">
      <UI.error_state id="item-error" title="This entry could not be loaded" retry={~p"/items/#{@id}"}>
        The registry's database did not answer, or the stored bundle could not be read.
      </UI.error_state>
    </Layouts.app>
    """
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current="browse">
      <nav class="mb-4 flex items-center gap-1 text-small text-ink-2" aria-label="Breadcrumb">
        <.link navigate={~p"/"} class="rounded-control hover:text-ink hover:underline">
          Ready to install
        </.link>
        <.icon name="hero-chevron-right-micro" class="size-4 text-ink-3" />
        <.link
          navigate={~p"/?#{[kind: @item.kind]}"}
          class="rounded-control hover:text-ink hover:underline"
        >
          {UI.kind_plural(@item.kind)}
        </.link>
      </nav>

      <div class="grid gap-6 lg:grid-cols-[minmax(0,1fr)_21rem] lg:gap-8">
        <div class="min-w-0 space-y-6">
          <header id="item-header" class="flex items-start gap-4">
            <UI.kind_tile kind={@item.kind} logo={@item.logo} class="size-12" />
            <div class="min-w-0 space-y-2">
              <h1 class="text-heading font-semibold text-ink sm:text-display">
                {ItemText.fill(@item.title, @meta["params"])}
              </h1>
              <p class="text-small text-ink-2">
                {UI.kind_name(@item.kind)}
                <span :if={@item.publisher}>· published by {ItemText.origin(@item.publisher)}</span>
                · version {@item.version}
              </p>
            </div>
          </header>

          <p id="item-description" class="max-w-3xl text-body text-ink">
            {ItemText.fill(@item.description, @meta["params"])}
          </p>

          <UI.button intent="primary" href="#item-install" class="lg:hidden">
            How to install it <.icon name="hero-arrow-down-micro" class="size-4" />
          </UI.button>

          <UI.panel id="item-installs" title="What it installs" padded={false}>
            <ul class="divide-y divide-line">
              <li :for={doc <- @manifests} class="flex items-start gap-3 px-4 py-3 sm:px-5">
                <span class="mt-0.5 grid size-8 shrink-0 place-items-center rounded-control bg-track text-ink-2">
                  <.icon name={UI.kind_icon(doc["kind"])} class="size-4" />
                </span>
                <div class="min-w-0">
                  <p class="text-small font-semibold text-ink">
                    {UI.kind_name(doc["kind"])}
                    <code class="ml-1 font-mono font-normal break-all text-ink-2">
                      {get_in(doc, ["metadata", "name"])}
                    </code>
                  </p>
                  <p :if={manifest_line(doc, @meta)} class="line-clamp-2 text-small text-ink-2">
                    {manifest_line(doc, @meta)}
                  </p>
                </div>
              </li>
            </ul>
            <p :if={@workspace} class="border-t border-line px-4 py-3 text-small text-ink-2 sm:px-5">
              They go into the workspace <code class="font-mono text-ink">{@workspace}</code>
              unless you choose another when you install. One Package owns them, so uninstalling removes them together.
            </p>
          </UI.panel>

          <UI.panel id="item-needs" title="What it needs from you" padded={false}>
            <p
              :if={@needs == []}
              class="flex items-center gap-2 px-4 py-4 text-small text-ink sm:px-5"
            >
              <.icon name="hero-check-circle" class="size-5 shrink-0 text-ok" />
              Nothing. It runs as installed.
            </p>
            <ul :if={@needs != []} class="divide-y divide-line">
              <li
                :for={need <- @needs}
                class="flex flex-col gap-2 px-4 py-3 sm:flex-row sm:items-start sm:justify-between sm:gap-4 sm:px-5"
              >
                <div class="min-w-0 space-y-1">
                  <div class="flex flex-wrap items-center gap-2">
                    <% {tone, icon, word} = need_chip(need.type) %>
                    <span class="text-small font-semibold text-ink">{need.title}</span>
                    <UI.chip tone={tone} icon={icon}>{word}</UI.chip>
                    <span :if={need[:required]} class="text-caption text-ink-2">Required</span>
                  </div>
                  <p :if={need.detail != ""} class="text-small text-ink-2">{need.detail}</p>
                </div>
                <UI.button
                  :if={need.link}
                  intent="secondary"
                  size="sm"
                  href={need.link.url}
                  target="_blank"
                  rel="noopener noreferrer"
                >
                  {need.link.label}
                  <.icon name="hero-arrow-top-right-on-square-micro" class="size-4" />
                  <span class="sr-only">(opens {URI.parse(need.link.url).host} in a new tab)</span>
                </UI.button>
              </li>
            </ul>
            <p
              :if={Enum.any?(@needs, &(&1.type == :secret))}
              class="border-t border-line px-4 py-3 text-small text-ink-2 sm:px-5"
            >
              A secret you enter goes to your organization's encrypted vault in your own Ragentic. It is never sent to this registry, a chat or a model.
            </p>
          </UI.panel>

          <UI.panel id="item-publisher" title="Who published it">
            <dl class="grid grid-cols-1 gap-x-6 gap-y-3 text-small sm:grid-cols-[9rem_minmax(0,1fr)]">
              <dt class="text-ink-2">Publisher</dt>
              <dd class="text-ink">{ItemText.origin(@item.publisher || "unknown")}</dd>
              <dt class="text-ink-2">Licence</dt>
              <dd class="text-ink">
                <a
                  :if={is_binary(@rights["licenseUrl"])}
                  href={@rights["licenseUrl"]}
                  class="font-medium text-accent-strong underline underline-offset-2"
                  rel="noopener noreferrer"
                  target="_blank"
                >{@rights["license"]}</a>
                <span :if={!is_binary(@rights["licenseUrl"])}>{@rights["license"] || "Not stated"}</span>
                <span :if={@rights["attribution"]} class="text-ink-2">
                  · {@rights["attribution"]}
                </span>
              </dd>
              <dt :if={@provenance["repository"]} class="text-ink-2">Source</dt>
              <dd :if={@provenance["repository"]} class="min-w-0 text-ink">
                <a
                  :if={source_url(@provenance)}
                  href={source_url(@provenance)}
                  class="font-mono break-all text-accent-strong underline underline-offset-2"
                  rel="noopener noreferrer"
                  target="_blank"
                >{@provenance["repository"]}/{@provenance["path"]}</a>
                <span :if={!source_url(@provenance)} class="font-mono break-all">
                  {@provenance["repository"]} {@provenance["path"]}
                </span>
                <span :if={@provenance["commit"]} class="block text-caption text-ink-2">
                  at commit
                  <span class="font-mono">{String.slice(@provenance["commit"], 0, 12)}</span>
                </span>
              </dd>
              <dt class="text-ink-2">Bundle</dt>
              <dd class="min-w-0 text-ink">
                <a
                  href={~p"/v1/item-bundles/#{@item.digest}"}
                  class="font-mono break-all text-accent-strong underline underline-offset-2"
                >sha256:{String.slice(@item.digest, 0, 16)}…</a>
                <span class="block text-caption text-ink-2">
                  Ragentic checks the bundle against this digest before it plans an install.
                </span>
              </dd>
            </dl>
            <details :if={is_binary(@rights["notice"])} class="group mt-4">
              <summary class="flex cursor-pointer list-none items-center gap-1 text-small font-semibold text-ink">
                <.icon
                  name="hero-chevron-right-micro"
                  class="size-4 text-ink-2 transition group-open:rotate-90"
                /> Licence notice
              </summary>
              <pre class="mt-2 max-h-64 overflow-auto rounded-control bg-page p-3 font-mono text-caption whitespace-pre-wrap text-ink-2">{@rights["notice"]}</pre>
            </details>
          </UI.panel>

          <UI.panel id="item-manifests" title="The manifests">
            <:actions>
              <UI.copy id="copy-yaml" value={@yaml} label="Copy the YAML" />
            </:actions>
            <p class="mb-3 text-small text-ink-2">
              Exactly what an install applies, before your answers and your choice of models are filled in.
            </p>
            <pre
              id="item-yaml"
              class="max-h-[28rem] overflow-auto rounded-control bg-page p-3 font-mono text-caption leading-relaxed text-ink"
              tabindex="0"
            ><code phx-no-curly-interpolation><%= @yaml %></code></pre>
          </UI.panel>
        </div>

        <aside class="min-w-0 space-y-4 lg:sticky lg:top-20 lg:self-start">
          <UI.panel id="item-install" title="Install it">
            <ol class="space-y-4 text-small text-ink">
              <li class="flex gap-3">
                <span class="grid size-6 shrink-0 place-items-center rounded-full bg-accent/10 text-caption font-semibold text-accent-strong">1</span>
                <span>
                  In Ragentic, open <span class="font-semibold">Build</span>, then <span class="font-semibold">Registry</span>, and choose <span class="font-semibold">{ItemText.fill(@item.title, @meta["params"])}</span>.
                </span>
              </li>
              <li class="flex gap-3">
                <span class="grid size-6 shrink-0 place-items-center rounded-full bg-accent/10 text-caption font-semibold text-accent-strong">2</span>
                <span>
                  {if @needs == [],
                    do: "Pick the workspace.",
                    else:
                      "Answer its setup form. It asks for what is listed under “What it needs from you”."}
                </span>
              </li>
              <li class="flex gap-3">
                <span class="grid size-6 shrink-0 place-items-center rounded-full bg-accent/10 text-caption font-semibold text-accent-strong">3</span>
                <span>Review the plan of what will be created, then install.</span>
              </li>
            </ol>
            <p class="mt-5 mb-2 text-caption font-medium text-ink-2">Or from a terminal</p>
            <UI.copy_line
              id="copy-install"
              value={"ragentic install #{@item.item_id}"}
              label="Copy the install command"
            />
          </UI.panel>

          <UI.panel :if={@tested} id="item-tested" title="How far it was tried">
            <UI.chip tone={@tested.tone} icon={@tested.icon}>{@tested.short}</UI.chip>
            <p class="mt-2 text-small text-ink-2">{@tested.long}</p>
          </UI.panel>

          <UI.panel id="item-labels" title="Find more like it">
            <ul class="flex flex-wrap gap-1.5">
              <li :for={category <- @item.categories}>
                <.link
                  navigate={~p"/?#{[category: category]}"}
                  class="rg-press inline-flex rounded-full bg-track px-2.5 py-1 text-caption font-medium text-ink-2 hover:bg-selected hover:text-ink"
                >
                  {ItemText.humanize(category)}
                </.link>
              </li>
              <li :if={@labels["audience"]}>
                <.link
                  navigate={~p"/?#{[label: ["audience=#{@labels["audience"]}"]]}"}
                  class="rg-press inline-flex rounded-full bg-track px-2.5 py-1 text-caption font-medium text-ink-2 hover:bg-selected hover:text-ink"
                >
                  For {String.downcase(ItemText.audience(@labels["audience"]))}
                </.link>
              </li>
              <li :if={@labels["origin"]}>
                <.link
                  navigate={~p"/?#{[label: ["origin=#{@labels["origin"]}"]]}"}
                  class="rg-press inline-flex rounded-full bg-track px-2.5 py-1 text-caption font-medium text-ink-2 hover:bg-selected hover:text-ink"
                >
                  From {ItemText.origin(@labels["origin"])}
                </.link>
              </li>
            </ul>
          </UI.panel>

          <UI.panel :if={length(@versions) > 1} id="item-versions" title="Versions" padded={false}>
            <ul class="divide-y divide-line">
              <li
                :for={v <- Enum.take(@versions, 8)}
                class="flex items-center justify-between gap-3 px-4 py-2 text-small sm:px-5"
              >
                <span class="font-mono text-ink">{v.version}</span>
                <span class="flex items-center gap-2 text-caption text-ink-2">
                  <UI.chip :if={v.listed} tone="accent">Current</UI.chip>
                  <span class="font-mono">{String.slice(v.digest, 0, 8)}</span>
                </span>
              </li>
            </ul>
          </UI.panel>
        </aside>
      </div>
    </Layouts.app>
    """
  end
end
