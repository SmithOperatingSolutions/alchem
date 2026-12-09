defmodule DbgCalls do
  # dbg/1,2 as Elixir's: what it writes to standard output (escapes
  # included), and the value it gives back. The place it writes first
  # names the file, which differs between the .alc and the .exs: each call
  # here leaves it out (print_location: false); the tests of
  # tests/fixtures/dbg_test.alc check it.
  defmodule Shapes do
    def area({:square, side}), do: dbg(side * side, print_location: false)
    def area({:rect, w, h}), do: dbg(w * h, print_location: false)
  end

  def main do
    x = dbg(1 + 2, print_location: false)
    IO.puts("given back: #{x}")

    dbg("text", print_location: false)
    dbg(:atom, print_location: false)
    dbg(nil, print_location: false)
    dbg(2.5 * 4, print_location: false)
    dbg({:ok, [1, 2]}, print_location: false)
    dbg(%{name: "ada", langs: ["en", "fr"]}, print_location: false)
    dbg([1,2,3] ++ [4], print_location: false)
    dbg(1_000_000 + 0xFF, print_location: false)

    total =
      [1, 2, 3, 4]
      |> Enum.filter(fn n -> rem(n, 2) == 0 end)
      |> Enum.map(fn n -> n * 10 end)
      |> Enum.sum()
      |> dbg(print_location: false)

    IO.puts("total: #{total}")
    dbg("Ada Lovelace" |> String.split() |> Enum.map(&String.upcase/1), print_location: false)

    dbg(x > 1 and x < 10, print_location: false)
    dbg(x == 0 || x > 2, print_location: false)

    dbg(if x > 2 do
      "big"
    else
      "small"
    end, print_location: false)

    for shape <- [{:circle, 1}, {:square, 2}] do
      dbg(case shape do
        {:square, side} -> side * side
        {:circle, r} -> 3 * r * r
      end, print_location: false)
    end

    IO.puts(Shapes.area({:square, 3}) + Shapes.area({:rect, 2, 5}))

    dbg(Enum.to_list(1..40), print_location: false)
    dbg(Enum.to_list(1..10), limit: 3, print_location: false)
    dbg(%{a: [1, 2, 3]}, width: 10, print_location: false)
    dbg(x * 3, syntax_colors: [], print_location: false)
    [3, 1, 2] |> Enum.sort() |> dbg(syntax_colors: [], print_location: false)

    task = Task.async(fn -> dbg(:from_a_task, print_location: false) end)
    IO.inspect(Task.await(task))
    IO.puts(dbg(dbg(2, print_location: false) * 21, print_location: false))
  end
end

DbgCalls.main()
