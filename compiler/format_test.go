package compiler

import (
	"encoding/json"
	"github.com/SmithOperatingSolutions/alchem/compiler/syntax"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"
)

func TestFormatCompleteGrammar(t *testing.T) {
	paths, err := filepath.Glob("../tests/fixtures/*.alc")
	if err != nil {
		t.Fatal(err)
	}
	for _, path := range paths {
		t.Run(filepath.Base(path), func(t *testing.T) {
			data, err := os.ReadFile(path)
			if err != nil {
				t.Fatal(err)
			}
			formatted, err := Format(string(data))
			if err != nil {
				t.Fatal(err)
			}
			again, err := Format(formatted)
			if err != nil || again != formatted {
				t.Fatalf("not idempotent: %v\n%s", err, formatted)
			}
			// Check the formatted file in a copy of the fixtures, so that files
			// which import their neighbours still resolve.
			copied := t.TempDir()
			if err := os.CopyFS(copied, os.DirFS(filepath.Dir(path))); err != nil {
				t.Fatal(err)
			}
			target := filepath.Join(copied, filepath.Base(path))
			if err := os.WriteFile(target, []byte(formatted), 0600); err != nil {
				t.Fatal(err)
			}
			if err := Check(target); err != nil {
				t.Fatalf("format invalidated program: %v", err)
			}
			if !strings.HasSuffix(formatted, "\n") {
				t.Fatal("missing newline")
			}
		})
	}
}

// Statements have no terminator, so formatting must never make one statement
// start with a parenthesis the author did not write.
func TestFormatPreservesStatementBoundaries(t *testing.T) {
	source := `defmodule F do
  def pick(xs: list[fn[integer,integer]]): integer do
    y = 1
    xs[0](y)
    t = {1, "a"}
    z = -(5)
    assert(t[0] == 1)
    assert((1 + 2) * 3 == 9)
    return [z][0]
  end
  def main() do
    f = fn(n: integer): integer do
      return n + 1
    end
    assert(pick([f]) == -5)
  end
end
`
	formatted, err := Format(source)
	if err != nil {
		t.Fatal(err)
	}
	again, err := Format(formatted)
	if err != nil || again != formatted {
		t.Fatalf("not idempotent: %v\n%s\n%s", err, formatted, again)
	}
	if _, err := syntax.Parse(source); err != nil {
		t.Fatal(err)
	}
	if _, err := syntax.Parse(formatted); err != nil {
		t.Fatalf("format invalidated program: %v\n%s", err, formatted)
	}
	for _, want := range []string{"    xs[0](y)\n", "    z = -5\n", "t[0] == 1"} {
		if !strings.Contains(formatted, want) {
			t.Fatalf("missing %q in\n%s", want, formatted)
		}
	}
}

// Formatting changes how a program is written, never what it means: the
// syntax tree of every fixture is the same before and after, ignoring
// positions.
func TestFormatKeepsMeaning(t *testing.T) {
	paths, err := filepath.Glob("../tests/fixtures/*.alc")
	if err != nil {
		t.Fatal(err)
	}
	positions := regexp.MustCompile(`"(Line|Column)":\d+,?`)
	generated := regexp.MustCompile(`\$\d+_\d+`)
	shape := func(source string) string {
		program, err := syntax.ParseSyntax(source)
		if err != nil {
			t.Fatal(err)
		}
		program.Leading = nil
		data, err := json.Marshal(program)
		if err != nil {
			t.Fatal(err)
		}
		// Names the parser makes up carry the position they were made at.
		return generated.ReplaceAllString(positions.ReplaceAllString(string(data), ""), "$$")
	}
	tricky := t.TempDir() + "/tricky.alc"
	if err := os.WriteFile(tricky, []byte(`defmodule Tricky do
  def main() do
    a = 1
    b = 2
    c = 3
    x = a - (b - c)
    y = (a - b) - c
    z = 2 ** (3 ** 2)
    w = (2 ** 3) ** 2
    v = (a + b) * c
    u = a + b * c
    s = ("a" <> "b") <> ("c" <> "d")
    r = (a < b) == (b < c)
    q = not (a == b) and (b == c or c == a)
    p = (a == b) or (b == c) and true
    o = [1, 2] ++ ([3] -- [3])
    m = (1..3) |> Enum.map(fn n -> n * (n + 1) end)
    l = 1..(c + 1)//2
    k = (a in [1, 2]) == true
    g = (a not in [1, 2]) == (not (b in [3]))
    e = ([a] |> Enum.map(fn n -> n end)) |> Enum.count()
    d = Enum.map([fn -> a end], fn make -> make.() end)
    t = fn -> a end
    n = t.()
    j = (a |> Integer.to_string()) <> "x"
    i = -(a + b)
    h = &(&1 * (&1 + 1))
    f = %{"k" => a + b}["k"] - (c - a)
  end
end
`), 0600); err != nil {
		t.Fatal(err)
	}
	for _, path := range append(paths, "../examples/system/main.alc", "../examples/system/workers.alc", tricky) {
		data, err := os.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		formatted, err := Format(string(data))
		if err != nil {
			t.Fatal(err)
		}
		if before, after := shape(string(data)), shape(formatted); before != after {
			t.Errorf("%s: formatting changed the program\n%s", path, formatted)
		}
	}
}

