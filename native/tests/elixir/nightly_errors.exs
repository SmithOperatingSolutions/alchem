defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def main() do
    show(fn -> inspect(Date.from_erl!({100, 42, 100}), pretty: true) end)

    show(fn -> inspect(List.to_atom([100, -7]), pretty: true) end)

    show(fn -> inspect(List.to_atom([55296]), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every([:nfc, :ok, :ok], 0), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every(["a"], 10, 9223372036854775807, :lower), pretty: true) end)

    show(fn -> inspect(Enum.chunk_every([1, 2, 3, 4], 2, 2, :other), pretty: true) end)

    show(fn -> inspect(String.pad_trailing("👍🏽z", 9223372036854775807, "#{1 + 1}z"), pretty: true) end)

    show(fn -> inspect(String.pad_trailing("a", 9223372036854775807, "x"), pretty: true) end)
  end
end

Main.main()
