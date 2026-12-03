defmodule Main do
  def pick(n) do
    if n == 0 do nil else if n == 1 do {:ok, 5} else {:exit, "boom"} end end
  end

  def main() do
    x = nil
    IO.inspect(x)
    IO.inspect(x == :nil)
    IO.inspect([nil, :a, nil])
    IO.inspect({nil, 1})
    case :nil do
      nil -> IO.puts("matched")
      _ -> IO.puts("no")
    end
    Enum.each([0, 1, 2], fn n ->
      IO.inspect(pick(n))
      case pick(n) do
        {:ok, v} -> IO.puts("ok #{v}")
        {:exit, why} -> IO.puts("exit " <> why)
        nil -> IO.puts("nothing")
      end
    end)
  end
end

Main.main()
