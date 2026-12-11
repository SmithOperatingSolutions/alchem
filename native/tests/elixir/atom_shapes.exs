defmodule Kinds do
  def named(x) when is_atom(x), do: Atom.to_string(x)
  def named(x) when is_list(x), do: "list"
  def named(x) when is_integer(x), do: "integer"
  def named(_), do: "?"

  def labelled(x) do
    case x do
      a when is_atom(a) and a != :skip -> Atom.to_string(a)
      l when is_list(l) -> "list of " <> Integer.to_string(length(l))
      _ -> "other"
    end
  end
end

defmodule AtomShapes do
  def pick(n), do: if(n > 0, do: :ready, else: :done)

  def main do
    IO.puts(Kinds.named(:ready))
    IO.puts(Kinds.named(pick(0)))
    IO.puts(Kinds.named(nil))
    IO.puts(Kinds.named(true))
    IO.puts(Kinds.named(false))
    IO.puts(Kinds.named([1]))
    IO.puts(Kinds.named(1))
    IO.puts(Kinds.named("text"))
    IO.puts(Kinds.labelled(:go))
    IO.puts(Kinds.labelled(:skip))
    IO.puts(Kinds.labelled(nil))
    IO.puts(Kinds.labelled([1, 2]))
    send(self(), :ready)
    send(self(), pick(0))
    send(self(), 7)
    receive do
      m -> IO.puts(Kinds.named(m))
    end
    receive do
      m -> IO.puts(Kinds.named(m))
    end
    receive do
      m -> IO.puts(Kinds.named(m))
    end
  end
end

AtomShapes.main()
