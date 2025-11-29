defmodule PaymentServicesWeb.UserSessionHTML do
  use PaymentServicesWeb, :html

  embed_templates "user_session_html/*"

  defp local_mail_adapter? do
    Application.get_env(:payment_services, PaymentServices.Mailer)[:adapter] == Swoosh.Adapters.Local
  end
end
