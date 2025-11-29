defmodule PaymentServicesWeb.AuthController do
  use PaymentServicesWeb, :controller
  alias PaymentServices.Accounts
  alias PaymentServices.Accounts.User
  action_fallback PaymentServicesWeb.FallbackController


 def login(conn, params) do
  email = Map.get(params, "email")
  password = Map.get(params, "password")

  if is_nil(email) or is_nil(password) do
    conn
    |> put_status(:unprocessable_entity)
    |> render(:login, message: "Email and password are required")
  else
    with {:ok, %User{} = _user, token} <- Accounts.get_user_by_email_and_password(email, password) do
      conn
      |> put_status(:ok)
      |> render(:login, message: "Login successful", token: token)
    else
      # my error message
      {:error, message} ->
        conn
        |> put_status(:unauthorized)
        |> render(:login, message: message)
    end
  end
end
def signup(conn, params) do

    with {:ok, %User{} = _user, token} <-
           Accounts.register_user(params) do
      conn
      |> put_status(:created)
      |> render(:signup, message: "User signed up successfully", token: token)

    else
      {:error, %Ecto.Changeset{} = changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> render(:signup, changeset: changeset)
    end
  end
end
