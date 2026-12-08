defmodule StringEscapes do
  def main do
    IO.inspect("\101\U\q\'\é", binaries: :as_binaries)
    IO.inspect("\a\b\d\e\f\n\r\s\t\v\0\\\"\#", binaries: :as_binaries)
    IO.inspect("\x41B\u{43}\u{1F600}")
    IO.inspect("one\
two")
    n = 3
    IO.inspect("first
second #{n +
  1}
third")
    IO.inspect(~s(sigil
over lines))
    IO.inspect(~w(words
  over lines))
    IO.inspect(~S(raw \n
kept))
    IO.inspect(~c(char
list))
    IO.puts("done")
  end
end

StringEscapes.main()
