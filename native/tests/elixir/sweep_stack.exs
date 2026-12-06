defmodule Stack do
  def new, do: []
  def push(stack, item), do: [item | stack]
  def pop([]), do: {:error, :empty}
  def pop([head | tail]), do: {:ok, head, tail}
end

defmodule SweepStack do
  def main do
    s = Stack.new() |> Stack.push(1) |> Stack.push(2)
    case Stack.pop(s) do
      {:ok, top, rest} -> IO.puts("top #{top}, #{length(rest)} left")
      {:error, reason} -> IO.puts("error #{reason}")
    end
    IO.inspect(Stack.pop([]))
  end
end

SweepStack.main()
