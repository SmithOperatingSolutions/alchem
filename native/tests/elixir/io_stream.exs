defmodule IoStream do
  def main() do
    IO.inspect(IO.binread(:line))
    IO.inspect(IO.stream() |> Enum.take(2))
    IO.inspect(IO.stream() |> Enum.take(1) |> Enum.map(&String.length/1))
    IO.inspect(IO.stream() |> Enum.map(&String.trim/1))
    IO.inspect(IO.stream() |> Enum.to_list())
  end
end

IoStream.main()
