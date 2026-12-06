defmodule Queue do
  defstruct front: [], back: []
  def new, do: %Queue{}
  def push(%Queue{back: b} = q, x), do: %Queue{q | back: [x | b]}
  def pop(%Queue{front: [], back: []}), do: :empty
  def pop(%Queue{front: [], back: b}), do: pop(%Queue{front: Enum.reverse(b), back: []})
  def pop(%Queue{front: [x | rest]} = q), do: {x, %Queue{q | front: rest}}
end

defmodule SweepQueue do
  def main do
    q = Queue.new() |> Queue.push(1) |> Queue.push(2) |> Queue.push(3)
    {a, q} = Queue.pop(q)
    {b, q} = Queue.pop(q)
    IO.inspect({a, b})
    IO.inspect(q)
    IO.inspect(Queue.pop(Queue.new()))
  end
end

SweepQueue.main()
