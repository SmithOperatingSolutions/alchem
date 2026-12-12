# Text that is not UTF-8 given to the functions of String: each takes the
# bytes that are no character as they stand, as Elixir does.
defmodule Main do
  def main() do
    b = <<97, 255, 98, 226, 130>>
    IO.inspect(String.normalize(b, :nfc))
    IO.inspect(String.normalize(b, :nfd))
    IO.inspect(String.normalize(b, :nfkc))
    IO.inspect(String.normalize(b, :nfkd))
    IO.inspect(String.normalize(<<101, 204, 129, 255>>, :nfc))
    IO.inspect(String.normalize(<<195, 169, 255>>, :nfd))
    IO.inspect(String.normalize(<<255, 204, 129>>, :nfc))
    IO.inspect(String.normalize(<<101, 255, 204, 129>>, :nfc))
    IO.inspect(String.normalize(<<239, 172, 129, 128>>, :nfkc))
    IO.inspect(String.normalize(<<255>>, :nfd))
    IO.inspect(String.length(b))
    IO.inspect(String.graphemes(b))
    IO.inspect(String.valid?(b))
    IO.inspect(String.upcase(b))
    IO.inspect(String.downcase(<<195, 137, 255, 65>>))
    IO.inspect(String.capitalize(<<255, 97, 66>>))
    IO.inspect(String.capitalize(<<97, 255, 66>>))
    IO.inspect(String.upcase(<<195, 159, 255>>))
    IO.inspect(String.reverse(<<97, 98, 255>>))
    IO.inspect(String.reverse(<<255, 97, 98>>))
    IO.inspect(String.reverse(<<97, 255, 98, 99>>))
    IO.inspect(String.reverse(<<97, 255, 254, 98>>))
    IO.inspect(String.reverse(<<226, 130, 97, 98>>))
    IO.inspect(String.reverse(<<255, 204, 129, 97>>))
    IO.inspect(String.reverse(<<97, 204, 129, 255, 204, 129, 98>>))
  end
end

Main.main()
