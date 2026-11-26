defmodule Backloggd.Repo.Migrations.CreateGenres do
  use Ecto.Migration

  def change do
    create table(:genres) do
      add :name, :string, null: false
      add :slug, :string, null: false
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:genres, [:user_id])

    create unique_index(:genres, [:slug])
    create unique_index(:genres, [:name])
  end
end
