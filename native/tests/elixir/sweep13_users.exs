defmodule Users do
  def by_age(users), do: Enum.sort_by(users, & &1.age)
  def names(users), do: Enum.map(users, & &1.name)
  def adults(users), do: Enum.filter(users, &(&1.age >= 18))
  def avg_age(users), do: Enum.sum(Enum.map(users, & &1.age)) / length(users)
end

defmodule Sweep13Users do
  def main do
    us = [%{name: "a", age: 30}, %{name: "b", age: 12}, %{name: "c", age: 22}]
    IO.inspect(us |> Users.by_age() |> Users.names())
    IO.inspect(us |> Users.adults() |> Users.names())
    IO.inspect(Users.avg_age(us))
  end
end

Sweep13Users.main()
