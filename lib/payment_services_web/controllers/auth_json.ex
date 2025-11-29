defmodule PaymentServicesWeb.AuthJSON do
  # alias PaymentServices.Users.User

  def login(%{message: message, token: token}) do
    %{message: message, token: token}
  end

  def login(%{message: message}) do
    %{message: message}
  end

  # def login(%{changeset: changeset}) do
  #   %{message: "User login failed",
  #     errors: Ecto.Changeset.traverse_errors(changeset, &PaymentServicesWeb.CoreComponents.translate_error/1)}
  # end



  def signup(%{changeset: changeset}) do
    %{message: "User creation failed",
      errors: Ecto.Changeset.traverse_errors(changeset, &PaymentServicesWeb.CoreComponents.translate_error/1)}
  end

  def signup(%{message: message, token: token}) do
    %{message: message, token: token}
  end
  end
