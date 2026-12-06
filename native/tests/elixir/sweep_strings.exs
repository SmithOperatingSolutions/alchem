

defmodule SweepStrings do
  def main do
    IO.puts(String.replace("hello world", "o", "0"))
    IO.inspect(String.split("a,b;c", [",", ";"]))
    IO.inspect(Regex.run(~r/(\d+)-(\d+)/, "tel 555-1234"))
    IO.inspect(Regex.scan(~r/\w+/, "one two"))
    IO.inspect(String.match?("abc123", ~r/^[a-z]+\d+$/))
    IO.puts(String.capitalize("elixir"))
    IO.inspect(String.to_atom("ok"))
    IO.inspect("abc" <> "def" == "abcdef")
    IO.inspect(String.starts_with?("prefix-x", "prefix"))
    IO.puts(Enum.join(Enum.map(1..3, &to_string/1), "-"))
    IO.inspect(String.slice("hello", 1..3))
    IO.inspect(String.reverse("abc"))
    IO.inspect(String.contains?("hello", ["x", "ell"]))
    <<first::binary-size(2), rest::binary>> = "hello"
    IO.inspect({first, rest})
    IO.inspect(to_charlist("hi"))
    IO.inspect(byte_size("héllo"))
    IO.inspect(String.length("héllo"))
  end
end

SweepStrings.main()
