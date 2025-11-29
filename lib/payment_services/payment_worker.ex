defmodule PaymentServices.Workers do
  use GenServer, restart: :transient

  @default_max_attempts 100
  @default_retry_ms 10_000
  alias PaymentServices.Payments

  # Start an anonymous worker for a given payment reference


  def start_link(reference) when is_binary(reference) do
    GenServer.start_link(__MODULE__, reference, name: {:via, Registry, {PaymentServices.PaymentRegistry, reference}})
  end

  def init(reference) when is_binary(reference) do
    state = %{
      reference: reference,
      attempts: 0,
      max_attempts: @default_max_attempts,
      retry_ms: @default_retry_ms
    }

    Process.send_after(self(), :verify, 0)
    {:ok, state}
  end

  def handle_info(:verify, state) do
    run_verification(state)
  end

  defp run_verification(%{reference: reference, attempts: attempts, max_attempts: max, retry_ms: retry_ms} = state) do
    case perform_verification(reference) do
      :ok ->
        IO.inspect("payment verified")
        {:stop, :normal, %{state | attempts: attempts + 1}}

      {:halt, reason} ->
        IO.inspect(reason, label: "payment verification failed")
        {:stop, :normal, %{state | attempts: attempts + 1}}

      {:retry} ->
        # if attempts + 1 >= max do
        #   IO.inspect("max attempts reached")
        #   {:stop, :normal, %{state | attempts: attempts + 1}}
        # else
          IO.inspect("retrying payment verification")
          Process.send_after(self(), :verify, retry_ms)
          {:noreply, %{state | attempts: attempts + 1}}
    end
  end

  defp perform_verification(reference) do
    req =
      Req.new(
        base_url: "https://api.paystack.co",
        headers: [
          {"accept", "application/json"},
          {"authorization", "Bearer #{paystack_secret_key()}"}
        ]
      )

    case Req.get(req, url: "/transaction/verify/#{reference}") do
      {:ok, %Req.Response{status: 200, body: %{"status" => true, "data" => %{"status" => "success"}}}} ->
        case Payments.get_payment_by_reference(reference) do
          %Payments.Payment{status: "pending"} = payment ->
            Payments.update_payment(payment, %{status: "completed"})
            :ok

          _ ->
            {:halt, "payment not pending"}
        end

      {:ok, %Req.Response{status: 400, body: %{"status" => false}}} ->
        case Payments.get_payment_by_reference(reference) do
          %Payments.Payment{status: "pending"} = payment ->
            Payments.update_payment(payment, %{status: "failed"})
            {:halt, "transaction does not exist"}

          _ ->
            {:halt, "transaction does not exist"}
        end

      {:ok, %Req.Response{status: 200, body: %{"status" => _, "data" => %{"status" => _}}}} ->
        {:retry}

      # {:ok, %Req.Response{status: 400}} ->
      #   case Payments.get_payment_by_reference(reference) do
      #     %Payments.Payment{status: "pending"} = payment ->
      #       Payments.update_payment(payment, %{status: "failed"})
      #       {:halt, "payment verification failed (400 Bad Request)"}

      #     _ ->
      #       {:halt, "payment verification failed (400 Bad Request)"}
      #   end

      {:ok, %Req.Response{status: code}} ->
        IO.inspect(code, label: "Paystack API HTTP Error")
        {:retry}

      {:error, reason} ->
        IO.inspect(reason, label: "Network Error")
        {:retry}
    end
  end

  defp paystack_secret_key do
    Application.get_env(:payment_services, :paystack_secret_key) ||
      raise "PAYSTACK_SECRET_KEY is not configured (env PAYSTACK_SECRET_KEY)"
  end
end
