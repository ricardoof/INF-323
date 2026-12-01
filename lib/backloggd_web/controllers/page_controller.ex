defmodule BackloggdWeb.PageController do
  use BackloggdWeb, :controller

  alias Backloggd.{Catalog, Library}

  def home(conn, _params) do
    render(conn, :home,
      page_title: "Início",
      # A home tem navegação própria no topo; esconde o menu do root layout.
      hide_root_menu: true,
      stats: Library.home_stats(),
      trending: Catalog.list_trending_games(6),
      cover_games: Catalog.list_games(),
      reviews: Library.list_recent_reviews(4)
    )
  end
end
