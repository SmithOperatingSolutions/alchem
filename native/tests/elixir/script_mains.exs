# A script whose statements call the main of several modules, as Elixir
# runs one: each call is made, in order, as any other function's.
defmodule Greeter do
  def main do
    IO.puts("Greeter.main")
    Outer.Inner.main()
  end
end

defmodule Outer.Inner do
  def main do
    IO.puts("Outer.Inner.main")
    :inner
  end
end

defmodule Countdown do
  def main(0), do: :done

  def main(n) when n > 0 do
    IO.puts("count #{n}")
    main(n - 1)
  end

  def twice(f), do: [f.(), f.()]
end

defmodule Labels do
  def main(name, times) do
    String.duplicate(name, times)
  end
end

IO.puts("before")
Greeter.main()
Greeter.main()
IO.inspect(Countdown.main(3))
IO.inspect(Countdown.twice(&Outer.Inner.main/0))
IO.inspect(Enum.map([1, 2], &Countdown.main/1))
IO.puts(Labels.main("ab", 3))

try do
  Countdown.main(-1)
rescue
  e in FunctionClauseError -> IO.puts(Exception.message(e))
end

IO.puts("after")
