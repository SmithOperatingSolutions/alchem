defmodule Queue2 do
  def run(jobs) do
    parent = self()
    Enum.each(jobs, fn {id, ms} ->
      spawn(fn ->
        Process.sleep(ms)
        send(parent, {:finished, id})
      end)
    end)
    collect(length(jobs), [])
  end
  defp collect(0, done), do: Enum.reverse(done)
  defp collect(n, done) do
    receive do
      {:finished, id} -> collect(n - 1, [id | done])
    after
      2000 -> Enum.reverse(done)
    end
  end
end

defmodule SweepJobs do
  def main do
    IO.inspect(Queue2.run([{:a, 30}, {:b, 10}, {:c, 20}]))
  end
end

SweepJobs.main()
