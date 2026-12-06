defmodule ManifestsWeb.ManifestLive do
  @moduledoc """
  One application at one version. The URL always names the version
  (`?version=latest`, `?version=<version>` or `?version=sha256:<digest>`); a link
  without one is rewritten to `latest`. `tab`, `op` and `ops` (operation filter)
  are in the URL too, so any view of any version can be deep-linked.

  Download counts on the overview are live: every bundle served for this
  application is broadcast (`Manifests.Analytics.topic/1`) and folded in here.
  """
  use ManifestsWeb, :live_view
  alias Manifests.Analytics
  alias Manifests.Registry.Lookup
  alias ManifestsWeb.UI
  import ManifestsWeb.CatalogComponents

  @tabs [
    {"overview", "Overview"},
    {"operations", "Operations"},
    {"versions", "Versions"},
    {"manifest", "Manifest"}
  ]

  @impl true
  def mount(_params, _session, socket),
    do: {:ok, assign(socket, digest: nil, downloads_for: nil)}

  @impl true
  def handle_params(%{"id" => id} = params, _uri, socket) do
    case Lookup.resolve(id, params["version"]) do
      {:ok, manifest, version} ->
        {:noreply,
         socket |> load(manifest, version) |> track_downloads(manifest.id) |> assign_view(params)}

      {:error, :version_required} ->
        {:noreply,
         push_patch(socket, to: link_to(id, Map.put(params, "version", "latest")), replace: true)}

      {:error, :version_not_found} ->
        {:noreply,
         socket
         |> put_flash(:error, "#{id} has no version “#{params["version"]}”. Showing the latest.")
         |> push_patch(
           to: link_to(id, Map.merge(params, %{"version" => "latest", "tab" => "versions"})),
           replace: true
         )}

      {:error, :retired} ->
        raise ManifestsWeb.ApplicationRetiredError

      {:error, :not_found} ->
        {:noreply,
         socket
         |> put_flash(:error, "No application called “#{id}”.")
         |> push_navigate(to: ~p"/apps?#{[q: id]}")}
    end
  end

  # The bundle is decoded once per version, not per tab or filter change.
  defp load(socket, manifest, version) do
    if socket.assigns.digest == version.digest do
      assign(socket, manifest: manifest)
    else
      payload = Lookup.payload(version)
      nodes = get_in(payload, ["graph", "nodes"]) || []

      assign(socket,
        digest: version.digest,
        manifest: manifest,
        version: version,
        versions: Lookup.versions(manifest.id),
        operations: Enum.filter(nodes, &(&1["kind"] == "operation")),
        schemas: Enum.count(nodes, &(&1["kind"] == "schema")),
        setup: payload["setup"] || %{},
        provenance: payload["provenance"] || %{},
        rights: payload["rights"] || %{},
        review: payload["review_required"] || %{},
        manifest_json: manifest_json(payload["manifest"]),
        page_title: "#{manifest.title} #{version.version}"
      )
    end
  end

  defp track_downloads(%{assigns: %{downloads_for: id}} = socket, id), do: socket

  defp track_downloads(socket, id) do
    if connected?(socket) do
      if old = socket.assigns.downloads_for,
        do: Phoenix.PubSub.unsubscribe(Manifests.PubSub, Analytics.topic(old))

      Phoenix.PubSub.subscribe(Manifests.PubSub, Analytics.topic(id))
    end

    assign(socket, downloads_for: id, downloads: Analytics.summary(id))
  end

  @impl true
  def handle_info({:download, digest, day}, socket) do
    downloads =
      if day == socket.assigns.downloads.today,
        do: Analytics.bump(socket.assigns.downloads, digest, day),
        else: Analytics.summary(socket.assigns.downloads_for)

    {:noreply, assign(socket, downloads: downloads)}
  end

  defp assign_view(socket, params) do
    tab = if params["tab"] in Enum.map(@tabs, &elem(&1, 0)), do: params["tab"], else: "overview"
    ops_q = params["ops"] |> to_string() |> String.trim()
    op = params["op"] && Enum.find(socket.assigns.operations, &(&1["id"] == params["op"]))
    tab = if op, do: "operations", else: tab

    assign(socket,
      params: Map.take(params, ~w(version tab op ops)),
      tab: tab,
      ops_q: ops_q,
      op: op,
      shown_ops: filter_ops(socket.assigns.operations, ops_q),
      requested: params["version"]
    )
  end

  defp filter_ops(ops, ""), do: ops

  defp filter_ops(ops, q) do
    terms = q |> String.downcase() |> String.split()

    Enum.filter(ops, fn op ->
      hay =
        String.downcase(
          "#{op["method"]} #{op["path"]} #{op["name"]} #{op["summary"]} #{Enum.join(op["tags"] || [], " ")}"
        )

      Enum.all?(terms, &String.contains?(hay, &1))
    end)
  end

  # The embedded API definition can run to megabytes; it's in the bundle download.
  defp manifest_json(nil), do: "{}"

  defp manifest_json(manifest) do
    manifest
    |> update_in(["spec", Access.key("base", %{}), Access.key("specification", %{})], fn
      %{"document" => _} = spec ->
        Map.put(spec, "document", "… embedded definition, see the Git bundle …")

      other ->
        other
    end)
    |> Jason.encode!(pretty: true)
  end

  @impl true
  def handle_event("version", %{"version" => v}, socket),
    do: {:noreply, push_patch(socket, to: here(socket, %{"version" => v, "op" => nil}))}

  def handle_event("filter_ops", %{"ops" => q}, socket),
    do:
      {:noreply,
       push_patch(socket, to: here(socket, %{"ops" => q, "tab" => "operations"}), replace: true)}

  defp here(%Phoenix.LiveView.Socket{assigns: assigns}, changes), do: here(assigns, changes)

  defp here(assigns, changes),
    do: link_to(assigns.manifest.id, Map.merge(assigns.params, changes))

  @doc "A manifest page URL; `version` first, empty params dropped."
  def link_to(id, params) do
    query =
      for k <- ~w(version tab op ops),
          v = params[k],
          v not in [nil, ""],
          not (k == "tab" and v == "overview"),
          do: {k, v}

    ~p"/apps/#{id}?#{query}"
  end

  defp permalink(assigns),
    do:
      link_to(assigns.manifest.id, %{
        assigns.params
        | "version" => "sha256:" <> assigns.version.digest
      })

  defp absolute(path), do: ManifestsWeb.Endpoint.url() <> path

  defp latest?(assigns), do: assigns.version.digest == assigns.manifest.latest_digest

  defp date(dt), do: Calendar.strftime(dt, "%Y-%m-%d")

  defp label_chip("category:" <> id), do: ManifestsWeb.Categories.title(id)
  defp label_chip(label), do: label

  # The earliest import of the latest version string.
  defp latest_release(assigns) do
    assigns.versions
    |> Enum.filter(&(&1.version == assigns.manifest.latest_version))
    |> Enum.min_by(& &1.inserted_at, DateTime, fn -> nil end)
  end

  defp ago(dt) do
    case Date.diff(Date.utc_today(), DateTime.to_date(dt)) do
      0 -> "today"
      1 -> "yesterday"
      n -> "#{number(n)} days ago"
    end
  end

  defp day_label(d), do: Calendar.strftime(d, "%b %-d")
  defp week_label(d), do: "Week of " <> Calendar.strftime(d, "%b %-d, %Y")
  defp year_label(d), do: Integer.to_string(d.year)

  @impl true
  def render(assigns) do
    assigns = assign(assigns, tabs: @tabs)

    ~H"""
    <Layouts.app flash={@flash} current="apps">
      <nav class="mb-4 flex items-center gap-1 text-small text-ink-2" aria-label="Breadcrumb">
        <.link navigate={~p"/apps"} class="rounded-control hover:text-ink hover:underline">
          API definitions
        </.link>
        <.icon name="hero-chevron-right-micro" class="size-4 text-ink-3" />
        <span class="font-mono text-ink">{@manifest.id}</span>
      </nav>

      <header class="flex flex-col gap-5 md:flex-row md:items-start md:justify-between">
        <div class="flex min-w-0 items-start gap-4">
          <.app_logo manifest={@manifest} class="size-12" />
          <div class="min-w-0 space-y-2">
            <h1 class="text-heading font-semibold text-ink sm:text-display">{@manifest.title}</h1>
            <div class="flex flex-wrap items-center gap-2 text-small text-ink-2">
              <UI.chip :if={@version.catalog == "published"} tone="ok" icon="hero-check-circle-micro">
                Connects in Ragentic
              </UI.chip>
              <UI.chip :if={@version.catalog == "draft"} tone="warn" icon="hero-eye-micro">
                Draft: preview only
              </UI.chip>
              <span>{operations_count(length(@operations))}</span>
            </div>
            <ul class="flex flex-wrap gap-1.5" aria-label="Labels">
              <li :for={label <- @manifest.labels} class="min-w-0 max-w-full">
                <.link
                  navigate={~p"/apps?#{[labels: label]}"}
                  class="rg-press inline-flex max-w-full rounded-full bg-track px-2.5 py-0.5 text-caption font-medium text-ink-2 [overflow-wrap:anywhere] hover:bg-selected hover:text-ink"
                  title={"Every application labelled #{label}"}
                >
                  {label_chip(label)}
                </.link>
              </li>
            </ul>
          </div>
        </div>

        <div class="w-full shrink-0 space-y-2 md:w-80">
          <form id="version-picker" phx-change="version">
            <label for="version" class="text-small font-semibold text-ink">Version</label>
            <select
              id="version"
              name="version"
              class="mt-1 h-10 w-full rounded-control border border-line bg-paper py-0 pr-8 pl-3 font-mono text-[16px] text-ink hover:border-ink-3 focus:outline-2 focus:outline-offset-0 focus:outline-accent sm:text-small"
            >
              <option :if={@manifest.listed} value="latest" selected={@requested == "latest"}>
                latest ({@manifest.latest_version})
              </option>
              <option
                :for={v <- @versions}
                value={"sha256:" <> v.digest}
                selected={@requested != "latest" and v.digest == @version.digest}
              >
                {v.version} · {date(v.inserted_at)} · {String.slice(v.digest, 0, 8)}
              </option>
            </select>
          </form>
          <div
            class="flex min-w-0 items-center gap-1 rounded-control border border-line bg-page py-1 pr-1 pl-3"
            title="Permalink to exactly this Git bundle"
          >
            <span class="min-w-0 flex-1 truncate font-mono text-caption text-ink-2">
              {URI.decode(permalink(assigns))}
            </span>
            <.copy_button
              id="copy-permalink"
              value={absolute(permalink(assigns))}
              label="Copy permalink"
            />
          </div>
        </div>
      </header>

      <p
        :if={not @manifest.listed}
        id="application-retired"
        role="status"
        class="mt-4 flex items-center gap-2 rounded-panel border border-warn/30 bg-warn/5 px-4 py-3 text-small text-ink"
      >
        <.icon name="hero-archive-box" class="size-5 shrink-0 text-warn" />
        This application has been retired. You are viewing an archived version.
      </p>
      <div
        :if={@manifest.listed and not latest?(assigns)}
        role="status"
        class="mt-4 flex flex-wrap items-center gap-3 rounded-panel border border-warn/30 bg-warn/5 px-4 py-3 text-small text-ink"
      >
        <.icon name="hero-clock" class="size-5 shrink-0 text-warn" />
        <span class="min-w-0 flex-1">
          You're viewing <span class="font-mono">{@version.version}</span>, imported {date(
            @version.inserted_at
          )}.
          The latest is <span class="font-mono">{@manifest.latest_version}</span>.
        </span>
        <UI.button intent="secondary" size="sm" patch={here(assigns, %{"version" => "latest"})}>
          View latest
        </UI.button>
      </div>

      <div class="mt-6 max-w-full overflow-x-auto">
        <div role="tablist" class="inline-flex gap-0.5 rounded-control bg-track p-[3px]">
          <.link
            :for={{key, name} <- @tabs}
            patch={here(assigns, %{"tab" => key, "op" => nil})}
            role="tab"
            class={[
              "rg-press rg-touch inline-flex items-center gap-1.5 rounded-[0.4375rem] px-3 py-1.5 text-small whitespace-nowrap transition-colors",
              @tab == key && "bg-paper font-semibold text-ink shadow-resting",
              @tab != key && "font-medium text-ink-2 hover:text-ink"
            ]}
            aria-selected={to_string(@tab == key)}
          >
            {name}
            <span :if={key == "operations"} class="text-caption tabular-nums text-ink-3">{length(
              @operations
            )}</span>
            <span :if={key == "versions"} class="text-caption tabular-nums text-ink-3">{length(
              @versions
            )}</span>
          </.link>
        </div>
      </div>

      <section class="pt-6">
        <.overview :if={@tab == "overview"} {assigns} />
        <.operations :if={@tab == "operations"} {assigns} />
        <.versions :if={@tab == "versions"} {assigns} />
        <div :if={@tab == "manifest"} class="space-y-3">
          <div class="flex flex-wrap items-center gap-2">
            <UI.button
              intent="secondary"
              size="sm"
              href={
                ~p"/api/v1/manifests/#{@manifest.id}/bundle?#{[version: "sha256:" <> @version.digest]}"
              }
            >
              <.icon name="hero-arrow-down-tray" class="size-4" /> Git bundle
            </UI.button>
            <UI.button
              size="sm"
              href={~p"/api/v1/manifests/#{@manifest.id}?#{[version: "sha256:" <> @version.digest]}"}
            >
              <.icon name="hero-code-bracket" class="size-4" /> API
            </UI.button>
          </div>
          <pre
            class="max-h-[70vh] overflow-auto rounded-panel border border-line bg-paper p-4 font-mono text-caption leading-relaxed text-ink"
            tabindex="0"
          ><code>{@manifest_json}</code></pre>
        </div>
      </section>
    </Layouts.app>
    """
  end

  defp overview(assigns) do
    assigns = assign(assigns, release: latest_release(assigns))

    ~H"""
    <div class="grid gap-6 lg:grid-cols-[minmax(0,1fr)_21rem] lg:gap-8">
      <div class="min-w-0 space-y-6">
        <UI.panel id="app-facts" title="What it connects to">
          <dl class="grid grid-cols-1 gap-x-6 gap-y-3 text-small sm:grid-cols-[9rem_minmax(0,1fr)]">
            <dt class="text-ink-2">Endpoint</dt>
            <dd class="font-mono break-all text-ink">{@version.endpoint || "Set at connection"}</dd>
            <dt class="text-ink-2">Protocol</dt>
            <dd><.protocol_badge protocol={@version.protocol} /></dd>
            <dt class="text-ink-2">Credential</dt>
            <dd class="font-mono text-ink">{@version.credential || "none"}</dd>
            <dt :if={@setup["probe"]} class="text-ink-2">Connection test</dt>
            <dd :if={@setup["probe"]} class="font-mono break-all text-ink">
              {@setup["probe"]["method"]} {@setup["probe"]["endpoint"]}
            </dd>
            <dt class="text-ink-2">Status</dt>
            <dd class="flex flex-wrap items-center gap-2">
              <UI.chip :if={@version.catalog == "published"} tone="ok" icon="hero-check-circle-micro">
                published
              </UI.chip>
              <UI.chip :if={@version.catalog == "draft"} tone="warn" icon="hero-eye-micro">
                draft
              </UI.chip>
              <span class="font-mono text-caption text-ink-2">{@version.readiness}</span>
            </dd>
            <dt class="text-ink-2">Graph</dt>
            <dd class="text-ink">{operations_count(length(@operations))} · {@schemas} schemas</dd>
          </dl>
        </UI.panel>

        <UI.panel id="app-publisher" title="Where the definition comes from">
          <dl class="grid grid-cols-1 gap-x-6 gap-y-3 text-small sm:grid-cols-[9rem_minmax(0,1fr)]">
            <dt :if={@provenance["url"]} class="text-ink-2">Source</dt>
            <dd :if={@provenance["url"]} class="min-w-0">
              <a
                href={@provenance["url"]}
                class="font-mono break-all text-accent-strong underline underline-offset-2"
                rel="noopener noreferrer"
                target="_blank"
              >{@provenance["url"]}</a>
            </dd>
            <dt :if={@provenance["license"]} class="text-ink-2">Licence</dt>
            <dd :if={@provenance["license"]} class="text-ink">{license(@provenance["license"])}</dd>
            <dt :if={@rights["brand"]["attribution"]} class="text-ink-2">Brand</dt>
            <dd :if={@rights["brand"]["attribution"]} class="text-ink">
              {@rights["brand"]["attribution"]}
            </dd>
            <dt class="text-ink-2">Imported</dt>
            <dd class="text-ink">{date(@version.inserted_at)}</dd>
            <dt class="text-ink-2">Bundle</dt>
            <dd
              class="font-mono break-all text-caption text-ink-2"
              title="SHA-256 of the exact bundle file bytes"
            >
              sha256:{@version.digest}
            </dd>
            <dt :if={@version.commit} class="text-ink-2">Commit</dt>
            <dd :if={@version.commit} class="font-mono text-caption text-ink-2">
              commit {String.slice(@version.commit, 0, 12)}
            </dd>
          </dl>
        </UI.panel>

        <UI.panel :if={@review != %{}} id="app-review" title="Review before publishing">
          <ul class="space-y-2 text-small text-ink">
            <li :for={{check, value} <- Enum.sort(@review)}>
              <span class="flex items-center gap-2">
                <.icon
                  name={if pending?(value), do: "hero-exclamation-circle", else: "hero-check-circle"}
                  class={[
                    "size-5 shrink-0",
                    if(pending?(value), do: "text-warn", else: "text-ok")
                  ]}
                />
                {String.replace(check, "_", " ")}
                <span class="text-caption text-ink-2">
                  {if pending?(value), do: "needs review", else: "reviewed"}
                </span>
              </span>
              <ul
                :if={is_list(value) and value != []}
                class="mt-1 ml-7 list-disc space-y-1 text-caption text-ink-2"
              >
                <li :for={note <- value}>{note}</li>
              </ul>
              <p :if={is_map(value)} class="mt-1 ml-7 font-mono text-caption text-ink-2">
                {Enum.map_join(value, ", ", fn {k, v} -> "#{String.replace(k, "_", " ")}: #{v}" end)}
              </p>
            </li>
          </ul>
        </UI.panel>
      </div>

      <aside class="min-w-0 space-y-4">
        <UI.panel id="app-connect" title="Connect it">
          <p :if={@version.catalog == "published"} class="text-small text-ink">
            In Ragentic, open <span class="font-semibold">Settings</span>, then <span class="font-semibold">Connections</span>, and choose <span class="font-semibold">{@manifest.title}</span>. Ragentic asks for the credential, tests it and saves the connection.
          </p>
          <p :if={@version.catalog != "published"} class="text-small text-ink">
            This is a draft. Ragentic shows its definition, and does not offer connection setup until its setup has been reviewed with the provider.
          </p>
        </UI.panel>

        <section id="downloads" aria-labelledby="downloads-heading" class="space-y-3">
          <UI.panel title="Downloads">
            <h2 id="downloads-heading" class="sr-only">Downloads</h2>
            <dl class="grid grid-cols-2 gap-4">
              <div>
                <dt class="flex items-center gap-1.5 text-caption text-ink-2">
                  All versions <span class="size-1.5 rounded-full bg-ok" title="Updates live"></span>
                </dt>
                <dd
                  id="downloads-total"
                  class="text-heading font-semibold text-ink tabular-nums"
                  aria-live="polite"
                >
                  {number(@downloads.total)}
                </dd>
                <dd class="text-caption text-ink-2">{number(@downloads.on_day)} today (UTC)</dd>
              </div>
              <div>
                <dt class="text-caption text-ink-2">This version</dt>
                <dd id="downloads-version" class="text-heading font-semibold text-ink tabular-nums">
                  {number(Map.get(@downloads.by_digest, @version.digest, 0))}
                </dd>
                <dd class="font-mono text-caption text-ink-2">
                  {@version.version}
                </dd>
              </div>
            </dl>
            <p
              :if={@manifest.listed and @release}
              id="latest-release"
              class="mt-4 text-caption text-ink-2"
            >
              Latest version
              <.link
                patch={link_to(@manifest.id, %{"version" => "latest"})}
                class="font-mono text-accent-strong underline underline-offset-2"
              >{@manifest.latest_version}</.link>
              first imported {date(@release.inserted_at)}, {ago(@release.inserted_at)}.
            </p>
          </UI.panel>
          <.bar_chart
            id="downloads-daily"
            title="Daily · last 30 days"
            series={@downloads.days}
            label={&day_label/1}
            slots={30}
          />
          <.bar_chart
            id="downloads-weekly"
            title="Weekly · last 26 weeks"
            series={@downloads.weeks}
            label={&week_label/1}
            slots={26}
          />
          <.bar_chart
            id="downloads-yearly"
            title="Yearly"
            series={@downloads.years}
            label={&year_label/1}
          />
        </section>
      </aside>
    </div>
    """
  end

  # The same version string may have different reviewed content in history.
  defp duplicate?(versions, v), do: Enum.count(versions, &(&1.version == v.version)) > 1

  defp pending?(value),
    do: value == true or (is_list(value) and value != []) or (is_map(value) and value != %{})

  defp license(%{"name" => name}), do: name
  defp license(%{"spdx" => spdx}), do: spdx
  defp license(l) when is_binary(l), do: l
  defp license(l), do: inspect(l)

  defp operations(assigns) do
    ~H"""
    <div class="grid gap-6 lg:grid-cols-[minmax(0,1fr)_minmax(0,1fr)]">
      <div class="min-w-0">
        <UI.search
          id="filter-ops"
          name="ops"
          value={@ops_q}
          label="Filter operations"
          placeholder="Filter by method, path, name or tag"
          phx-change="filter_ops"
          phx-submit="filter_ops"
        />
        <p class="mt-3 mb-2 text-caption text-ink-2">
          {length(@shown_ops)} of {operations_count(length(@operations))}
        </p>
        <UI.empty_state :if={@shown_ops == []} id="ops-empty" title="No operation matches">
          Try a method such as get, or part of a path.
        </UI.empty_state>
        <ul
          :if={@shown_ops != []}
          class="rg-results divide-y divide-line overflow-hidden rounded-panel border border-line bg-paper"
        >
          <li :for={op <- Enum.take(@shown_ops, 400)}>
            <.link
              patch={here(assigns, %{"op" => op["id"], "tab" => "operations"})}
              aria-current={@op && @op["id"] == op["id"] && "true"}
              class={[
                "flex items-center gap-3 px-3 py-2 text-small transition-colors hover:bg-hover",
                @op && @op["id"] == op["id"] && "bg-selected"
              ]}
            >
              <.method_badge method={op["method"]} />
              <span class="min-w-0 flex-1">
                <span class="block truncate font-mono text-caption text-ink">
                  {op["path"] || op["name"]}
                </span>
                <span :if={op["summary"]} class="block truncate text-caption text-ink-2">{op[
                  "summary"
                ]}</span>
              </span>
              <UI.chip :if={op["deprecated"]} tone="warn">deprecated</UI.chip>
            </.link>
          </li>
        </ul>
        <p :if={length(@shown_ops) > 400} class="mt-2 text-caption text-ink-2">
          Showing the first 400. Narrow the filter to see the rest.
        </p>
      </div>

      <div class="min-w-0">
        <UI.empty_state :if={!@op} title="Pick an operation" icon="hero-cursor-arrow-rays">
          Its parameters and responses show here. The link is shareable.
        </UI.empty_state>
        <article
          :if={@op}
          class="sticky top-20 space-y-4 rounded-panel border border-line bg-paper p-4 sm:p-5"
        >
          <header class="space-y-2">
            <div class="flex items-center gap-2">
              <.method_badge method={@op["method"]} />
              <h2 class="min-w-0 flex-1 truncate font-mono text-small font-semibold text-ink">
                {@op["path"] || @op["name"]}
              </h2>
              <.copy_button
                id="copy-op"
                value={
                  absolute(
                    here(assigns, %{
                      "op" => @op["id"],
                      "tab" => "operations",
                      "version" => "sha256:" <> @version.digest
                    })
                  )
                }
                label="Copy link to this operation"
              />
            </div>
            <p class="font-mono text-caption text-ink-2">{@op["name"]}</p>
            <p :if={@op["summary"]} class="text-small text-ink">{@op["summary"]}</p>
            <div class="flex flex-wrap gap-1.5">
              <UI.chip :if={@op["safe"]} tone="ok" icon="hero-eye-micro">read only</UI.chip>
              <UI.chip :if={@op["safe"] == false} tone="warn" icon="hero-pencil-micro">
                writes
              </UI.chip>
              <UI.chip :for={tag <- @op["tags"] || []}>{tag}</UI.chip>
            </div>
          </header>

          <div :if={(@op["parameters"] || []) != []}>
            <h3 class="mb-2 text-small font-semibold text-ink">Parameters</h3>
            <div class="overflow-x-auto">
              <table class="w-full text-left text-caption">
                <tbody class="divide-y divide-line">
                  <tr :for={p <- @op["parameters"]}>
                    <td class="py-1.5 pr-3 font-mono text-ink">
                      {p["name"]}
                      <span :if={p["required"]} class="text-ink-2">(required)</span>
                    </td>
                    <td class="py-1.5 pr-3 text-ink-2">{p["in"]}</td>
                    <td class="py-1.5 pr-3 font-mono text-ink-2">{p["type"]}</td>
                    <td class="py-1.5 text-ink-2">{p["description"]}</td>
                  </tr>
                </tbody>
              </table>
            </div>
          </div>

          <div :if={@op["request"]}>
            <h3 class="mb-2 text-small font-semibold text-ink">Request body</h3>
            <p class="font-mono text-caption text-ink">
              {@op["request"]["type"]}
              <span class="text-ink-2">{Enum.join(
                @op["request"]["content_types"] || [],
                ", "
              )}</span>
            </p>
          </div>

          <div :if={(@op["responses"] || []) != []}>
            <h3 class="mb-2 text-small font-semibold text-ink">Responses</h3>
            <ul class="space-y-1 font-mono text-caption text-ink">
              <li :for={r <- @op["responses"]}>
                <span class={[
                  "mr-2 font-semibold",
                  String.starts_with?(to_string(r["status"]), "2") && "text-ok"
                ]}>{r["status"]}</span>
                {r["type"]}
              </li>
            </ul>
          </div>
        </article>
      </div>
    </div>
    """
  end

  defp versions(assigns) do
    ~H"""
    <div class="overflow-x-auto rounded-panel border border-line bg-paper">
      <table class="w-full min-w-[36rem] text-left text-small">
        <thead class="border-b border-line text-caption text-ink-2">
          <tr>
            <th class="px-4 py-2 font-medium">Version</th>
            <th class="px-4 py-2 font-medium">Imported</th>
            <th class="px-4 py-2 font-medium">Catalog</th>
            <th class="px-4 py-2 font-medium">Commit</th>
            <th class="px-4 py-2 font-medium">Digest</th>
            <th class="sr-only">Links</th>
          </tr>
        </thead>
        <tbody class="divide-y divide-line">
          <tr :for={v <- @versions} class={[v.digest == @version.digest && "bg-selected"]}>
            <td class="px-4 py-2 font-mono text-ink">
              <.link
                patch={here(assigns, %{"version" => "sha256:" <> v.digest})}
                class="text-accent-strong underline-offset-2 hover:underline"
              >{v.version}</.link>
              <span :if={duplicate?(@versions, v)} class="ml-1 text-caption text-ink-2">revised</span>
              <UI.chip
                :if={@manifest.listed and v.digest == @manifest.latest_digest}
                tone="accent"
                class="ml-1"
              >
                latest
              </UI.chip>
            </td>
            <td class="px-4 py-2 text-ink-2 tabular-nums">{date(v.inserted_at)}</td>
            <td class="px-4 py-2 text-ink-2">{v.catalog}</td>
            <td class="px-4 py-2 font-mono text-caption text-ink-2">
              {String.slice(v.commit || "", 0, 12)}
            </td>
            <td class="px-4 py-2 font-mono text-caption text-ink-2" title={v.digest}>
              {String.slice(v.digest, 0, 12)}
            </td>
            <td class="px-2 py-1 text-right">
              <.copy_button
                id={"copy-#{v.digest}"}
                value={absolute(link_to(@manifest.id, %{"version" => "sha256:" <> v.digest}))}
                label={"Copy link to #{v.version}"}
              />
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    """
  end
end
