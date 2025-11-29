defmodule PaymentServices.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      PaymentServices.PaymentSupervisor,
      PaymentServicesWeb.Telemetry,
      PaymentServices.Repo,
      {Ecto.Migrator,
       repos: Application.fetch_env!(:payment_services, :ecto_repos), skip: skip_migrations?()},
      {DNSCluster, query: Application.get_env(:payment_services, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: PaymentServices.PubSub},
      {Registry, keys: :unique, name: PaymentServices.PaymentRegistry},
      {Task.Supervisor, name: PaymentServices.TaskSupervisor},
      # Start a worker by calling: PaymentServices.Worker.start_link(arg)
      # {PaymentServices.Worker, arg},
      PaymentServices.PaymentSweeper,
      # Start to serve requests, typically the last entry
      PaymentServicesWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PaymentServices.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PaymentServicesWeb.Endpoint.config_change(changed, removed)
    :ok
  end

  defp skip_migrations?() do
    # By default, sqlite migrations are run when using a release
    System.get_env("RELEASE_NAME") == nil
  end
end
