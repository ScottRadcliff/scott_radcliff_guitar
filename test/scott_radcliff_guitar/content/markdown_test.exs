defmodule ScottRadcliffGuitar.Content.MarkdownTest do
  use ExUnit.Case, async: true

  alias ScottRadcliffGuitar.Content.Markdown

  test "renders Markdown while sanitizing unsafe HTML and links" do
    rendered =
      Markdown.to_html("""
      # Safe

      <script>alert("unsafe")</script>

      [unsafe link](javascript:alert("unsafe"))
      """)
      |> Phoenix.HTML.Safe.to_iodata()
      |> IO.iodata_to_binary()

    assert rendered =~ "<h1>Safe</h1>"
    refute rendered =~ "<script"
    refute rendered =~ "javascript:"
  end
end
