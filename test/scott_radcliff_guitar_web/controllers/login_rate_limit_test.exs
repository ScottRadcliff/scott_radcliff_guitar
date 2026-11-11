defmodule ScottRadcliffGuitarWeb.LoginRateLimitTest do
  use ScottRadcliffGuitarWeb.ConnCase

  test "the router blocks a throttled login before creating a session", %{conn: conn} do
    user = ScottRadcliffGuitar.AccountsFixtures.admin_fixture()
    key = ScottRadcliffGuitar.RateLimiter.email_key(:login, user.email)

    for _ <- 1..10 do
      assert :ok = ScottRadcliffGuitar.RateLimiter.check(key, 10, 900_000)
    end

    conn =
      post(conn, ~p"/users/log_in",
        user: %{
          email: user.email,
          password: ScottRadcliffGuitar.AccountsFixtures.valid_user_password()
        }
      )

    assert response(conn, 429) =~ "Too many attempts"
    assert get_session(conn, :user_token) == nil
    assert [_] = get_resp_header(conn, "retry-after")
  end
end
