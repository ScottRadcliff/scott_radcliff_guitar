defmodule ScottRadcliffGuitar.Content.Article do
  use Ecto.Schema
  import Ecto.Changeset

  schema "articles" do
    field :title, :string
    field :slug, :string
    field :body, :string        # markdown
    field :status, Ecto.Enum, values: [:draft, :published]
    field :published_at, :utc_datetime

    timestamps()
  end

  @doc false
  def changeset(article, attrs) do
    article
    |> cast(attrs, [:title, :body, :status])
    |> maybe_put_slug()
    |> validate_required([:title, :body])
  end

  defp maybe_put_slug(changeset) do
    if title = get_change(changeset, :title) do
      put_change(changeset, :slug, Slug.slugify(title))
    else
      changeset
    end
  end

end




