defmodule ScottRadcliffGuitar.Repo.Migrations.CreateArticles do
  use Ecto.Migration

  def change do
    create table(:articles) do
      add :title, :string
      add :slug, :string
      add :body, :text
      add :status, :string, default: "draft", null: false
      add :published_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    # create indexes in separate statements
    create unique_index(:articles, [:slug])
  end
end
