defmodule Main do
  def got do
    receive do
      <<"a", rest::binary>> -> IO.inspect({:a, rest})
      <<n::8, _::binary>> -> IO.inspect({:n, n})
      "" -> IO.puts("empty")
    after
      200 -> IO.puts("none")
    end
  end

  def main do
    send(self(), "abc")
    got()
    send(self(), "xyz")
    got()
    send(self(), "")
    got()
    got()
  end
end

Main.main()
