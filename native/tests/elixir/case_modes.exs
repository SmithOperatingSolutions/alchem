defmodule CaseModes do
  # String.upcase, downcase and capitalize with a mode: the empty string is
  # the empty string whatever the mode; a mode Elixir does not know raises
  # FunctionClauseError for any other text, capitalize's from downcase of
  # what follows the first character (none where nothing follows).
  def cased(f) do
    try do
      inspect(f.())
    rescue
      e in FunctionClauseError -> "FunctionClauseError: " <> Exception.message(e)
    end
  end

  def main() do
    IO.puts(cased(fn -> String.downcase("", :ok) end))
    IO.puts(cased(fn -> String.upcase("", :ok) end))
    IO.puts(cased(fn -> String.capitalize("", :ok) end))
    IO.puts(cased(fn -> String.downcase("", :greek) end))
    IO.puts(cased(fn -> String.downcase("AB", :ok) end))
    IO.puts(cased(fn -> String.upcase("ab", :other) end))
    IO.puts(cased(fn -> String.capitalize("ab", :ok) end))
    IO.puts(cased(fn -> String.capitalize("é", :ok) end))
    IO.puts(cased(fn -> String.capitalize("i", :ok) end))
    IO.puts(cased(fn -> String.capitalize("ß", :ok) end))
    IO.puts(cased(fn -> String.capitalize("i", :turkic) end))
    IO.puts(cased(fn -> String.capitalize("ǆa", :turkic) end))
    IO.puts(cased(fn -> String.capitalize("ǆa", :ascii) end))
    IO.puts(cased(fn -> String.capitalize("aBC", :ascii) end))
    IO.puts(cased(fn -> String.capitalize("ΣΑΣ", :greek) end))
    IO.puts(cased(fn -> String.upcase("istanbul", :turkic) end))
    IO.puts(cased(fn -> String.downcase("ÀB", :ascii) end))
    mode = Enum.at([:x, :default], 0)
    IO.puts(cased(fn -> String.downcase("Q", mode) end))
    IO.puts(cased(fn -> String.downcase("", mode) end))
  end
end

CaseModes.main()
