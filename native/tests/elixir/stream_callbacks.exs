# Stream.unfold, transform, resource and chunk_while with the tuples
# Elixir's functions give, and when each stream is closed.
defmodule StreamCallbacks do
  def step(3, sum), do: {:halt, sum}
  def step(n, sum), do: {[n, sum], sum + n}

  def pages(1), do: {:ok, [1, 2], 2}
  def pages(2), do: {:ok, [3], nil}
  def pages(_), do: {:error, "none"}

  def rescued(stream) do
    try do
      IO.inspect(Enum.to_list(stream))
      :ok
    rescue
      e in RuntimeError -> IO.puts(e.message)
    end
  end

  def unfolds() do
    IO.inspect(Stream.unfold({0, 1}, fn {a, b} -> {a, {b, a + b}} end) |> Enum.take(8))
    IO.inspect(Stream.unfold(3, fn n -> if n > 0, do: {n, n - 1} end) |> Enum.to_list())
    next = fn n -> {Integer.to_string(n), n * 2} end
    IO.inspect(Stream.unfold(1, next) |> Enum.take(3))
  end

  def transforms() do
    IO.inspect(Stream.transform(1..10, 0, &step/2) |> Enum.to_list())
    IO.inspect(Stream.transform([2, 3], 0, fn n, sum -> {1..n, sum + n} end) |> Enum.to_list())
    IO.inspect(Stream.transform([1, 1, 2], nil, fn n, last -> if n == last, do: {[], last}, else: {[n], n} end) |> Enum.to_list())
    IO.inspect(Stream.transform(%{a: 1}, [], fn {k, v}, seen -> {[{k, v, seen}], [k | seen]} end) |> Enum.to_list())
    inner = Stream.resource(fn -> 1 end, fn n -> {[n], n + 1} end, fn last -> IO.inspect({:inner, last}) end)
    outer = Stream.transform(inner, fn -> 0 end, fn n, sum -> if n > 2, do: {:halt, sum}, else: {[n, n], sum + n} end, fn last -> IO.inspect({:outer, last}) end)
    IO.inspect(Enum.to_list(outer))
    IO.inspect(Enum.take(outer, 1))
    pairs = Stream.transform([1, 2, 3], fn -> [] end, fn n, held -> if held == [], do: {[], [n]}, else: {[[n | held]], []} end, fn held -> {[held], []} end, fn last -> IO.inspect({:pairs, last}) end)
    IO.inspect(Enum.map(pairs, &Enum.sum/1))
    rescued(Stream.transform([1, 5], fn -> 0 end, fn n, sum -> if n > 4, do: raise("too many"), else: {[n], sum + n} end, fn last -> IO.inspect({:failed, last}) end))
  end

  def resources() do
    down = Stream.resource(fn -> 3 end, fn
      0 -> {:halt, 0}
      n -> {[n], n - 1}
    end, fn last -> IO.inspect({:down, last}) end)
    IO.inspect(Enum.to_list(down))
    IO.inspect(down |> Stream.map(&(&1 * 2)) |> Enum.take(2))
    all = Stream.resource(fn -> 1 end, fn
      nil -> {:halt, nil}
      page ->
        case pages(page) do
          {:ok, items, next} -> {items, next}
          {:error, _} -> {:halt, page}
        end
    end, fn last -> IO.inspect({:pages, last}) end)
    IO.inspect(Enum.to_list(all))
    rescued(Stream.resource(fn -> 1 end, fn n -> if n > 2, do: raise("no more"), else: {[n], n + 1} end, fn last -> IO.inspect({:broken, last}) end))
  end

  def chunks() do
    step = fn n, held -> if rem(n, 2) == 0, do: {:cont, Enum.reverse([n | held]), []}, else: {:cont, [n | held]} end
    last = fn
      [] -> {:cont, []}
      held -> {:cont, Enum.reverse(held), []}
    end
    IO.inspect(Stream.chunk_while(1..5, [], step, last) |> Enum.map(&Enum.sum/1))
    IO.inspect(Stream.chunk_while(1..9, 0, fn n, sum -> if n == 4, do: {:halt, sum}, else: {:cont, n, sum + n} end, fn sum -> {:cont, sum, 0} end) |> Enum.to_list())
  end

  def counted({i, n}) when i >= n, do: {:halt, {i, n}}
  def counted({i, n}), do: {[i], {i + 1, n}}

  def by_name() do
    IO.inspect(Enum.to_list(Stream.resource(fn -> {0, 3} end, &counted/1, fn _ -> :ok end)))
  end

  def main() do
    by_name()
    unfolds()
    transforms()
    resources()
    chunks()
  end
end

StreamCallbacks.main()
