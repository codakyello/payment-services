defmodule PaymentServices.PaymentsFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `PaymentServices.Payments` context.
  """

  @doc """
  Generate a payment.
  """
  def payment_fixture(attrs \\ %{}) do
    {:ok, payment} =
      attrs
      |> Enum.into(%{
        cost: 120.5,
        reference: "some reference",
        status: "some status"
      })
      |> PaymentServices.Payments.create_payment()

    payment
  end
end
