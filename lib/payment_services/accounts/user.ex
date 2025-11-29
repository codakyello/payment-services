defmodule PaymentServices.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :email, :string
    field :password, :string
    field :password_confirmation, :string, virtual: true
    field :last_token_issued_at, :utc_datetime
    field :role, :string
    has_many :payments, PaymentServices.Payments.Payment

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

def correct_password(user, password) when is_binary(password) and byte_size(password) > 0 do
  Bcrypt.verify_pass(password, user.password)
end

def valid_password(_, _) do
  Bcrypt.no_user_verify()
  false
end

def role_changeset(user, attrs) do
  user
  |> cast(attrs, [:role])
  |> validate_role()
end

defp validate_role(changeset) do
  changeset
  |> validate_required([:role])
  |> validate_inclusion(:role, ["admin", "user"])
end

  def last_token_issued_at_changeset(user, datetime) do
    truncated = DateTime.truncate(datetime, :second)
    change(user, last_token_issued_at: truncated)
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



# defmodule PaymentServices.Accounts.User do
#   use Ecto.Schema
#   import Ecto.Changeset

#   schema "users" do
#     field :email, :string
#     field :password, :string, virtual: true, redact: true
#     field :hashed_password, :string, redact: true
#     field :confirmed_at, :utc_datetime
#     field :authenticated_at, :utc_datetime, virtual: true

#     timestamps(type: :utc_datetime)
#   end

#   @doc """
#   A user changeset for registering or changing the email.

#   It requires the email to change otherwise an error is added.

#   ## Options

#     * `:validate_unique` - Set to false if you don't want to validate the
#       uniqueness of the email, useful when displaying live validations.
#       Defaults to `true`.
#   """

#   # validation for email
#   def email_changeset(user, attrs, opts \\ []) do
#     user
#     |> cast(attrs, [:email])
#     |> validate_email(opts)
#   end

#   defp validate_email(changeset, opts) do
#     changeset =
#       changeset
#       |> validate_required([:email])
#       |> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+$/,
#         message: "must have the @ sign and no spaces"
#       )
#       |> validate_length(:email, max: 160)

#     if Keyword.get(opts, :validate_unique, true) do
#       changeset
#       |> unsafe_validate_unique(:email, PaymentServices.Repo)
#       |> unique_constraint(:email)
#       |> validate_email_changed()
#     else
#       changeset
#     end
#   end

#   defp validate_email_changed(changeset) do
#     if get_field(changeset, :email) && get_change(changeset, :email) == nil do
#       add_error(changeset, :email, "did not change")
#     else
#       changeset
#     end
#   end

#   @doc """
#   A user changeset for changing the password.

#   It is important to validate the length of the password, as long passwords may
#   be very expensive to hash for certain algorithms.

#   ## Options

#     * `:hash_password` - Hashes the password so it can be stored securely
#       in the database and ensures the password field is cleared to prevent
#       leaks in the logs. If password hashing is not needed and clearing the
#       password field is not desired (like when using this changeset for
#       validations on a LiveView form), this option can be set to `false`.
#       Defaults to `true`.
#   """
#   def password_changeset(user, attrs, opts \\ []) do
#     user
#     |> cast(attrs, [:password])
#     |> validate_confirmation(:password, message: "does not match password")
#     |> validate_password(opts)
#   end

#   defp validate_password(changeset, opts) do
#     changeset
#     |> validate_required([:password])
#     |> validate_length(:password, min: 12, max: 72)
#     # Examples of additional password validation:
#     # |> validate_format(:password, ~r/[a-z]/, message: "at least one lower case character")
#     # |> validate_format(:password, ~r/[A-Z]/, message: "at least one upper case character")
#     # |> validate_format(:password, ~r/[!?@#$%^&*_0-9]/, message: "at least one digit or punctuation character")
#     |> maybe_hash_password(opts)
#   end

#   defp maybe_hash_password(changeset, opts) do
#     hash_password? = Keyword.get(opts, :hash_password, true)
#     password = get_change(changeset, :password)

#     if hash_password? && password && changeset.valid? do
#       changeset
#       # If using Bcrypt, then further validate it is at most 72 bytes long
#       |> validate_length(:password, max: 72, count: :bytes)
#       # Hashing could be done with `Ecto.Changeset.prepare_changes/2`, but that
#       # would keep the database transaction open longer and hurt performance.
#       |> put_change(:hashed_password, Bcrypt.hash_pwd_salt(password))
#       |> delete_change(:password)
#     else
#       changeset
#     end
#   end

#   @doc """
#   Confirms the account by setting `confirmed_at`.
#   """
#   def confirm_changeset(user) do
#     now = DateTime.utc_now(:second)
#     change(user, confirmed_at: now)
#   end

#   @doc """
#   Verifies the password.

#   If there is no user or the user doesn't have a password, we call
#   `Bcrypt.no_user_verify/0` to avoid timing attacks.
#   """
#   def valid_password?(%PaymentServices.Accounts.User{password: password}, candidatePassword)
#       when is_binary(password) and byte_size(candidatePassword) > 0 do
#     Bcrypt.verify_pass(password, candidatePassword)
#   end

#   def valid_password?(_, _) do
#     Bcrypt.no_user_verify()
#     false
#   end
# end
