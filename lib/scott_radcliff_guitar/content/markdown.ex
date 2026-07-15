defmodule ScottRadcliffGuitar.Content.Markdown do
  @moduledoc """
  Utilities for rendering Markdown content.
  """

  def to_html(markdown) when is_binary(markdown) do
    markdown
    |> MDEx.to_html!(
      render: [unsafe: true],
      sanitize: MDEx.Document.default_sanitize_options()
    )
    |> Phoenix.HTML.raw()
  end

  def to_html(_), do: ""
end
