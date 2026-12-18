defmodule Main do
  def main() do
    step = fn n, sum ->
      if n == 3 do
        {:halt, sum}
      else
        {:cont, Integer.to_string(n), sum + n}
      end
    end
    finish = fn sum -> {:cont, Integer.to_string(sum), sum} end
    IO.inspect(Enum.chunk_while([1, 2, 3], 0, step, finish))
    collect = fn n, acc -> {:cont, [n | acc]} end
    flush = fn acc -> {:cont, Enum.reverse(acc), []} end
    IO.inspect(Enum.chunk_while([1, 2, 3], [], collect, flush))
  end
end

Main.main()
