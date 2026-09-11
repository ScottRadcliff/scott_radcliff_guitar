defmodule ScottRadcliffGuitarWeb.MusicController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.MusicAssets

  def index(conn, _params) do
    render(conn, :index,
      page_title: "Music",
      music_links: Application.fetch_env!(:scott_radcliff_guitar, :music_links)
    )
  end

  def show(conn, %{"id" => id}) do
    music = MusicAssets.get_music!(id)
    render(conn, :show, music: music)
  end
end
