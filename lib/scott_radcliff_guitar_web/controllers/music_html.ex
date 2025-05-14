defmodule ScottRadcliffGuitarWeb.MusicHTML do
  use ScottRadcliffGuitarWeb, :html

  embed_templates "music_html/*"

  @doc """
  Renders a music form.
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def music_form(assigns)
end
