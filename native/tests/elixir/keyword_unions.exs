defmodule Main do

  def main() do
    results = [{:ok, 1}, {:error, "bad"}, {:ok, 3}]
    IO.inspect(results)
    some = [{:ok, 1}, :none]
    IO.inspect(some)
    IO.inspect(Enum.map(Task.yield_many([Task.async(fn -> 7 end)], 1000), fn {_, r} -> r end))
    empty = []
    IO.inspect(empty)
    IO.inspect({results, 1})
  end
end

Main.main()
