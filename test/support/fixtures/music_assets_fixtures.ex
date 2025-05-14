defmodule ScottRadcliffGuitar.MusicAssetsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `ScottRadcliffGuitar.MusicAssets` context.
  """

  @doc """
  Generate a music.
  """
  def music_fixture(attrs \\ %{}) do
    {:ok, music} =
      attrs
      |> Enum.into(%{
        title: "some title",
        url: "some url"
      })
      |> ScottRadcliffGuitar.MusicAssets.create_music()

    music
  end
end
