defmodule PaymentServicesWeb.UserJSON do
  alias PaymentServices.Accounts.User

  @doc """
  Renders a list of users.
  """
  def me(%{user: user}) do
    %{data: data(user)}
  end

  def index(%{users: users}) do
    %{data: for(user <- users, do: data(user))}
  end

  @doc """
  Renders a single user.
  """
  def show(%{user: user}) do
    %{data: data(user)}
  end

  defp data(%User{} = user) do
    payments =
      case user.payments do
        %Ecto.Association.NotLoaded{} -> []
        list when is_list(list) ->
          for p <- list do
            %{
              id: p.id,
              amount: p.amount,
              status: p.status,
              reference: p.reference,
              inserted_at: p.inserted_at,
              updated_at: p.updated_at
            }
          end
      end

    %{
      id: user.id,
      email: user.email,
      role: user.role,
      payments: payments
    }
  end
end
