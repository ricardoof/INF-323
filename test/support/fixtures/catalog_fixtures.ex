defmodule Backloggd.CatalogFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Backloggd.Catalog` context.
  """

  @doc """
  Generate a unique game slug.
  """
  def unique_game_slug, do: "some-slug#{System.unique_integer([:positive])}"

  @doc """
  Generate a game.
  """
  def game_fixture(attrs \\ %{}) do
    {:ok, game} =
      attrs
      |> Enum.into(%{
        cover_url: "some cover_url",
        release_date: ~D[2026-11-25],
        slug: unique_game_slug(),
        summary: "some summary",
        title: "some title"
      })
      |> Backloggd.Catalog.create_game()

    game
  end
end
