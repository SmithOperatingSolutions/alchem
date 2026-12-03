defmodule Receive do
  def echo() do
    receive do
      {:ping, from, n} ->
        send(from, {:pong, n * 2})
        echo()
      {:add, from, a, b} ->
        send(from, {:sum, a + b})
        echo()
      :stop -> :ok
    end
  end

  def collect(total) do
    receive do
      {:sum, n} -> collect(total + n)
      {:pong, n} -> collect(total + n)
    after
      100 -> total
    end
  end

  def main() do
    me = self()
    pid = spawn(fn -> echo() end)
    send(pid, {:ping, me, 21})
    receive do
      {:pong, n} -> IO.puts("pong #{n}")
    end
    send(pid, {:add, me, 2, 3})
    send(pid, {:ping, me, 5})
    IO.puts("collected #{collect(0)}")
    send(pid, :stop)
    send(me, "hello")
    send(me, {1, 2})
    receive do
      {a, b} -> IO.puts("pair #{a + b}")
    end
    receive do
      text when is_binary(text) -> IO.puts("got " <> text)
    end
    receive do
      {:pong, _} -> IO.puts("unexpected")
    after
      0 -> IO.puts("nothing waiting")
    end
    worker = spawn_link(fn -> send(me, {:done, 7}) end)
    receive do
      {:done, n} -> IO.puts("done #{n} #{is_pid(worker)}")
    end
  end
end
Receive.main()
