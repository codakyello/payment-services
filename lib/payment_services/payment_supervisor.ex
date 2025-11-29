defmodule PaymentServices.PaymentSupervisor do
  use Supervisor

  def start_link(_args) do
    Supervisor.start_link(__MODULE__, :ok, name: :payment_supervisor)
  end

  def init(_opts) do
    children = [
{ DynamicSupervisor, name: :dynamic_payment_sup}
    ]
    Supervisor.init(children, strategy: :one_for_one)
  end

  def start_payment_worker(reference) do
    DynamicSupervisor.start_child(:dynamic_payment_sup, {PaymentServices.Workers, reference})
  end
end
