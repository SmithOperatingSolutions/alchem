defmodule Text do
  def wrap(text, width) do
    text
    |> String.split()
    |> Enum.reduce([""], fn word, [line | rest] ->
      cond do
        line == "" -> [word | rest]
        String.length(line) + 1 + String.length(word) <= width -> [line <> " " <> word | rest]
        true -> [word, line | rest]
      end
    end)
    |> Enum.reverse()
  end
  def center(s, width) do
    pad = div(width - String.length(s), 2)
    String.duplicate(" ", pad) <> s
  end
end

defmodule SweepWrap do
  def main do
    Text.wrap("the quick brown fox jumps over the lazy dog", 12) |> Enum.each(&IO.puts/1)
    IO.puts("[" <> Text.center("hi", 6) <> "]")
    IO.inspect(String.split("a-b_c", ["-", "_"]))
    IO.inspect("Hello World" |> String.downcase() |> String.split(" ") |> Enum.map(&String.capitalize/1) |> Enum.join(""))
  end
end

SweepWrap.main()
