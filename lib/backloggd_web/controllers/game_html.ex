defmodule BackloggdWeb.GameHTML do
  use BackloggdWeb, :html
  import BackloggdWeb.PageHTML, only: [stars: 1, status_label: 1, status_dot: 1, format_date: 1, format_count: 1]

  embed_templates "game_html/*"

  defdelegate cover_src(game), to: BackloggdWeb.PageHTML


  def format_avg(nil), do: "—"
  def format_avg(avg), do: avg |> :erlang.float_to_binary(decimals: 1) |> String.replace(".", ",")

  def format_release(date), do: Calendar.strftime(date, "%d/%m/%Y")

  def bar_height(count, distribution) do
    top = Enum.max(distribution)
    if top == 0, do: 4, else: max(round(count / top * 100), 4)
  end

  def status_rows(stats) do
    [
      {"Jogaram", stats.played, "hero-check-circle"},
      {"Jogando", stats.playing, "hero-play-circle"},
      {"No backlog", stats.backlog, "hero-rectangle-stack"},
      {"Na wishlist", stats.wishlist, "hero-gift"},
      {"Abandonaram", stats.abandoned, "hero-x-circle"}
    ]
  end

  def sort_options do
    [{"popular", "Popularidade"}, {"title", "Título"}, {"recent", "Lançamento"}]
  end

  @doc """
  Renders a game form.

  The form is defined in the template at
  game_html/game_form.html.heex
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true
  attr :return_to, :string, default: nil

  def game_form(assigns)
end
