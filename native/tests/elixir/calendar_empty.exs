defmodule Main do
  def parse(text) do
    if text == "" do
      {:error, :empty}
    else
      Date.from_iso8601(text)
    end
  end

  def main() do
    IO.inspect(parse(""))
    IO.inspect(parse("2024-02-29"))
    IO.inspect(parse("bad"))
  end
end
Main.main()
