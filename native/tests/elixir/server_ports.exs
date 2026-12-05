defmodule Runner do
  use GenServer

  def start_link(command), do: GenServer.start_link(__MODULE__, command)

  @impl true
  def init(command) do
    port = Port.open({:spawn, command}, [:binary, :exit_status])
    {:ok, %{output: "", status: -1, held: is_port(port)}}
  end

  @impl true
  def handle_info({_port, {:data, data}}, state) do
    {:noreply, %{state | output: state.output <> data}}
  end

  def handle_info({_port, {:exit_status, status}}, state) do
    {:noreply, %{state | status: status}}
  end

  @impl true
  def handle_call(:result, _from, state) do
    {:reply, {state.output, state.status, state.held}, state}
  end
end

defmodule Counter do
  use GenServer

  def start_link(name), do: GenServer.start_link(__MODULE__, name)

  @impl true
  def init(name) do
    {:ok, %{name: name, count: 0}}
  end

  @impl true
  def handle_call(:bump, _from, state) do
    {:reply, state.count + 1, %{state | count: state.count + 1}}
  end

  def handle_call(:size, _from, state) do
    {:reply, String.length(state.name), state}
  end

  def handle_call(:name, _from, state) do
    {:reply, state.name, state}
  end
end

defmodule ServerPorts do
  def main do
    {:ok, runner} = Runner.start_link("echo from-port")
    Process.sleep(300)
    IO.inspect(GenServer.call(runner, :result))
    {:ok, counter} = Counter.start_link("abc")
    IO.inspect(GenServer.call(counter, :bump))
    IO.inspect(GenServer.call(counter, :bump))
    IO.inspect(GenServer.call(counter, :size))
    name = GenServer.call(counter, :name)
    IO.puts(String.upcase(name))
    IO.inspect(GenServer.call(counter, :bump) + 10)
    IO.puts("#{GenServer.call(counter, :name)} has #{GenServer.call(counter, :bump)}")
    IO.inspect(GenServer.call(counter, :name) == "abc")
  end
end

ServerPorts.main()
