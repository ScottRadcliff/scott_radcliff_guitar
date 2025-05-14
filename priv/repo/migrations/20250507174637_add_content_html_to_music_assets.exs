defmodule ScottRadcliffGuitar.Repo.Migrations.AddContentHtmlToMusicAssets do
  use Ecto.Migration

  def change do
    alter table(:music_assets) do
      add :embed_html, :text
    end
  end
end
