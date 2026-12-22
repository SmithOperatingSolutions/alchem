defmodule P do
  defstruct x: 0, y: "a"
end

defmodule Q do
  defstruct z: 0
end

defmodule Main do
  def of(%{x: x}), do: x

  def named(v) do
    case v do
      %{x: 0} -> "zero"
      %{y: "b" <> r} -> r
      %{} -> "any"
    end
  end

  def main do
    IO.inspect(of(%P{x: 5}))
    IO.inspect(named(%P{}))
    IO.inspect(named(%P{x: 1, y: "bcd"}))
    IO.inspect(named(%P{x: 1}))
    %{x: x} = %P{x: 7}
    IO.inspect(x)

    IO.inspect(for %{x: x} <- [%P{x: 1}, %P{x: 2}], do: x)
    IO.inspect(Enum.map([%P{x: 1}], fn %{x: x} -> x end))

    send(self(), %P{x: 9})

    receive do
      %{x: x} -> IO.inspect(x)
    end

    with %{z: z} <- %Q{z: 4} do
      IO.inspect(z)
    end
  end
end

Main.main()
