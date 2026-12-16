defmodule Main do
  def read do
    inspect(Enum.fetch!([], ([2] |> Enum.find(-7, fn _ -> false end))))
  end

  def main do
    try do
      IO.inspect(List.to_float([100, -1]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_integer([1000, 9223372036854775807]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(List.to_integer([-1], 16))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect([k: 3.75] |> Keyword.validate!([:nfc, :nfc]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Keyword.validate!([k: 3], [size: 4]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.slice(["42", "42"], 10, -1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(String.chunk("1", :a))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.puts(read())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Enum.sum([3, 255, nil]))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end
end

Main.main()
