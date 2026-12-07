defmodule VoidValues do
  def say(x) do
    IO.puts("said #{x}")
  end

  def main() do
    x = IO.puts("bound")
    IO.inspect(x)
    IO.inspect(IO.puts(5))
    IO.inspect(IO.puts(1.5))
    IO.inspect(IO.puts(:atom))
    IO.inspect(IO.puts(true))
    IO.inspect(IO.write("written\n"))
    IO.inspect(IO.warn("warned"))
    IO.inspect(IO.puts(:stderr, "to standard error"))
    IO.inspect(IO.binwrite("bytes\n"))
    IO.inspect(Enum.each([1, 2], fn n -> n end))
    IO.inspect(Stream.run(Stream.map([1], &(&1 + 1))))
    IO.inspect(System.put_env("VOID_VALUES", "set"))
    IO.inspect(System.delete_env("VOID_VALUES"))
    IO.inspect(File.write!("void.txt", "x"))
    IO.inspect(File.rm!("void.txt"))
    IO.inspect(for n <- [1, 2], do: IO.puts(n))
    lines = for s <- ["p", "q"] do
      t = s <> "!"
      IO.puts(t)
    end
    IO.inspect(lines)
    IO.inspect(Enum.map(["a"], fn s -> IO.puts(s) end))
    IO.inspect(Enum.map([1, 2], fn n ->
      case n do
        1 -> IO.puts("one")
        _ -> IO.write("other\n")
      end
    end))
    IO.inspect(Enum.map([5], fn n -> if n > 1 do IO.puts("big") else IO.puts("small") end end))
    IO.inspect(Enum.map(["dir"], fn d -> File.mkdir_p!(d) end))
    IO.inspect(say(1))
    IO.inspect(Enum.map([3], fn n -> say(n) end))
    IO.inspect(for n <- [4], do: say(n))
    Enum.each([6], fn n -> IO.puts(n) end)
  end
end

VoidValues.main()
