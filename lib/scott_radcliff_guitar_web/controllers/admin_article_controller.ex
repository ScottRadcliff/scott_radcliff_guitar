defmodule ScottRadcliffGuitarWeb.AdminArticleController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.Content
  alias ScottRadcliffGuitar.Content.Article

  def index(conn, _params) do
    render(conn, :index, articles: Content.list_all_articles())
  end

  def new(conn, _params) do
    render(conn, :new, changeset: Content.change_article(%Article{}))
  end

  def create(conn, %{"article" => article_params}) do
    case Content.create_article(article_params) do
      {:ok, article} ->
        conn
        |> put_flash(:info, "Article created successfully.")
        |> redirect(to: after_save_path(article))

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def edit(conn, %{"id" => id}) do
    article = Content.get_article!(id)
    render(conn, :edit, article: article, changeset: Content.change_article(article))
  end

  def update(conn, %{"id" => id, "article" => article_params}) do
    article = Content.get_article!(id)

    case Content.update_article(article, article_params) do
      {:ok, article} ->
        conn
        |> put_flash(:info, "Article updated successfully.")
        |> redirect(to: after_save_path(article))

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, article: article, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    article = Content.get_article!(id)
    {:ok, _article} = Content.delete_article(article)

    conn
    |> put_flash(:info, "Article deleted successfully.")
    |> redirect(to: ~p"/admin/articles")
  end

  defp after_save_path(%Article{status: :published, slug: slug}), do: ~p"/articles/#{slug}"
  defp after_save_path(%Article{}), do: ~p"/admin/articles"
end
