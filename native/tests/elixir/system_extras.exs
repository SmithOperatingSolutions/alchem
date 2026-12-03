defmodule SystemExtras do
  def main do
    System.at_exit(fn status -> IO.puts("first handler #{status}") end)
    System.at_exit(fn status -> IO.puts("second handler #{status}") end)
    a = System.unique_integer([:positive, :monotonic])
    b = System.unique_integer([:positive, :monotonic])
    c = System.unique_integer()
    IO.inspect({a > 0, b > a, c != a and c != b})
    IO.inspect(Enum.uniq(Enum.map(1..100, fn _ -> System.unique_integer() end)) |> length())
    IO.inspect({System.schedulers() >= 1, System.schedulers_online() >= 1})
    try do
      System.unique_integer([:loud])
    rescue
      e -> IO.puts(Exception.message(e))
    end
    IO.puts("main done")
  end
end

SystemExtras.main()
