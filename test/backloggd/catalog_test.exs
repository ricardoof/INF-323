defmodule Backloggd.CatalogTest do
  use Backloggd.DataCase

  alias Backloggd.Catalog

  describe "games" do
    alias Backloggd.Catalog.Game

    import Backloggd.CatalogFixtures

    @invalid_attrs %{title: nil, summary: nil, slug: nil, release_date: nil, cover_url: nil}

    test "list_games/0 returns all games" do
      game = game_fixture()
      assert Catalog.list_games() == [game]
    end

    test "get_game!/1 returns the game with given id" do
      game = game_fixture()
      assert Catalog.get_game!(game.id) == game
    end

    test "create_game/1 with valid data creates a game" do
      valid_attrs = %{title: "some title", summary: "some summary", slug: "some-slug", release_date: ~D[2026-11-25], cover_url: "some cover_url"}

      assert {:ok, %Game{} = game} = Catalog.create_game(valid_attrs)
      assert game.title == "some title"
      assert game.summary == "some summary"
      assert game.slug == "some-slug"
      assert game.release_date == ~D[2026-11-25]
      assert game.cover_url == "some cover_url"
    end

    test "create_game/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Catalog.create_game(@invalid_attrs)
    end

    test "update_game/2 with valid data updates the game" do
      game = game_fixture()
      update_attrs = %{title: "some updated title", summary: "some updated summary", slug: "some-updated-slug", release_date: ~D[2026-11-26], cover_url: "some updated cover_url"}

      assert {:ok, %Game{} = game} = Catalog.update_game(game, update_attrs)
      assert game.title == "some updated title"
      assert game.summary == "some updated summary"
      assert game.slug == "some-updated-slug"
      assert game.release_date == ~D[2026-11-26]
      assert game.cover_url == "some updated cover_url"
    end

    test "update_game/2 with invalid data returns error changeset" do
      game = game_fixture()
      assert {:error, %Ecto.Changeset{}} = Catalog.update_game(game, @invalid_attrs)
      assert game == Catalog.get_game!(game.id)
    end

    test "delete_game/1 deletes the game" do
      game = game_fixture()
      assert {:ok, %Game{}} = Catalog.delete_game(game)
      assert_raise Ecto.NoResultsError, fn -> Catalog.get_game!(game.id) end
    end

    test "change_game/1 returns a game changeset" do
      game = game_fixture()
      assert %Ecto.Changeset{} = Catalog.change_game(game)
    end
  end
end
