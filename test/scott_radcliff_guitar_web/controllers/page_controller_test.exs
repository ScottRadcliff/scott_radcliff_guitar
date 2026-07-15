defmodule ScottRadcliffGuitarWeb.PageControllerTest do
  use ScottRadcliffGuitarWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Scott Radcliff Guitar"
  end
end
