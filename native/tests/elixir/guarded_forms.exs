defmodule Point do
  @derive JSON.Encoder
  defstruct x: 0, y: 0
end

defmodule GuardedForms do
  def depth(n) do
    if n == 0 do
      raise("bottom")
    end

    depth(n - 1) + 1
  end

  def main() do
    IO.inspect(for(n when n != nil <- [1, nil, 3], do: n + 1))
    IO.inspect(for {k, v} when v > 1 <- [{:a, 1}, {:b, 2}], do: k)
    IO.inspect(for x when rem(x, 2) == 0 <- 1..6, y <- [x], y > 2, do: y)

    for w when w != "b" <- ["a", "b", "c"] do
      IO.write(w)
    end

    IO.puts("")
    xs = [4, nil, 6]
    IO.inspect(xs)
    IO.inspect(Enum.filter(xs, fn v -> v != nil end))
    stopped = try do depth(3) rescue e -> Exception.message(e) end
    IO.inspect(stopped)
    IO.inspect((fn x -> x * 2 end).(21))
    IO.inspect((fn a, b -> a <> b end).("x", "y"))
    IO.inspect(IO.chardata_to_string(IO.ANSI.format([:green, "ok"], true)))
    IO.inspect(IO.chardata_to_string(IO.ANSI.format([:bright, :red, "no", " way"], false)))
    IO.inspect(IO.chardata_to_string("plain"))
    IO.puts(JSON.encode!(%Point{x: 1, y: 2}))
  end
end

GuardedForms.main()
