defmodule PaymentServices.Repo.Migrations.AddLastTokenIssuedAtToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add :last_token_issued_at, :utc_datetime
    end
  end
end
