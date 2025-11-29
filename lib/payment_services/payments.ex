defmodule PaymentServices.Payments do
  @moduledoc """
  The Payments context.
  """

  import Ecto.Query, warn: false
  alias PaymentServices.Repo

  alias PaymentServices.Payments.Payment

  @doc """
  Returns the list of payments.

  ## Examples

      iex> list_payments()
      [%Payment{}, ...]

  """
  def list_payments do
    Payment
    |> Repo.all()
    |> Repo.preload(:user)
  end

  def list_stuck_pending_payments(minutes_ago \\ 5) do
    cutoff_time = DateTime.add(DateTime.utc_now(), -minutes_ago, :minute)

    payment = Payment
    |> where([p], p.status == "pending" and p.updated_at < ^cutoff_time)
    |> Repo.all()

    IO.inspect(payment, label: "stuck pending payments")
    payment
  end

  @doc """
  Gets a single payment.

  Raises `Ecto.NoResultsError` if the Payment does not exist.

  ## Examples

      iex> get_payment!(123)
      %Payment{}

      iex> get_payment!(456)
      ** (Ecto.NoResultsError)

  """
  def get_payment(id)
   do
    Repo.get(Payment, id)
    |> Repo.preload(:user)
  end

  def get_payment_by_reference(reference) do
    Payment
    |> Repo.get_by(reference: reference)
    |> Repo.preload(:user)
  end

  @doc """
  Creates a payment.

  ## Examples

      iex> create_payment(%{field: value})
      {:ok, %Payment{}}

      iex> create_payment(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_payment(attrs) do
    reference = Ecto.UUID.generate()
    attrs = Map.put(attrs, "reference", reference)

    with {:ok, %Payment{} = payment} <-
           %Payment{}
           |> Payment.changeset(attrs)
           |> Repo.insert() do
      case initiate_payment(attrs) do
        {:ok, %{"data" => %{"authorization_url" => authorization_url}} = body} ->
          case payment
          |> Payment.changeset(%{status: "pending"})
          |> Payment.authorization_url_changeset(%{authorization_url: authorization_url})
          |> Repo.update() do
            {:ok, updated} ->
              # kick off an unsupervised worker to verify this payment
              PaymentServices.PaymentSupervisor.start_payment_worker(reference)
              {:ok, updated, body}
            {:error, changeset} -> {:error, changeset}
          end

        {:error, body} ->
          _ = payment |> Payment.changeset(%{status: "failed"}) |> Repo.update()
          {:error, body}
      end
    end
  end

  def initiate_payment(attrs) do
    req =
      Req.new(
        base_url: "https://api.paystack.co",
        headers: [
          {"accept", "application/json"},
          {"authorization", "Bearer #{paystack_secret_key()}"}
        ]
      )

    case Req.post(req, url: "/transaction/initialize", json: attrs) do
      {:ok, %Req.Response{status: 200, body: body}} ->
        {:ok, body}

      {:ok, %Req.Response{status: _status, body: body}} ->
        {:error, body}

      {:error, %Req.TransportError{} = err} ->
        {:error, err}

      {:error, reason} ->
        {:error, reason}
    end

  end

  defp paystack_secret_key do
    Application.get_env(:payment_services, :paystack_secret_key) ||
      raise "PAYSTACK_SECRET_KEY is not configured (env PAYSTACK_SECRET_KEY)"
  end

  # defp verify_payment(%Payment{} = payment) do
  #   req =
  #     Req.new(
  #       base_url: "https://api.paystack.co",
  #       headers: [
  #         {"accept", "application/json"},
  #         {"authorization", "Bearer #{paystack_secret_key()}"}
  #       ]
  #     )

  #   result =
  #     case Req.get(req, url: "/transaction/verify/#{payment.reference}") do
  #       {:ok, %Req.Response{status: 200, body: %{"status" => true, "data" => %{"status" => "success"}}}} ->
  #         Repo.update(Payment.changeset(payment, %{status: "completed"}))

  #       {:ok, %Req.Response{status: 200, body: %{"status" => _}}} ->
  #         Repo.update(Payment.changeset(payment, %{status: "failed"}))

  #       {:ok, %Req.Response{status: _code}} ->
  #         Repo.update(Payment.changeset(payment, %{status: "failed"}))

  #       {:error, reason} ->
  #         {:error, reason}
  #     end

  #   result
  # end

  @doc """
  Updates a payment.

  ## Examples

      iex> update_payment(payment, %{field: new_value})
      {:ok, %Payment{}}

      iex> update_payment(payment, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_payment(%Payment{} = payment, attrs) do
    payment
    |> Payment.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a payment.

  ## Examples

      iex> delete_payment(payment)
      {:ok, %Payment{}}

      iex> delete_payment(payment)
      {:error, %Ecto.Changeset{}}

  """
  def delete_payment(%Payment{} = payment) do
    Repo.delete(payment)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking payment changes.

  ## Examples

      iex> change_payment(payment)
      %Ecto.Changeset{data: %Payment{}}

  """
  def change_payment(%Payment{} = payment, attrs \\ %{}) do
    Payment.changeset(payment, attrs)
  end
end
