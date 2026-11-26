defmodule Backloggd.Catalog.Game do
  use Ecto.Schema
  import Ecto.Changeset

  schema "games" do
    field :title, :string
    field :slug, :string
    field :summary, :string
    field :release_date, :date
    field :cover_url, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(game, attrs) do
    game
    |> cast(attrs, [:title, :slug, :summary, :release_date, :cover_url])
    |> validate_required([:title, :slug, :summary, :release_date, :cover_url])
    |> unique_constraint(:slug)
  end
end
