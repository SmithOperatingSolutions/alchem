defmodule SwitchArms do
  def first(), do: hd([1, 2.5])
  def zero(), do: hd([0, 2.5])

  def ending(n) do
    case n do
      0 -> :origin
      other -> other
    end
  end

  def main do
    x = case first() do
      0 -> :origin
      other -> other
    end
    y = case zero() do
      0 -> :origin
      other -> other
    end
    IO.inspect({x, y})
    a = case first() do
      0 -> 0.5
      other -> other
    end
    b = case zero() do
      0 -> 0.5
      other -> other
    end
    IO.inspect({a, b})
    c = if first() == 0, do: "zero", else: first()
    d = if zero() == 0, do: "zero", else: zero()
    IO.inspect({c, d})
    IO.inspect({ending(first()), ending(zero())})
    {opts, _, _} = OptionParser.parse(["--level", "debug", "--port", "80"], strict: [level: :string, port: :integer])
    level = case Keyword.get(opts, :level) do
      nil -> :none
      other -> other
    end
    IO.inspect(level)
    port = if opts[:port] == nil, do: 4000, else: opts[:port]
    IO.inspect(port + 1)
  end
end

SwitchArms.main()
