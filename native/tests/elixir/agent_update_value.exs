# Agent.update gives :ok, as Elixir's does, where its value is taken: given
# to a function, bound to a name, piped into, in a list.
defmodule Main do
  def main() do
    {:ok, ag} = Agent.start(fn -> 1 end)
    IO.inspect(Agent.update(ag, fn s -> s + 1 end))
    y = Agent.update(ag, fn s -> s * 3 end)
    IO.inspect(y)
    z = Agent.update(ag, fn s -> s - 1 end, 5000)
    IO.inspect(z)
    piped = ag |> Agent.update(fn s -> s + 10 end)
    IO.inspect(piped)
    IO.inspect([Agent.update(ag, fn s -> s * 2 end), :done])
    IO.inspect(Agent.get(ag, fn s -> s end))
    Agent.update(ag, fn s -> s + 1 end)
    IO.inspect(Agent.get(ag, fn s -> s end))
  end
end

Main.main()
