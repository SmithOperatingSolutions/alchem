defmodule Todo do
  defstruct items: [], next_id: 1
  def add(%Todo{items: items, next_id: id} = t, text) do
    %{t | items: items ++ [%{id: id, text: text, done: false}], next_id: id + 1}
  end
  def complete(%Todo{items: items} = t, id) do
    %{t | items: Enum.map(items, fn i -> if i.id == id, do: %{i | done: true}, else: i end)}
  end
  def pending(%Todo{items: items}), do: Enum.reject(items, & &1.done) |> Enum.map(& &1.text)
end
defmodule Sweep12Todo do
  def main do
    t = %Todo{} |> Todo.add("milk") |> Todo.add("eggs") |> Todo.add("bread") |> Todo.complete(2)
    IO.inspect(Todo.pending(t))
    IO.inspect(t.next_id)
  end
end

Sweep12Todo.main()
