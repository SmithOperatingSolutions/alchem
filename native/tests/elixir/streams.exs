defmodule Main do
  def values(results) do
    Enum.map(results, fn
      {:ok, v} -> v
      _ -> -1
    end)
  end

  def main() do
    IO.inspect(values(Task.async_stream([1, 2, 3], fn n -> n * n end) |> Enum.to_list()))
    IO.inspect(Task.async_stream(1..4, fn n -> n + 1 end, max_concurrency: 2) |> Enum.map(fn {:ok, v} -> v end))
    IO.inspect(values(Task.async_stream([30, 1, 10], fn wait ->
      Process.sleep(wait)
      wait
    end, max_concurrency: 3, timeout: 1000) |> Enum.to_list()))
    {:ok, sup} = Task.Supervisor.start_link()
    IO.inspect(values(Task.Supervisor.async_stream(sup, [1, 2], fn n -> n * 10 end) |> Enum.to_list()))
    IO.inspect(values(Task.Supervisor.async_stream_nolink(sup, [1, 2], fn n -> div(10, n) end) |> Enum.to_list()))
    {:ok, _} = Task.Supervisor.start_link(name: Streams)
    IO.inspect(hd(Task.Supervisor.async_stream(Streams, [3], fn n -> n end, max_concurrency: 1) |> Enum.to_list()))
  end
end

Main.main()
