# Each way of raising a module's exception: its fields given as options,
# with or without brackets, a message, or nothing.
defmodule Bad do
  defexception [:code, message: "bad thing"]
end

defmodule Main do
  def run(n) do
    case n do
      1 -> raise Bad, code: n, message: "m" <> Integer.to_string(n)
      2 -> raise Bad, [code: n]
      3 -> raise Bad, "worded"
      4 -> raise ArgumentError, "arg"
      5 -> raise ArgumentError, message: "arg2"
      6 -> raise Bad
      _ -> n
    end
  end

  def shown(n) do
    try do
      "ran " <> Integer.to_string(run(n))
    rescue
      e in Bad -> "bad " <> inspect(e.code) <> " " <> e.message
      e in ArgumentError -> "arg " <> e.message
    end
  end

  def main() do
    Enum.each(0..6, fn n -> IO.puts(shown(n)) end)
  end
end

Main.main()
