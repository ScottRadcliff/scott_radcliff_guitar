defmodule ScottRadcliffGuitar.Contact.Message do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key false
  embedded_schema do
    field :name, :string
    field :email, :string
    field :subject, :string
    field :message, :string
  end

  def changeset(message, attrs) do
    message
    |> cast(attrs, [:name, :email, :subject, :message])
    |> validate_required([:name, :email, :subject, :message])
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+$/, message: "must be a valid email address")
    |> validate_length(:name, max: 100)
    |> validate_length(:email, max: 160)
    |> validate_length(:subject, max: 160)
    |> validate_length(:message, min: 10, max: 5_000)
  end
end
