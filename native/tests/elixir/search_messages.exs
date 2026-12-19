defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def read do
    inspect(Enum.fetch!([], [2] |> Enum.find(-7, fn _ -> false end)))
  end

  def main do
    show(fn -> inspect(List.to_float([100, -1]), pretty: true) end)

    show(fn -> inspect(List.to_integer([1000, 9_223_372_036_854_775_807]), pretty: true) end)

    show(fn -> inspect(List.to_integer([-1], 16), pretty: true) end)

    show(fn -> inspect([k: 3.75] |> Keyword.validate!([:nfc, :nfc]), pretty: true) end)

    show(fn -> inspect(Keyword.validate!([k: 3], size: 4), pretty: true) end)

    show(fn -> inspect(Enum.slice(["42", "42"], 10, -1), pretty: true) end)

    show(fn -> inspect(String.chunk("1", :a), pretty: true) end)

    try do
      IO.puts(read())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    show(fn -> inspect(Enum.sum([3, 255, nil]), pretty: true) end)
  end
end

Main.main()
