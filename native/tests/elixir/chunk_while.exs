defmodule Main do
  def main() do
    chunks = Enum.chunk_while(1..8, 0, fn n, sum ->
      cond do
        n == 6 -> {:halt, sum}
        rem(n, 2) == 1 -> {:cont, sum + n}
        true -> {:cont, Integer.to_string(sum + n), 0}
      end
    end, fn sum -> {:cont, Integer.to_string(sum), 0} end)
    IO.inspect(chunks)

    IO.inspect(Enum.chunk_while([1, 2], 0, fn n, acc ->
      {:cont, n, acc + n}
    end, fn acc -> {:cont, acc} end))

    IO.inspect(Enum.chunk_while([1, 2], 0, fn n, acc ->
      {:cont, acc + n}
    end, fn acc -> {:cont, [acc], 0} end))

    IO.inspect(Enum.chunk_while(Stream.iterate(1, fn n -> n + 1 end), 0, fn n, acc ->
      if n > 2 do
        {:halt, acc}
      else
        {:cont, n, acc + n}
      end
    end, fn acc -> {:cont, acc, 0} end))

    IO.inspect(Enum.chunk_while([1, 2], 0, fn n, acc -> {:cont, acc + n} end, fn acc -> {:cont, acc} end))
    IO.inspect(Enum.chunk_while(%{a: 3}, 0, fn {_, n}, acc -> {:cont, n, acc} end, &{:cont, &1}))
    IO.inspect(Enum.chunk_while([], 0, fn n, acc -> {:cont, n, acc} end, fn acc -> {:cont, 7, acc} end))
  end
end
Main.main()
