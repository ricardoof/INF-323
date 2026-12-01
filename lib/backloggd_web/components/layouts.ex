defmodule BackloggdWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use BackloggdWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Tema do daisyUI usado no site. Para trocar, mude o nome aqui e no
  `themes:` do assets/css/app.css.
  """
  def theme, do: "forest"

  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current_scope, :map, default: nil, doc: "the current scope"
  attr :search, :string, default: nil, doc: "texto já digitado na busca"
  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <div data-theme={theme()} class="flex min-h-screen flex-col bg-base-100 text-base-content">
      <header class="bg-base-200">
        <nav class="mx-auto flex max-w-6xl flex-wrap items-center gap-x-5 gap-y-3 px-6 py-3">
          <.link navigate={~p"/"} class="mr-auto text-2xl font-bold">Backloggd</.link>

          <div class="flex items-center gap-4 text-sm font-semibold">
            <%= if @current_scope && @current_scope.user do %>
              <.link href={~p"/users/settings"} class="hover:text-primary">
                {@current_scope.user.username}
              </.link>
              <.link href={~p"/users/log-out"} method="delete" class="hover:text-primary">Sair</.link>
            <% else %>
              <.link href={~p"/users/log-in"} class="hover:text-primary">Entrar</.link>
              <.link href={~p"/users/register"} class="hover:text-primary">Criar conta</.link>
            <% end %>
            <.link navigate={~p"/games"} class="hover:text-primary">Jogos</.link>
          </div>

          <form action={~p"/games"} method="get" role="search" class="w-full sm:w-64">
            <label class="input input-sm w-full">
              <.icon name="hero-magnifying-glass" class="size-4 opacity-60" />
              <input type="search" name="q" value={@search} placeholder="Buscar jogos" aria-label="Buscar jogos" />
            </label>
          </form>
        </nav>
      </header>

      <main class="flex-1">
        <div class="mx-auto max-w-6xl px-6 py-8">
          {render_slot(@inner_block)}
        </div>
      </main>

      <footer class="bg-base-200">
        <div class="mx-auto flex max-w-6xl flex-wrap gap-x-5 gap-y-2 px-6 py-5 text-sm text-base-content/60">
          <.link navigate={~p"/games"} class="font-semibold hover:text-primary">Jogos</.link>
          <span>Backloggd, projeto de estudo em Phoenix.</span>
        </div>
      </footer>
    </div>

    <.flash_group flash={@flash} />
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
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 [[data-theme-source=system]_&]:!left-0 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end
end
