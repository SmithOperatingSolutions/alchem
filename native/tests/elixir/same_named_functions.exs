# A function that gives what another module's function of the same name
# gives, and beside it functions that call themselves.
defmodule Conf do
  def name(), do: "alchem"
  def limit(), do: 40
  def ratio(), do: 1.5
  def pair(), do: {:ok, 3}
  def flag(), do: true
  def none(), do: nil
  def list(), do: [1, 2]
  def map(), do: %{a: 1}
  def empty(), do: []
  def twice(n), do: n * 2
  def text(s), do: s <> "!"
  def add(a, b), do: a + b
  def add(a), do: a + 100
end

defmodule Alone do
  def name(), do: Conf.name()
  def limit(), do: Conf.limit()
  def ratio(), do: Conf.ratio()
  def pair(), do: Conf.pair()
  def flag(), do: Conf.flag()
  def none(), do: Conf.none()
  def list(), do: Conf.list()
  def map(), do: Conf.map()
  def empty(), do: Conf.empty()
  def twice(n), do: Conf.twice(n)
  def text(s), do: Conf.text(s)
  def add(a, b), do: Conf.add(a, b)
  def add(a), do: Conf.add(a, 1)
end

defmodule Placed do
  @spec pair() :: {:ok, integer()}
  def pair(), do: Conf.pair()

  @spec list() :: [integer()]
  def list() do
    found = Conf.list()
    found
  end

  def limit() do
    n = Conf.limit()
    n
  end

  def name() do
    IO.puts("name")
    Conf.name()
  end

  def flag() do
    case Conf.limit() do
      40 -> Conf.flag()
      _ -> false
    end
  end

  def ratio() do
    if Conf.flag() do
      Conf.ratio()
    else
      0.0
    end
  end

  def map(), do: {:map, Conf.map()}
  def none(), do: [Conf.none()]
  def twice(n), do: {n, Conf.twice(n)}
  def text(s), do: Conf.text(s) |> String.upcase()
  def add(a, b) when a > 0, do: Conf.add(a, b)
  def add(_, b), do: b
  def go(), do: empty()
  defp empty(), do: Conf.empty()
end

defmodule Outer.Conf do
  def limit(), do: 41
  def pair(), do: {:outer, 1}
end

defmodule App.Conf do
  alias Outer.Conf, as: Other
  def limit(), do: Outer.Conf.limit()
  def pair(), do: Other.pair()
  def name(), do: Alone.name()
end

defmodule Library do
  def upcase(s), do: String.upcase(s)
  def count(list), do: Enum.count(list)
  def utc_now(), do: DateTime.utc_now()
  def utc_today(), do: Date.utc_today()
  def cwd!(), do: File.cwd!()
  def monotonic_time(), do: System.monotonic_time()
  def argv(), do: System.argv()
  def pid(), do: self()
end

defmodule First do
  def value(), do: Second.value()
end

defmodule Second do
  def value(), do: Third.value()
end

defmodule Third do
  def value(), do: {:ok, [1]}
end

# Calls of itself, alone and beside another's of its name.
defmodule Deep do
  def deep(0), do: 0
  def deep(n), do: deep(n - 1) + 2
end

defmodule Deeper do
  def deep(n) when n > 100, do: Deep.deep(n)
  def deep(0), do: 0
  def deep(n), do: deep(n - 1) + 1
  def down(0), do: :zero
  def down(n), do: Deeper.down(n - 1)
end

defmodule Loop do
  def loop() do
    receive do
      {:get, from} ->
        send(from, {:value, 1})
        loop()
    end
  end
end

defmodule Looped do
  def loop(), do: Loop.loop()
end

# The same of a parameter that is one of several tuples.
defmodule Plain do
  def calc(x), do: x * 2
  def calc(x, y), do: x * y
end

defmodule Once do
  def calc({:neg, a}), do: -Plain.calc(a)
  def calc({:num, n}), do: n
end

defmodule Often do
  def calc({:neg, a}), do: -Plain.calc(a)
  def calc({:twice, a}), do: Plain.calc(a)
  def calc({:sum, a, b}), do: Plain.calc(a) + Plain.calc(b)
  def calc(:zero), do: 0
end

defmodule Tree do
  def calc({:add, a, b}), do: calc(a) + calc(b)
  def calc({:neg, a}), do: -Tree.calc(a)
  def calc({:mul, a, n}), do: calc(a) * Plain.calc(n)
  def calc({:num, n}), do: n
end

defmodule Second.Of do
  def calc(k, {:neg, a}), do: k - calc(k, a)
  def calc(k, {:num, n}), do: Plain.calc(k, n)
end

# A function nothing calls, and a variable of its name.
defmodule Uncalled do
  def taken(x), do: x
  def two(), do: 2
end

defmodule SameNamedFunctions do
  def limit(), do: Conf.limit()
  def pair(), do: Alone.pair()

  def main() do
    IO.inspect({Alone.name(), Alone.limit(), Alone.ratio(), Alone.pair(), Alone.flag()})
    IO.inspect({Alone.none(), Alone.list(), Alone.map(), Alone.empty()})
    IO.inspect({Alone.twice(4), Alone.text("a"), Alone.add(1, 2), Alone.add(1)})
    IO.inspect({Alone.limit() + 1, Alone.name() <> "?", elem(Alone.pair(), 1)})
    IO.inspect({limit(), pair(), (&Alone.limit/0).()})
    taken = Uncalled.two()
    IO.inspect({taken, Enum.map([1], fn taken -> taken end)})
    IO.inspect({Placed.pair(), Placed.list(), Placed.limit(), Placed.name(), Placed.flag()})
    IO.inspect({Placed.ratio(), Placed.map(), Placed.none(), Placed.go()})
    IO.inspect({Placed.twice(4), Placed.text("a"), Placed.add(1, 2), Placed.add(0, 2)})
    IO.inspect({App.Conf.limit(), App.Conf.pair(), App.Conf.name()})
    IO.inspect({Library.upcase("a"), Library.count([1, 2]), Library.argv()})
    IO.inspect({Library.utc_now().year > 2000, Library.utc_today().year > 2000})
    IO.inspect({Library.cwd!() != "", is_integer(Library.monotonic_time())})
    IO.inspect(is_pid(Library.pid()))
    IO.inspect({First.value(), Second.value()})
    IO.inspect({Deep.deep(3), Deeper.deep(3), Deeper.deep(101), Deeper.down(3)})
    pid = spawn(fn -> Looped.loop() end)
    send(pid, {:get, self()})

    receive do
      {:value, n} -> IO.inspect(n)
    end

    IO.inspect({Once.calc({:neg, 3}), Once.calc({:num, 3})})
    IO.inspect({Often.calc({:neg, 3}), Often.calc({:sum, 1, 2}), Often.calc(:zero)})
    IO.inspect(Often.calc({:twice, 3}))
    IO.inspect(Tree.calc({:add, {:neg, {:num, 1}}, {:mul, {:num, 2}, 3}}))
    IO.inspect({Second.Of.calc(1, {:neg, {:num, 3}}), Second.Of.calc(2, {:num, 3})})
  end
end

SameNamedFunctions.main()
