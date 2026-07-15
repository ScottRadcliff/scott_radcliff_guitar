defmodule ScottRadcliffGuitar.Content do
  @moduledoc """
  The Content context.
  """

  import Ecto.Query, warn: false
  alias ScottRadcliffGuitar.Repo

  alias ScottRadcliffGuitar.Content.Article

  @doc """
  Lists all published articles
  """
  def list_published_articles do
    now = DateTime.utc_now()

    from(a in Article,
      where: a.status == :published and a.published_at <= ^now,
      order_by: [desc: a.published_at]
    )
    |> Repo.all()
  end

  # Admin / internal
  def list_all_articles do
    Article
    |> order_by([a], desc: a.updated_at)
    |> Repo.all()
  end

  @doc """
  Fetch an article by slug. Raises if not found.
  Includes drafts.
  """
  def get_article_by_slug!(slug) do
    Article
    |> where([a], a.slug == ^slug)
    |> Repo.one!()
  end

  @doc """
  Fetch a published article by slug. Raises if not found.
  """
  def get_published_article_by_slug!(slug) do
    now = DateTime.utc_now()

    Article
    |> where([a], a.status == :published and a.published_at <= ^now and a.slug == ^slug)
    |> Repo.one!()
  end

  def publish_article(%Article{} = article) do
    article
    |> Article.changeset(%{
      status: :published,
      published_at: DateTime.utc_now()
    })
    |> Repo.update()
  end

  @doc """
  Returns the list of articles.

  ## Examples

      iex> list_articles()
      [%Article{}, ...]

  """
  def list_articles do
    Repo.all(Article)
  end

  @doc """
  Gets a single article.

  Raises `Ecto.NoResultsError` if the Article does not exist.

  ## Examples

      iex> get_article!(123)
      %Article{}

      iex> get_article!(456)
      ** (Ecto.NoResultsError)

  """
  def get_article!(id), do: Repo.get!(Article, id)

  @doc """
  Creates a article.

  ## Examples

      iex> create_article(%{field: value})
      {:ok, %Article{}}

      iex> create_article(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_article(attrs \\ %{}) do
    %Article{}
    |> Article.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a article.

  ## Examples

      iex> update_article(article, %{field: new_value})
      {:ok, %Article{}}

      iex> update_article(article, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_article(%Article{} = article, attrs) do
    article
    |> Article.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a article.

  ## Examples

      iex> delete_article(article)
      {:ok, %Article{}}

      iex> delete_article(article)
      {:error, %Ecto.Changeset{}}

  """
  def delete_article(%Article{} = article) do
    Repo.delete(article)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking article changes.

  ## Examples

      iex> change_article(article)
      %Ecto.Changeset{data: %Article{}}

  """
  def change_article(%Article{} = article, attrs \\ %{}) do
    Article.changeset(article, attrs)
  end
end
