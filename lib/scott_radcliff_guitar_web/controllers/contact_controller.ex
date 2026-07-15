defmodule ScottRadcliffGuitarWeb.ContactController do
  use ScottRadcliffGuitarWeb, :controller

  alias ScottRadcliffGuitar.Contact
  alias ScottRadcliffGuitar.Contact.Message

  def index(conn, _params) do
    render(conn, :index,
      changeset: Contact.change_message(%Message{}),
      social_links: social_links()
    )
  end

  def create(conn, %{"message" => message_params}) do
    case Contact.deliver_message(message_params) do
      {:ok, _message} ->
        conn
        |> put_flash(:info, "Thanks for reaching out. Your message has been sent.")
        |> redirect(to: ~p"/contact")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :index, changeset: changeset, social_links: social_links())
    end
  end

  defp social_links do
    Application.fetch_env!(:scott_radcliff_guitar, :social_links)
  end
end
