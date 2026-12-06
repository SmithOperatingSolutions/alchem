defmodule Light do
  def next(:red), do: :green
  def next(:green), do: :yellow
  def next(:yellow), do: :red
  def wait(:red), do: 30
  def wait(:green), do: 25
  def wait(_), do: 5
end

defmodule SweepLight do
  def main do
    states = Stream.iterate(:red, &Light.next/1) |> Enum.take(5)
    IO.inspect(states)
    IO.inspect(Enum.map(states, &Light.wait/1) |> Enum.sum())
    IO.inspect(Enum.zip(states, Enum.map(states, &Light.wait/1)))
  end
end

SweepLight.main()
