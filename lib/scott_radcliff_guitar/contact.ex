defmodule ScottRadcliffGuitar.Contact do
  alias ScottRadcliffGuitar.Contact.{Message, Notifier}

  def change_message(%Message{} = message, attrs \\ %{}) do
    Message.changeset(message, attrs)
  end

  def deliver_message(attrs) do
    changeset = change_message(%Message{}, attrs)

    with {:ok, message} <- Ecto.Changeset.apply_action(changeset, :insert),
         {:ok, _email} <- Notifier.deliver(message) do
      {:ok, message}
    else
      {:error, %Ecto.Changeset{} = changeset} ->
        {:error, changeset}

      {:error, _reason} ->
        {:error,
         changeset
         |> Ecto.Changeset.add_error(:message, "could not be sent; please try again")
         |> Map.put(:action, :insert)}
    end
  end
end
