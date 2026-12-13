# What inspect writes of a rescued exception whose kind has fields besides
# its message: the runtime's KeyError, CaseClauseError and
# FunctionClauseError.
defmodule Main do
  def show(f) do
    try do
      f.()
      raise "none"
    rescue
      e -> e
    end
  end

  def main() do
    IO.inspect(show(fn -> _ = Map.fetch!(%{a: 1}, :c); :x end))
    IO.inspect(show(fn -> _ = Map.fetch!(%{"a" => "x\"y"}, "c"); :x end))
    IO.inspect(show(fn -> _ = Keyword.fetch!([a: 1], :z); :x end))
    IO.inspect(show(fn -> case hd([5]) do 1 -> :one end end))
    IO.inspect(show(fn -> _ = Integer.digits(5, 1); :x end))
    IO.inspect([show(fn -> _ = Map.fetch!(%{a: 1}, :c); :x end)])
    IO.puts(Exception.message(show(fn -> _ = Map.fetch!(%{a: 1}, :c); :x end)))
  end
end

Main.main()
