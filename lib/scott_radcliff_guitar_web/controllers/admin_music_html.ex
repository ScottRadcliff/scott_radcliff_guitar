defmodule ScottRadcliffGuitarWeb.AdminMusicHTML do
  use ScottRadcliffGuitarWeb, :html

  embed_templates "admin_music_html/*"

  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def music_form(assigns)
end
