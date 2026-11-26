defmodule Backloggd.Repo.Migrations.CreateGamePlatforms do
  use Ecto.Migration

  def change do
    create table(:game_platforms, primary_key: false) do
      add :game_id, references(:games, on_delete: :delete_all), null: false
      add :platform_id, references(:platforms, on_delete: :delete_all), null: false
    end

    create unique_index(:game_platforms, [:game_id, :platform_id])
  end
end
