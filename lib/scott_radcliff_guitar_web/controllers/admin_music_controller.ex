defmodule ScottRadcliffGuitarWeb.AdminMusicController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.MusicAssets
  alias ScottRadcliffGuitar.MusicAssets.Music

  def index(conn, _params) do
    render(conn, :index, music_assets: MusicAssets.list_music_assets())
  end

  def new(conn, _params) do
    render(conn, :new, changeset: MusicAssets.change_music(%Music{}))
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

  def edit(conn, %{"id" => id}) do
    music = MusicAssets.get_music!(id)
    render(conn, :edit, music: music, changeset: MusicAssets.change_music(music))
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
    |> redirect(to: ~p"/admin/music_assets")
  end
end
