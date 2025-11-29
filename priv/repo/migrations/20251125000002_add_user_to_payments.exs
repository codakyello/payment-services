defmodule PaymentServices.Repo.Migrations.AddUserToPayments do
  use Ecto.Migration

  def change do
    alter table(:payments) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
    end

    create index(:payments, [:user_id])
  end
end
