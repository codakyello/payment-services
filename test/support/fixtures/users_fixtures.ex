defmodule PaymentServices.UsersFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `PaymentServices.Users` context.
  """

  @doc """
  Generate a user.
  """
  def user_fixture(attrs \\ %{}) do
    {:ok, user} =
      attrs
      |> Enum.into(%{
        email: "some email",
        password: "some password"
      })
      |> PaymentServices.Users.create_user()

    user
  end
end
