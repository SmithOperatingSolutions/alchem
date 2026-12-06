defmodule User do
  defstruct [:name, :age, active: true]
end

defmodule SweepStructs do
  def main do
    users = [%User{name: "ann", age: 31}, %User{name: "bob", age: 17, active: false}]
    adults = Enum.filter(users, fn u -> u.age >= 18 end)
    IO.inspect(Enum.map(adults, & &1.name))
    IO.inspect(Enum.group_by(users, & &1.active, & &1.name))
    IO.inspect(Enum.sort_by(users, & &1.age) |> Enum.map(& &1.name))
    by_name = Map.new(users, fn u -> {u.name, u} end)
    IO.inspect(by_name["ann"].age)
    IO.inspect(Enum.find(users, &(&1.name == "zed")))
    IO.inspect(%{hd(users) | age: 32})
  end
end

SweepStructs.main()
