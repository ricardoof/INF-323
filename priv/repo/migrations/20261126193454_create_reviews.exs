defmodule Backloggd.Repo.Migrations.CreateReviews do
  use Ecto.Migration

  def change do
    create table(:reviews) do
      add :body, :text, null: false
      add :spoilers, :boolean, null: false, default: false
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :game_id, references(:games, on_delete: :delete_all), null: false
      add :log_id, references(:logs, on_delete: :nilify_all)

      timestamps(type: :utc_datetime)
    end

    create index(:reviews, [:user_id])
    create index(:reviews, [:game_id])
    create index(:reviews, [:log_id])
  end
end
