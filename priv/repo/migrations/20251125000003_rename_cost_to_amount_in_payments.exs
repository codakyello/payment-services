defmodule PaymentServices.Repo.Migrations.RenameCostToAmountInPayments do
  use Ecto.Migration

  def change do
    rename table(:payments), :cost, to: :amount
  end
end