// Heredocs are written back as heredocs, at the indentation of the code
// around them; formatting changes nothing else about them.
func TestFormatKeepsHeredocs(t *testing.T) {
	source := `defmodule Main do
  def text(name: string): list[string] do
      plain = """
        line one
          indented "quoted"
        """
      raw = ~S"""
      no \n escapes #{here}
      """
      escaped = ~s"""
      hi #{name}\tthere
      """
      words = ~w"""
      alpha beta
      """
      [plain, raw, escaped] ++ words
  end

  def size(): integer do
    String.length(
      """
      abc
      """
    )
  end

  def main() do
    IO.inspect(text("x"))
  end
end
`
	want := `defmodule Main do
  def text(name: string): list[string] do
    plain = """
    line one
      indented "quoted"
    """
    raw = ~S"""
    no \n escapes #{here}
    """
    escaped = ~s"""
    hi #{name}\tthere
    """
    words = ~w"""
    alpha beta
    """
    [plain, raw, escaped] ++ words
  end

  def size(): integer do
    String.length("""
    abc
    """)
  end

  def main() do
    IO.inspect(text("x"))
  end
end
`
	got, err := Format(source)
	if err != nil {
		t.Fatal(err)
	}
	if got != want {
		t.Fatalf("formatted:\n%s\nwant:\n%s", got, want)
	}
	again, err := Format(got)
	if err != nil || again != got {
		t.Fatalf("not stable: %v\n%s", err, again)
	}
}

// A one-line sigil keeps the delimiters it was written with.
func TestFormatKeepsSigilDelimiters(t *testing.T) {
	source := `defmodule Main do
  def main() do
    name = "ada"
    page = ~h"<p class=\"x\">#{name}</p>"
    plain = ~H(<br>)
    words = ~w[a b]
    pattern = ~r{a/b}i
    text = ~S|raw \n|
    quoted = ~s'it\'s'
    day = ~D"2026-01-02"
    IO.inspect({page, plain, words, pattern, text, quoted, day})
  end
end
`
	got, err := Format(source)
	if err != nil {
		t.Fatal(err)
	}
	if got != source {
		t.Fatalf("formatted:\n%s\nwant it unchanged:\n%s", got, source)
	}
}

// The one-line if and unless and the empty struct literal are written back
// as they were.
func TestFormatKeepsOneLineIfAndEmptyStructs(t *testing.T) {
	source := `defmodule Main do
  struct Options do
    retries: integer = 3
  end

  def main() do
    n = 2
    word = if n == 1, do: "item", else: "items"
    unless n == 1, do: IO.puts(word)
    if n > 0, do: assert(true)
    options = %Options{}
    IO.inspect(options)
  end
end
`
	got, err := Format(source)
	if err != nil {
		t.Fatal(err)
	}
	if got != source {
		t.Fatalf("formatted:\n%s\nwant it unchanged:\n%s", got, source)
	}
}

