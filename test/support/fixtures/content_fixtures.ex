defmodule ScottRadcliffGuitar.ContentFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `ScottRadcliffGuitar.Content` context.
  """

  @doc """
  Generate a article.
  """
  def article_fixture(attrs \\ %{}) do
    {:ok, article} =
      attrs
      |> Enum.into(%{
        body: "some body",
        published_at: ~U[2026-01-19 19:35:00Z],
        slug: "some slug",
        status: "some status",
        title: "some title"
      })
      |> ScottRadcliffGuitar.Content.create_article()

    article
  end
end
