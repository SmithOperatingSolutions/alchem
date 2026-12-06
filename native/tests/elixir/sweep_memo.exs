defmodule Fib do
  def memo(n), do: elem(memo(n, %{0 => 0, 1 => 1}), 0)
  defp memo(n, cache) do
    case Map.fetch(cache, n) do
      {:ok, v} -> {v, cache}
      :error ->
        {a, cache} = memo(n - 1, cache)
        {b, cache} = memo(n - 2, cache)
        {a + b, Map.put(cache, n, a + b)}
    end
  end
end

defmodule SweepMemo do
  def main do
    IO.inspect(Fib.memo(30))
    IO.inspect(Enum.map(0..10, &Fib.memo/1))
  end
end

SweepMemo.main()
