defmodule ScottRadcliffGuitarWeb.AdminArticleHTML do
  use ScottRadcliffGuitarWeb, :html

  embed_templates "admin_article_html/*"

  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def article_form(assigns)
end
