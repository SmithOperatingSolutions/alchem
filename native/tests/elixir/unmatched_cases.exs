defmodule UnmatchedCases do
  def size_word(n) do
    case n do
      0 -> "none"
      1 -> "one"
    end
  end

  def main do
    IO.puts(size_word(1))
    sign = fn
      x when x > 0 -> "positive"
      x when x < 0 -> "negative"
    end
    IO.puts(sign.(5))
    try do
      size_word(7)
    rescue
      _ -> IO.puts("no clause for 7")
    end
    try do
      sign.(0)
    rescue
      _ -> IO.puts("no clause for 0")
    end
  end
end

UnmatchedCases.main()
