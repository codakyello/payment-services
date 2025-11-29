# lib/payment_services_web/plugs/authorize.ex
defmodule PaymentServicesWeb.Plugs.Authorize do
  import Plug.Conn

  def init(opts), do: opts

  def call(conn, roles) do
    allowed_roles = List.wrap(roles)

    case conn.assigns[:user] do
      %{role: role} ->
        if role in allowed_roles do
          conn
        else
          conn |> send_resp(:forbidden, "") |> halt()
        end
      _ ->
        conn |> send_resp(:forbidden, "") |> halt()
    end
  end
end
