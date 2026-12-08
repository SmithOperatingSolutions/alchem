defmodule BlockOperators do
  def tail(c, x) do
    case x do
      _ ->
        if c do
          [1]
        else
          []
        end ++ [2]
    end
  end

  def label(c) do
    if c do
      "a"
    else
      "b"
    end <>
      "x"
  end

  def counted(xs) do
    case xs do
      [] -> 0
      _ -> 1
    end + length(xs)
  end

  def main() do
    IO.inspect(tail(true, 0))
    IO.inspect(tail(false, 0))
    IO.inspect(label(false))
    IO.inspect(counted([5, 6]))
    IO.inspect(counted([]))
  end
end

BlockOperators.main()
