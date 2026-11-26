defmodule Backloggd.Library.Log do
  use Ecto.Schema
  import Ecto.Changeset

  schema "logs" do
    field :status, Ecto.Enum, values: [:played, :playing, :backlog, :wishlist, :abandoned]
    field :rating, :integer
    field :played_on, :date

    belongs_to :user, Backloggd.Accounts.User
    belongs_to :game, Backloggd.Catalog.Game
    belongs_to :platform, Backloggd.Catalog.Platform
    has_many :reviews, Backloggd.Library.Review

    timestamps(type: :utc_datetime)
  end

  @doc """
  O user_id não é aceito pelo cast de propósito: quem chama define o dono
  (ex.: %Log{user_id: user.id}), para um formulário não poder trocá-lo.
  """
  def changeset(log, attrs) do
    log
    |> cast(attrs, [:status, :rating, :played_on, :game_id, :platform_id])
    |> validate_required([:status, :game_id])
    |> validate_number(:rating, greater_than_or_equal_to: 1, less_than_or_equal_to: 10)
    |> check_constraint(:rating, name: :rating_range)
    |> foreign_key_constraint(:game_id)
    |> foreign_key_constraint(:platform_id)
  end
end
