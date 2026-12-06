defmodule Queue2 do
  def new, do: {[], []}
  def push({f, b}, x), do: {f, [x | b]}
  def pop({[], []}), do: :empty
  def pop({[], b}), do: pop({Enum.reverse(b), []})
  def pop({[h | t], b}), do: {h, {t, b}}
end

defmodule Sweep11Queue do
  def main do
    q = Queue2.new() |> Queue2.push(1) |> Queue2.push(2) |> Queue2.push(3)
    {a, q} = Queue2.pop(q)
    {b, q} = Queue2.pop(q)
    IO.inspect({a, b})
    IO.inspect(Queue2.pop(q) |> elem(0))
  end
end

Sweep11Queue.main()
