defmodule ScottRadcliffGuitar.Contact do
  alias ScottRadcliffGuitar.Contact.{LessonInquiry, Message, Notifier}

  def change_lesson_inquiry(attrs \\ %{}) do
    LessonInquiry.changeset(%LessonInquiry{}, attrs)
  end

  def deliver_lesson_inquiry(attrs) do
    changeset = change_lesson_inquiry(attrs)

    with {:ok, inquiry} <- Ecto.Changeset.apply_action(changeset, :insert) do
      case deliver_message(%{
             name: "#{inquiry.first_name} #{inquiry.last_name}",
             email: inquiry.email,
             subject: "Guitar lesson inquiry",
             message:
               "I'd like details about guitar lessons and scheduling.\n\n#{inquiry.details}"
           }) do
        {:ok, _message} ->
          {:ok, inquiry}

        {:error, _reason} ->
          {:error,
           changeset
           |> Ecto.Changeset.add_error(:base, "Your inquiry could not be sent. Please try again.")
           |> Map.put(:action, :insert)}
      end
    end
  end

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
