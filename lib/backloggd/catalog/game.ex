defmodule Backloggd.Catalog.Game do
  use Ecto.Schema
  import Ecto.Changeset

  @derive {Phoenix.Param, key: :slug}
  schema "games" do
    field :title, :string
    field :slug, :string
    field :summary, :string
    field :release_date, :date
    field :cover_url, :string

    has_many :logs, Backloggd.Library.Log
    has_many :reviews, Backloggd.Library.Review

    many_to_many :platforms, Backloggd.Catalog.Platform,
      join_through: "game_platforms",
      on_replace: :delete

    many_to_many :genres, Backloggd.Catalog.Genre,
      join_through: "game_genres",
      on_replace: :delete

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(game, attrs) do
    game
    |> cast(attrs, [:title, :slug, :summary, :release_date, :cover_url])
    |> validate_required([:title])
    |> put_slug()
    |> validate_required([:slug])
    |> validate_format(:slug, ~r/^[a-z0-9-]+$/,
      message: "use apenas letras minúsculas, números e hífens"
    )
    |> unique_constraint(:slug)
  end

  defp put_slug(changeset) do
    case {get_field(changeset, :slug), get_change(changeset, :title)} do
      {slug, title} when slug in [nil, ""] and is_binary(title) ->
        put_change(changeset, :slug, slugify(title))

      _ ->
        changeset
    end
  end

  defp slugify(title) do
    title
    |> :unicode.characters_to_nfd_binary()
    |> String.replace(~r/\p{Mn}/u, "")
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9]+/, "-")
    |> String.trim("-")
  end
end
