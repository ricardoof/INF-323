defmodule Backloggd.Repo.Migrations.CreatePlatforms do
  use Ecto.Migration

  def change do
    create table(:platforms) do
      add :name, :string, null: false
      add :slug, :string, null: false
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:platforms, [:user_id])

    create unique_index(:platforms, [:slug])
    create unique_index(:platforms, [:name])
  end
end
