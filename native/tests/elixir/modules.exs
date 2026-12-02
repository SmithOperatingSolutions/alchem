defmodule Mods do
  def which(a) do
    case a do
      Counter -> "counter"
      Foo.Bar -> "foo bar"
      __MODULE__ -> "me"
      _ -> "other"
    end
  end

  def main do
    IO.inspect(Counter)
    IO.inspect([Counter, Foo.Bar, __MODULE__, :ok])
    IO.inspect(Counter == :"Elixir.Counter")
    IO.inspect(Atom.to_string(Foo.Bar))
    IO.inspect(Enum.map([Counter, Foo.Bar, Mods, :x], fn a -> which(a) end))
    IO.inspect({Counter, 1})
    IO.inspect([{Counter, 1}])
  end
end
Mods.main()
