defmodule ScottRadcliffGuitar.ContentTest do
  use ScottRadcliffGuitar.DataCase

  alias ScottRadcliffGuitar.Content

  describe "articles" do
    alias ScottRadcliffGuitar.Content.Article

    import ScottRadcliffGuitar.ContentFixtures

    @invalid_attrs %{status: nil, title: nil, body: nil, slug: nil, published_at: nil}

    test "list_articles/0 returns all articles" do
      article = article_fixture()
      assert Content.list_articles() == [article]
    end

    test "get_article!/1 returns the article with given id" do
      article = article_fixture()
      assert Content.get_article!(article.id) == article
    end

    test "create_article/1 with valid data creates a article" do
      valid_attrs = %{
        status: :draft,
        title: "some title",
        body: "some body",
        slug: "some slug",
        published_at: ~U[2026-01-19 19:35:00Z]
      }

      assert {:ok, %Article{} = article} = Content.create_article(valid_attrs)
      assert article.status == :draft
      assert article.title == "some title"
      assert article.body == "some body"
      assert article.slug == "some-title"
      assert is_nil(article.published_at)
    end

    test "create_article/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Content.create_article(@invalid_attrs)
    end

    test "update_article/2 with valid data updates the article" do
      article = article_fixture()

      update_attrs = %{
        status: :published,
        title: "some updated title",
        body: "some updated body",
        slug: "some updated slug",
        published_at: ~U[2026-01-20 19:35:00Z]
      }

      assert {:ok, %Article{} = article} = Content.update_article(article, update_attrs)
      assert article.status == :published
      assert article.title == "some updated title"
      assert article.body == "some updated body"
      assert article.slug == "some-updated-title"
      assert article.published_at == ~U[2026-01-20 19:35:00Z]
    end

    test "update_article/2 with invalid data returns error changeset" do
      article = article_fixture()
      assert {:error, %Ecto.Changeset{}} = Content.update_article(article, @invalid_attrs)
      assert article == Content.get_article!(article.id)
    end

    test "delete_article/1 deletes the article" do
      article = article_fixture()
      assert {:ok, %Article{}} = Content.delete_article(article)
      assert_raise Ecto.NoResultsError, fn -> Content.get_article!(article.id) end
    end

    test "change_article/1 returns a article changeset" do
      article = article_fixture()
      assert %Ecto.Changeset{} = Content.change_article(article)
    end
  end

  describe "published articles" do
    import ScottRadcliffGuitar.ContentFixtures

    test "list_published_articles/0 excludes drafts" do
      published = article_fixture()
      _draft = article_fixture(%{title: "A private draft", status: :draft})

      assert Content.list_published_articles() == [published]
    end

    test "publishing sets the publication time when it is missing" do
      draft = article_fixture(%{status: :draft})

      assert {:ok, article} = Content.update_article(draft, %{status: :published})
      assert article.status == :published
      assert article.published_at
    end

    test "get_published_article_by_slug!/1 excludes drafts" do
      draft = article_fixture(%{status: :draft})

      assert_raise Ecto.NoResultsError, fn ->
        Content.get_published_article_by_slug!(draft.slug)
      end
    end
  end
end
