defmodule PaymentServicesWeb.Plugs.JWTAuth do
  import Plug.Conn
  alias PaymentServices.{Accounts, JWT}

  def init(opts), do: opts

  def call(conn, _opts) do
    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         {:ok, %{"sub" => user_id, "iat" => iat}} <- JWT.verify(token),
         %Accounts.User{last_token_issued_at: last} = user <- Accounts.get_user(user_id),
         true <- token_fresh?(iat, last) do
          assign(conn, :user, user)
    else
      _ ->
        conn
        |> send_resp(:unauthorized, "")
        |> halt()
    end
  end

defp token_fresh?(iat, nil), do: true
defp token_fresh?(iat, %DateTime{} = last) do
  DateTime.compare(DateTime.from_unix!(iat), last) in [:eq, :gt]
end
end
