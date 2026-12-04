defmodule WithBinaries do
  def header(packet) do
    with <<version::8, size::16, rest::binary>> <- packet,
         <<body::binary-size(^size), _::binary>> <- rest do
      {:ok, version, body}
    else
      _ -> :error
    end
  end

  def verb(line) do
    with "GET " <> path <- line do
      path
    else
      "PUT /x" -> "put /x"
      other -> "not a get: " <> other
    end
  end

  def number(text) do
    with "n=" <> digits <- text,
         {n, ""} <- Integer.parse(digits) do
      n
    else
      :error -> -1
      {_, rest} -> 0 - String.length(rest)
      _ -> -2
    end
  end

  def take(packet) do
    case packet do
      <<length::16, rest::binary>> -> {length, rest}
      _ -> {0, ""}
    end
  end

  def main() do
    IO.inspect(header(<<1, 0, 2, 104, 105, 33>>))
    IO.inspect(header(<<1, 0>>))
    IO.inspect(header(<<1, 0, 9, 104>>))
    IO.puts(verb("GET /index"))
    IO.puts(verb("PUT /x"))
    IO.puts(verb("DELETE /x"))
    IO.inspect(Enum.map(["n=12", "n=x", "n=4kg", "12"], fn text -> number(text) end))
    IO.inspect(take(<<0, 2, 104>>))
    IO.inspect(take("x"))
  end
end

WithBinaries.main()
