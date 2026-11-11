defmodule ScottRadcliffGuitarWeb.UserForgotPasswordLiveTest do
  use ScottRadcliffGuitarWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import Swoosh.TestAssertions
  import ScottRadcliffGuitar.AccountsFixtures

  alias ScottRadcliffGuitar.Accounts
  alias ScottRadcliffGuitar.Repo

  test "throttled resets keep the generic response and do not send email", %{conn: conn} do
    user = user_fixture()
    key = ScottRadcliffGuitar.RateLimiter.email_key(:password_reset, user.email)

    for _ <- 1..3 do
      assert :ok = ScottRadcliffGuitar.RateLimiter.check(key, 3, 900_000)
    end

    {:ok, lv, _html} = live(conn, ~p"/users/reset_password")

    {:ok, conn} =
      lv
      |> form("#reset_password_form", user: %{"email" => user.email})
      |> render_submit()
      |> follow_redirect(conn, "/")

    assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "If your email is in our system"
    assert Repo.all(Accounts.UserToken) == []
    refute_email_sent()
  end

  describe "Forgot password page" do
    test "renders email page", %{conn: conn} do
      {:ok, lv, html} = live(conn, ~p"/users/reset_password")

      assert html =~ "Forgot your password?"
      assert has_element?(lv, ~s|a[href="#{~p"/users/log_in"}"]|, "Return to login")
    end

    test "redirects if already logged in", %{conn: conn} do
      result =
        conn
        |> log_in_user(admin_fixture())
        |> live(~p"/users/reset_password")
        |> follow_redirect(conn, ~p"/admin")

      assert {:ok, _conn} = result
    end
  end

  describe "Reset link" do
    setup do
      %{user: user_fixture()}
    end

    test "sends a new reset password token", %{conn: conn, user: user} do
      {:ok, lv, _html} = live(conn, ~p"/users/reset_password")

      {:ok, conn} =
        lv
        |> form("#reset_password_form", user: %{"email" => user.email})
        |> render_submit()
        |> follow_redirect(conn, "/")

      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "If your email is in our system"

      assert Repo.get_by!(Accounts.UserToken, user_id: user.id).context ==
               "reset_password"
    end

    test "does not send reset password token if email is invalid", %{conn: conn} do
      {:ok, lv, _html} = live(conn, ~p"/users/reset_password")

      {:ok, conn} =
        lv
        |> form("#reset_password_form", user: %{"email" => "unknown@example.com"})
        |> render_submit()
        |> follow_redirect(conn, "/")

      assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "If your email is in our system"
      assert Repo.all(Accounts.UserToken) == []
    end
  end
end
