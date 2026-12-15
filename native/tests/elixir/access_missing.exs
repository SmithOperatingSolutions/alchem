defmodule Holder do
  defstruct x: 1, y: "a"
end

defmodule AccessMissing do
  # m[:key] of a map is the value, or nil where the map has no such key,
  # whatever the map is written as: a name, a map written there, what a
  # function gives; of a record (a map of values of several types) too.
  # m.key and Map.fetch! raise KeyError where the key is not there, of a
  # map, a record and a struct, the map written there or given by a call
  # as well as held by a name.
  def atoms(), do: %{a: 1}
  def record(), do: %{a: 1, b: "s"}

  def key_error(f) do
    try do
      inspect(f.())
    rescue
      e in KeyError -> "KeyError: " <> hd(String.split(Exception.message(e), "\n"))
    end
  end

  def key_message(f) do
    try do
      inspect(f.())
    rescue
      e in KeyError -> "KeyError: " <> Exception.message(e)
    end
  end

  def main() do
    IO.inspect(%{a: 1}[:c])
    IO.inspect(%{a: 1}[:a])
    IO.inspect(%{"k" => 2}["z"])
    IO.inspect(atoms()[:c])
    IO.inspect(atoms()[:a])
    m = %{a: 1, b: 2}
    IO.inspect(m[:c])
    IO.inspect(%{a: 1, b: "s"}[:c])
    IO.inspect(%{a: 1, b: "s"}[:b])
    IO.inspect(record()[:c])
    IO.inspect(record()[:a])
    r = record()
    IO.inspect(r[:c])
    IO.puts("[#{%{a: 1}[:c]}]")
    IO.puts(key_message(fn -> atoms().c end))
    IO.puts(key_message(fn -> %{a: 1}.c end))
    IO.puts(key_message(fn -> atoms().a end))
    one = atoms()
    IO.puts(key_message(fn -> one.c end))
    IO.puts(key_message(fn -> Map.fetch!(one, :c) end))
    IO.puts(key_error(fn -> Map.fetch!(r, :x) end))
    IO.puts(key_error(fn -> Map.fetch!(record(), :x) end))
    IO.puts(key_error(fn -> Map.fetch!(r, :b) end))
    s = %Holder{}
    IO.puts(key_message(fn -> Map.fetch!(s, :zz) end))
    IO.puts(key_message(fn -> Map.fetch!(s, :y) end))
    IO.puts(key_message(fn -> s.x end))
  end
end

AccessMissing.main()
