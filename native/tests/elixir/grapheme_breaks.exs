# Where a grapheme ends, as Elixir ends it with Unicode 17: marks Unicode
# leaves out of SpacingMark, the Indic conjunct rule, what is pictographic
# and what is not, and a byte that is no UTF-8.
defmodule Main do
  def show(text) do
    IO.inspect({String.length(text), String.graphemes(text), String.reverse(text), String.slice(text, 1, 2), String.next_grapheme(text)})
  end

  def main() do
    # A letter and a mark Unicode leaves out of SpacingMark: two graphemes.
    show("ကါ")
    show("ကးက")
    show("ᨠᩡᩣ")
    show("ꩻꩽ")
    show("\u{11700}\u{11720}\u{11721}")
    # A SpacingMark still joins.
    show("का")
    # A consonant, a linker and a consonant: one grapheme (Devanagari,
    # Bengali, Myanmar, Khmer), and the same with marks between.
    show("क्ष")
    show("क्षि")
    show("ক্ষ")
    show("က္ခ")
    show("ក្ខ")
    show("क़्ष")
    show("क़्ष")
    show("क्‍ष")
    show("क्ष्र")
    # No linker, or a joiner that does not join: two graphemes.
    show("किष")
    show("क्‌ष")
    show("a्ष")
    # Not pictographic: no joining across a joiner.
    show("⏿‍⏿")
    show("\u{1F000}‍\u{1F000}")
    show("\u{1F200}‍\u{1F200}")
    # Pictographic: one grapheme.
    show("\u{1F469}‍\u{1F680}")
    show("❤️‍\u{1F525}")
    # A byte that is no UTF-8 is a grapheme of its own.
    show(<<0xDA, 0xCC, 0x89>>)
    show(<<0xFF, 0xCC, 0x81>>)
    show(<<"e", 0xFF>>)
    show(<<"e", 0xCC, 0x81, 0xE2, 0x82>>)
  end
end

Main.main()
