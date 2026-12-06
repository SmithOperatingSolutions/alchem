defmodule Log do
  def parse(line) do
    case Regex.run(~r/^\[(\w+)\] (\d+): (.*)$/, line) do
      [_, level, code, msg] -> {:ok, %{level: String.to_atom(String.downcase(level)), code: String.to_integer(code), msg: msg}}
      nil -> {:error, line}
    end
  end
end

defmodule SweepLog do
  def main do
    lines = ["[INFO] 200: ok", "[ERROR] 500: boom", "garbage"]
    results = Enum.map(lines, &Log.parse/1)
    IO.inspect(Enum.count(results, &match?({:ok, _}, &1)))
    for {:ok, e} <- results, e.level == :error, do: IO.puts("#{e.code} #{e.msg}")
    IO.inspect(Enum.filter(results, &match?({:error, _}, &1)))
  end
end

SweepLog.main()
