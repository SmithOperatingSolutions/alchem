defmodule OptionArms do
  # A plain arm before an arm that may give nil, and the other way round:
  # the value is nil where the second arm gives it, not a failure.
  def pick(xs) do
    case length(xs) do
      1 -> 7
      _ -> List.first(xs)
    end
  end

  def pick_first(xs) do
    case length(xs) do
      0 -> List.first(xs)
      _ -> 8
    end
  end

  def last_or_zero(xs) do
    if xs == [] do
      0
    else
      List.last(xs)
    end
  end

  def main do
    empty = Enum.filter([1, 2], fn x -> x > 5 end)
    full = [4, 5]
    m = %{"a" => 1}
    IO.inspect(pick(empty))
    IO.inspect(pick([3]))
    IO.inspect(pick(full))
    IO.inspect(pick_first(empty))
    IO.inspect(pick_first(full))
    IO.inspect(last_or_zero(empty))
    IO.inspect(last_or_zero(full))
    r = case length(empty) do
      1 -> 7
      _ -> List.first(empty)
    end
    IO.inspect(r)
    IO.inspect(if map_size(m) > 5, do: 2, else: Map.get(m, "z"))
    IO.inspect(if map_size(m) > 0, do: 2, else: Map.get(m, "z"))
    c = cond do
      length(empty) == 3 -> 3
      true -> List.first(empty)
    end
    IO.inspect(c)
    t = try do
      if map_size(m) > 3, do: 1, else: Map.get(m, "q")
    rescue
      _ -> 0
    end
    IO.inspect(t)
    nested = case empty do
      [] -> (case length(empty) do 0 -> 2; _ -> List.first(empty) end)
      _ -> 3
    end
    IO.inspect(nested)
    w = with a when a != nil <- List.first(full), b when b != nil <- Enum.at(full, 1) do
      a + b
    end
    IO.inspect(w)
    w2 = with a when a != nil <- List.first(full), b when b != nil <- Enum.at(full, 5) do
      a + b
    end
    IO.inspect(w2)
    IO.inspect([1, List.first(empty), 3])
    IO.inspect([List.first(full), 9])
    IO.inspect({1, List.first(empty)})
  end
end

OptionArms.main()
