defmodule PaymentServices.Repo.Migrations.CreatePayments do
  use Ecto.Migration

  def change do
    create table(:payments) do
      add :cost, :float
      add :status, :string
      add :reference, :string

      timestamps(type: :utc_datetime)
    end
  end
end
