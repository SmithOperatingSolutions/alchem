defmodule User do
  defstruct name: "ann", age: 3
end

defmodule TruthyOps do
  def find(users, name) do
    Enum.find(users, fn u -> u.name == name end)
  end

  def noisy(v) do
    IO.puts("ran #{v}")
    v
  end

  def main do
    m = %{a: 1}
    users = [%User{name: "ann", age: 3}, %User{name: "bo", age: 5}]
    # || over values that may be nil, and over values that never are
    IO.inspect(Map.get(m, :b) || 5)
    IO.inspect(Map.get(m, :a) || 5)
    IO.inspect(3 || noisy(4))
    IO.inspect("x" || "y")
    IO.inspect(nil || 4)
    IO.inspect(nil || false)
    IO.inspect(false || "z")
    IO.inspect(true || false)
    IO.inspect(false || true)
    # && over values that may be nil
    user = find(users, "bo")
    IO.inspect(user && user.age)
    missing = find(users, "cy")
    IO.inspect(missing && missing.age)
    IO.inspect(Map.get(m, :a) && 7)
    IO.inspect(Map.get(m, :b) && noisy(7))
    IO.inspect(3 && "three")
    IO.inspect(nil && noisy(1))
    IO.inspect(false && noisy(2))
    IO.inspect(true && false)
    IO.inspect(:ok && :done)
    # ! of any value
    IO.inspect(!Map.get(m, :b))
    IO.inspect(!Map.get(m, :a))
    IO.inspect(!3)
    IO.inspect(!"")
    IO.inspect(!nil)
    IO.inspect(!true)
    IO.inspect(!!user)
    # in conditions
    if user, do: IO.puts("found #{user.name}"), else: IO.puts("none")
    if missing, do: IO.puts("found"), else: IO.puts("none")
    if "text", do: IO.puts("strings are true")
    if Map.get(m, :a) && Map.get(m, :b) do IO.puts("both") else IO.puts("not both") end
    # piped and nested
    m |> Map.get(:c) |> then(&(&1 || 9)) |> IO.inspect()
    IO.inspect((Map.get(m, :b) || Map.get(m, :a)) || 0)
    IO.inspect(Map.get(m, :b) || Map.get(m, :a) || 0)
    IO.inspect(Map.get(m, :b) || Map.get(m, :c))
    x = Map.get(m, :b) || Map.get(m, :c) || Map.get(m, :a) || 9
    IO.inspect(x)
    IO.inspect(Map.get(m, :a) && Map.get(m, :a) && 3)
  end
end

TruthyOps.main()
