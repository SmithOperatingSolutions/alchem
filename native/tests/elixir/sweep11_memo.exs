defmodule Fib do
  def memo(n), do: elem(go(n, %{0 => 0, 1 => 1}), 0)
  defp go(n, cache) do
    case Map.fetch(cache, n) do
      {:ok, v} -> {v, cache}
      :error ->
        {a, c1} = go(n - 1, cache)
        {b, c2} = go(n - 2, c1)
        {a + b, Map.put(c2, n, a + b)}
    end
  end
end

defmodule Sweep11Memo do
  def main do
    IO.inspect(Fib.memo(50))
    IO.inspect(Enum.map(0..10, &Fib.memo/1))
  end
end

Sweep11Memo.main()
