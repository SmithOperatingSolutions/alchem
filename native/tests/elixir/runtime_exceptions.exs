defmodule RuntimeExceptions do
  def divide(a, b) do
    div(a, b)
  end

  def kind(n) do
    case n do
      1 -> "one"
      2 -> "two"
    end
  end

  def main() do
    try do
      divide(1, 0)
    rescue
      e in ArithmeticError -> IO.puts("arithmetic: " <> Exception.message(e))
    end
    try do
      String.to_integer("twelve")
    rescue
      e in ArgumentError -> IO.puts("argument: " <> Exception.message(e))
    end
    try do
      hd(Enum.filter([1, 2], fn x -> x > 5 end))
    rescue
      e in ArgumentError -> IO.puts("argument: " <> Exception.message(e))
    end
    try do
      Enum.max(Enum.filter([1, 2], fn x -> x > 5 end))
    rescue
      e in Enum.EmptyError -> IO.puts("empty: " <> Exception.message(e))
    end
    try do
      kind(3)
    rescue
      e in CaseClauseError -> IO.puts("case: " <> Exception.message(e))
    end
    try do
      Map.fetch!(%{a: 1}, :b)
    rescue
      KeyError -> IO.puts("a key not found")
    end
    try do
      divide(2, 0)
    rescue
      e in KeyError -> IO.puts("not this one: " <> Exception.message(e))
      e -> IO.puts("any: " <> Exception.message(e))
    end
    try do
      raise "plain"
    rescue
      e in ArithmeticError -> IO.puts("not this one: " <> Exception.message(e))
      e in RuntimeError -> IO.puts("runtime: " <> Exception.message(e))
    end
  end
end

RuntimeExceptions.main()
