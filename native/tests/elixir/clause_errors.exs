defmodule ClauseErrors do
  def kind(1), do: "one"
  def kind(2), do: "two"

  def main do
    line = IO.read(:stdio, :line)
    try do
      IO.puts(String.trim(line))
    rescue
      e in FunctionClauseError -> IO.puts("clause: #{String.slice(Exception.message(e), 0, 27)}")
    end
    try do
      IO.puts(String.length(IO.read(:stdio, :line)))
    rescue
      FunctionClauseError -> IO.puts("clause")
    end
    try do
      IO.puts(kind(3))
    rescue
      e in FunctionClauseError -> IO.puts(Exception.message(e) |> String.split("\n") |> hd())
    end
    try do
      IO.puts(kind(4))
    rescue
      e in [FunctionClauseError, ArgumentError] -> IO.puts("either: " <> (Exception.message(e) |> String.split("\n") |> hd()))
    end
  end
end

ClauseErrors.main()
