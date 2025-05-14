defmodule ScottRadcliffGuitar.MusicAssets.Music do
  use Ecto.Schema
  import Ecto.Changeset

  schema "music_assets" do
    field :title, :string
    field :url, :string
    field :embed_html, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(music, attrs) do
    music
    |> cast(attrs, [:url, :title, :embed_html])
    |> validate_required([:title])
  end
end
