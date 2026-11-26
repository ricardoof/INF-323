defmodule Backloggd.Repo.Migrations.CreateGameGenres do
  use Ecto.Migration

  def change do
    create table(:game_genres, primary_key: false) do
      add :game_id, references(:games, on_delete: :delete_all), null: false
      add :genre_id, references(:genres, on_delete: :delete_all), null: false
    end

    create unique_index(:game_genres, [:game_id, :genre_id])
  end
end
