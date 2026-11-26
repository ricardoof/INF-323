defmodule Backloggd.Repo.Migrations.CreateGames do
  use Ecto.Migration

  def change do
    create table(:games) do
      add :title, :string, null: false
      add :slug, :string, null: false
      add :summary, :text
      add :release_date, :date
      add :cover_url, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:games, [:slug])
  end
end
