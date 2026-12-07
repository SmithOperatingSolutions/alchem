defmodule Stack do
  @moduledoc """
  A GenServer written as Elixir writes one: callbacks returning tagged tuples.
  """
  use GenServer

  def start_link(items) do
    GenServer.start_link(__MODULE__, items, name: __MODULE__)
  end

  def push(item) do
    GenServer.call(__MODULE__, {:push, item})
  end

  @impl true
  def init(items) do
    if items == [-1] do
      :ignore
    else
      if items == [-2] do
        {:stop, :bad_items}
      else
        {:ok, items, {:continue, :announce}}
      end
    end
  end

  @impl true
  def handle_continue(:announce, items) do
    IO.puts("started with #{length(items)}")
    {:noreply, items}
  end

  @impl true
  def handle_call(:pop, _from, items) do
    case items do
      [top | rest] -> {:reply, top, rest}
      [] -> {:reply, -1, []}
    end
  end

  def handle_call(:size, _from, items) do
    {:reply, length(items), items}
  end

  def handle_call(:wait, from, items) do
    Process.send_after(self(), {:log, "waited"}, 1)
    GenServer.reply(from, 100)
    {:noreply, items}
  end

  def handle_call(:release, _from, items) do
    {:stop, :normal, length(items), items}
  end

  def handle_call({:push, item}, _from, items) do
    {:reply, length(items) + 1, [item | items]}
  end

  @impl true
  def handle_cast(:clear, _items) do
    {:noreply, []}
  end

  def handle_cast({:push, item}, items) do
    {:noreply, [item | items]}
  end

  @impl true
  def handle_info(:tick, items) do
    IO.puts("tick at #{length(items)}")
    {:noreply, items}
  end

  def handle_info({:log, text}, items) do
    IO.puts("log: #{text}")
    {:noreply, items}
  end

  @impl true
  def terminate(reason, items) do
    IO.puts("terminate #{reason} with #{inspect(items)}")
    :ok
  end

  def main() do
    {:ok, stack} = Stack.start_link([1, 2])
    IO.inspect(GenServer.call(stack, :size))
    IO.inspect(push(3))
    GenServer.cast(Stack, {:push, 4})
    IO.inspect(GenServer.call(Stack, :pop))
    send(stack, :tick)
    IO.inspect(GenServer.call(stack, :size, 1000))
    IO.inspect(GenServer.call(stack, :wait))
    Process.sleep(20)

    case Stack.start_link([]) do
      {:error, _} -> IO.puts("already started")
      _ -> IO.puts("started twice")
    end

    case GenServer.whereis(Stack) do
      nil -> IO.puts("not running")
      found -> IO.inspect(GenServer.call(found, :pop))
    end

    GenServer.cast(stack, :clear)
    IO.inspect(GenServer.call(stack, :release))

    case GenServer.whereis(Stack) do
      nil -> IO.puts("stopped")
      _ -> IO.puts("still running")
    end

    IO.inspect(GenServer.start(Stack, [-1]))
    IO.inspect(GenServer.start(Stack, [-2]))
    {:ok, other} = GenServer.start(Stack, [5])
    IO.inspect(GenServer.call(other, :pop))
    GenServer.stop(other)
  end
end

Stack.main()
