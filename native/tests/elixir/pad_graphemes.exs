# String.pad_leading and pad_trailing pad with the graphemes of the text
# given, each counting as one, their bytes as they are.
defmodule Main do
  def main() do
    IO.inspect(String.pad_leading("ab", 5, <<0xff>>))
    IO.inspect(String.pad_trailing("ab", 4, <<0xff>>))
    IO.inspect(String.pad_leading("a", 4, "é"))
    IO.inspect(String.pad_trailing("a", 4, "é"))
    IO.inspect(String.pad_leading("a", 6, "xé"))
    IO.inspect(String.pad_leading("abc", 2, "é"))
    IO.inspect(String.pad_leading("a", 3, "-"))
    IO.inspect(String.pad_leading("🇺🇸🇨🇦🇬", 5, "\xff"))
    IO.inspect(String.pad_trailing("a", 4, "x\xff"))
    fill = "ü"
    IO.inspect(String.pad_trailing("a", 3, fill))
  end
end

Main.main()
