defmodule BackloggdWeb.GameHTML do
  use BackloggdWeb, :html

  embed_templates "game_html/*"

  defdelegate cover_src(game), to: BackloggdWeb.PageHTML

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
