defmodule PaymentServices.Payments.Payment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "payments" do
    field :amount, :float
    field :status, :string
    field :reference, :string
    field :authorization_url, :string
    belongs_to :user, PaymentServices.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  #this is the required changeset for the payment model
  def changeset(payment, attrs) do
    payment
    |> cast(attrs, [:amount, :status, :reference, :user_id, :authorization_url])
    # default status only when not provided
    |> maybe_put_default_status()
    |> foreign_key_constraint(:user_id)
    |> validate_required([:amount, :status, :reference, :user_id])
  end

  def authorization_url_changeset(payment, attrs) do
    payment
    |> cast(attrs, [:authorization_url])
    |> validate_required([:authorization_url])
  end

  # def amount_changeset(payment, attrs) do
  #   payment
  #   |> cast(attrs, [:amount])
  #   |> validate_required([:amount])
  # end

  # def status_changeset(payment, attrs) do
  #   payment
  #   |> cast(attrs, [:status])
  #   |> maybe_put_default_status()
  #   |> validate_required([:status])
  # end

  # def reference_changeset(payment, attrs) do
  #   payment
  #   |> cast(attrs, [:reference])
  #   |> validate_required([:reference])
  # end

  # def user_id_changeset(payment, attrs) do
  #   payment
  #   |> cast(attrs, [:user_id])
  #   |> validate_required([:user_id])
  # end



  defp maybe_put_default_status(%Ecto.Changeset{changes: %{status: _status}} = changeset), do: changeset
  defp maybe_put_default_status(changeset), do: change(changeset, status: "draft")
end
