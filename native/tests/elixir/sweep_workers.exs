defmodule Worker do
  def start(parent, id) do
    spawn(fn ->
      receive do
        {:work, n} -> send(parent, {:done, id, n * n})
      end
    end)
  end
end

defmodule SweepWorkers do
  def main do
    parent = self()
    pids = for id <- 1..3, do: Worker.start(parent, id)
    Enum.each(Enum.with_index(pids, 1), fn {pid, i} -> send(pid, {:work, i * 10}) end)
    results = for _ <- 1..3 do
      receive do
        {:done, id, value} -> {id, value}
      after
        1000 -> {0, 0}
      end
    end
    IO.inspect(Enum.sort(results))
  end
end

SweepWorkers.main()
