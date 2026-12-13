# A failure rescued by a bare arm and raised again, by raise or by
# reraise: what a later arm takes is the same exception, of its kind and
# with its fields.
defmodule Bad do
  defexception [:code, message: "bad thing"]
end

defmodule Main do
  def risky(n) do
    if n == 1, do: raise(Bad, code: 7)
    if n == 2, do: raise(ArgumentError, "arg")
    if n == 3, do: String.to_integer("zz")
    if n == 4, do: raise("plain")
    n
  end

  def again(n) do
    try do
      try do
        "ok " <> Integer.to_string(risky(n))
      rescue
        e -> raise e
      end
    rescue
      e in Bad -> "bad " <> inspect(e.code)
      e in ArgumentError -> "argument " <> e.message
      e -> "other " <> Exception.message(e)
    end
  end

  def traced(n) do
    try do
      try do
        "ok " <> Integer.to_string(risky(n))
      rescue
        e -> reraise e, __STACKTRACE__
      end
    rescue
      e in Bad -> "bad " <> inspect(e.code)
      e in ArgumentError -> "argument " <> e.message
      e -> "other " <> Exception.message(e)
    end
  end

  def main() do
    Enum.each(0..4, fn n -> IO.puts(again(n)) end)
    Enum.each(0..4, fn n -> IO.puts(traced(n)) end)
  end
end

Main.main()
