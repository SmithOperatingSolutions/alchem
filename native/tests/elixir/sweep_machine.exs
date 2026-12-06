defmodule Machine do
  def run(state, []), do: state
  def run(state, [event | rest]), do: run(step(state, event), rest)
  defp step(:idle, :coin), do: :ready
  defp step(:ready, :push), do: :idle
  defp step(:ready, :coin), do: :ready
  defp step(state, _), do: state
end

defmodule SweepMachine do
  def main do
    IO.inspect(Machine.run(:idle, [:coin, :push]))
    IO.inspect(Machine.run(:idle, [:push, :coin, :coin]))
    IO.inspect(Enum.scan([:coin, :push, :push], :idle, fn e, s -> if e == :coin, do: :ready, else: s end))
  end
end

SweepMachine.main()
