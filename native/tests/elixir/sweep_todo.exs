defmodule Todo do
  defstruct id: 0, title: "", done: false
  def add(list, title), do: list ++ [%Todo{id: length(list) + 1, title: title}]
  def complete(list, id), do: Enum.map(list, fn t -> if t.id == id, do: %Todo{t | done: true}, else: t end)
  def pending(list), do: Enum.reject(list, & &1.done)
  def show(%Todo{done: true, title: t}), do: "[x] #{t}"
  def show(%Todo{title: t}), do: "[ ] #{t}"
end

defmodule SweepTodo do
  def main do
    list = [] |> Todo.add("write") |> Todo.add("test") |> Todo.add("ship")
    list = Todo.complete(list, 2)
    Enum.each(list, &IO.puts(Todo.show(&1)))
    IO.inspect(length(Todo.pending(list)))
    IO.inspect(Enum.find(list, &(&1.title == "ship")))
    IO.inspect(Enum.find(list, &(&1.title == "none")))
  end
end

SweepTodo.main()
