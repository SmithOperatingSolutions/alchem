defmodule Schedule do
  def slots(start, finish, step) do
    Stream.iterate(start, &(&1 + step)) |> Stream.take_while(&(&1 < finish)) |> Enum.to_list()
  end
  def format(minutes), do: "#{div(minutes, 60)}:#{String.pad_leading(Integer.to_string(rem(minutes, 60)), 2, "0")}"
end

defmodule SweepSchedule do
  def main do
    Schedule.slots(9 * 60, 11 * 60, 45) |> Enum.map(&Schedule.format/1) |> Enum.each(&IO.puts/1)
    IO.inspect(Enum.chunk_every(1..7, 3))
    IO.inspect(Enum.zip_with([1, 2], [10, 20], &+/2))
  end
end

SweepSchedule.main()
