package compiler

import "testing"

// inspect stops where Elixir's does: 200 elements of collections, nested
// ones counted too, and 4,096 characters of a string; inspect/2 and
// IO.inspect/2 take limit:, printable_limit: and label:. Each expected line
// is what Elixir 1.20 prints for the same expression (with charlists:
// :as_lists, since Alchem has no charlists).
func TestInspectLimits(t *testing.T) {
	output, err := buildAndRun(t, map[string]string{"main.alc": `defmodule App do
  def main() do
    IO.puts(inspect(Enum.to_list(1..201)) |> String.slice(-24, 24))
    IO.puts(inspect(Enum.to_list(1..200)) |> String.slice(-24, 24))
    IO.puts(inspect([Enum.to_list(1..150), Enum.to_list(1..150)]) |> String.slice(-40, 40))
    IO.puts(inspect(String.duplicate("a", 4097)) |> String.slice(-12, 12))
    IO.puts(inspect(String.duplicate("\x01", 300)) |> String.slice(-30, 30))
    IO.puts(inspect([1, 2, 3], [limit: 0]))
    IO.puts(inspect([1, 2, 3], [limit: 1, limit: 2]))
    IO.puts(inspect([1, 2, 3], [limit: -1]))
    IO.puts(inspect("abc", [printable_limit: 2]))
    IO.puts(inspect([[1, 2], [3, 4], [5, 6]], [limit: 3]))
    IO.puts(inspect(%{1 => [1, 2, 3], 2 => [4]}, [limit: 4]))
    IO.puts(inspect([MapSet.new(1..10), MapSet.new(1..3)], [limit: 4]))
    IO.puts(inspect([a: [1], b: [1, 2, 3], c: [3]], [limit: 4]))
    IO.puts(inspect(["\x01\x02\x03", "b"], [limit: 3]))
    IO.puts(inspect(Enum.to_list(1..300), [limit: :infinity]) |> String.length() |> Integer.to_string())
    IO.puts(inspect(String.duplicate("a", 5000), [printable_limit: :infinity]) |> String.length() |> Integer.to_string())
    IO.inspect([1, 2, 3], [limit: 2])
    IO.inspect([1, 2, 3], [label: "xs"])
  end
end
`})
	if err != nil {
		t.Fatalf("run: %v\n%s", err, output)
	}
	want := `197, 198, 199, 200, ...]
196, 197, 198, 199, 200]
0, 41, 42, 43, 44, 45, 46, 47, 48, ...]]
aaaa" <> ...
 1, 1, 1, 1, 1, 1, 1, 1, ...>>
[...]
[1, 2, ...]
[...]
"ab" <> ...
[[1, 2], ...]
%{1 => [1, 2, 3], ...}
[MapSet.new([1, 2, 3, ...]), ...]
[a: [1], b: [1, ...], ...]
[<<1, 2, ...>>, ...]
1392
5002
[1, 2, ...]
xs: [1, 2, 3]
`
	if output != want {
		t.Fatalf("got\n%s\nwant\n%s", output, want)
	}
}
