defmodule PaymentServices.Repo do
  use Ecto.Repo,
    otp_app: :payment_services,
    adapter: Ecto.Adapters.SQLite3
end
