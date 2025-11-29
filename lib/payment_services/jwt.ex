defmodule PaymentServices.JWT do
  defp signer do
    Application.fetch_env!(:payment_services, :jwt_signer)
  end

  def generate(%{user_id: id, issued_at: now}) do
    claims = %{"sub" => id, "iat" => now, "exp" => expires_in(3600)}

    case Joken.encode_and_sign(claims, signer()) do
      {:ok, token, _claims} -> {:ok, token}
      {:error, reason} -> {:error, reason}
    end
  end


  @spec verify(binary()) :: {:error, atom() | keyword()} | {:ok, %{optional(binary()) => any()}}
  def verify(token) do
    Joken.verify_and_validate(%{}, token, signer())
  end

  defp expires_in(seconds) do
    DateTime.utc_now() |> DateTime.add(seconds, :second) |> DateTime.to_unix()
  end
end
