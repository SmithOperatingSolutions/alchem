defmodule KeywordBlocks do
  def collect(n) do
    for _ <- 1..n, do: (receive do
      {:v, x} -> x
    end)
  end

  def pick(x), do: (case x do
    1 -> :one
    _ -> :other
  end)

  def short(x), do: (if x, do: 1, else: 2)

  def sized(xs),
    do:
      (case length(xs) do
         0 -> :empty
         _ -> :full
       end)

  def run do
    send(self(), {:v, 7})
    send(self(), {:v, 8})
    IO.inspect(collect(2))
    IO.inspect(pick(1))
    IO.inspect(pick(5))
    IO.inspect(short(false))
    IO.inspect(sized([]))
    IO.inspect(sized([1]))
  end

  def main, do: run()
end

KeywordBlocks.main()
