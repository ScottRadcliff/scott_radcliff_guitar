defmodule ScottRadcliffGuitarWeb.ContactControllerTest do
  use ScottRadcliffGuitarWeb.ConnCase

  import Swoosh.TestAssertions

  @valid_attrs %{
    name: "Taylor Player",
    email: "taylor@example.com",
    subject: "Guitar lesson",
    message: "I would like to ask about guitar lessons."
  }

  test "GET /contact renders the form and social links", %{conn: conn} do
    conn = get(conn, ~p"/contact")
    response = html_response(conn, 200)

    assert response =~ "Send a message"
    assert response =~ "Spotify"
    assert response =~ "YouTube"
    assert response =~ "Instagram"
  end

  test "POST /contact delivers the message", %{conn: conn} do
    conn = post(conn, ~p"/contact", message: @valid_attrs)

    assert redirected_to(conn) == ~p"/contact"
    assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "message has been sent"

    assert_email_sent(fn email ->
      email.subject == "Website contact: Guitar lesson" and
        email.text_body =~ "Taylor Player" and
        email.text_body =~ "taylor@example.com"
    end)
  end

  test "POST /contact renders validation errors", %{conn: conn} do
    conn =
      post(conn, ~p"/contact",
        message: %{name: "", email: "invalid", subject: "", message: "short"}
      )

    response = html_response(conn, 200)
    assert response =~ "Please check the form"
    assert response =~ "must be a valid email address"
    assert response =~ "should be at least 10 character"
    refute_email_sent()
  end
end
