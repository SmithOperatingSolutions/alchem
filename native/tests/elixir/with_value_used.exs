# A with without an else, bound to a name: v = with {:ok, x} <- Map.fetch(m, k), do: x.
# v is the value, or :error where the key is not there, and every use of it
# is Elixir's: arithmetic of :error raises ArithmeticError, abs, round and
# trunc ArgumentError, a comparison puts :error after every number, and
# :error is no key of a map and no member of a list. For an integer, a float,
# a string, a boolean and an atom, each with the key there and not.
defmodule Main do
  def key(n), do: if(n > 1, do: :b, else: :a)

  def told(f) do
    try do
      inspect(f.())
    rescue
      e in ArgumentError -> "ArgumentError: " <> hd(String.split(Exception.message(e), "\n"))
      e in ArithmeticError -> "ArithmeticError: " <> hd(String.split(Exception.message(e), "\n"))
      e in BadBooleanError -> "BadBooleanError: " <> hd(String.split(Exception.message(e), "\n"))
      e in FunctionClauseError -> "FunctionClauseError: " <> hd(String.split(Exception.message(e), "\n"))
    end
  end

  def integer(n) do
    v = with {:ok, x} <- Map.fetch(%{a: 4}, key(n)), do: x
    f = 1.5
    s = "text"
    b = true
    a = :x
    IO.puts(told(fn -> v * 2 end))
    IO.puts(told(fn -> v + 1 end))
    IO.puts(told(fn -> 10 - v end))
    IO.puts(told(fn -> v / 2 end))
    IO.puts(told(fn -> -v end))
    IO.puts(told(fn -> abs(v) end))
    IO.puts(told(fn -> v * 1.5 end))
    IO.puts(told(fn -> v + 0.5 end))
    IO.inspect(max(v, 0))
    IO.inspect(min(v, 9))
    IO.inspect(max(v, 0.5))
    IO.puts(told(fn -> round(v) end))
    IO.puts(told(fn -> trunc(v) end))
    IO.inspect(v < 5)
    IO.inspect(v > 0)
    IO.inspect(v <= 5)
    IO.inspect(v >= 0)
    IO.inspect(v < 2.5)
    IO.inspect(v > 0.5)
    IO.inspect(is_integer(v))
    IO.inspect(is_float(v))
    IO.inspect(is_number(v))
    IO.inspect(v == 4.0)
    IO.inspect(v == 1)
    IO.inspect(v in [4, 5])
    IO.inspect(v in [1.5, 2.5])
    IO.inspect(Map.get(%{4 => "four"}, v))
    IO.inspect(Map.has_key?(%{4 => 1}, v))
    IO.inspect(Map.fetch(%{4 => 1}, v))
    IO.inspect(Map.delete(%{4 => 1}, v))
    IO.inspect(MapSet.member?(MapSet.new([4]), v))
    IO.inspect(Enum.member?([4, 5], v))
    IO.inspect(List.delete([4, 5], v))
    IO.inspect(v in 1..5)
    IO.inspect(v not in [4, 5])
    IO.inspect(v == 4)
    IO.inspect(v != 4)
    IO.inspect(v === 4)
    IO.inspect(4 == v)
    IO.puts(told(fn -> div(v, 2) end))
    IO.puts(told(fn -> rem(v, 3) end))
    IO.puts(told(fn -> Integer.to_string(v) end))
    IO.puts(told(fn -> String.duplicate("a", v) end))
    IO.puts(told(fn -> Enum.at([1, 2, 3, 4, 5], v) end))
    IO.puts(told(fn -> v * v end))
    IO.puts(told(fn -> Enum.sum([v, 1]) end))
    IO.inspect(v == :error)
    IO.inspect(v != :error)
    IO.inspect(v == nil)
    IO.inspect(is_atom(v))
    IO.inspect("#{v}")
    IO.inspect(inspect(v))
    IO.inspect(to_string(v))
    IO.inspect([v, v])
    IO.inspect({v, 1})
    IO.inspect(%{k: v})
    IO.inspect(v || 0)
    IO.inspect(!v)
    IO.inspect(if v == :error, do: 0, else: v)
    IO.inspect(case v do
      :error -> 0
      x -> x
    end)
    IO.inspect(Enum.member?([v], v))
    IO.inspect(hd([v]))
    IO.inspect(elem({v}, 0))
    IO.inspect(v)
    {f, s, b, a}
  end

  def float(n) do
    v = with {:ok, x} <- Map.fetch(%{a: 1.5}, key(n)), do: x
    f = 1.5
    s = "text"
    b = true
    a = :x
    IO.puts(told(fn -> v * 2 end))
    IO.puts(told(fn -> v + 1 end))
    IO.puts(told(fn -> 10 - v end))
    IO.puts(told(fn -> v / 2 end))
    IO.puts(told(fn -> -v end))
    IO.puts(told(fn -> abs(v) end))
    IO.puts(told(fn -> v * 1.5 end))
    IO.puts(told(fn -> v + 0.5 end))
    IO.inspect(max(v, 0))
    IO.inspect(min(v, 9))
    IO.inspect(max(v, 0.5))
    IO.puts(told(fn -> round(v) end))
    IO.puts(told(fn -> trunc(v) end))
    IO.inspect(v < 5)
    IO.inspect(v > 0)
    IO.inspect(v <= 5)
    IO.inspect(v >= 0)
    IO.inspect(v < 2.5)
    IO.inspect(v > 0.5)
    IO.inspect(is_integer(v))
    IO.inspect(is_float(v))
    IO.inspect(is_number(v))
    IO.inspect(v == 4.0)
    IO.inspect(v == 1)
    IO.inspect(v in [4, 5])
    IO.inspect(v in [1.5, 2.5])
    IO.inspect(Enum.member?([1.5], v))
    IO.inspect(Map.get(%{1.5 => "x"}, v))
    IO.inspect(v not in [1.5])
    IO.inspect(v == 1.5)
    IO.inspect(v != 1.5)
    IO.inspect(v === 1.5)
    IO.inspect(1.5 == v)
    IO.puts(told(fn -> Float.round(v) end))
    IO.puts(told(fn -> Float.to_string(v) end))
    IO.puts(told(fn -> Float.floor(v) end))
    IO.puts(told(fn -> v * v end))
    IO.inspect(v == f)
    IO.inspect(v == :error)
    IO.inspect(v != :error)
    IO.inspect(v == nil)
    IO.inspect(is_atom(v))
    IO.inspect("#{v}")
    IO.inspect(inspect(v))
    IO.inspect(to_string(v))
    IO.inspect([v, v])
    IO.inspect({v, 1})
    IO.inspect(%{k: v})
    IO.inspect(v || 0)
    IO.inspect(!v)
    IO.inspect(if v == :error, do: 0, else: v)
    IO.inspect(case v do
      :error -> 0
      x -> x
    end)
    IO.inspect(Enum.member?([v], v))
    IO.inspect(hd([v]))
    IO.inspect(elem({v}, 0))
    IO.inspect(v)
    {f, s, b, a}
  end

  def string(n) do
    v = with {:ok, x} <- Map.fetch(%{a: "text"}, key(n)), do: x
    f = 1.5
    s = "text"
    b = true
    a = :x
    IO.inspect(Map.get(%{"text" => 1}, v))
    IO.inspect(Map.has_key?(%{"text" => 1}, v))
    IO.inspect(Enum.member?(["text"], v))
    IO.inspect(MapSet.member?(MapSet.new(["text"]), v))
    IO.inspect(List.delete(["text"], v))
    IO.inspect(v not in ["text"])
    IO.puts(told(fn -> v <> "!" end))
    IO.puts(told(fn -> "<" <> v end))
    IO.puts(told(fn -> String.length(v) end))
    IO.puts(told(fn -> String.upcase(v) end))
    IO.puts(told(fn -> byte_size(v) end))
    IO.inspect(v == "text")
    IO.inspect(v != "text")
    IO.inspect(v < "z")
    IO.inspect(v in ["text", "t"])
    IO.inspect(is_binary(v))
    IO.puts(told(fn -> String.split(v, "e") end))
    IO.puts(told(fn -> String.contains?(v, "ex") end))
    IO.puts(told(fn -> v =~ "ex" end))
    IO.puts(told(fn -> String.to_atom(v) end))
    IO.inspect(v == s)
    IO.inspect(v == :error)
    IO.inspect(v != :error)
    IO.inspect(v == nil)
    IO.inspect(is_atom(v))
    IO.inspect("#{v}")
    IO.inspect(inspect(v))
    IO.inspect(to_string(v))
    IO.inspect([v, v])
    IO.inspect({v, 1})
    IO.inspect(%{k: v})
    IO.inspect(v || 0)
    IO.inspect(!v)
    IO.inspect(if v == :error, do: 0, else: v)
    IO.inspect(case v do
      :error -> 0
      x -> x
    end)
    IO.inspect(Enum.member?([v], v))
    IO.inspect(hd([v]))
    IO.inspect(elem({v}, 0))
    IO.inspect(v)
    {f, s, b, a}
  end

  def boolean(n) do
    v = with {:ok, x} <- Map.fetch(%{a: true}, key(n)), do: x
    f = 1.5
    s = "text"
    b = true
    a = :x
    IO.inspect(v in [true])
    IO.inspect(v == true)
    IO.inspect(v != true)
    IO.puts(told(fn -> v and true end))
    IO.puts(told(fn -> v or false end))
    IO.puts(told(fn -> not v end))
    IO.inspect(!v)
    IO.inspect(v && 1)
    IO.inspect(v || 2)
    IO.inspect(is_boolean(v))
    IO.inspect(if v, do: 1, else: 2)
    IO.inspect(unless v, do: 1, else: 2)
    IO.inspect(true and v)
    IO.inspect(v == b)
    IO.inspect(v == :error)
    IO.inspect(v != :error)
    IO.inspect(v == nil)
    IO.inspect(is_atom(v))
    IO.inspect(is_nil(v))
    IO.inspect("#{v}")
    IO.inspect(inspect(v))
    IO.inspect(to_string(v))
    IO.inspect([v, v])
    IO.inspect({v, 1})
    IO.inspect(%{k: v})
    IO.inspect(v || 0)
    IO.inspect(v && 1)
    IO.inspect(!v)
    IO.inspect(if v == :error, do: 0, else: v)
    IO.inspect(case v do
      :error -> 0
      x -> x
    end)
    IO.inspect(Enum.member?([v], v))
    IO.inspect(hd([v]))
    IO.inspect(elem({v}, 0))
    IO.inspect(v)
    {f, s, b, a}
  end

  def atom(n) do
    v = with {:ok, x} <- Map.fetch(%{a: :x}, key(n)), do: x
    f = 1.5
    s = "text"
    b = true
    a = :x
    IO.inspect(v == :x)
    IO.inspect(v != :x)
    IO.inspect(v == :error)
    IO.inspect(Atom.to_string(v))
    IO.inspect(is_atom(v))
    IO.inspect(v in [:x, :y])
    IO.inspect(case v do
      :x -> 1
      :error -> 2
    end)
    IO.inspect(v == a)
    IO.inspect(v == :error)
    IO.inspect(v != :error)
    IO.inspect(v == nil)
    IO.inspect(is_atom(v))
    IO.inspect(is_nil(v))
    IO.inspect("#{v}")
    IO.inspect(inspect(v))
    IO.inspect(to_string(v))
    IO.inspect([v, v])
    IO.inspect({v, 1})
    IO.inspect(%{k: v})
    IO.inspect(v || 0)
    IO.inspect(v && 1)
    IO.inspect(!v)
    IO.inspect(if v == :error, do: 0, else: v)
    IO.inspect(case v do
      :error -> 0
      x -> x
    end)
    IO.inspect(Enum.member?([v], v))
    IO.inspect(hd([v]))
    IO.inspect(elem({v}, 0))
    IO.inspect(v)
    {f, s, b, a}
  end

  def main() do
    for n <- [1, 2] do
      IO.puts("integer #{n}")
      integer(n)
      IO.puts("float #{n}")
      float(n)
      IO.puts("string #{n}")
      string(n)
      IO.puts("boolean #{n}")
      boolean(n)
      IO.puts("atom #{n}")
      atom(n)
    end
  end
end

Main.main()
