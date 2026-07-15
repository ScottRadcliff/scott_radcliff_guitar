defmodule ScottRadcliffGuitarWeb.ArticleControllerTest do
  use ScottRadcliffGuitarWeb.ConnCase

  import ScottRadcliffGuitar.ContentFixtures

  describe "public articles" do
    test "lists published articles and hides drafts", %{conn: conn} do
      published = article_fixture(%{title: "Published lesson"})
      draft = article_fixture(%{title: "Secret draft", status: :draft})

      conn = get(conn, ~p"/articles")
      response = html_response(conn, 200)

      assert response =~ published.title
      refute response =~ draft.title
    end

    test "renders a published Markdown article", %{conn: conn} do
      article = article_fixture(%{title: "Fingerstyle basics", body: "## Start slowly"})

      conn = get(conn, ~p"/articles/#{article.slug}")
      response = html_response(conn, 200)

      assert response =~ "Fingerstyle basics"
      assert response =~ "<h2>Start slowly</h2>"
    end

    test "returns 404 for an anonymous draft", %{conn: conn} do
      article = article_fixture(%{status: :draft})

      assert_error_sent 404, fn -> get(conn, ~p"/articles/#{article.slug}") end
    end

    test "allows an administrator to preview a draft", %{conn: conn} do
      article = article_fixture(%{status: :draft})
      admin = ScottRadcliffGuitar.AccountsFixtures.admin_fixture()

      conn = conn |> log_in_user(admin) |> get(~p"/articles/#{article.slug}")

      assert html_response(conn, 200) =~ "Draft preview"
    end
  end

  describe "admin article CRUD" do
    setup [:register_and_log_in_user]

    test "lists every article", %{conn: conn} do
      draft = article_fixture(%{status: :draft})

      conn = get(conn, ~p"/admin/articles")

      assert html_response(conn, 200) =~ draft.title
    end

    test "creates a draft", %{conn: conn} do
      conn =
        post(conn, ~p"/admin/articles",
          article: %{title: "New practice notes", body: "Use a metronome.", status: "draft"}
        )

      assert redirected_to(conn) == ~p"/admin/articles"

      assert ScottRadcliffGuitar.Content.get_article_by_slug!("new-practice-notes").status ==
               :draft
    end

    test "publishes an article", %{conn: conn} do
      article = article_fixture(%{status: :draft})

      conn =
        put(conn, ~p"/admin/articles/#{article}",
          article: %{title: article.title, body: article.body, status: "published"}
        )

      assert redirected_to(conn) == ~p"/articles/#{article.slug}"
      assert ScottRadcliffGuitar.Content.get_article!(article.id).published_at
    end

    test "updates an article title and slug", %{conn: conn} do
      article = article_fixture(%{status: :draft})

      conn =
        put(conn, ~p"/admin/articles/#{article}",
          article: %{title: "Updated title", body: article.body, status: "draft"}
        )

      assert redirected_to(conn) == ~p"/admin/articles"
      assert ScottRadcliffGuitar.Content.get_article!(article.id).slug == "updated-title"
    end

    test "renders validation errors", %{conn: conn} do
      conn =
        post(conn, ~p"/admin/articles", article: %{title: "", body: "", status: "draft"})

      assert html_response(conn, 200) =~ "New article"
    end

    test "deletes an article", %{conn: conn} do
      article = article_fixture()

      conn = delete(conn, ~p"/admin/articles/#{article}")

      assert redirected_to(conn) == ~p"/admin/articles"

      assert_raise Ecto.NoResultsError, fn ->
        ScottRadcliffGuitar.Content.get_article!(article.id)
      end
    end
  end

  test "redirects anonymous visitors away from article management", %{conn: conn} do
    conn = get(conn, ~p"/admin/articles")

    assert redirected_to(conn) == ~p"/users/log_in"
  end
end
