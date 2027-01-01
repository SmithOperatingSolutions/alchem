defmodule KeywordAtoms do
  def kind(x) when is_integer(x), do: :integer
  def kind(x) when is_atom(x), do: :atom
  def kind(_), do: :other

  def main do
    # Sent as messages.
    send(self(), :end)
    send(self(), :do)
    send(self(), :fn)
    send(self(), {:end, 1})
    receive do
      :end -> IO.puts("end")
    end
    receive do
      :do -> IO.puts("do")
    end
    receive do
      :fn -> IO.puts("fn")
    end
    receive do
      {:end, n} -> IO.inspect({:end, n})
    end
    # An arm that begins with one, of a receive and of a case.
    send(self(), :after)
    receive do
      :after -> IO.puts("after")
    end
    word = List.last([:do, :end])
    case word do
      :end -> IO.puts("the end")
      _ -> IO.puts("not the end")
    end
    # Among values of several types.
    row = [1, "a", [2, ["b"]]]
    IO.inspect(List.flatten(row, [:end]))
    IO.inspect([:end, 1, [2]])
    IO.inspect([:do, :fn, 1, {2, 3}])
    IO.inspect([:a, 1, {2, 3}])
    IO.inspect([1, :a, :b, [2]])
    IO.inspect([:a, nil, 1, [2]])
    IO.inspect(Enum.map([:end, 1, [2]], fn v -> kind(v) end))
    IO.inspect(Enum.filter([:end, 1, [2], :do], &is_atom/1))
  end
end

KeywordAtoms.main()
