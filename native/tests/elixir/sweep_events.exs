defmodule Events do
  def summarize(events) do
    events
    |> Enum.group_by(& &1.type)
    |> Enum.map(fn {type, list} -> {type, length(list), list |> Enum.map(& &1.ms) |> Enum.sum()} end)
    |> Enum.sort()
  end
end

defmodule SweepEvents do
  def main do
    events = [%{type: :click, ms: 10}, %{type: :view, ms: 200}, %{type: :click, ms: 15}]
    for {type, n, total} <- Events.summarize(events), do: IO.puts("#{type}: #{n} (#{total}ms)")
    IO.inspect(Enum.frequencies_by(events, & &1.type))
    IO.inspect(Enum.max_by(events, & &1.ms).type)
  end
end

SweepEvents.main()
