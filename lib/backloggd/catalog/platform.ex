defmodule Backloggd.Catalog.Platform do
  use Ecto.Schema
  import Ecto.Changeset

  schema "platforms" do
    field :name, :string
    field :slug, :string
    field :user_id, :id

    many_to_many :games, Backloggd.Catalog.Game, join_through: "game_platforms"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(platform, attrs, user_scope) do
    platform
    |> cast(attrs, [:name, :slug])
    |> validate_required([:name, :slug])
    |> unique_constraint(:slug)
    |> unique_constraint(:name)
    |> put_change(:user_id, user_scope.user.id)
  end
end
