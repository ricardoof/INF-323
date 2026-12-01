defmodule BackloggdWeb.GameController do
  use BackloggdWeb, :controller

  alias Backloggd.Catalog
  alias Backloggd.Catalog.Game

  def index(conn, params) do
    q = String.trim(params["q"] || "")
    sort = if params["sort"] in ~w(popular title recent), do: params["sort"], else: "popular"

    games = Catalog.list_games(search: q, sort: sort)
    render(conn, :index, games: games, q: q, sort: sort)
  end

  def new(conn, _params) do
    changeset = Catalog.change_game(%Game{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"game" => game_params}) do
    case Catalog.create_game(game_params) do
      {:ok, game} ->
        conn
        |> put_flash(:info, "Game created successfully.")
        |> redirect(to: ~p"/games/#{game}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    game = Catalog.get_game_by_slug!(id)
    render(conn, :show, game: game)
  end

  def edit(conn, %{"id" => id}) do
    game = Catalog.get_game_by_slug!(id)
    changeset = Catalog.change_game(game)
    render(conn, :edit, game: game, changeset: changeset)
  end

  def update(conn, %{"id" => id, "game" => game_params}) do
    game = Catalog.get_game_by_slug!(id)

    case Catalog.update_game(game, game_params) do
      {:ok, game} ->
        conn
        |> put_flash(:info, "Game updated successfully.")
        |> redirect(to: ~p"/games/#{game}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, game: game, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    game = Catalog.get_game_by_slug!(id)
    {:ok, _game} = Catalog.delete_game(game)

    conn
    |> put_flash(:info, "Game deleted successfully.")
    |> redirect(to: ~p"/games")
  end
end
