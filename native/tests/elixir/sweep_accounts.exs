defmodule MyApp.Accounts.User do
  defstruct [:name, :email, admin: false]
  def new(name, email), do: %__MODULE__{name: name, email: email}
end
defmodule MyApp.Accounts do
  alias MyApp.Accounts.User
  def register(users, name, email) do
    if Enum.any?(users, &(&1.email == email)) do
      {:error, :taken}
    else
      {:ok, [User.new(name, email) | users]}
    end
  end
  def admins(users), do: Enum.filter(users, & &1.admin)
end
defmodule SweepAccounts do
  alias MyApp.Accounts
  def main do
    {:ok, users} = Accounts.register([], "ann", "a@x")
    IO.inspect(Accounts.register(users, "bob", "a@x"))
    {:ok, users} = Accounts.register(users, "cy", "c@x")
    IO.inspect(length(users))
    IO.inspect(hd(users))
    IO.inspect(Accounts.admins(users))
    IO.inspect(MyApp.Accounts.User)
  end
end
SweepAccounts.main()
