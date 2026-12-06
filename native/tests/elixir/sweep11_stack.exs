defmodule Stack do
  defstruct items: []
  def push(%Stack{items: i} = s, x), do: %{s | items: [x | i]}
  def pop(%Stack{items: []}), do: {:error, :empty}
  def pop(%Stack{items: [h | t]} = s), do: {:ok, h, %{s | items: t}}
end
defmodule Sweep11Stack do
  def main do
    s = %Stack{} |> Stack.push(1) |> Stack.push(2)
    {:ok, v, s} = Stack.pop(s)
    IO.inspect(v)
    {:ok, v2, s} = Stack.pop(s)
    IO.inspect(v2)
    IO.inspect(Stack.pop(s))
  end
end

Sweep11Stack.main()
