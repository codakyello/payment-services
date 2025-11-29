defmodule PaymentServicesWeb.UserController do
  use PaymentServicesWeb, :controller
  plug PaymentServicesWeb.Plugs.Authorize, ["user"] when action in [:me]
  alias PaymentServices.Accounts
  alias PaymentServices.Accounts.User

  def me(conn, _params) do
    user_id = conn.assigns[:user].id
    case Accounts.get_user(user_id) do
      %User{} = user ->
        render(conn, :me, user: user)
      nil ->
        conn
        |> put_status(:unprocessable_entity)
        |> render(:error, message: "User not found")
    end

  end
end
