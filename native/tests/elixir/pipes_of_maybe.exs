# A pipe that goes on after a value that may be nil: what is written around
# that value for the compiler goes around the whole pipe up to there, not the
# last call of it alone. Each place the value comes from, what follows it (one
# of Kernel's functions, the library's, the program's, or one with an argument
# more), and in turn where the pipe stands.
defmodule Main do
  def main() do
    of_pair()
    of_int()
    of_str()
    of_list()
    of_map()
    in_functions()
  end

  def of_pair() do
    IO.inspect([{"a", 3}] |> Enum.find(fn x -> x == {"a", 3} end) |> elem(0))
    x2 = [{"a", 3}] |> Enum.find(fn x -> x == {"a", 3} end) |> elem(1)
    IO.inspect(x2)
    IO.puts("<#{inspect([{"a", 3}] |> List.first() |> elem(0))}>")

    IO.inspect(
      Enum.max([[{"a", 3}] |> List.first() |> elem(1), [{"a", 3}] |> List.first() |> elem(1)])
    )

    if [{"a", 3}] |> Enum.at(0) |> elem(0) == [{"a", 3}] |> Enum.at(0) |> elem(0) and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect([{"a", 3}] |> Enum.at(0) |> elem(1) == [{"a", 3}] |> Enum.at(0) |> elem(1))
    IO.inspect({1, %{1 => {"a", 3}} |> Map.get(1) |> elem(0)})
    %{1 => {"a", 3}} |> Map.get(1) |> elem(1) |> IO.inspect()

    [[{"a", 3}]]
    |> hd()
    |> List.last()
    |> elem(0)
    |> IO.inspect()

    IO.inspect([[{"a", 3}]] |> hd() |> List.last() |> elem(1))
    x11 = 1 |> held_pair() |> elem(0)
    IO.inspect(x11)
    IO.puts("<#{inspect(1 |> held_pair() |> elem(1))}>")
  end

  def of_int() do
    IO.inspect(
      Enum.max([
        [3] |> Enum.find(fn x -> x == 3 end) |> abs(),
        [3] |> Enum.find(fn x -> x == 3 end) |> abs()
      ])
    )

    if [3] |> Enum.find(fn x -> x == 3 end) |> Integer.to_string() == [3] |> Enum.find(fn x -> x == 3 end) |> Integer.to_string() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(
      [3] |> Enum.find(fn x -> x == 3 end) |> up() == [3] |> Enum.find(fn x -> x == 3 end) |> up()
    )

    IO.inspect({1, [3] |> List.first() |> abs()})
    [3] |> List.first() |> Integer.to_string() |> IO.inspect()

    [3]
    |> List.first()
    |> up()
    |> IO.inspect()

    IO.inspect([3] |> Enum.at(0) |> abs())
    x20 = [3] |> Enum.at(0) |> Integer.to_string()
    IO.inspect(x20)
    IO.puts("<#{inspect([3] |> Enum.at(0) |> up())}>")
    IO.inspect(Enum.max([%{1 => 3} |> Map.get(1) |> abs(), %{1 => 3} |> Map.get(1) |> abs()]))

    if %{1 => 3} |> Map.get(1) |> Integer.to_string() == %{1 => 3} |> Map.get(1) |> Integer.to_string() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(%{1 => 3} |> Map.get(1) |> up() == %{1 => 3} |> Map.get(1) |> up())
    IO.inspect({1, [[3]] |> hd() |> List.last() |> abs()})
    [[3]] |> hd() |> List.last() |> Integer.to_string() |> IO.inspect()

    [[3]]
    |> hd()
    |> List.last()
    |> up()
    |> IO.inspect()

    IO.inspect(1 |> held_int() |> abs())
    x29 = 1 |> held_int() |> Integer.to_string()
    IO.inspect(x29)
    IO.puts("<#{inspect(1 |> held_int() |> up())}>")
  end

  def of_str() do
    IO.inspect(
      Enum.max([
        ["abc"] |> Enum.find(fn x -> x == "abc" end) |> byte_size(),
        ["abc"] |> Enum.find(fn x -> x == "abc" end) |> byte_size()
      ])
    )

    if ["abc"] |> Enum.find(fn x -> x == "abc" end) |> String.length() == ["abc"] |> Enum.find(fn x -> x == "abc" end) |> String.length() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(
      ["abc"] |> Enum.find(fn x -> x == "abc" end) |> loud() ==
        ["abc"] |> Enum.find(fn x -> x == "abc" end) |> loud()
    )

    IO.inspect({1, ["abc"] |> Enum.find(fn x -> x == "abc" end) |> String.split("b")})
    ["abc"] |> List.first() |> byte_size() |> IO.inspect()

    ["abc"]
    |> List.first()
    |> String.length()
    |> IO.inspect()

    IO.inspect(["abc"] |> List.first() |> loud())
    x38 = ["abc"] |> List.first() |> String.split("b")
    IO.inspect(x38)
    IO.puts("<#{inspect(["abc"] |> Enum.at(0) |> byte_size())}>")

    IO.inspect(
      Enum.max([
        ["abc"] |> Enum.at(0) |> String.length(),
        ["abc"] |> Enum.at(0) |> String.length()
      ])
    )

    if ["abc"] |> Enum.at(0) |> loud() == ["abc"] |> Enum.at(0) |> loud() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(
      ["abc"] |> Enum.at(0) |> String.split("b") == ["abc"] |> Enum.at(0) |> String.split("b")
    )

    IO.inspect({1, %{1 => "abc"} |> Map.get(1) |> byte_size()})
    %{1 => "abc"} |> Map.get(1) |> String.length() |> IO.inspect()

    %{1 => "abc"}
    |> Map.get(1)
    |> loud()
    |> IO.inspect()

    IO.inspect(%{1 => "abc"} |> Map.get(1) |> String.split("b"))
    x47 = [["abc"]] |> hd() |> List.last() |> byte_size()
    IO.inspect(x47)
    IO.puts("<#{inspect([["abc"]] |> hd() |> List.last() |> String.length())}>")

    IO.inspect(
      Enum.max([
        [["abc"]] |> hd() |> List.last() |> loud(),
        [["abc"]] |> hd() |> List.last() |> loud()
      ])
    )

    if [["abc"]] |> hd() |> List.last() |> String.split("b") == [["abc"]] |> hd() |> List.last() |> String.split("b") and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(1 |> held_str() |> byte_size() == 1 |> held_str() |> byte_size())
    IO.inspect({1, 1 |> held_str() |> String.length()})
    1 |> held_str() |> loud() |> IO.inspect()

    1
    |> held_str()
    |> String.split("b")
    |> IO.inspect()
  end

  def of_list() do
    IO.inspect([[1, 2]] |> Enum.find(fn x -> x == [1, 2] end) |> length())
    x56 = [[1, 2]] |> Enum.find(fn x -> x == [1, 2] end) |> Enum.sum()
    IO.inspect(x56)
    IO.puts("<#{inspect([[1, 2]] |> Enum.find(fn x -> x == [1, 2] end) |> total())}>")

    IO.inspect(
      Enum.max([
        [[1, 2]] |> Enum.find(fn x -> x == [1, 2] end) |> hd(),
        [[1, 2]] |> Enum.find(fn x -> x == [1, 2] end) |> hd()
      ])
    )

    if [[1, 2]] |> List.first() |> length() == [[1, 2]] |> List.first() |> length() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect([[1, 2]] |> List.first() |> Enum.sum() == [[1, 2]] |> List.first() |> Enum.sum())
    IO.inspect({1, [[1, 2]] |> List.first() |> total()})
    [[1, 2]] |> List.first() |> hd() |> IO.inspect()

    [[1, 2]]
    |> Enum.at(0)
    |> length()
    |> IO.inspect()

    IO.inspect([[1, 2]] |> Enum.at(0) |> Enum.sum())
    x65 = [[1, 2]] |> Enum.at(0) |> total()
    IO.inspect(x65)
    IO.puts("<#{inspect([[1, 2]] |> Enum.at(0) |> hd())}>")

    IO.inspect(
      Enum.max([
        %{1 => [1, 2]} |> Map.get(1) |> length(),
        %{1 => [1, 2]} |> Map.get(1) |> length()
      ])
    )

    if %{1 => [1, 2]} |> Map.get(1) |> Enum.sum() == %{1 => [1, 2]} |> Map.get(1) |> Enum.sum() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(%{1 => [1, 2]} |> Map.get(1) |> total() == %{1 => [1, 2]} |> Map.get(1) |> total())
    IO.inspect({1, %{1 => [1, 2]} |> Map.get(1) |> hd()})
    [[[1, 2]]] |> hd() |> List.last() |> length() |> IO.inspect()

    [[[1, 2]]]
    |> hd()
    |> List.last()
    |> Enum.sum()
    |> IO.inspect()

    IO.inspect([[[1, 2]]] |> hd() |> List.last() |> total())
    x74 = [[[1, 2]]] |> hd() |> List.last() |> hd()
    IO.inspect(x74)
    IO.puts("<#{inspect(1 |> held_list() |> length())}>")
    IO.inspect(Enum.max([1 |> held_list() |> Enum.sum(), 1 |> held_list() |> Enum.sum()]))

    if 1 |> held_list() |> total() == 1 |> held_list() |> total() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(1 |> held_list() |> hd() == 1 |> held_list() |> hd())
  end

  def of_map() do
    IO.inspect({1, [%{k: 5}] |> Enum.find(fn x -> x == %{k: 5} end) |> map_size()})
    [%{k: 5}] |> Enum.find(fn x -> x == %{k: 5} end) |> Map.keys() |> IO.inspect()

    [%{k: 5}]
    |> Enum.find(fn x -> x == %{k: 5} end)
    |> kay()
    |> IO.inspect()

    IO.inspect([%{k: 5}] |> Enum.find(fn x -> x == %{k: 5} end) |> Map.get(:k))
    x83 = [%{k: 5}] |> List.first() |> map_size()
    IO.inspect(x83)
    IO.puts("<#{inspect([%{k: 5}] |> List.first() |> Map.keys())}>")
    IO.inspect(Enum.max([[%{k: 5}] |> List.first() |> kay(), [%{k: 5}] |> List.first() |> kay()]))

    if [%{k: 5}] |> List.first() |> Map.get(:k) == [%{k: 5}] |> List.first() |> Map.get(:k) and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect([%{k: 5}] |> Enum.at(0) |> map_size() == [%{k: 5}] |> Enum.at(0) |> map_size())
    IO.inspect({1, [%{k: 5}] |> Enum.at(0) |> Map.keys()})
    [%{k: 5}] |> Enum.at(0) |> kay() |> IO.inspect()

    [%{k: 5}]
    |> Enum.at(0)
    |> Map.get(:k)
    |> IO.inspect()

    IO.inspect(%{1 => %{k: 5}} |> Map.get(1) |> map_size())
    x92 = %{1 => %{k: 5}} |> Map.get(1) |> Map.keys()
    IO.inspect(x92)
    IO.puts("<#{inspect(%{1 => %{k: 5}} |> Map.get(1) |> kay())}>")

    IO.inspect(
      Enum.max([
        %{1 => %{k: 5}} |> Map.get(1) |> Map.get(:k),
        %{1 => %{k: 5}} |> Map.get(1) |> Map.get(:k)
      ])
    )

    if [[%{k: 5}]] |> hd() |> List.last() |> map_size() == [[%{k: 5}]] |> hd() |> List.last() |> map_size() and 1 > 0,
      do: IO.puts("there"),
      else: IO.puts("not")

    IO.inspect(
      [[%{k: 5}]] |> hd() |> List.last() |> Map.keys() ==
        [[%{k: 5}]] |> hd() |> List.last() |> Map.keys()
    )

    IO.inspect({1, [[%{k: 5}]] |> hd() |> List.last() |> kay()})
    [[%{k: 5}]] |> hd() |> List.last() |> Map.get(:k) |> IO.inspect()

    1
    |> held_map()
    |> map_size()
    |> IO.inspect()

    IO.inspect(1 |> held_map() |> Map.keys())
    x101 = 1 |> held_map() |> kay()
    IO.inspect(x101)
    IO.puts("<#{inspect(1 |> held_map() |> Map.get(:k))}>")
  end

  # Two such values in one pipe, a pipe within another, and one a function
  # ends in.
  def in_functions() do
    IO.inspect(first_up([4, 5]))
    IO.inspect(last_of([[1], [2, 3]]))
    IO.puts(named([%{id: 1, name: "ann"}, %{id: 2, name: "bob"}], 2))
    IO.inspect(Enum.map([[1, 2], [3]], fn l -> l |> List.first() |> up() |> up() end))
    IO.inspect(added([1, 2]))
  end

  def first_up(l), do: l |> List.first() |> up() |> up()
  def last_of(l), do: l |> List.last() |> List.last() |> abs()
  def added(l), do: (l |> List.first() |> up()) + (l |> List.last() |> up()) * 2

  def named(people, id) do
    people
    |> Enum.find(fn p -> p.id == id end)
    |> Map.get(:name)
    |> String.upcase()
  end

  def up(x), do: x + 1
  def loud(s), do: s <> "!"
  def total(l), do: Enum.sum(l)
  def kay(m), do: m.k
  def held_pair(n), do: if(n > 0, do: {"a", 3})
  def held_int(n), do: if(n > 0, do: 3)
  def held_str(n), do: if(n > 0, do: "abc")
  def held_list(n), do: if(n > 0, do: [1, 2])
  def held_map(n), do: if(n > 0, do: %{k: 5})
end

Main.main()
