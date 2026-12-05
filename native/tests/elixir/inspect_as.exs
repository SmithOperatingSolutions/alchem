defmodule InspectAs do
  def main do
    IO.puts(inspect(255, base: :hex))
    IO.puts(inspect(-255, base: :hex))
    IO.puts(inspect(5, base: :binary))
    IO.puts(inspect(64, base: :octal))
    IO.puts(inspect(64, base: :decimal))
    IO.puts(inspect({[10, 255], {16, "17 x"}, 1.5, :a1}, base: :hex))
    IO.puts(inspect(%{"k9" => 31}, base: :hex))
    IO.puts(inspect(~c"abc", charlists: :as_lists))
    IO.puts(inspect([~c"ab", ~c"\n"], charlists: :as_lists))
    IO.puts(inspect(~c"abc", charlists: :infer))
    IO.puts(inspect("héllo", binaries: :as_binaries))
    IO.puts(inspect(["a", "b\n"], binaries: :as_binaries))
    IO.puts(inspect("abc", binaries: :as_strings))
    IO.inspect(255, base: :hex, label: "h")
    IO.inspect(~c"abc", charlists: :as_lists)
    IO.puts(inspect(~c"abc", charlists: :as_lists, base: :hex))
  end
end

InspectAs.main()
