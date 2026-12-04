defmodule ScottRadcliffGuitar.Contact.LessonInquiry do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key false
  embedded_schema do
    field :first_name, :string
    field :last_name, :string
    field :email, :string
    field :details, :string
  end

  def changeset(inquiry, attrs) do
    inquiry
    |> cast(attrs, [:first_name, :last_name, :email, :details])
    |> validate_required([:first_name, :last_name, :email])
    |> validate_length(:first_name, max: 49)
    |> validate_length(:last_name, max: 50)
    |> validate_length(:email, max: 160)
    |> validate_length(:details, max: 2_000)
    |> validate_format(:email, ~r/^[^\s]+@[^\s]+$/, message: "must be a valid email address")
  end
end
