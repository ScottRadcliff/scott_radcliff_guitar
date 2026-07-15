defmodule ScottRadcliffGuitarWeb.ArticleLive.Form do
  use ScottRadcliffGuitarWeb, :live_view

  alias ScottRadcliffGuitar.Content
  alias ScottRadcliffGuitar.Content.Article

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    # Edit mode
    article = Content.get_article!(id)
    changeset = Content.change_article(article)

    {:ok, assign(socket, article: article, changeset: changeset, preview: "")}
  end

  def mount(_params, _session, socket) do
    # New article mode
    article = %Article{}
    changeset = Content.change_article(article)
    {:ok, assign(socket, article: article, changeset: changeset, preview: "")}
  end

  @impl true
  def handle_event("validate", %{"article" => params}, socket) do
    changeset =
      %Article{}
      |> Article.changeset(params)
      |> Map.put(:action, :validate)

    {:noreply, assign(socket, changeset: changeset)}
  end

  # @impl true
  # def handle_event("save", %{"article" => params}, socket) do
  #   save_article(socket, params)
  # end
  #
  # defp save_article(%{assigns: %{article: %Article{id: nil}}} = socket, params) do
  #   # Create new article
  #   case Content.create_article(params) do
  #     {:ok, article} ->
  #       {:noreply,
  #        socket
  #        |> put_flash(:info, "Article created")
  #        |> push_navigate(to: ~p"/admin/articles/#{article.slug}")}
  #
  #     {:error, %Ecto.Changeset{} = changeset} ->
  #       {:noreply, assign(socket, changeset: changeset)}
  #   end
  # end
  #
  # defp save_article(%{assigns: %{article: article}} = socket, params) do
  #   # Update existing article
  #   case Content.update_article(article, params) do
  #     {:ok, article} ->
  #       {:noreply,
  #        socket
  #        |> put_flash(:info, "Article updated")
  #        |> push_navigate(to: ~p"/admin/articles/#{article.slug}")}
  #
  #     {:error, %Ecto.Changeset{} = changeset} ->
  #       {:noreply, assign(socket, changeset: changeset)}
  #   end
  # end
end

