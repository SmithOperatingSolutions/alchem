defmodule Main do
  def main() do
    x = 1
    y = 1.0
    IO.inspect(match?(^y, x))
    IO.inspect(match?(^x, y))
    try do
      ^y = x
      IO.puts("matched")
    rescue
      e in MatchError -> IO.inspect(e.term)
    end
    try do
      ^x = y
      IO.puts("matched")
    rescue
      e in MatchError -> IO.inspect(e.term)
    end
  end
end
Main.main()