// A comment above a module attribute stays above it, and a module that
// starts with attributes gets no blank first line.
func TestFormatKeepsCommentsAboveConstants(t *testing.T) {
	source := `defmodule Limits do
  # How many times to try.
  @tries 3
  # How long to wait,
  # in milliseconds.
  @wait_ms 500
  @plain 1

  # The total wait.
  def total(): integer do
    @tries * @wait_ms
  end
  # Nothing follows this.
end
`
	formatted, err := Format(source)
	if err != nil || formatted != source {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
}

// A comment among a list's elements stays above the element it came before,
// and the list keeps one element to a line (issue #40).
func TestFormatKeepsCommentsInsideLists(t *testing.T) {
	source := `defmodule Probe do
  def items(a: string): list[string] do
    [
      a,
      # The last one is odd.
      a <> "y"
      # Nothing follows this.
    ]
  end

  def pairs(): list[tuple[atom, integer]] do
    [
      # The first pair.
      one: 1,
      two: 2
    ]
  end

  def short(): list[integer] do
    [1, 2]
  end
end
`
	formatted, err := Format(source)
	if err != nil || formatted != source {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
	if joined, err := Format(strings.Replace(source, "[1, 2]", "[\n      1,\n      2\n    ]", 1)); err != nil || joined != source {
		t.Fatalf("a list without comments should still be joined: err=%v\n%s", err, joined)
	}
}

// A heredoc among other elements puts each element on a line of its own.
func TestFormatSplitsListsHoldingHeredocs(t *testing.T) {
	source := "defmodule Probe do\n  def docs(a: string): list[string] do\n    [a, a, ~s\"\"\"\n    hello\n    \"\"\"]\n  end\nend\n"
	want := "defmodule Probe do\n  def docs(a: string): list[string] do\n    [\n      a,\n      a,\n      ~s\"\"\"\n      hello\n      \"\"\"\n    ]\n  end\nend\n"
	formatted, err := Format(source)
	if err != nil || formatted != want {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
	if again, err := Format(formatted); err != nil || again != want {
		t.Fatalf("not stable: err=%v\n%s", err, again)
	}
}

// A comment before a clause stays above that clause, at its indentation, and
// the clause above stays on its line (issue #42). One indented as the body
// above it ends that body.
func TestFormatKeepsCommentsBetweenClauses(t *testing.T) {
	source := `defmodule Probe do
  def name(n: integer): string do
    case n do
      0 -> "zero"
      # One is the only odd one here.
      1 -> "one"
      2 ->
        text = "two"
        text
        # The body above ends here.
      _ -> "many"
      # Nothing else is left.
    end
  end

  def sign(n: integer): string do
    cond do
      n < 0 -> "negative"
      # Zero is neither.
      n == 0 -> "zero"
      true -> "positive"
    end
  end

  def both(a: string, b: string): result[integer, string] do
    with ok(x) <- Integer.parse(a),
         # The second number.
         ok(y) <- Integer.parse(b) do
      ok(x + y)
    end
  end

  def total(items: list[integer]): integer do
    items
    # Only the even ones.
    |> Enum.filter(fn x -> rem(x, 2) == 0 end)
    |> Enum.sum()
  end
end
`
	formatted, err := Format(source)
	if err != nil || formatted != source {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
}

// Comments stay above the parts of a module that are not functions or types.
func TestFormatKeepsCommentsAboveDeclarations(t *testing.T) {
	source := `defmodule Probe do
  # Why this is here.
  @moduledoc """
  A module.
  """
  # The helpers.
  import "helpers.alc"

  # A point on the plane.
  struct Point do
    # Across.
    x: integer
    # Up.
    y: integer
    # Nothing more.
  end

  type Shape do
    # Round.
    circle(radius: integer)
    square(side: integer)
  end

  # Anything with an area.
  defprotocol Sized do
    # In square units.
    def area(shape): integer
  end

  # Squares are easy.
  defimpl Sized, for: Point do
    # Always nothing.
    def area(point: Point): integer do
      0
    end
  end

  @doc """
  The origin.
  """
  # Kept under the documentation.
  def origin(): Point do
    %Point{x: 0, y: 0}
  end
end
`
	formatted, err := Format(source)
	if err != nil || formatted != source {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
	tests := `defmodule ProbeTest do
  # The sums.
  describe "adding" do
    # The simplest one.
    test "one and one" do
      assert(1 + 1 == 2)
    end
    # No more sums.
  end
end
`
	if formatted, err = Format(tests); err != nil || formatted != tests {
		t.Fatalf("err=%v\n%s", err, formatted)
	}
}
