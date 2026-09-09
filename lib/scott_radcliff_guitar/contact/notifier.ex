defmodule ScottRadcliffGuitar.Contact.Notifier do
  import Swoosh.Email

  alias ScottRadcliffGuitar.Contact.Message
  alias ScottRadcliffGuitar.Mailer

  def deliver(%Message{} = message) do
    recipient = Application.fetch_env!(:scott_radcliff_guitar, :contact_recipient)

    new()
    |> to(recipient)
    |> from(Application.fetch_env!(:scott_radcliff_guitar, :mail_sender))
    |> reply_to({message.name, message.email})
    |> subject("Website contact: #{message.subject}")
    |> text_body(body(message))
    |> Mailer.deliver()
  end

  defp body(message) do
    """
    New message from scottradcliffguitar.com

    Name: #{message.name}
    Email: #{message.email}
    Subject: #{message.subject}

    #{message.message}
    """
  end
end
