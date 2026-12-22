defmodule AnyType do
  def tag(xs, v), do: Enum.map(xs, fn x -> {x, v} end)
  def pairs(xs), do: inspect(Enum.map(xs, fn x -> {x, 1} end))
  def show(x), do: inspect(x)

  def characters() do
    IO.puts("-- integers that are characters")
    IO.inspect(Enum.filter([97, "a", 98], fn x -> is_integer(x) end))
    IO.inspect([97, "a", 98])
    IO.inspect(Enum.map([:a, :a], fn k -> Map.get(%{a: 97}, k) end))
    IO.inspect(Enum.map([:a, :b], fn k -> Map.get(%{a: 97}, k) end))
    IO.inspect(Enum.reject([35, :a, 123, 34, 92, 10], fn x -> is_atom(x) end))
    IO.inspect(JSON.decode!("[[97, 98], [1], null, {\"a\": [104, 105]}]"))
  end
end

defmodule InspectByValue do
  # inspect tells a keyword list, a map of atoms and a charlist from the
  # values, whatever type they have here: an atom, a boolean, a value that
  # may be nil, a fetch, a result, a union written with @type or not.
  @type expr :: {:num, integer} | {:list, list(expr)} | :none
  @type shape :: {:neg, integer} | {:tag, String.t()} | {:add, integer, integer}
  @type mark :: :on | :off | nil
  @type key :: atom | integer
  @type at :: {atom, integer} | :never

  @spec tree(integer) :: expr
  def tree(0), do: {:num, 0}
  def tree(n), do: {:list, [tree(n - 1), {:num, n}]}

  @spec leaf(integer) :: expr
  def leaf(n), do: if(n > 0, do: {:num, n}, else: :none)

  @spec shape(integer) :: shape
  def shape(1), do: {:neg, 1}
  def shape(2), do: {:tag, "x"}
  def shape(_), do: {:add, 1, 2}

  @spec mark(integer) :: mark
  def mark(1), do: :on
  def mark(2), do: :off
  def mark(_), do: nil

  @spec key(integer) :: key
  def key(n), do: if(n > 5, do: n, else: :small)

  @spec at(integer) :: at
  def at(0), do: :never
  def at(9), do: {Foo, 9}
  def at(n), do: {:at, n}

  def firsts() do
    IO.puts("-- atoms")
    IO.inspect(a: 1, b: 2)
    IO.inspect([{:"a b", 1}, {:"1a", 2}, {:"a-b", 3}, {:"", 4}, {:D, 5}, {:a?, 6}, {:b!, 7}, {:e@f, 8}])
    IO.inspect([{:+, 1}, {:<>, 2}, {:.., 3}, {:&&, 4}, {:"::", 5}, {:|, 6}, {:"=>", 7}])
    IO.inspect([{:{}, 1}, {:%{}, 2}, {:., 3}, {:when, 4}, {:do, 5}, {:fn, 6}, {:not, 7}, {:_, 8}])
    IO.inspect([{nil, 1}])
    IO.inspect([{nil, 1}, {:a, 2}])
    IO.inspect([{true, 1}, {:a, 2}, {nil, "x"}])
    IO.inspect([{Foo, 1}, {:a, 2}])
    IO.inspect([{:a, 1}, {Foo.Bar, 2}])
    IO.inspect([{:Elixir, 1}, {:"Elixir.", 2}])
    IO.puts("-- booleans")
    IO.inspect(Enum.map([1, 2], fn n -> {n > 1, n} end))
    IO.puts("-- may be nil")
    m = %{a: 1}
    s = %{a: "x"}
    IO.inspect(Enum.map([:b, :c], fn k -> {Map.get(m, k), 1} end))
    IO.inspect(Enum.map([:b, :a], fn k -> {Map.get(m, k), 1} end))
    IO.inspect(Enum.map([:b, :c], fn k -> {Map.get(s, k), k} end))
    IO.inspect(Enum.map([:b, :a], fn k -> {Map.get(%{a: :x}, k), 1} end))
    IO.inspect(Enum.map([:b, :a], fn k -> {Map.get(%{a: Foo}, k), 1} end))
    IO.inspect(Enum.map([:a, :b, :c], fn k -> {Map.get(%{a: true, c: false}, k), 1} end))
    IO.inspect(Enum.map([:b], fn k -> {Map.get(m, k), Map.get(m, k)} end))
    IO.puts("-- fetches and results")
    IO.inspect(Enum.zip([Map.fetch(m, :b)], [1]))
    IO.inspect(Enum.zip([Map.fetch(m, :b)], [Map.get(m, :c)]))
    IO.inspect(Enum.map([:b, :a], fn k -> {Map.fetch(m, k), 1} end))
    IO.inspect(Enum.map([:a, :a], fn k -> Map.fetch(m, k) end))
    IO.inspect(Enum.map([:a, :b], fn k -> Map.fetch(m, k) end))
    IO.inspect(Enum.map(["1", "x"], fn t -> {Integer.parse(t), 1} end))
    IO.inspect(Enum.map(["y", "x"], fn t -> {Integer.parse(t), 1} end))
    IO.inspect(Enum.map(["/nowhere/a"], fn p -> File.read(p) end))
  end

  def unions() do
    IO.puts("-- unions")
    IO.inspect(tree(2))
    IO.inspect(Enum.map([1, 2], fn n -> leaf(n) end))
    IO.inspect(Enum.map([1, 0], fn n -> leaf(n) end))
    IO.inspect(Enum.map([0, 0], fn n -> {leaf(n), n} end))
    IO.inspect(Enum.map([0, 1], fn n -> {leaf(n), n} end))
    IO.inspect(Enum.map([1, 2], fn n -> shape(n) end))
    IO.inspect(Enum.map([1, 2, 3], fn n -> shape(n) end))
    IO.inspect(Enum.map([1, 2, 3], fn n -> {mark(n), n} end))
    IO.inspect(Enum.map([1, 2], fn n -> {key(n), n} end))
    IO.inspect(Enum.map([1, 7], fn n -> {key(n), n} end))
    IO.inspect(Enum.map([1, 2], fn n -> at(n) end))
    IO.inspect(Enum.map([1, 9], fn n -> at(n) end))
    IO.inspect(Enum.map([0, 0], fn n -> {at(n), n} end))
    IO.inspect([{:a, 1}, {"b", 2}])
    IO.inspect([{:a, 1}, :b])
    IO.inspect([{:a, 1}, {:b, 2, 3}])
    IO.inspect([{:a, [1]}, {:b, %{c: 1}}, {true, nil}])
    mixed = %{a: :x, b: :y, c: 1}
    IO.inspect(Enum.map([:a, :b], fn k -> {Map.get(mixed, k), 1} end))
    IO.inspect(Enum.map([:a, :c], fn k -> {Map.get(mixed, k), 1} end))
    IO.inspect(Enum.map([97, 98], fn n -> key(n) end))
    IO.puts("-- any type")
    IO.inspect(AnyType.tag([:a, :b], 1))
    IO.inspect(AnyType.tag([:c, nil], "x"))
    IO.inspect(AnyType.tag([1, 2], :a))
    IO.puts(AnyType.pairs([true, false]))
    IO.puts(AnyType.pairs(Enum.map([:b], fn k -> Map.get(%{a: 1}, k) end)))
    IO.puts(AnyType.pairs(["a"]))
    IO.inspect(List.zip(Function.identity([[nil, :a], [:b, nil]])))
    IO.inspect(Enum.with_index([nil, nil]))
  end

  def containers() do
    IO.puts("-- maps and sets")
    none = Enum.map([:b], fn k -> {Map.get(%{a: 1}, k), 1} end)
    IO.inspect(%{nil => 1})
    IO.inspect(%{true => 1, false => 2})
    IO.inspect(%{Foo => 1})
    IO.inspect(Enum.frequencies([nil, nil]))
    IO.inspect(MapSet.new([{:a, 1}]))
    IO.inspect(MapSet.new([{Foo, 1}]))
    IO.inspect(MapSet.new([97, 98]))
    IO.inspect(map_size(Map.new(1..200, fn n -> {String.to_atom("k#{n}"), n} end)))
    IO.puts(String.contains?(inspect(Map.new(1..100, fn n -> {String.to_atom("k#{n}"), n} end)), "k77: 77"))
    IO.puts(String.contains?(inspect(MapSet.new(1..100, fn n -> {String.to_atom("k#{n}"), n} end)), "k77: 77"))
    IO.puts("-- nested")
    IO.inspect([none, none])
    IO.inspect({none, 1})
    IO.inspect({:ok, none})
    IO.inspect(%{k: none})
    IO.inspect(%{"k" => none})
    IO.inspect(k: none)
    IO.inspect([{none, 1}])
    IO.inspect(Map.get(%{a: none}, :a))
  end

  def main() do
    firsts()
    unions()
    containers()
    AnyType.characters()
  end
end

InspectByValue.main()
