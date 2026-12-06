defmodule Users do
  def adults(users), do: for(%{age: a} = u <- users, a >= 18, do: u.name)
  def by_initial(users), do: users |> Enum.group_by(&String.slice(&1.name, 0, 1)) |> Map.new(fn {k, v} -> {k, length(v)} end)
  def oldest(users), do: users |> Enum.sort_by(& &1.age, :desc) |> hd()
end

defmodule SweepUsers do
  def main do
    users = [%{name: "ann", age: 31}, %{name: "bob", age: 12}, %{name: "amy", age: 22}]
    IO.inspect(Users.adults(users))
    IO.inspect(Users.by_initial(users) |> Enum.sort())
    IO.inspect(Users.oldest(users).name)
  end
end

SweepUsers.main()
