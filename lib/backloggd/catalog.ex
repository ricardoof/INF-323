defmodule Backloggd.Catalog do
  @moduledoc """
  The Catalog context.
  """

  import Ecto.Query, warn: false
  alias Backloggd.Repo

  alias Backloggd.Catalog.Game

  @doc """
  Returns the list of games.

  ## Examples

      iex> list_games()
      [%Game{}, ...]

  """
  def list_games do
    Repo.all(Game)
  end

  @doc """
  Lista jogos com busca pelo título e ordenação.

  Opções: `:search` (texto) e `:sort` ("popular", "title" ou "recent").
  """
  def list_games(opts) do
    Game
    |> filter_search(Keyword.get(opts, :search, ""))
    |> sort_games(Keyword.get(opts, :sort, "popular"))
    |> Repo.all()
  end

  defp filter_search(query, ""), do: query

  defp filter_search(query, term) do
    pattern = "%" <> String.replace(term, ~r/[\\%_]/, "\\\\\\0") <> "%"
    where(query, [g], ilike(g.title, ^pattern))
  end

  defp sort_games(query, "title"), do: order_by(query, [g], asc: g.title)

  defp sort_games(query, "recent"),
    do: order_by(query, [g], desc_nulls_last: g.release_date, asc: g.title)

  defp sort_games(query, _popular) do
    from g in query,
      left_join: l in assoc(g, :logs),
      group_by: g.id,
      order_by: [desc: count(l.id), asc: g.title]
  end

  @doc """
  Gets a single game.

  Raises `Ecto.NoResultsError` if the Game does not exist.

  ## Examples

      iex> get_game!(123)
      %Game{}

      iex> get_game!(456)
      ** (Ecto.NoResultsError)

  """
  def get_game!(id), do: Repo.get!(Game, id)

  def get_game_by_slug!(slug), do: Repo.get_by!(Game, slug: slug)

  @doc """
  Creates a game.

  ## Examples

      iex> create_game(%{field: value})
      {:ok, %Game{}}

      iex> create_game(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_game(attrs) do
    %Game{}
    |> Game.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a game.

  ## Examples

      iex> update_game(game, %{field: new_value})
      {:ok, %Game{}}

      iex> update_game(game, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_game(%Game{} = game, attrs) do
    game
    |> Game.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a game.

  ## Examples

      iex> delete_game(game)
      {:ok, %Game{}}

      iex> delete_game(game)
      {:error, %Ecto.Changeset{}}

  """
  def delete_game(%Game{} = game) do
    Repo.delete(game)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking game changes.

  ## Examples

      iex> change_game(game)
      %Ecto.Changeset{data: %Game{}}

  """
  def change_game(%Game{} = game, attrs \\ %{}) do
    Game.changeset(game, attrs)
  end

  def list_trending_games(limit \\ 6) do
    from(g in Game,
      left_join: l in assoc(g, :logs),
      group_by: g.id,
      order_by: [desc: count(l.id), desc: g.release_date],
      limit: ^limit
    )
    |> Repo.all()
  end

  def get_game_for_page!(slug) do
    Game
    |> Repo.get_by!(slug: slug)
    |> Repo.preload([:platforms, :genres])
  end
end
