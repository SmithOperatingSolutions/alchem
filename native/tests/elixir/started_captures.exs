defmodule StartedCaptures do
  import ExUnit.Assertions

  def push(n, items), do: [n | items]
  def count(word, acc), do: Map.put(acc, word, String.length(word))
  def collect(n, acc), do: acc ++ [n]
  def explode(n), do: div(n, 0)

  def main() do
    # A reduce from [] or %{}, given only a function of the program.
    IO.inspect(Enum.reduce([1, 2, 3], [], &push/2))
    IO.inspect(Enum.reduce(["a", "bb"], %{}, &count/2))
    IO.inspect(Enum.reduce([1, 2], [], &collect/2))
    # Nothing to map: the function never runs.
    IO.inspect(Enum.map([], &explode/1))
    # An empty map, typed by what it is compared with.
    empty = %{}
    single = %{"a" => true}
    IO.inspect(Map.delete(single, "a") == empty)
    # A value of a list that may be nil, called or taken apart.
    fns = [fn -> 1 end, fn -> 2 end]
    IO.inspect(Enum.at(fns, 1).())
    pairs = Map.to_list(%{"x" => 10})
    IO.inspect(elem(Enum.at(pairs, 0), 1))
    # Elixir's assertions of an exception's module, and of the mailbox.
    assert_raise(ArithmeticError, fn -> div(1, 0) end)
    assert_raise(RuntimeError, "boom", fn -> raise("boom") end)
    send(self(), {:done, 3})
    assert_receive({:done, 3}, 100)
    refute_receive({:done, _}, 10)
    IO.puts("captures started")
  end
end

StartedCaptures.main()
