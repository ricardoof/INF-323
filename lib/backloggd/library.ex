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
end
