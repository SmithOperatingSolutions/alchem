defmodule InspectOptions do
  def main do
    IO.inspect([1, 2, 3], width: 5)
    IO.inspect(%{"a" => [1], "b" => [1, 2]}, pretty: true, width: 10)
    IO.inspect(:stdio, [1, 2], label: "x")
    IO.inspect([1, 2], label: "y", width: 80)
    IO.inspect(Enum.to_list(1..40), limit: 5, label: "z")
    IO.puts(inspect(Enum.to_list(1..40), limit: 5))
    IO.puts(inspect(%{"a" => [1, 2, 3], "b" => [4]}, limit: 2))
    IO.puts(inspect(Enum.to_list(1..40), limit: :infinity))
    IO.inspect(Enum.to_list(1..60), limit: :infinity)
    IO.puts(inspect("abc", printable_limit: 2))
    IO.puts(inspect([1, 2], width: 3))
    IO.puts(inspect(Enum.to_list(100..140), pretty: true))
    IO.puts(inspect(%{"a" => [1, 2, 3], "b" => [700]}, pretty: true, width: 0))
    [1, 2, 3] |> IO.inspect(label: :piped, width: 4)
    IO.puts([4, 5, 6] |> inspect(pretty: true, width: 2))
    x = Enum.map(1..3, fn i -> i * 2 end) |> IO.inspect(label: "doubled", limit: 2)
    IO.inspect(length(x), label: "n", pretty: true)
    w = 6
    IO.inspect(["aa", "bb", "cc"], width: w, limit: :infinity)
    IO.inspect({:ok, %{"name" => ["a"], "tags" => ["x", "y"]}}, width: 12)
    IO.inspect(Enum.to_list(1..30), width: :infinity, label: "wide")
    # A charlist stops at printable_limit:, not at limit:, and a list of
    # {boolean, value} is a keyword list.
    IO.inspect(List.duplicate(7, 60), limit: 5, width: :infinity)
    IO.inspect(~c"abcdef", printable_limit: 3)
    IO.inspect([~c"abcdefgh", [1, 2, 3]], limit: 3)
    IO.inspect([List.first([7]), 97])
    IO.inspect([{true, 1.5}, {false, 2.5}])
    IO.inspect([{true, [1]}, {false, [2, 3]}], limit: 3)
  end
end

InspectOptions.main()
