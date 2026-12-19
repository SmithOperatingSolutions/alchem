defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def rescued() do
    show(fn ->
      inspect(try do x = 5; case x do 1 -> 2 end; "none" rescue e -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do x = 5; cond do x > 9 -> 1 end; "none" rescue e -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do m = Enum.at([%{a: 1}], 5); Map.put(m, :a, 1); "none" rescue e -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do Keyword.fetch!([a: 1], :b); "none" rescue e -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do List.duplicate(1, -1); "none" rescue e -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do Enum.fetch!([1], 5); "none" rescue e -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do x = Enum.at([true], 4); x and true; "none" rescue e -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do Enum.map(Enum.at([[1]], 3), fn x -> x end); "none" rescue e -> inspect(e) end)
    end)
  end

  def named() do
    show(fn ->
      inspect(try do x = [1]; case x do [] -> 2 end; "none" rescue e in CaseClauseError -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do m = Enum.at([%{a: 1}], 5); Map.put(m, :a, 1); "none" rescue e in BadMapError -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do Map.fetch!(%{a: 1}, :b); "none" rescue e in KeyError -> inspect(e) end)
    end)
    show(fn ->
      inspect(try do String.duplicate("a", -1); "none" rescue e in FunctionClauseError -> inspect(e) end)
    end)
  end

  def main() do
    rescued()
    named()
  end
end

Main.main()
