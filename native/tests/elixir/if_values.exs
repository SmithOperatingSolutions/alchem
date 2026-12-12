defmodule IfValues do
  def said(x) do
    if x > 0 do
      IO.puts("said #{x}")
    end
  end

  def seven(x) do
    if x > 0 do
      7
    end
  end

  def word(x) do
    unless x > 0 do
      "neg"
    end
  end

  def nested(x) do
    if x > 0 do
      if x > 5 do
        "big"
      end
    end
  end

  def counted(n) do
    if n > 0 do
      IO.puts(n)
      counted(n - 1)
    end
  end

  def main do
    IO.inspect({said(1), said(0)})
    IO.inspect({seven(1), seven(0)})
    IO.inspect({word(-1), word(1)})
    IO.inspect({nested(9), nested(3), nested(0)})
    IO.inspect(counted(2))
    f = fn x ->
      if x > 0 do
        IO.puts("fn #{x}")
      end
    end
    IO.inspect({f.(1), f.(0)})
    g = fn x -> if x > 0 do x * 2 end end
    IO.inspect({g.(4), g.(-4)})
    x = 3
    r = if x > 0 do
      IO.puts("bound")
    end
    s = if x < 0 do
      IO.puts("never")
    end
    t = if x > 0 do
      x + 1
    end
    IO.inspect({r, s, t})
  end
end

IfValues.main()
