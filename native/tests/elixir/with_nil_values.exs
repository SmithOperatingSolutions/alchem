defmodule WithNilValues do
  def first_two(xs) do
    with a when a != nil <- List.first(xs),
         b when b != nil <- Enum.at(xs, 1) do
      a + b
    end
  end

  def doubled(xs) do
    with a when a != nil <- List.first(xs) do
      a * 2
    end
  end

  def main() do
    IO.inspect(first_two([4, 5, 6]))
    IO.inspect(first_two([4]))
    IO.inspect(first_two([]))
    IO.inspect(doubled([4]))
    IO.inspect(doubled([]))
    IO.inspect(for(n when n != nil <- [1, nil, 3], do: n + 1))
    IO.inspect(for n <- [5, nil, 7], n != nil, do: n * 1000)
    n = length([1])

    IO.inspect(
      try do
        String.to_integer("12")
      rescue
        _ -> "bad"
      end
    )

    IO.inspect(
      try do
        String.to_integer("zz")
      rescue
        _ -> "bad"
      end
    )

    IO.inspect(
      case n do
        1 -> 2
        _ -> "s"
      end
    )

    IO.inspect(if n > 3 do 1 else "x" end)
  end
end

WithNilValues.main()
