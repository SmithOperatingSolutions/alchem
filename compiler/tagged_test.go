package compiler

import (
	"strings"
	"testing"

	"github.com/SmithOperatingSolutions/alchem/compiler/syntax"
)

// A union of atoms and tagged tuples declared with @type is a sum type: the
// atoms and tuples build its values where it is expected, match it, and are
// how inspect writes it, from its own module and from others.
func TestTaggedUnions(t *testing.T) {
	output, err := buildAndRun(t, map[string]string{
		"counter.alc": `defmodule Counter do
  @typedoc "What a counter is asked."
  @type request :: :read | {:add, integer} | {:add, integer, String.t()}
  @type count :: integer

  def handle(:read, total: count): count do
    total
  end

  def handle({:add, n}: request(), total: count): count do
    total + n
  end

  def handle({:add, n, _why}, total: count): count do
    total + n
  end

  def parse(text: string): request do
    case Integer.parse(text) do
      {:ok, n} -> {:add, n}
      _ -> :read
    end
  end
end
`,
		"main.alc": `defmodule App do
  import "counter.alc"

  @opaque color :: :red | :green

  defp name(color: color): string do
    case color do
      :red -> "red"
      :green -> "green"
    end
  end

  def main() do
    IO.inspect(Counter.parse("3"))
    IO.inspect([Counter.parse("x"), {:add, 1, "why"}])
    IO.puts("#{Counter.handle({:add, 5}, 1)} #{Counter.handle(:read, 1)}")
    asked: Counter.request = {:add, 2}
    assert(asked == {:add, 2} and asked != :read)
    IO.puts(name(:green))
    fetched: result[integer, string] = {:ok, 4}
    IO.inspect(fetched)
    case fetched do
      {:ok, n} -> IO.puts("ok #{n}")
      {:error, reason} -> IO.puts(reason)
    end
  end
end
`})
	want := "{:add, 3}\n[:read, {:add, 1, \"why\"}]\n6 1\ngreen\nok(4)\nok 4\n"
	if err != nil || output != want {
		t.Fatalf("err=%v output=%q", err, output)
	}
}

func TestTaggedUnionErrors(t *testing.T) {
	cases := []struct{ declarations, body, want string }{
		{`@type r :: :a | {:b, integer}`, `x: r = :c`, "expected Main.r, found :c, which is not one of its shapes: :a | {:b, integer}"},
		{`@type r :: :a | {:b, integer}`, `x: r = {:b, "s"}`, "expected integer, found string"},
		{`@type r :: :a | {:b, integer}`, `x = {:b, 1} y: list[r] = [x]`, "give its binding that type: name: r = ..."},
		{`@type r :: :a | {:b, integer} def f(x: r): integer do case x do :a -> 1 end end`, `assert(true)`, "non-exhaustive"},
		{`@type r :: :a | {:b, integer} | {:b, integer}`, `assert(true)`, "@type r lists {:b, _} twice"},
		{`@type r :: :a | :a`, `assert(true)`, "@type r lists :a twice"},
		{`@type r :: :a | integer`, `assert(true)`, "a @type union lists atoms and tuples that start with an atom, not integer"},
		{`@type r :: {1, :a}`, `assert(true)`, "a tuple in a @type union starts with an atom"},
		{`@type r(t) :: :a`, `assert(true)`, "takes no parameters"},
		{`@type integer :: :a`, `assert(true)`, "lowercase name that no builtin type has"},
		{`@type Big :: :a`, `assert(true)`, "lowercase name"},
		{`@type a :: b @type b :: a def f(x: a): a do x end`, `assert(true)`, "stands for itself"},
		{`@type r :: :a`, `x: r = r()`, "undefined"},
		{``, `x: widget() = 1`, "unknown type"},
		{`@type r :: :a | {:b, integer}`, `x: r = Main.r.b(1)`, "a variant of r, declared with @type, is written {:b, _}"},
		{`@typep r :: :a | {:b, integer}`, `x: r = Main.r.a`, "a variant of r, declared with @typep, is written :a"},
		{`@type r :: :a | {:b, integer} def f(x: r): integer do case x do Main.r.a -> 1 _ -> 2 end end`, `assert(true)`, "is written :a"},
	}
	for _, tc := range cases {
		t.Run(tc.declarations+tc.body, func(t *testing.T) {
			_, err := syntax.Parse("defmodule Main do " + tc.declarations + " def main() do " + tc.body + " end end")
			if err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Fatalf("got %v, want %q", err, tc.want)
			}
		})
	}
}

// The formatter writes @type back, keeping consecutive ones together and
// breaking a long union as Elixir's formatter does.
func TestFormatTypeAttributes(t *testing.T) {
	source := `defmodule Main do
  @type count :: integer()
  @typep color :: :red | {:mixed, integer, list(integer)}
  @type long :: :first_alternative | {:second_alternative, integer} | {:third_alternative, string, string}

  def main() do
    c: color = :red
    IO.inspect(c)
  end
end
`
	want := `defmodule Main do
  @type count :: integer
  @typep color :: :red | {:mixed, integer, list[integer]}
  @type long ::
          :first_alternative
          | {:second_alternative, integer}
          | {:third_alternative, string, string}

  def main() do
    c: color = :red
    IO.inspect(c)
  end
end
`
	formatted, err := Format(source)
	if err != nil || formatted != want {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
	again, err := Format(formatted)
	if err != nil || again != formatted {
		t.Fatalf("not idempotent: %v\n%s", err, again)
	}
}
