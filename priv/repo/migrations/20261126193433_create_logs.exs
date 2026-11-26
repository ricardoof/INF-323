defmodule Backloggd.Repo.Migrations.CreateLogs do
  use Ecto.Migration

  def change do
    create table(:logs) do
      add :status, :string, null: false
      add :rating, :integer
      add :played_on, :date
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :game_id, references(:games, on_delete: :delete_all), null: false
      add :platform_id, references(:platforms, on_delete: :nilify_all)

      timestamps(type: :utc_datetime)
    end

    create index(:logs, [:user_id])
    create index(:logs, [:game_id])
    create index(:logs, [:platform_id])
    create constraint(:logs, :rating_range, check: "rating BETWEEN 1 AND 10")
  end
end
