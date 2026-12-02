package compiler

import (
	"strings"
	"testing"

	"github.com/SmithOperatingSolutions/alchem/compiler/syntax"
)

// A module that uses GenServer runs its callbacks in a server that another
// module starts, calls, casts to, sends to and stops, as Elixir does.
func TestGenServerAcrossModules(t *testing.T) {
	output, err := buildAndRun(t, map[string]string{
		"counter.alc": `defmodule Counter do
  use GenServer

  @type request :: :read | {:add, integer}

  def start_link(initial: integer): GenServer.on_start[server] do
    GenServer.start_link(__MODULE__, initial, name: __MODULE__)
  end

  @impl true
  def init(initial: integer) do
    {:ok, initial}
  end

  @impl true
  def handle_call(:read, _from: GenServer.from[integer], total: integer) do
    {:reply, total, total}
  end

  def handle_call({:add, n}: request, _from, total) do
    {:reply, total + n, total + n}
  end

  @impl true
  def handle_info(text: string, total: integer) do
    IO.puts("#{text} #{total}")
    {:noreply, total}
  end
end
`,
		"main.alc": `defmodule App do
  import "counter.alc"

  defp read(counter: Counter.server): integer do
    GenServer.call(counter, :read)
  end

  def main() do
    {:ok, counter} = Counter.start_link(1)
    IO.inspect(GenServer.call(Counter, {:add, 2}))
    send(counter, "total")
    IO.inspect(read(counter))
    GenServer.stop(Counter)
    case GenServer.whereis(Counter) do
      some(_) -> IO.puts("running")
      none -> IO.puts("stopped")
    end
  end
end
`})
	want := "3\ntotal 3\n3\nstopped\n"
	if err != nil || output != want {
		t.Fatalf("err=%v output=%q", err, output)
	}
}

func TestGenServerErrors(t *testing.T) {
	const call = "@type r :: :a | {:b, integer} def init(n: integer) do {:ok, n} end def handle_call(:a: r, _from: GenServer.from[integer], n: integer) do {:reply, n, n} end def handle_call({:b, k}, _from, n) do {:reply, k, n} end"
	cases := []struct{ declarations, body, want string }{
		{`use GenServer def handle_cast(n: integer, s: integer) do {:noreply, s} end`, `assert(true)`, "defines init/1"},
		{`use GenServer def init(n) do {:ok, n} end def handle_cast(n: integer, s: integer) do {:noreply, s} end`, `assert(true)`, "the parameter of init needs a type"},
		{`use GenServer def init(n: integer) do {:ok, n} end`, `assert(true)`, "whose last parameter gives the state's type"},
		{`use GenServer def init(n: integer) do {:ok, n} end def handle_cast(n: integer, s: integer) do {:noreply, s} end def handle_info(n: integer, s: string) do {:noreply, s} end`, `assert(true)`, "handle_cast takes the state as integer, and handle_info as string"},
		{`use GenServer def init(n: integer) do {:ok, n} end def handle_call(n: integer, from: integer, s: integer) do {:reply, n, s} end`, `assert(true)`, "the second parameter of handle_call is the caller"},
		{`use GenServer def init(n: integer) do {:ok, n} end def handle_cast(n: integer, s: integer) do {:reply, n, s} end`, `assert(true)`, "found {:reply, _, _}, which is not one of its shapes: {:noreply, state} | {:noreply, state, {:continue, value}} | {:stop, reason, state}"},
		{`use GenServer ` + call, `{:ok, s} = GenServer.start_link(Main, 1) GenServer.call(s, :c)`, "expected Main.r, found :c, which is not one of its shapes: :a | {:b, integer}"},
		{`use GenServer ` + call, `{:ok, s} = GenServer.start_link(Main, 1) GenServer.cast(s, :a)`, "Main has no handle_cast/2"},
		{`use GenServer ` + call, `{:ok, s} = GenServer.start_link(Main, 1) x: string = GenServer.call(s, :a)`, "expected string, found integer"},
		{`use GenServer ` + call, `GenServer.start_link(Main, 1, name: 5)`, "name: takes an atom or the module's name"},
		{`use GenServer ` + call, `GenServer.start_link(Main, 1, links: true)`, "takes the options name:"},
		{`use GenServer ` + call, `GenServer.call(5, :a)`, "takes a server started with GenServer.start_link"},
		{`use GenServer ` + call, `GenServer.multi_call(Main, :a)`, "is not one of GenServer's functions"},
		{``, `GenServer.call(Main, :a)`, "takes a module that uses GenServer; Main does not"},
		{`def f(s: server): integer do 1 end`, `assert(true)`, "written alone it is the server of a module that uses GenServer"},
		{`struct GenServerReply do a: integer end use GenServer ` + call, `assert(true)`, "use GenServer declares GenServerReply"},
		{`def f(a: list[tuple[atom, integer]], b: integer): integer do b end`, `f(x: 1, 2)`, "arguments written name: value come after the others"},
	}
	for _, tc := range cases {
		t.Run(tc.declarations+tc.body, func(t *testing.T) {
			_, err := syntax.Parse("defmodule Main do " + tc.declarations + " def main() do " + tc.body + " end end")
			if err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Fatalf("got %v, want %q", err, tc.want)
			}
		})
	}
	if _, err := syntax.Parse("defmodule Main do def main() do assert(true) end @impl true end"); err == nil || !strings.Contains(err.Error(), "@impl true is not followed by a function") {
		t.Fatalf("got %v", err)
	}
}

// alchem fmt keeps @impl, the options a call ends with and GenServer.from
// as they were written.
func TestFormatGenServer(t *testing.T) {
	source := `defmodule Counter do
  use GenServer

  @type request :: :read

  def start_link(initial: integer): GenServer.on_start[server] do
    GenServer.start_link(__MODULE__, initial, name: __MODULE__, timeout: 100)
  end

  # Callbacks
  @impl true
  # the first state
  def init(initial: integer) do
    {:ok, initial}
  end

  @doc """
  Reads the total.
  """
  # between the doc and the mark
  @impl GenServer
  def handle_call(:read: request, _from: GenServer.from[integer], total: integer) do
    {:reply, total, total}
  end

  def main() do
    {:ok, counter} = start_link(1)
    IO.inspect(GenServer.call(counter, :read))
  end
end
`
	formatted, err := Format(source)
	if err != nil || formatted != source {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
}
