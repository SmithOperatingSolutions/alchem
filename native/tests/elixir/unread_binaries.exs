defmodule UnreadBinaries do
  @moduledoc "Arms of binary patterns that end in values of several types nothing reads."

  def go(b) do
    case b do
      <<1, r::binary>> -> IO.inspect(r)
      <<n, _::binary>> -> {:n, n}
      _ -> IO.puts("empty")
    end
  end

  def pat({:ok, <<n, _::binary>>}), do: IO.inspect(n)

  def nested(b) do
    with <<n, _::binary>> <- b do
      case n do
        1 -> Map.fetch(%{1 => 2}, n)
        _ -> if n > 5, do: IO.inspect(n), else: "small"
      end
    else
      _ -> IO.puts("no")
    end
  end

  def main() do
    Enum.each([<<1, 2>>, <<3, 4>>, ""], fn b -> go(b) end)

    Enum.each([<<1, 2>>, <<3, 4>>, ""], fn b ->
      case b do
        <<1, r::binary>> -> IO.inspect(r)
        <<n, _::binary>> -> {:n, n}
        _ -> IO.puts("empty")
      end
    end)

    pat({:ok, "ab"})
    Enum.each([<<1>>, <<3>>, <<9>>, ""], fn b -> nested(b) end)
    send(self(), %{k: 1})
    send(self(), {:t, <<5, 6>>})
    wait()
    wait()
    wait()
  end

  def wait() do
    receive do
      %{k: v} -> IO.inspect(v)
      {:t, <<n, _::binary>>} -> {:got, n}
    after
      20 -> IO.puts("none")
    end
  end
end

UnreadBinaries.main()
