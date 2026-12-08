defmodule OptionNames do
  # Variables named some and none, as Elixir allows.
  def named(some, none), do: some + none

  def pick(xs) do
    case xs do
      [] -> List.first([1, 2])
      [x | _] -> x
    end
  end

  # One function called with a list of values and a list of nil.
  def tally(xs), do: length(xs)
  def first(xs), do: List.first(xs)
  def add(x), do: (x || 0) + 1

  def main do
    some = 1
    none = 2
    IO.inspect({some, none})
    IO.inspect([some, nil])
    v = case some do
      1 -> List.first([7])
      _ -> 3
    end
    IO.inspect(v)
    IO.inspect([List.first([none]), nil])
    IO.inspect(named(3, 4))
    IO.inspect(pick([]))
    IO.inspect(pick([5]))
    empty = []
    _unused = 5
    IO.inspect([List.first(empty), 3])
    # A receive whose first arm gives nil and the next the message.
    send(self(), 4)
    send(self(), 0)
    a = receive do
      0 -> nil
      n -> n
    end
    b = receive do
      0 -> nil
      n -> n
    end
    IO.inspect({a, b})
    IO.inspect(tally([nil]))
    IO.inspect(tally([1, 2]))
    IO.inspect(first([1, 2]))
    IO.inspect(first([nil]))
    IO.inspect(add(3))
    IO.inspect(add(nil))
  end
end

OptionNames.main()
