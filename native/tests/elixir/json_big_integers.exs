defmodule Main do
  # Around the 64 bits, around the largest float and around the 310 digits
  # Elixir's JSON reads.
  def texts do
    [
      "9223372036854775807",
      "9223372036854775808",
      "-9223372036854775808",
      "-9223372036854775809",
      "18446744073709551616",
      "-0",
      "100000000000000000000",
      "[1, 18446744073709551616, -5, 2.5]",
      "{\"id\": 340282366920938463463374607431768211456, \"n\": 1}",
      "1.0e25",
      "9223372036854775808.0",
      "9223372036854775808e2",
      String.duplicate("9", 308),
      String.duplicate("9", 309),
      String.duplicate("9", 310),
      "-" <> String.duplicate("9", 310),
      String.duplicate("9", 311),
      "[-" <> String.duplicate("1", 400) <> "]",
      String.duplicate("7", 100_000)
    ]
  end

  def main do
    for text <- texts() do
      case JSON.decode(text) do
        {:ok, value} -> IO.puts("ok " <> JSON.encode!(value))
        {:error, reason} -> IO.puts("error " <> inspect(reason))
      end
    end

    IO.inspect(JSON.decode("[18446744073709551616, -9223372036854775809]"))
    IO.inspect(JSON.decode!("9223372036854775808"))

    try do
      JSON.decode!(String.duplicate("1", 311))
    rescue
      e in JSON.DecodeError -> IO.puts(Exception.message(e))
    end
  end
end

Main.main()
