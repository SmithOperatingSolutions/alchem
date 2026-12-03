defmodule Exits do
  def main do
    ended = spawn(fn -> exit(:boom) end)
    quiet = spawn(fn -> exit(:normal) end)
    waiting = spawn(fn -> Process.sleep(10000) end)
    Process.sleep(50)
    IO.inspect({Process.alive?(ended), Process.alive?(quiet), Process.alive?(waiting)})
    IO.puts("main")
    exit(:normal)
    IO.puts("not here")
  end
end

Exits.main()
