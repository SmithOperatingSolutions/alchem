defmodule Gone do
  defexception message: "gone", id: 0
end

defmodule CatchKinds do

  def lookup(id) do
    try do
      if id > 3, do: raise(Gone, id: id), else: id
    rescue
      e in Gone -> reraise(e, __STACKTRACE__)
    end
  end

  def main do
    r = try do
      try do
        raise "inner"
      rescue
        e -> reraise e, __STACKTRACE__
      end
    rescue
      e in RuntimeError -> "outer " <> e.message
    end
    IO.puts(r)
    try do
      lookup(9)
    rescue
      e in Gone -> IO.puts("gone #{e.id}")
    end
    IO.inspect(try do
      throw(5)
    catch
      kind, value -> {kind, value}
    end)
    IO.inspect(try do
      throw(:x)
    catch
      :throw, v -> v
    end)
    v = try do
      throw({:a, 1})
    catch
      k, {:a, n} -> if k == :throw, do: n + 1, else: 0
      _, _ -> -1
    end
    IO.puts(v)
  end
end

CatchKinds.main()
