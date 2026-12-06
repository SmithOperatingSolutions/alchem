defmodule Parser do
  def parse(line) do
    case String.split(line, "=", parts: 2) do
      [key, value] -> {:ok, {String.trim(key), String.trim(value)}}
      _ -> {:error, "no = in #{inspect(line)}"}
    end
  end
  def parse_all(lines) do
    Enum.reduce_while(lines, {:ok, %{}}, fn line, {:ok, acc} ->
      case parse(line) do
        {:ok, {k, v}} -> {:cont, {:ok, Map.put(acc, k, v)}}
        {:error, why} -> {:halt, {:error, why}}
      end
    end)
  end
end

defmodule SweepParser do
  def main do
    IO.inspect(Parser.parse("a = 1"))
    IO.inspect(Parser.parse("oops"))
    {:ok, conf} = Parser.parse_all(["host = localhost", "port = 80"])
    IO.inspect(Enum.sort(Map.to_list(conf)))
    IO.inspect(Parser.parse_all(["a = 1", "bad"]))
    IO.inspect(Enum.reduce(["a", "b"], {0, %{}}, fn k, {n, acc} -> {n + 1, Map.put(acc, k, n)} end))
  end
end

SweepParser.main()
