defmodule Auth do
  @users %{"ann" => "secret", "bob" => "hunter2"}
  def login(user, pass) do
    case Map.fetch(@users, user) do
      {:ok, ^pass} -> {:ok, user}
      {:ok, _} -> {:error, :bad_password}
      :error -> {:error, :no_user}
    end
  end
end

defmodule SweepAuth do
  def main do
    IO.inspect(Auth.login("ann", "secret"))
    IO.inspect(Auth.login("ann", "nope"))
    IO.inspect(Auth.login("zed", "x"))
  end
end

SweepAuth.main()
