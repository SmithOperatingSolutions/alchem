# How an atom is written, as Elixir's Macro.inspect_atom writes it: after a
# colon as it is when it reads back as the same atom (an identifier, with ?
# or ! at its end and @ anywhere, a name in capitals, an operator), a module
# without its Elixir. prefix, nil, true and false alone, and anything else
# between quote marks with its control characters escaped. An identifier
# outside ASCII follows Unicode's rules as Elixir restricts them: letters of
# one script (or several separated by _), in normalization form C. As the key
# of a keyword list or of a map the colon comes after, and the quote marks
# stay.
defmodule Main do
  def show(a) do
    IO.puts(inspect(a) <> "  " <> inspect([{a, 1}]) <> "  " <> inspect(%{a => 2}))
  end

  def main() do
    texts = [
      "plain", "snake_case", "digits123", "ends?", "ends!", "mid?dle", "two??", "a@b", "at@", "@x", "_", "__x", "_1",
      "1abc", "Upper", "UpperCase", "Upper?", "Up@per", "Nil", "a b", "", "a-b", "a.b",
      "+", "-", "!", "^", "::", "->", "&&&", "<<>>", "%{}", "{}", "%", "..", "...", "..//", ".", "//", "=>",
      "^^^", "~~~", "<|>", "|||", "<~>", "\\\\", "not", "and", "when", "fn", "do",
      "Elixir", "Elixir.Foo", "Elixir.Foo.Bar2", "Elixir.Elixir", "Elixir.Elixir.Foo", "Elixir.foo", "Elixir.",
      "Elixir.Foo.", "Elixir.Foo-1", "Elixirx",
      "é", "über", "ü?", "Ärger", "Éa", "ω", "ωmega", "Ωmega", "αβγ", "日本", "日本語", "日本_test", "привет",
      "Привет", "москва_city", "한국어", "ñandú", "straße",
      "quote\"inside", "back\\slash", "\#{x}", "#", "a#b", "tab\there", "new\nline", "bell\a", "esc\e", "nul\0",
      "µ", "aµ", "Aµ", "👍", "👍🏽z", "z👍"
    ]
    Enum.each(texts, fn text -> show(String.to_atom(text)) end)
    points = [
      [1], [0], [7], [8], [27], [31], [127], [0x80], [0x9F], [0xA0], [0xAD], [0x200B], [0xFEFF], [0xFFFE],
      [0x10FFFF], [0x1F44D, 0x1F3FD, ?z], [?e, 0x301], [0x301, ?e], [?E, 0x306, 0x3C9], [?e, 0x306, ?@, 0x3C9],
      [?e, 0x306, 0x3C9], [0x1100, 0x1161], [0xAC00, 0x11A8], [0xAC01], [?a, 0x323, 0x301], [?a, 0x301, 0x323],
      [0xE9, 0x323], [0x212B], [0x2126], [0xC5], [0x3A9], [0x4E12], [0x4E13], [0x3400], [0x20000],
      [?x, 0x200D, ?y], [?a, ?_, 0x3B1], [0x3B1, ?_, ?a], [0x3B1, ?a], [?a, 0x430], [0x430, ?_, ?a]
    ]
    Enum.each(points, fn codes -> show(List.to_atom(codes)) end)
    IO.inspect([:"a b", :+, :"::", :Foo, Foo, Foo.Bar])
    IO.inspect({nil, true, false, :nil, :true})
    IO.inspect([a: 1, "b c": 2, "d\"e": 4, nil: 6, Foo: 7])
    IO.inspect(%{"a b": 1})
    IO.inspect({:"x y", :"x\ty"})
  end
end
Main.main()
