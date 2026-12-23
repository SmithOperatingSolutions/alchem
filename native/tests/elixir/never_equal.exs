# == and != of two values of types of their own, user.name == nil or
# String.trim(s) != :none: Elixir compares them, and they are never equal.
# For a field, a call, an operation and a name on the one side, and nil,
# an atom, a string, a number, a boolean, a list and a tuple on the other;
# each side is still worked out. Numbers of the two kinds are equal by
# value, also within a tuple or a list, and stay so (numbers).
defmodule Main do
  def field_s(n, _s, _l, _t, m) do
    IO.inspect({m.name == nil, m.name != nil})
    IO.inspect({nil == m.name, nil != m.name, m.name === nil, m.name !== nil})
    IO.inspect({m.name == :error, m.name != :error})
    IO.inspect({:error == m.name, :error != m.name, m.name === :error, m.name !== :error})
    IO.inspect({m.name == 5, m.name != 5})
    IO.inspect({m.name == true, m.name != true})
    IO.inspect({m.name == 5.5, m.name != 5.5})
    IO.inspect({m.name == n, m.name != n})
    IO.inspect({m.name == [5], m.name != [5]})
    IO.inspect({m.name == {5, "a"}, m.name != {5, "a"}})
    IO.inspect({(if m.name == nil, do: 1, else: 2), not (m.name == nil), m.name == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> m.name != nil end))
  end

  def field_i(n, s, _l, _t, m) do
    IO.inspect({m.age == nil, m.age != nil})
    IO.inspect({nil == m.age, nil != m.age, m.age === nil, m.age !== nil})
    IO.inspect({m.age == :error, m.age != :error})
    IO.inspect({:error == m.age, :error != m.age, m.age === :error, m.age !== :error})
    IO.inspect({m.age == "Ada", m.age != "Ada"})
    IO.inspect({m.age == true, m.age != true})
    IO.inspect({m.age == s, m.age != s})
    IO.inspect({m.age == [5], m.age != [5]})
    IO.inspect({m.age == {5, "a"}, m.age != {5, "a"}})
    IO.inspect({(if m.age == nil, do: 1, else: 2), not (m.age == nil), m.age == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> m.age != nil end))
  end

  def field_b(n, s, _l, _t, m) do
    IO.inspect({m.on == nil, m.on != nil})
    IO.inspect({nil == m.on, nil != m.on, m.on === nil, m.on !== nil})
    IO.inspect({m.on == "Ada", m.on != "Ada"})
    IO.inspect({m.on == 5, m.on != 5})
    IO.inspect({m.on == 5.5, m.on != 5.5})
    IO.inspect({m.on == s, m.on != s})
    IO.inspect({m.on == n, m.on != n})
    IO.inspect({m.on == [5], m.on != [5]})
    IO.inspect({m.on == {5, "a"}, m.on != {5, "a"}})
    IO.inspect({(if m.on == nil, do: 1, else: 2), not (m.on == nil), m.on == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> m.on != nil end))
  end

  def field_a(n, s, _l, _t, m) do
    IO.inspect({m.kind == "Ada", m.kind != "Ada"})
    IO.inspect({m.kind == 5, m.kind != 5})
    IO.inspect({m.kind == 5.5, m.kind != 5.5})
    IO.inspect({m.kind == s, m.kind != s})
    IO.inspect({m.kind == n, m.kind != n})
    IO.inspect({m.kind == [5], m.kind != [5]})
    IO.inspect({m.kind == {5, "a"}, m.kind != {5, "a"}})
  end

  def field_f(n, s, _l, _t, m) do
    IO.inspect({m.rate == nil, m.rate != nil})
    IO.inspect({nil == m.rate, nil != m.rate, m.rate === nil, m.rate !== nil})
    IO.inspect({m.rate == :error, m.rate != :error})
    IO.inspect({:error == m.rate, :error != m.rate, m.rate === :error, m.rate !== :error})
    IO.inspect({m.rate == "Ada", m.rate != "Ada"})
    IO.inspect({m.rate == true, m.rate != true})
    IO.inspect({m.rate == s, m.rate != s})
    IO.inspect({m.rate == [5], m.rate != [5]})
    IO.inspect({m.rate == {5, "a"}, m.rate != {5, "a"}})
    IO.inspect({(if m.rate == nil, do: 1, else: 2), not (m.rate == nil), m.rate == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> m.rate != nil end))
  end

  def call_s(n, s, _l, _t, _m) do
    IO.inspect({String.trim(s) == nil, String.trim(s) != nil})
    IO.inspect({nil == String.trim(s), nil != String.trim(s), String.trim(s) === nil, String.trim(s) !== nil})
    IO.inspect({String.trim(s) == :error, String.trim(s) != :error})
    IO.inspect({:error == String.trim(s), :error != String.trim(s), String.trim(s) === :error, String.trim(s) !== :error})
    IO.inspect({String.trim(s) == 5, String.trim(s) != 5})
    IO.inspect({String.trim(s) == true, String.trim(s) != true})
    IO.inspect({String.trim(s) == 5.5, String.trim(s) != 5.5})
    IO.inspect({String.trim(s) == n, String.trim(s) != n})
    IO.inspect({String.trim(s) == [5], String.trim(s) != [5]})
    IO.inspect({String.trim(s) == {5, "a"}, String.trim(s) != {5, "a"}})
    IO.inspect({(if String.trim(s) == nil, do: 1, else: 2), not (String.trim(s) == nil), String.trim(s) == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> String.trim(s) != nil end))
  end

  def call_i(n, s, l, _t, _m) do
    IO.inspect({length(l) == nil, length(l) != nil})
    IO.inspect({nil == length(l), nil != length(l), length(l) === nil, length(l) !== nil})
    IO.inspect({length(l) == :error, length(l) != :error})
    IO.inspect({:error == length(l), :error != length(l), length(l) === :error, length(l) !== :error})
    IO.inspect({length(l) == "Ada", length(l) != "Ada"})
    IO.inspect({length(l) == true, length(l) != true})
    IO.inspect({length(l) == s, length(l) != s})
    IO.inspect({length(l) == [5], length(l) != [5]})
    IO.inspect({length(l) == {5, "a"}, length(l) != {5, "a"}})
    IO.inspect({(if length(l) == nil, do: 1, else: 2), not (length(l) == nil), length(l) == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> length(l) != nil end))
  end

  def hd(n, s, l, _t, _m) do
    IO.inspect({hd(l) == nil, hd(l) != nil})
    IO.inspect({nil == hd(l), nil != hd(l), hd(l) === nil, hd(l) !== nil})
    IO.inspect({hd(l) == :error, hd(l) != :error})
    IO.inspect({:error == hd(l), :error != hd(l), hd(l) === :error, hd(l) !== :error})
    IO.inspect({hd(l) == "Ada", hd(l) != "Ada"})
    IO.inspect({hd(l) == true, hd(l) != true})
    IO.inspect({hd(l) == s, hd(l) != s})
    IO.inspect({hd(l) == [5], hd(l) != [5]})
    IO.inspect({hd(l) == {5, "a"}, hd(l) != {5, "a"}})
    IO.inspect({(if hd(l) == nil, do: 1, else: 2), not (hd(l) == nil), hd(l) == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> hd(l) != nil end))
  end

  def get(n, _s, _l, _t, m) do
    IO.inspect({Map.get(m, :name) == nil, Map.get(m, :name) != nil})
    IO.inspect({nil == Map.get(m, :name), nil != Map.get(m, :name), Map.get(m, :name) === nil, Map.get(m, :name) !== nil})
    IO.inspect({Map.get(m, :name) == :error, Map.get(m, :name) != :error})
    IO.inspect({:error == Map.get(m, :name), :error != Map.get(m, :name), Map.get(m, :name) === :error, Map.get(m, :name) !== :error})
    IO.inspect({Map.get(m, :name) == 5, Map.get(m, :name) != 5})
    IO.inspect({Map.get(m, :name) == true, Map.get(m, :name) != true})
    IO.inspect({Map.get(m, :name) == 5.5, Map.get(m, :name) != 5.5})
    IO.inspect({Map.get(m, :name) == n, Map.get(m, :name) != n})
    IO.inspect({Map.get(m, :name) == [5], Map.get(m, :name) != [5]})
    IO.inspect({Map.get(m, :name) == {5, "a"}, Map.get(m, :name) != {5, "a"}})
    IO.inspect({(if Map.get(m, :name) == nil, do: 1, else: 2), not (Map.get(m, :name) == nil), Map.get(m, :name) == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> Map.get(m, :name) != nil end))
  end

  def elem(n, s, _l, t, _m) do
    IO.inspect({elem(t, 0) == nil, elem(t, 0) != nil})
    IO.inspect({nil == elem(t, 0), nil != elem(t, 0), elem(t, 0) === nil, elem(t, 0) !== nil})
    IO.inspect({elem(t, 0) == :error, elem(t, 0) != :error})
    IO.inspect({:error == elem(t, 0), :error != elem(t, 0), elem(t, 0) === :error, elem(t, 0) !== :error})
    IO.inspect({elem(t, 0) == "Ada", elem(t, 0) != "Ada"})
    IO.inspect({elem(t, 0) == true, elem(t, 0) != true})
    IO.inspect({elem(t, 0) == s, elem(t, 0) != s})
    IO.inspect({elem(t, 0) == [5], elem(t, 0) != [5]})
    IO.inspect({elem(t, 0) == {5, "a"}, elem(t, 0) != {5, "a"}})
    IO.inspect({(if elem(t, 0) == nil, do: 1, else: 2), not (elem(t, 0) == nil), elem(t, 0) == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> elem(t, 0) != nil end))
  end

  def op_i(n, s, _l, _t, _m) do
    IO.inspect({(n + 1) == nil, (n + 1) != nil})
    IO.inspect({nil == (n + 1), nil != (n + 1), (n + 1) === nil, (n + 1) !== nil})
    IO.inspect({(n + 1) == :error, (n + 1) != :error})
    IO.inspect({:error == (n + 1), :error != (n + 1), (n + 1) === :error, (n + 1) !== :error})
    IO.inspect({(n + 1) == "Ada", (n + 1) != "Ada"})
    IO.inspect({(n + 1) == true, (n + 1) != true})
    IO.inspect({(n + 1) == s, (n + 1) != s})
    IO.inspect({(n + 1) == [5], (n + 1) != [5]})
    IO.inspect({(n + 1) == {5, "a"}, (n + 1) != {5, "a"}})
    IO.inspect({(if (n + 1) == nil, do: 1, else: 2), not ((n + 1) == nil), (n + 1) == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> (n + 1) != nil end))
  end

  def op_s(n, s, _l, _t, _m) do
    IO.inspect({(s <> "a") == nil, (s <> "a") != nil})
    IO.inspect({nil == (s <> "a"), nil != (s <> "a"), (s <> "a") === nil, (s <> "a") !== nil})
    IO.inspect({(s <> "a") == :error, (s <> "a") != :error})
    IO.inspect({:error == (s <> "a"), :error != (s <> "a"), (s <> "a") === :error, (s <> "a") !== :error})
    IO.inspect({(s <> "a") == 5, (s <> "a") != 5})
    IO.inspect({(s <> "a") == true, (s <> "a") != true})
    IO.inspect({(s <> "a") == 5.5, (s <> "a") != 5.5})
    IO.inspect({(s <> "a") == n, (s <> "a") != n})
    IO.inspect({(s <> "a") == [5], (s <> "a") != [5]})
    IO.inspect({(s <> "a") == {5, "a"}, (s <> "a") != {5, "a"}})
    IO.inspect({(if (s <> "a") == nil, do: 1, else: 2), not ((s <> "a") == nil), (s <> "a") == nil or n > 0})
    IO.inspect(Enum.filter([1, 2], fn _ -> (s <> "a") != nil end))
  end

  def numbers(_n, _s, l, _t, m) do
    IO.inspect(m.age == 5.0)
    IO.inspect(length(l) == 1.0)
    IO.inspect({m.age, 1} == {5.0, 1.0})
    IO.inspect([m.age] == [5.0])
    IO.inspect(m.rate == 1)
    IO.inspect(hd(l) != 5.0)
    IO.inspect({length(l), "a"} == {1.0, "a"})
  end

  def main() do
    for {n, s, l, t, m} <- [{5, "Ada", [5], {5, "a"}, %{name: "Ada", age: 5, on: true, kind: :error, rate: 5.5}}, {0, "", [7, 8], {1, "b"}, %{name: "", age: 6, on: false, kind: :b, rate: 1.0}}] do
      IO.puts("field_s")
      field_s(n, s, l, t, m)
      IO.puts("field_i")
      field_i(n, s, l, t, m)
      IO.puts("field_b")
      field_b(n, s, l, t, m)
      IO.puts("field_a")
      field_a(n, s, l, t, m)
      IO.puts("field_f")
      field_f(n, s, l, t, m)
      IO.puts("call_s")
      call_s(n, s, l, t, m)
      IO.puts("call_i")
      call_i(n, s, l, t, m)
      IO.puts("hd")
      hd(n, s, l, t, m)
      IO.puts("get")
      get(n, s, l, t, m)
      IO.puts("elem")
      elem(n, s, l, t, m)
      IO.puts("op_i")
      op_i(n, s, l, t, m)
      IO.puts("op_s")
      op_s(n, s, l, t, m)
      IO.puts("numbers")
      numbers(n, s, l, t, m)
    end
  end
end

Main.main()
