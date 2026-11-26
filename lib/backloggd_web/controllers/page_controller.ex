defmodule BackloggdWeb.PageController do
  use BackloggdWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
