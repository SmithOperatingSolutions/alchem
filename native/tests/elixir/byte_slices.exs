# String.byte_slice takes a size of 0 or more, as Elixir's: a negative one
# is no clause of it (FunctionClauseError); a start past either end gives
# what is there, and a slice that cuts a character keeps whole ones.
defmodule Main do
  def main() do
    cases = [{"abc", 0, 2}, {"abc", 1, 0}, {"abc", -1, 2}, {"abc", 5, 1}, {"abc", -5, 2}, {"abc", 0, 10},
             {"héllo", 1, 2}, {"héllo", 1, 1}, {"👍🏽z", 0, 4}, {"abc", 0, -1}, {"abc", 2, -5}]
    for {s, a, n} <- cases do
      try do
        IO.inspect(String.byte_slice(s, a, n))
      rescue
        e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
      end
    end
  end
end
Main.main()
