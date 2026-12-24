defmodule RaisedInspectOptions do
  # A rescued exception given out of its arm, written by IO.inspect and
  # inspect with options: the struct of its kind, as Elixir writes it, alone
  # and in a tuple, a list and a map.
  def caught(text) do
    try do
      raise(ArgumentError, text)
    rescue
      e -> e
    end
  end

  def failed() do
    try do
      raise("boom")
    rescue
      e -> e
    end
  end

  def main() do
    x = caught("bad")
    IO.inspect(x)
    IO.inspect(x, label: "got")
    IO.inspect(x, label: :got)
    x |> IO.inspect(label: "piped")
    IO.inspect(x, pretty: true)
    IO.inspect(x, width: 20)
    IO.inspect(x, limit: 5)
    IO.inspect(x, label: "both", width: 20)
    IO.inspect(:stderr, x, label: "to stderr")
    IO.inspect({:error, x})
    IO.inspect({:error, x}, label: "tuple")
    IO.inspect([x, x], label: "list")
    IO.inspect(%{e: x}, label: "map")
    IO.inspect({:error, x}, pretty: true, width: 30)
    IO.puts(inspect(x))
    IO.puts(inspect(x, pretty: true))
    IO.puts(inspect(x, width: 20, pretty: true))
    IO.puts(inspect({:error, x}, pretty: true, width: 30))
    IO.puts(inspect([x], limit: 5))
    IO.puts("got #{inspect(x)}")
    y = failed()
    IO.inspect(y, label: "runtime")
    IO.inspect(y, pretty: true)
    IO.inspect({y, x}, label: "two")
    try do
      raise(ArgumentError, "in its arm")
    rescue
      e ->
        IO.inspect(e, label: "arm")
        IO.inspect(e, width: 20)
    end
    long = caught(String.duplicate("word ", 20))
    IO.inspect(long, label: "long")
    IO.inspect(long, width: 40)
  end
end

RaisedInspectOptions.main()
