defmodule PaymentServices.PaymentSweeper do
  use GenServer

  alias PaymentServices.Payments
  alias PaymentServices.PaymentSupervisor

  # Run every 5 minutes
  @interval :timer.minutes(5)

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  def init(state) do
    # Schedule the first run
    # schedule_sweep()
    Process.send_after(self(), :sweep, 0) # run immediately
    {:ok, state}
  end

  def handle_info(:sweep, state) do
    run_sweep()
    Process.send_after(self(), :sweep, @interval)
    {:noreply, state}
  end

  defp run_sweep do
    # Find payments that have been pending for more than 5 minutes
    stuck_payments = Payments.list_stuck_pending_payments(5)

    if length(stuck_payments) > 0 do
      IO.inspect(length(stuck_payments), label: "Found stuck payments")
    end

    Enum.each(stuck_payments, fn payment ->
      IO.inspect(payment.reference, label: "Checking verification for payment")
      case PaymentSupervisor.start_payment_worker(payment.reference) do
        {:ok, _pid} -> IO.puts("Started new worker for #{payment.reference}")
        {:error, {:already_started, _pid}} -> IO.puts("Worker already running for #{payment.reference}")
        error -> IO.inspect(error, label: "Failed to start worker")
      end
    end)
  end
end
