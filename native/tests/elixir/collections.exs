defmodule Collections do
  defp check(true), do: :ok
  defp check(false), do: raise("assertion failed")

  def total(xs) do
    case xs do
      [] -> 0
      [head | tail] -> head + total(tail)
    end
  end

  def pair(n, text), do: {n, text}
  def wrapped(xs), do: {xs, true}
  def unit(), do: {}

  def make_pair() do
    IO.puts("tuple-once")
    {1, 2}
  end

  def observed() do
    IO.puts("subject-once")
    [1, 2]
  end

  def empty(), do: []

  def note(text, n) do
    IO.puts(text)
    n
  end

  def add(a, b), do: a + b

  def main() do
    empty = []
    nested = [[], [1, 2]]
    items = [1, 2, 3]
    check(items == [1, 2, 3])
    check(items != [1, 2])
    check(empty == [])
    check([] == empty())
    check(Enum.at(nested, 0) == [])
    check(Enum.at(Enum.at(nested, 1), 1) == 2)
    check(length(nested) == 2)
    data = {items, {true, "ok"}}
    check(data == {[1, 2, 3], {true, "ok"}})
    check(tuple_size(data) == 2)
    check(elem(elem(data, 1), 1) == "ok")
    check({} == {})
    check(tuple_size({}) == 0)
    {count, label} = 3 |> pair("three")
    check(count == 3 and label == "three")
    [a, b, c] = items
    check(a + b + c == 6)
    [first | rest] = items
    check(first == 1 and rest == [2, 3])
    {_, {flag, message}} = data
    check(flag)
    true = flag
    "ok" = message
    [1, 2, 3] = items
    check((items |> total()) == 6)
    check(([] |> total()) == 0)
    check(wrapped([]) == {[], true})
    check(unit() == {})
    check(tuple_size(make_pair()) == 2)

    case observed() do
      [1, 2] -> check(true)
      _ -> check(false)
    end

    case -1 do
      -1 -> check(true)
      _ -> check(false)
    end

    case "ok" do
      "bad" -> check(false)
      "ok" -> check(true)
      _ -> check(false)
    end

    {} = unit()
    _ = items
    [last | endlist] = [1]
    check(last == 1 and endlist == empty)
    [x | [y, z]] = items
    check(x + y + z == 6)
    true |> check()
    "piped" |> IO.puts()
    check((1 |> add(2) |> add(3)) == 6)
    check((note("left", 1) |> add(note("right", 2))) == 3)

    case items do
      [] -> check(false)
      [9] -> check(false)
      [head | tail] -> check(head == 1 and length(tail) == 2)
    end

    case {count, label} do
      {0, _} -> check(false)
      {value, text} -> check(value == 3 and text == "three")
    end

    case true do
      false -> check(false)
      true -> IO.puts("matched")
    end

    case nested do
      [[], [nx, ny]] -> check(nx == 1 and ny == 2)
      _ -> check(false)
    end
  end
end

Collections.main()
