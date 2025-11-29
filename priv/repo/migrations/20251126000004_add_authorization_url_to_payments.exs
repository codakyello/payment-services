defmodule PaymentServices.Repo.Migrations.AddAuthorizationUrlToPayments do
  use Ecto.Migration

  def change do
    alter table(:payments) do
      add :authorization_url, :string
    end
  end
end
