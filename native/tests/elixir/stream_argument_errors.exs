defmodule Main do
  def chunks() do
    try do
      IO.inspect(Stream.chunk_every([1, 2, 3], 0) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.chunk_every([1, 2, 3], 2, 0) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.chunk_every([1, 2, 3], -1) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.chunk_every(1..5, 2, 0) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.chunk_every(1..5, 2) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.chunk_every([], 0) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def steps() do
    try do
      IO.inspect(Stream.take_every([1, 2], -1) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.drop_every([1, 2], -1) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.map_every([1, 2], -1, fn x -> x end) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.drop_every([], -1) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.take_every([], -1) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.drop_every(1..0//1, -1) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.drop_every([1, 2, 3], 2) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.drop_every([], 2) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def makers() do
    try do
      IO.inspect(Stream.cycle([]) |> Enum.take(1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.cycle(1..0//1) |> Enum.take(1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.cycle(%{}) |> Enum.take(1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.cycle([]) |> Stream.map(fn x -> x end) |> Enum.take(1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.cycle([1, 2]) |> Enum.take(3))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.interval(-1) |> Enum.take(1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.timer(-1) |> Enum.take(1))
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.timer(0) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.duplicate(1, -1) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    try do
      IO.inspect(Stream.duplicate(1, 2) |> Enum.to_list())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end

    :ok
  end

  def main() do
    chunks()
    steps()
    makers()
  end
end

Main.main()
