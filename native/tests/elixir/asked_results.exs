defmodule AskedResults do
  # What is written of a function says what it gives and never changes
  # it: one that ends in IO.puts gives :ok, as Elixir's does, and is
  # written fn[..., atom]; one asked for the empty tuple ends with {}.
  def told(f) do
    f.(1)
  end

  def each(items, f) do
    Enum.each(items, fn item -> f.(item) end)
    length(items)
  end

  def shown(items) do
    for item <- items do
      IO.puts("shown " <> item)
    end
  end

  def done(items) do
    for item <- items do
      IO.puts("done " <> item)
      {}
    end
  end

  def main do
    IO.inspect(told(fn n -> IO.puts("told #{n}") end))

    unit = fn n ->
      IO.puts("unit #{n}")
      {}
    end

    IO.inspect(unit.(2))
    empty = fn _ -> {} end
    IO.inspect(empty.(2))
    said = fn n -> IO.puts(:stderr, "said #{n}") end
    IO.inspect(said.(3))
    written = fn n -> IO.write("written #{n}\n") end
    IO.inspect(written.(4))

    either = fn n ->
      if n > 0 do
        IO.puts("more")
      else
        :none
      end
    end

    IO.inspect({either.(1), either.(0)})
    IO.inspect(each([5, 6], fn n -> IO.puts("each #{n}") end))
    IO.inspect(Enum.map([7, 8], fn n -> IO.puts("map #{n}") end))
    plain = fn n -> IO.puts("plain #{n}") end
    IO.inspect(plain.(9))
    IO.inspect(shown(["a", "b"]))
    IO.inspect(done(["c"]))
  end
end

AskedResults.main()
