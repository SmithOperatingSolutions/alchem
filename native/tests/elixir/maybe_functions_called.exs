# A function that may be nil, as List.first or Enum.at of a list of
# functions gives one, called: the function, as Elixir calls it, and for
# nil Elixir's BadFunctionError.
defmodule Main do
  def main() do
    IO.inspect(List.first([fn x -> x + 1 end]).(2))
    fs = [fn x -> x * 2 end, fn x -> x - 1 end]
    IO.inspect(List.first(fs).(5))
    IO.inspect(Enum.at(fs, 1).(7))
    IO.inspect(List.last(fs).(1))
    joins = [fn a, b -> a <> b end]
    IO.inspect(List.first(joins).("a", "b"))
    none = Enum.filter(fs, fn _ -> false end)
    try do
      IO.inspect(List.first(none).(1))
    rescue
      e in BadFunctionError -> IO.puts("BadFunctionError: " <> Exception.message(e))
    end
    try do
      IO.inspect(Enum.at(fs, 5).(1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end
end

Main.main()
