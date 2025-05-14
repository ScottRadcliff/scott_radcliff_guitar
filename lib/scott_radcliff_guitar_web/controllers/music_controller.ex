defmodule ScottRadcliffGuitarWeb.MusicController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.MusicAssets
  alias ScottRadcliffGuitar.MusicAssets.Music

  def index(conn, _params) do
    music_assets = MusicAssets.list_music_assets()
    render(conn, :index, music_assets: music_assets)
  end

  def new(conn, _params) do
    changeset = MusicAssets.change_music(%Music{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"music" => music_params}) do
    case MusicAssets.create_music(music_params) do
      {:ok, music} ->
        conn
        |> put_flash(:info, "Music created successfully.")
        |> redirect(to: ~p"/music_assets/#{music}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    music = MusicAssets.get_music!(id)
    render(conn, :show, music: music)
  end

  def edit(conn, %{"id" => id}) do
    music = MusicAssets.get_music!(id)
    changeset = MusicAssets.change_music(music)
    render(conn, :edit, music: music, changeset: changeset)
  end

  def update(conn, %{"id" => id, "music" => music_params}) do
    music = MusicAssets.get_music!(id)

    case MusicAssets.update_music(music, music_params) do
      {:ok, music} ->
        conn
        |> put_flash(:info, "Music updated successfully.")
        |> redirect(to: ~p"/music_assets/#{music}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, music: music, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    music = MusicAssets.get_music!(id)
    {:ok, _music} = MusicAssets.delete_music(music)

    conn
    |> put_flash(:info, "Music deleted successfully.")
    |> redirect(to: ~p"/music_assets")
  end
end
