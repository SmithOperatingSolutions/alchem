defmodule Main do
  # The options of String.split and Regex.split, and several separators.
  def part_1 do
    IO.inspect(String.split("abc", ["b", "bc"]))
    IO.inspect(String.split("abc", ["bc", "b"]))
    IO.inspect(String.split("a,b;c", [",", ";"]))
    IO.inspect(String.split("a,;b", [",", ";"]))
    IO.inspect(String.split("abab", ["ab", "b"]))
    IO.inspect(String.split("aXbXYc", ["X", "XY"]))
    IO.inspect(String.splitter("abc", ["b", "bc"]) |> Enum.to_list())
    IO.inspect(String.splitter("aXbXYc", ["X", "XY"]) |> Enum.to_list())
    IO.inspect(String.split("", ["a"]))
    IO.inspect(String.split("abc", []))
    IO.inspect(String.split(",a,,b,c,", ",", trim: true))
    IO.inspect(String.split(",a,,b,c,", ",", parts: 2))
    IO.inspect(String.split(",a,,b,c,", ",", trim: true, parts: 2))
    IO.inspect(String.split(",a,,b,c,", ",", parts: 3, trim: true))
    IO.inspect(String.split(",a,,b,c,", ",", parts: 3, trim: false))
    IO.inspect(String.split(",a,,b,c,", ",", parts: 1, trim: true))
    IO.inspect(String.split(",", ",", parts: 1, trim: true))
    IO.inspect(String.split(",", ",", parts: 2, trim: true))
    IO.inspect(String.split("", ",", parts: 1, trim: true))
    IO.inspect(String.split("", ",", trim: true))
    IO.inspect(String.split(",a;,b,c,", [",", ";"], trim: true))
    IO.inspect(String.split(",a;,b,c,", [",", ";"], parts: 3))
    IO.inspect(String.split(",a;,b,c,", [",", ";"], parts: 2, trim: true))
    IO.inspect(String.split(",a", ",", parts: :infinity))
    IO.inspect(String.split(",a", ",", parts: :infinity, trim: true))
  end

  def part_2 do
    IO.inspect(String.split("a1b2c", ~r/\d/, trim: true, parts: 2))
    IO.inspect(String.split("1a1b2c", ~r/\d/, trim: true, parts: 2))
    IO.inspect(String.split("1a1b2c", ~r/\d/, trim: true, include_captures: true))
    IO.inspect(String.split("1a1b2c", ~r/\d/, parts: 2, include_captures: true))
    IO.inspect(String.split("1a1b2c", ~r/\d/, trim: true, parts: 2, include_captures: true))
    IO.inspect(String.split("1a1b2c", ~r/\d/, include_captures: false))
    IO.inspect(Regex.split(~r/\d/, "1a1b2c", trim: true))
    IO.inspect(Regex.split(~r/\d/, "1a1b2c", parts: 2))
    IO.inspect(Regex.split(~r/\d/, "1a1b2c", include_captures: true))
    IO.inspect(Regex.split(~r/\d/, "1a1b2c", include_captures: true, parts: 3))
    IO.inspect(Regex.split(~r//, "abc", trim: true))
    IO.inspect(Regex.split(~r//, "abc", include_captures: true))
    IO.inspect(Regex.split(~r//, "abc", parts: 2))
    IO.inspect(Regex.split(~r/a*/, "baac", include_captures: true))
    IO.inspect(Regex.split(~r/a*/, "baac", include_captures: true, trim: true))
    IO.inspect(Regex.split(~r/a/, "", include_captures: true))
    IO.inspect(Regex.split(~r/a/, "", trim: true))

    try do
      IO.inspect(String.split("a b", " ", parts: 0))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(String.split("a1b", ~r/\d/, parts: 0))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(String.split("abc", "", trim: true))
    IO.inspect(String.split("abc", "", parts: 2))
    IO.inspect(String.split("abc", "", parts: 2, trim: true))
    IO.inspect(String.split("abc", "", parts: 1))
    IO.inspect(String.split("", ""))
    IO.inspect(String.split("", "", trim: true))
  end

  def part_3 do
    IO.inspect(String.split("a b", " ", include_captures: true))
    opts = [trim: true]
    IO.inspect(String.split(",a", ",", opts))
    opts = [include_captures: true]
    IO.inspect(String.split("a1b", ~r/\d/, opts))
    opts = [include_captures: true, trim: true]
    IO.inspect(String.split("1a1b", ~r/\d/, opts))
    IO.inspect("a1b" |> String.split(~r/\d/, include_captures: true))
    IO.inspect(Regex.replace(~r/(a)(b)?/, "ac", fn w -> inspect(w) end))
    IO.inspect(Regex.replace(~r/|a/, "aba", "-"))
    IO.inspect(Regex.scan(~r/|a/, "aba"))
    IO.inspect(Regex.scan(~r/a*?/, "aab"))
    IO.inspect(Regex.scan(~r/\b|ab/, " ab c"))
    IO.inspect(Regex.scan(~r/^|b/, "bb"))
    IO.inspect(Regex.scan(~r/$|b/, "bb"))
    IO.inspect(Regex.scan(~r/a|b*/, "bbacb"))
    IO.inspect(Regex.scan(~r/(a?)(b?)/, "ab"))
    IO.inspect(Regex.scan(~r/(?:|a)(b)?/, "ab"))

    try do
      IO.inspect(String.split("abc", ["a", ""]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(String.split("abc", ["a", ""], trim: true))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(String.split("abc", ["a", ""], parts: 2))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def main do
    part_1()
    part_2()
    part_3()
  end
end

Main.main()
