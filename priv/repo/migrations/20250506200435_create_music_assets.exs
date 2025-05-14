defmodule ScottRadcliffGuitar.Repo.Migrations.CreateMusicAssets do
  use Ecto.Migration

  def change do
    create table(:music_assets) do
      add :url, :string
      add :title, :string

      timestamps(type: :utc_datetime)
    end
  end
end
