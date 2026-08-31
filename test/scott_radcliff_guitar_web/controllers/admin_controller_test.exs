defmodule ScottRadcliffGuitarWeb.AdminControllerTest do
  use ScottRadcliffGuitarWeb.ConnCase, async: true

  test "redirects anonymous visitors to login", %{conn: conn} do
    conn = get(conn, ~p"/admin")

    assert redirected_to(conn) == ~p"/users/log_in"
  end

  test "renders the dashboard for a confirmed administrator", %{conn: conn} do
    user = ScottRadcliffGuitar.AccountsFixtures.admin_fixture()

    conn = conn |> log_in_user(user) |> get(~p"/admin")

    response = html_response(conn, 200)

    assert response =~ "Manage content for Scott Radcliff Guitar"
    assert response =~ ~p"/admin/music_assets"
  end
end
