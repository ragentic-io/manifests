defmodule ManifestsWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use ManifestsWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current, :string, default: nil, doc: "the section the page belongs to: browse or apps"
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <a
      href="#main"
      class="sr-only focus:not-sr-only focus:absolute focus:z-50 focus:m-2 focus:rounded-control focus:bg-paper focus:px-3 focus:py-2"
    >
      Skip to content
    </a>
    <header class="sticky top-0 z-30 border-b border-line bg-page/90 backdrop-blur">
      <div class="mx-auto flex h-14 max-w-6xl items-center gap-2 px-4 sm:gap-4 sm:px-6">
        <.link
          navigate={~p"/"}
          class="flex shrink-0 items-center gap-2 rounded-control py-1 pr-2"
          aria-label="Ragentic manifests, home"
        >
          <img src={~p"/assets/ragentic/blobly.svg"} alt="" width="28" height="28" class="size-7" />
          <span class="hidden text-body font-semibold tracking-tight text-ink sm:inline">
            Manifests
          </span>
        </.link>
        <nav class="flex min-w-0 flex-1 items-center gap-1 overflow-x-auto" aria-label="Sections">
          <.nav_link to={~p"/"} current={@current == "browse"}>Ready to install</.nav_link>
          <.nav_link to={~p"/apps"} current={@current == "apps"}>
            <span class="sm:hidden">APIs</span><span class="hidden sm:inline">API definitions</span>
          </.nav_link>
        </nav>
        <.theme_toggle />
      </div>
    </header>

    <main id="main" class="mx-auto max-w-6xl px-4 py-6 sm:px-6 sm:py-8">
      {render_slot(@inner_block)}
    </main>

    <footer class="mx-auto max-w-6xl px-4 pt-4 pb-10 text-caption text-ink-2 sm:px-6">
      <div class="flex flex-col gap-3 border-t border-line pt-6 sm:flex-row sm:items-center sm:justify-between">
        <p>
          The catalog is plain JSON in Git. Ragentic checks every entry against its SHA-256 before it installs anything.
        </p>
        <nav class="flex flex-wrap gap-x-4 gap-y-1" aria-label="Machine-readable catalog">
          <a
            href="/api/v1/items"
            class="font-medium text-ink-2 underline-offset-2 hover:text-ink hover:underline"
          >
            Items API
          </a>
          <a
            href="/api/v1/manifests"
            class="font-medium text-ink-2 underline-offset-2 hover:text-ink hover:underline"
          >
            Apps API
          </a>
          <a
            href="/v1/items-index.json"
            class="font-medium text-ink-2 underline-offset-2 hover:text-ink hover:underline"
          >
            Index files
          </a>
          <a
            href="https://github.com/ragentic-io/manifests"
            class="font-medium text-ink-2 underline-offset-2 hover:text-ink hover:underline"
          >
            Source
          </a>
        </nav>
      </div>
    </footer>

    <.flash_group flash={@flash} />
    """
  end

  attr :to, :string, required: true
  attr :current, :boolean, default: false
  slot :inner_block, required: true

  # A ghost button: no surface until hovered; the current section keeps one.
  defp nav_link(assigns) do
    ~H"""
    <.link
      navigate={@to}
      aria-current={@current && "page"}
      class={[
        "rg-press rg-touch inline-flex items-center rounded-control px-3 py-1.5 text-small whitespace-nowrap transition-colors",
        @current && "bg-selected font-semibold text-ink",
        !@current && "font-medium text-ink-2 hover:bg-hover hover:text-ink"
      ]}
    >
      {render_slot(@inner_block)}
    </.link>
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div
      role="group"
      aria-label="Color scheme"
      class="inline-flex shrink-0 gap-0.5 rounded-control bg-track p-[3px]"
    >
      <button
        :for={
          {theme, icon, label} <- [
            {"system", "hero-computer-desktop-micro", "Match the device"},
            {"light", "hero-sun-micro", "Light"},
            {"dark", "hero-moon-micro", "Dark"}
          ]
        }
        type="button"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme={theme}
        aria-label={label}
        title={label}
        class={[
          "rg-press grid size-7 cursor-pointer place-items-center rounded-[0.4375rem] text-ink-2 transition-colors hover:text-ink",
          theme == "system" &&
            "[[data-theme-source=system]_&]:bg-paper [[data-theme-source=system]_&]:text-ink [[data-theme-source=system]_&]:shadow-resting",
          theme == "light" &&
            "[[data-theme-source=user][data-theme=light]_&]:bg-paper [[data-theme-source=user][data-theme=light]_&]:text-ink [[data-theme-source=user][data-theme=light]_&]:shadow-resting",
          theme == "dark" &&
            "[[data-theme-source=user][data-theme=dark]_&]:bg-paper [[data-theme-source=user][data-theme=dark]_&]:text-ink [[data-theme-source=user][data-theme=dark]_&]:shadow-resting"
        ]}
      >
        <.icon name={icon} class="size-4" />
      </button>
    </div>
    """
  end
end
