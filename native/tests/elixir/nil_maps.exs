defmodule Acc do
  def add(nil, v), do: %{total: v, count: 1}
  def add(m, v), do: %{m | total: m.total + v, count: m.count + 1}
  def mean(nil), do: 0
  def mean(m), do: div(m.total, m.count)
end
defmodule Queue2 do
  def new, do: {[], []}
  def push({f, b}, x), do: {f, [x | b]}
  def pop({[], []}), do: :empty
  def pop({[], b}), do: pop({Enum.reverse(b), []})
  def pop({[h | t], b}), do: {h, {t, b}}
end
defmodule Shape do
  def area({:circle, r}), do: 3.14159 * r * r
  def area({:rect, w, h}), do: w * h
  def area({:square, s}), do: area({:rect, s, s})
end
defmodule NilMaps do
  def main do
    a = Enum.reduce([4, 6, 8], nil, fn v, acc -> Acc.add(acc, v) end)
    IO.inspect(a.total)
    IO.inspect(a.count)
    IO.inspect(Acc.mean(a))
    q = Queue2.new() |> Queue2.push(1) |> Queue2.push(2)
    IO.inspect(Queue2.pop(q) |> elem(0))
    {_, rest} = Queue2.pop(q)
    IO.inspect(elem(Queue2.pop(rest), 0))
    IO.inspect(Enum.map([{:circle, 1.0}, {:rect, 2, 3}, {:square, 4}], &Shape.area/1))
  end
end

NilMaps.main()
