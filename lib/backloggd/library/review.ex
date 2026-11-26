defmodule Backloggd.Library.Review do
  use Ecto.Schema
  import Ecto.Changeset

  schema "reviews" do
    field :body, :string
    field :spoilers, :boolean, default: false

    belongs_to :user, Backloggd.Accounts.User
    belongs_to :game, Backloggd.Catalog.Game
    belongs_to :log, Backloggd.Library.Log

    timestamps(type: :utc_datetime)
  end

  @doc """
  Assim como no Log, o user_id é definido por quem chama, não pelo cast.
  """
  def changeset(review, attrs) do
    review
    |> cast(attrs, [:body, :spoilers, :game_id, :log_id])
    |> validate_required([:body, :game_id])
    |> foreign_key_constraint(:game_id)
    |> foreign_key_constraint(:log_id)
  end
end
