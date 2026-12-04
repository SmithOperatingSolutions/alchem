defmodule Main do
  def main do
    waiting = spawn(fn ->
      receive do
        :never -> :ok
      end
    end)
    IO.inspect(Process.alive?(waiting))
    receive do
      :never -> IO.puts("got")
    after
      10 -> IO.puts("timeout")
    end
    receive do
      {:data, n} -> IO.inspect(n)
    after
      10 -> IO.puts("no data")
    end
  end
end

Main.main()
