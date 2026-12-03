defmodule UnsentArms do
  def main() do
    send(self(), {:ping, 1})
    receive do
      {:pong, n} -> IO.puts("pong #{n}")
      {:ping, n} -> IO.puts("ping #{n}")
      :stop ->
        IO.puts("stop")
        IO.puts("really")
    end
    receive do
      {:never, _} -> IO.puts("never")
    after
      50 -> IO.puts("timed out")
    end
  end
end

UnsentArms.main()
