defmodule MoreForms do
  def main do
    m = %{"a" => 1, "b" => 2}
    IO.inspect(Enum.max([m["a"], 7]))
    IO.inspect(Enum.min([m["a"], m["b"]]))
    IO.inspect(Enum.sort([m["b"], m["a"]]))
    IO.inspect(Enum.member?([], 1))
    IO.inspect(Enum.member?([], "x"))
    IO.puts(inspect([97, 98], charlists: :as_charlists))
    IO.puts(inspect([1, 2], charlists: :as_charlists))
    IO.puts(inspect({[104, 105], "x", [10, 34]}, charlists: :as_charlists))
    IO.inspect([72, 105], charlists: :as_charlists, label: "c")
    line = IO.read(:stdio, :line)
    try do
      IO.puts(String.trim(line))
    rescue
      e in FunctionClauseError -> IO.puts(Exception.message(e) |> String.split("\n") |> hd())
    end
    try do
      IO.puts(String.length(line))
    rescue
      e in FunctionClauseError -> IO.puts(Exception.message(e) |> String.split("\n") |> hd())
    end
  end
end

MoreForms.main()
