defmodule ShapesInCase do
  # A case of the parameter over tagged tuples and an atom.
  def step(x) do
    case x do
      {:val, n} -> n * 2
      :stop -> 0
    end
  end

  # Tags whose values are of different types, in a case and as clauses.
  def outcome(x) do
    base = "result"
    case x do
      {:ok, v} -> base <> " ok " <> Integer.to_string(v)
      {:error, reason} -> base <> " error " <> reason
      :pending -> base <> " pending"
    end
  end

  def area(:unit), do: 1
  def area({:square, s}), do: s * s
  def area({:rect, w, h}), do: w * h

  def strict({:num, n}), do: n
  def strict(:halt), do: 0

  def partial(x) do
    case x do
      {:num, n} -> n
      :halt -> 0
    end
  end

  # Lists that may hold nil, beside lists that do not.
  def missing(list), do: Enum.count(list, fn x -> x == nil end)
  def compacted(list), do: Enum.reject(list, &is_nil/1)

  def main do
    Enum.each([{:val, 4}, :stop, {:val, 1}], fn s -> IO.puts(step(s)) end)
    IO.puts(outcome({:ok, 1}))
    IO.puts(outcome({:error, "bad"}))
    IO.puts(outcome(:pending))
    IO.puts(area(:unit) + area({:square, 3}) + area({:rect, 2, 5}))
    IO.puts(strict({:num, 4}))
    IO.puts(partial(:halt))
    try do
      partial(:other)
    rescue
      e -> IO.puts(inspect(e.__struct__))
    end
    try do
      strict({:other, 1})
    rescue
      e -> IO.puts(Exception.message(e))
    end
    IO.puts(missing([1, 2]))
    IO.puts(missing([1, nil]))
    IO.puts(missing([]))
    IO.inspect(compacted([nil, nil]))
    IO.inspect(compacted([1, nil, 2]))
    IO.inspect(compacted(["a", nil]))
  end
end

ShapesInCase.main()
