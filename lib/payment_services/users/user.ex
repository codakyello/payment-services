defmodule PaymentServices.Users.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :email, :string
    field :password, :string
    field :password_confirmation, :string, virtual: true

    timestamps(type: :utc_datetime)
  end

  @doc false

  # This is like a schema validator for the user model like in node.js
  # only difference is that we are calling it manually in node.js express calls it before the model is saved.
#   def changeset(user, attrs) do
#     user
#     |> cast(attrs, [:email, :password, :password_confirmation])
#     |> validate_required([:email, :password, :password_confirmation])
#     |> validate_confirmation(:password, message: "Passwords do not match")
#     |> validate_format(:email, ~r/@/, message: "Invalid email format")
#     |> validate_length(:password, min: 8, message: "Password must be at least 8 characters long")
#     |> unique_constraint(:email, message: "Email already exists")
#     |> hash_password()
#   end

#   defp hash_password(%Ecto.Changeset{valid?: true, changes: %{password: pw}} = cs) do
#     put_change(cs, :password, Argon2.hash_pwd_salt(pw))
#   end
#   defp hash_password(cs), do: cs

def email_changeset(user, attrs, opts) do
  user
  |> cast(attrs, [:email])
  |> validate_email(opts)
end

def password_changeset(user, attrs) do
  user
  |> cast(attrs, [:password, :password_confirmation])
  |> validate_password()
end

defp validate_email(changeset, opts) do
#  return the changeset
changeset
|> validate_required([:email])
|> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+$/,
        message: "must have the @ sign and no spaces"
        )
|> validate_length(:email, max: 160)

if Keyword.get(opts, :validate_unique, true) do
  changeset
  |> unsafe_validate_unique(:email, PaymentServices.Repo)
  |> unique_constraint(:email)
  |> validate_email_changed()
else
  changeset
end
end

defp validate_password(changeset) do
  changeset
  |> validate_confirmation(:password, message: "the passwords do not match")
  |> validate_required([:password])
  |> validate_length(:password, min: 8, max: 72)
  |> hash_password()
end

defp hash_password(changeset) do
  password = get_change(changeset, :password)
  if password && changeset.valid? do
    changeset
    |> validate_length(:password, max: 72, count: :bytes)
    |> put_change(:password, Bcrypt.hash_pwd_salt(password))
  else
    changeset
  end
end


defp validate_email_changed(changeset) do
  if get_field(changeset, :email) && get_change(changeset, :email) == nil do
    add_error(changeset, :email, "did not change")
  else
    changeset
  end
end
end
