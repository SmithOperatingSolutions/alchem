defmodule MessageHelpers do
  def ticker(parent, n) do
    receive do
      :stop -> send(parent, {:ticks, n})
    end
  end

  defp wait() do
    receive do
      {:ticks, n} -> n
    end
  end

  def first_or_timeout() do
    receive do
      m -> m
    after
      10 -> :timeout
    end
  end

  def first_or_nil() do
    receive do
      m -> m
    after
      10 -> nil
    end
  end

  def main() do
    me = self()
    t = spawn(fn -> ticker(me, 3) end)
    send(t, :stop)
    n = wait()
    IO.puts(if n >= 1, do: "ticked #{n}", else: "no")
    send(self(), 5)
    IO.inspect(first_or_timeout())
    IO.inspect(first_or_timeout())
    send(self(), 7)
    IO.inspect(first_or_nil())
    IO.inspect(first_or_nil())
    IO.inspect(IO.puts(Enum.at([1, 2], 0)))
    IO.inspect(IO.puts(["a", "b"]))
    IO.inspect(IO.puts(List.first(["q"])))
    IO.puts(Enum.at([1, 2], 5))
    IO.puts([?h, ?i])
    said = IO.puts([?o, ?k])
    IO.inspect(said)
  end
end

MessageHelpers.main()
