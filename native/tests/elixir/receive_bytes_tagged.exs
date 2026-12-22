defmodule Main do
  def got do
    receive do
      {:data, <<"a", rest::binary>>} -> IO.inspect({:a, rest})
      {:data, "b" <> rest} -> IO.inspect({:b, rest})
      {:data, <<n::8, _::binary>>} -> IO.inspect({:n, n})
      {:pair, <<x::8>>, <<y::8>>} when x > y -> IO.inspect({x, y})
      {:pair, <<x::8>>, y} -> IO.inspect({:other, x, y})
      {:list, [<<h::8, _::binary>> | _]} -> IO.inspect({:h, h})
    after
      200 -> IO.puts("none")
    end
  end

  def main do
    send(self(), {:data, "abc"})
    got()
    send(self(), {:data, "bcd"})
    got()
    send(self(), {:data, "xyz"})
    got()
    send(self(), {:data, ""})
    got()
    send(self(), {:pair, "b", "a"})
    got()
    send(self(), {:pair, "a", "b"})
    got()
    send(self(), {:pair, "aa", "b"})
    got()
    send(self(), {:list, ["qq"]})
    got()
    # One tag holding a number and a text: each taken by its guard.
    send(self(), {:value, 1})
    send(self(), {:value, "s"})

    receive do
      {:value, x} when is_binary(x) -> IO.inspect(x)
    after
      0 -> IO.puts("none")
    end

    receive do
      {:value, x} when is_integer(x) -> IO.inspect(x)
    after
      0 -> IO.puts("none")
    end
  end
end

Main.main()
