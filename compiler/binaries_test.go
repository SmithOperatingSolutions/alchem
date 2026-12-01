package compiler

import (
	"strings"
	"testing"

	"github.com/SmithOperatingSolutions/alchem/compiler/syntax"
)

// <<...>> builds a string of the bytes written, as Elixir does: each integer
// gives its low byte and a string joins as it is. Each expected line is what
// Elixir 1.20 prints for the same expression.
func TestBinaries(t *testing.T) {
	output, err := buildAndRun(t, map[string]string{"main.alc": `defmodule App do
  def main() do
    s = "xy"
    n = 300
    IO.inspect(<<1, 2, 300, -1>>)
    IO.inspect(<<"ab", 1, "c">>)
    IO.inspect(<<s::binary, 0>>)
    IO.inspect(<<>>)
    IO.inspect(byte_size(<<1, 2>>))
    IO.inspect(<<n, n + 1>>)
    IO.inspect(<<104, 105>> == "hi")
    IO.inspect(<<"a#{n}", 0>>)
    IO.inspect(<<0, 255>> <> <<1>>)
  end
end
`})
	if err != nil {
		t.Fatalf("run: %v\n%s", err, output)
	}
	want := `<<1, 2, 44, 255>>
<<97, 98, 1, 99>>
<<120, 121, 0>>
""
2
",-"
true
<<97, 51, 48, 48, 0>>
<<0, 255, 1>>
`
	if output != want {
		t.Fatalf("got\n%s\nwant\n%s", output, want)
	}
}

func TestBinariesFormatAndRefuse(t *testing.T) {
	source := "defmodule App do\n  def main() do\n    s = \"a\"\n    IO.inspect(<<1, s::binary, \"b\">>)\n  end\nend\n"
	formatted, err := Format(source)
	if err != nil {
		t.Fatal(err)
	}
	if formatted != source {
		t.Fatalf("formatting changed the binary:\n%s", formatted)
	}
	_, err = syntax.Parse("defmodule App do\n  def main() do\n    IO.inspect(<<1::16>>)\n  end\nend\n")
	if err == nil || !strings.Contains(err.Error(), "sizes and other types are not taken") {
		t.Fatalf("a sized segment was not refused: %v", err)
	}
}
