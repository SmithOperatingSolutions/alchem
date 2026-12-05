defmodule IoReads do
  def total(sum) do
    case IO.gets("") do
      :eof -> sum
      line -> total(sum + String.to_integer(String.trim(line)))
    end
  end

  def lines(acc) do
    line = IO.read(:stdio, :line)
    if line == :eof do
      Enum.reverse(acc)
    else
      lines([String.trim_trailing(line) | acc])
    end
  end

  def next() do
    IO.gets("")
  end

  def shout(text) do
    String.upcase(text)
  end

  def main() do
    first = IO.gets("")
    IO.puts("first: #{first}")
    IO.write(first)
    IO.puts(first <> "!")
    IO.puts(IO.gets("") |> String.trim() |> String.upcase())
    IO.puts(shout(IO.gets("")))
    case next() do
      :eof -> IO.puts("none")
      "4\n" -> IO.puts("four")
      other -> IO.puts("other " <> other)
    end
    word = next()
    if word != :eof do
      IO.puts(String.length(word))
    end
    IO.puts(total(0))
    IO.inspect(lines(["top"]))
    IO.inspect(next())
  end
end

IoReads.main()
