defmodule StringsTime do
  import ExUnit.Assertions

  def label(name, count) do
    name <> ": " <> Integer.to_string(count)
  end

  def shout(word) do
    String.upcase(word) <> "!"
  end

  def main() do
    assert("a" <> "b" <> "c" == "abc")
    assert("" <> "x" == "x")
    assert(label("total", 1 + 2) == "total: 3")
    assert("n=" <> Integer.to_string(-9223372036854775808) == "n=-9223372036854775808")
    assert(String.length("") == 0)
    assert(String.length("héllo") == 5)
    assert(String.length("日本語") == 3)
    assert(String.slice("héllo wörld", 1, 4) == "éllo")
    assert(String.slice("héllo", 0, 0) == "")
    assert(String.slice("héllo", 3, 100) == "lo")
    assert(String.slice("héllo", 5, 1) == "")
    assert(String.slice("héllo", 99, 1) == "")
    assert(String.slice("日本語", 1, 1) == "本")
    assert(String.contains?("haystack", "st"))
    assert(not String.contains?("haystack", "needle"))
    assert(String.contains?("anything", ""))
    assert(String.split("a,b,,c", ",") == ["a", "b", "", "c"])
    assert(String.split("plain", ",") == ["plain"])
    assert(String.split("", ",") == [""])
    assert(Enum.join(["a", "b", "c"], "-") == "a-b-c")
    assert(Enum.join([], "-") == "")
    assert((String.split("x y z", " ") |> Enum.join("+")) == "x+y+z")
    assert(String.trim("  padded\t\n") == "padded")
    assert(String.upcase("héllo wörld") == "HÉLLO WÖRLD")
    assert(String.upcase("Straße") == "STRASSE")
    assert(String.downcase("LOUD Ünïcode") == "loud ünïcode")
    assert(Enum.map(["a", "b"], &shout/1) == ["A!", "B!"])
    assert(Integer.to_string(0) == "0")
    IO.puts(label("strings and time", String.length("ready")))
  end
end

StringsTime.main()
