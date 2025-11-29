defmodule PaymentServicesWeb.PageController do
  use PaymentServicesWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
