defmodule Main do
  # A process registered in a supervisor's registry is linked to it: it is
  # told of the registry's end, or ends with it.
  def told do
    receive do
      {:EXIT, _, why} -> IO.inspect({:told, why})
    after
      500 -> IO.puts("nothing")
    end
  end

  def main do
    Process.flag(:trap_exit, true)
    {:ok, s} = Supervisor.start_link([{Registry, keys: :unique, name: Names}], strategy: :one_for_one)

    p =
      spawn(fn ->
        {:ok, _} = Registry.register(Names, "p", 1)

        receive do
          :never -> :ok
        end
      end)

    ref = Process.monitor(p)
    {:ok, _} = Registry.register(Names, "main", 1)
    Process.sleep(50)
    IO.inspect(Registry.count(Names))
    IO.inspect(Supervisor.stop(s))

    receive do
      {:DOWN, ^ref, :process, _, why} -> IO.inspect({:down, why})
    after
      500 -> IO.puts("alive")
    end

    told()
    told()
  end
end

Main.main()
