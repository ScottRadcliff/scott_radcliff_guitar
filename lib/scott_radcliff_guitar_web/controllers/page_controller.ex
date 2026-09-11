defmodule ScottRadcliffGuitarWeb.PageController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.Contact

  def home(conn, _params) do
    # The home page is often custom made,
    # so skip the default app layout.
    render(conn, :home)
  end

  def lessons(conn, _params) do
    render(conn, :lessons,
      page_title: "Guitar Lessons",
      changeset: Contact.change_lesson_inquiry()
    )
  end

  def create_lesson_inquiry(conn, %{"lesson_inquiry" => params}) do
    case Contact.deliver_lesson_inquiry(params) do
      {:ok, _inquiry} ->
        conn
        |> put_flash(:info, "Thanks! Your lesson inquiry has been sent.")
        |> redirect(to: ~p"/lessons")

      {:error, changeset} ->
        render(conn, :lessons, page_title: "Guitar Lessons", changeset: changeset)
    end
  end
end
