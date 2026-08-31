defmodule ScottRadcliffGuitarWeb.MusicController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.MusicAssets

  def index(conn, _params) do
    music_assets = MusicAssets.list_music_assets()
    render(conn, :index, music_assets: music_assets)
  end

  def show(conn, %{"id" => id}) do
    music = MusicAssets.get_music!(id)
    render(conn, :show, music: music)
  end
end
