defmodule PaymentServicesWeb.PaymentController do
  use PaymentServicesWeb, :controller
  plug PaymentServicesWeb.Plugs.Authorize, ["admin"] when action in [:index]

  alias PaymentServices.Payments
  alias PaymentServices.Payments.Payment

  action_fallback PaymentServicesWeb.FallbackController

  def index(conn, _params) do
    payments = Payments.list_payments()
    render(conn, :index, payments: payments)
  end

  def create(conn, params) do
    user_id = conn.assigns[:user].id
    params = Map.put(params, "user_id", user_id)

    with {:ok, %Payment{} = payment, %{"data" => %{"authorization_url" => authorization_url}} = _body} <-
           Payments.create_payment(params) do
      conn
      |> put_status(:created)
      |> put_resp_header("location", ~p"/api/payments/#{payment}")
      |> render(:show, payment: payment, authorization_url: authorization_url)
    else
      {:error, %Ecto.Changeset{} = changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> render(:error, changeset: changeset)

      {:error, reason} ->
        conn
        |> put_status(:bad_gateway)
        |> render(:error, message: inspect(reason))
    end
  end

  def show(conn, %{"id" => id}) do
    payment = Payments.get_payment(id)
    render(conn, :show, payment: payment)
  end

  def update(conn, %{"id" => id, "payment" => payment_params}) do
    payment = Payments.get_payment(id)

    with {:ok, %Payment{} = payment} <- Payments.update_payment(payment, payment_params) do
      render(conn, :show, payment: payment)
    end
  end

  def delete(conn, %{"id" => id}) do
    payment = Payments.get_payment(id)

    with {:ok, %Payment{}} <- Payments.delete_payment(payment) do
      send_resp(conn, :no_content, "")
    end
  end
end
