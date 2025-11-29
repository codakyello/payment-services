defmodule PaymentServicesWeb.PaymentJSON do
  alias PaymentServices.Payments.Payment

  @doc """
  Renders a list of payments.
  """
  def index(%{payments: payments}) do
    %{data: for(payment <- payments, do: data(payment))}
  end

  @doc """
  Renders a single payment.
  """
  def show(%{payment: payment}) do
    %{data: data(payment)}
  end


  def error(%{message: message}) do
    %{error: message}
  end

  def error(%{changeset: changeset}) do
    errors =
      Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
        Enum.reduce(opts, msg, fn {key, value}, acc ->
          String.replace(acc, "%{#{key}}", to_string(value))
        end)
      end)

    %{errors: errors}
  end

  defp data(%Payment{} = payment) do
    %{
      id: payment.id,
      user_id: payment.user_id,
      amount: payment.amount,
      status: payment.status,
      reference: payment.reference,
      authorization_url: payment.authorization_url
    }
  end
end
