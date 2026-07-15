defmodule ScottRadcliffGuitarWeb.AdminController do
  use ScottRadcliffGuitarWeb, :controller

  def index(conn, _params), do: render(conn, :index)
end
