defmodule ScottRadcliffGuitar.MusicAssetsTest do
  use ScottRadcliffGuitar.DataCase

  alias ScottRadcliffGuitar.MusicAssets

  describe "music_assets" do
    alias ScottRadcliffGuitar.MusicAssets.Music

    import ScottRadcliffGuitar.MusicAssetsFixtures

    @invalid_attrs %{title: nil, url: nil}

    test "list_music_assets/0 returns all music_assets" do
      music = music_fixture()
      assert MusicAssets.list_music_assets() == [music]
    end

    test "get_music!/1 returns the music with given id" do
      music = music_fixture()
      assert MusicAssets.get_music!(music.id) == music
    end

    test "create_music/1 with valid data creates a music" do
      valid_attrs = %{title: "some title", url: "some url"}

      assert {:ok, %Music{} = music} = MusicAssets.create_music(valid_attrs)
      assert music.title == "some title"
      assert music.url == "some url"
    end

    test "create_music/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = MusicAssets.create_music(@invalid_attrs)
    end

    test "update_music/2 with valid data updates the music" do
      music = music_fixture()
      update_attrs = %{title: "some updated title", url: "some updated url"}

      assert {:ok, %Music{} = music} = MusicAssets.update_music(music, update_attrs)
      assert music.title == "some updated title"
      assert music.url == "some updated url"
    end

    test "update_music/2 with invalid data returns error changeset" do
      music = music_fixture()
      assert {:error, %Ecto.Changeset{}} = MusicAssets.update_music(music, @invalid_attrs)
      assert music == MusicAssets.get_music!(music.id)
    end

    test "delete_music/1 deletes the music" do
      music = music_fixture()
      assert {:ok, %Music{}} = MusicAssets.delete_music(music)
      assert_raise Ecto.NoResultsError, fn -> MusicAssets.get_music!(music.id) end
    end

    test "change_music/1 returns a music changeset" do
      music = music_fixture()
      assert %Ecto.Changeset{} = MusicAssets.change_music(music)
    end
  end
end
