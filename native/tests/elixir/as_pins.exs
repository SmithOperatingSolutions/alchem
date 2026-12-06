defmodule Score do
  defstruct name: "", points: 0
end
defmodule AsPins do
  def pick(s, from) do
    case s do
      %Score{name: ^from} = x -> x.points
      _ -> 0
    end
  end
  def tag(s) do
    case s do
      x = %Score{points: 0} -> {:none, x.name}
      %Score{name: "b"} = x -> {:bee, x.points}
      x -> {:other, x.name}
    end
  end
  def main do
    s = %Score{name: "a", points: 4}
    IO.inspect(pick(s, "a"))
    IO.inspect(pick(s, "q"))
    IO.inspect(tag(%Score{name: "z"}))
    IO.inspect(tag(%Score{name: "b", points: 2}))
    IO.inspect(tag(s))
    r = case {:ok, 5} do
      {:ok, v} = whole -> {v, whole}
      _ -> {0, {:error, 0}}
    end
    IO.inspect(r)
    q = case %{a: 1} do
      %{a: n} = all -> {n, map_size(all)}
    end
    IO.inspect(q)
    x = 3
    y = if x > 5, do: x, else: nil
    IO.inspect(y)
    z = if x > 0, do: x * 2, else: nil
    IO.inspect(z)
    w = case {:error, 5} do
      {:ok, v} -> v
      _ -> nil
    end
    IO.inspect(w || 0)
    p = case {:ok, 5} do
      {:ok, v} -> {v, v}
      _ -> nil
    end
    IO.inspect(p)
    if p do IO.puts("yes") end
  end
end

AsPins.main()
