defmodule ScottRadcliffGuitar.Content.Article do
  use Ecto.Schema
  import Ecto.Changeset

  schema "articles" do
    field :title, :string
    field :slug, :string
    field :body, :string
    field :status, Ecto.Enum, values: [:draft, :published], default: :draft
    field :published_at, :utc_datetime

    timestamps()
  end

  @doc false
  def changeset(article, attrs) do
    article
    |> cast(attrs, [:title, :body, :status, :published_at])
    |> maybe_put_slug()
    |> maybe_put_published_at()
    |> validate_required([:title, :body, :status])
    |> validate_length(:title, max: 160)
    |> unique_constraint(:slug)
  end

  defp maybe_put_slug(changeset) do
    if title = get_change(changeset, :title) do
      put_change(changeset, :slug, Slug.slugify(title))
    else
      changeset
    end
  end

  defp maybe_put_published_at(changeset) do
    case {get_field(changeset, :status), get_field(changeset, :published_at)} do
      {:published, nil} -> put_change(changeset, :published_at, DateTime.utc_now(:second))
      {:draft, _published_at} -> put_change(changeset, :published_at, nil)
      _ -> changeset
    end
  end
end
