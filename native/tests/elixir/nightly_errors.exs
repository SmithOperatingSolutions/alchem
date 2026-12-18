defmodule Main do
  def main() do
    try do
      IO.inspect(Date.from_erl!({100, 42, 100}))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_atom([100, -7]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_atom([55296]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.chunk_every([:nfc, :ok, :ok], 0))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.chunk_every(["a"], 10, 9223372036854775807, :lower))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.chunk_every([1, 2, 3, 4], 2, 2, :other))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.pad_trailing("👍🏽z", 9223372036854775807, "#{1 + 1}z"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.pad_trailing("a", 9223372036854775807, "x"))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end
end

Main.main()
