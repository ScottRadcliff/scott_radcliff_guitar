defmodule ScottRadcliffGuitar.ContactTest do
  use ExUnit.Case, async: true

  alias ScottRadcliffGuitar.Contact
  alias ScottRadcliffGuitar.Contact.Message

  test "change_message/2 validates required fields" do
    changeset = Contact.change_message(%Message{}, %{})

    refute changeset.valid?
    assert Keyword.has_key?(changeset.errors, :name)
    assert Keyword.has_key?(changeset.errors, :email)
    assert Keyword.has_key?(changeset.errors, :subject)
    assert Keyword.has_key?(changeset.errors, :message)
  end

  test "change_message/2 accepts valid contact details" do
    changeset =
      Contact.change_message(%Message{}, %{
        name: "Taylor Player",
        email: "taylor@example.com",
        subject: "Hello",
        message: "This is a valid message."
      })

    assert changeset.valid?
  end
end
