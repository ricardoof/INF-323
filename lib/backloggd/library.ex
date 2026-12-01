defmodule Backloggd.Library do
  @moduledoc """
  Biblioteca dos usuários: logs (jogos registrados) e reviews.
  """

  import Ecto.Query, warn: false

  alias Backloggd.Repo
  alias Backloggd.Accounts.User
  alias Backloggd.Catalog.Game
  alias Backloggd.Library.{Log, Review}

  @doc """
  Reviews mais recentes, com usuário, jogo e log (e a plataforma do log) já carregados.
  """
  def list_recent_reviews(limit \\ 4) do
    Review
    |> order_by(desc: :inserted_at, desc: :id)
    |> limit(^limit)
    |> preload([:user, :game, log: :platform])
    |> Repo.all()
  end

  @doc """
  Números gerais exibidos na home.
  """
  def home_stats do
    %{
      played: Repo.aggregate(from(l in Log, where: l.status == :played), :count),
      games: Repo.aggregate(Game, :count),
      ratings: Repo.aggregate(from(l in Log, where: not is_nil(l.rating)), :count),
      reviews: Repo.aggregate(Review, :count),
      users: Repo.aggregate(User, :count)
    }
  end

  @doc """
  Números de um jogo: registros por status, notas (média e distribuição de 1 a 10)
  e quantidade de reviews.
  """
  def game_stats(game_id) do
    by_status =
      from(l in Log,
        where: l.game_id == ^game_id,
        group_by: l.status,
        select: {l.status, count(l.id)}
      )
      |> Repo.all()
      |> Map.new()

    by_rating =
      from(l in Log,
        where: l.game_id == ^game_id and not is_nil(l.rating),
        group_by: l.rating,
        select: {l.rating, count(l.id)}
      )
      |> Repo.all()
      |> Map.new()

    total_ratings = by_rating |> Map.values() |> Enum.sum()

    average =
      if total_ratings > 0 do
        sum = Enum.sum(for {rating, count} <- by_rating, do: rating * count)
        Float.round(sum / total_ratings / 2, 1)
      end

    %{
      played: Map.get(by_status, :played, 0),
      playing: Map.get(by_status, :playing, 0),
      backlog: Map.get(by_status, :backlog, 0),
      wishlist: Map.get(by_status, :wishlist, 0),
      abandoned: Map.get(by_status, :abandoned, 0),
      ratings: total_ratings,
      average: average,
      rating_distribution: for(r <- 1..10, do: Map.get(by_rating, r, 0)),
      reviews: Repo.aggregate(from(r in Review, where: r.game_id == ^game_id), :count)
    }
  end

  @doc "Reviews de um jogo, das mais novas para as mais antigas."
  def list_game_reviews(game_id) do
    from(r in Review,
      where: r.game_id == ^game_id,
      order_by: [desc: r.inserted_at, desc: r.id],
      preload: [:user, log: :platform]
    )
    |> Repo.all()
  end

  @doc "O registro mais recente de um usuário para um jogo, ou nil."
  def get_user_log(user, game_id) do
    from(l in Log,
      where: l.user_id == ^user.id and l.game_id == ^game_id,
      order_by: [desc: l.inserted_at],
      limit: 1,
      preload: :platform
    )
    |> Repo.one()
  end
end
