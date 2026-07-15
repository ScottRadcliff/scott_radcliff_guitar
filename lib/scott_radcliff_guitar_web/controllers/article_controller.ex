defmodule ScottRadcliffGuitarWeb.ArticleController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.Accounts.User
  alias ScottRadcliffGuitar.Content

  def index(conn, _params) do
    articles = Content.list_published_articles()
    render(conn, :index, articles: articles)
  end

  def show(conn, %{"slug" => slug}) do
    article =
      if admin?(conn) do
        Content.get_article_by_slug!(slug)
      else
        Content.get_published_article_by_slug!(slug)
      end

    render(conn, :show, article: article, draft?: article.status == :draft)
  end

  defp admin?(conn) do
    User.admin?(conn.assigns[:current_user])
  end
end
