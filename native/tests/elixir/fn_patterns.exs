defmodule FnPatterns do
  @type msg :: {:text, String.t()} | {:count, integer}

  def main() do
    want = 2
    pick = fn
      ^want -> "two"
      _ -> "other"
    end
    IO.puts(pick.(2) <> " " <> pick.(3))
    IO.inspect(Enum.map(["abc", "xy"], fn <<c, _::binary>> -> c end))
    IO.inspect(Enum.map(["GET /a", "PUT /b"], fn
      "GET " <> path -> {:get, path}
      <<verb::binary-size(3), " ", rest::binary>> -> {String.to_atom(verb), rest}
    end))
    IO.inspect(Enum.map(["ab"], fn <<a, b>> = whole -> {whole, a + b} end))
    sized = case "hey" do
      <<first, _::binary>> = word -> {first, word}
    end
    IO.inspect(sized)
    send(self(), {:text, "hello"})
    send(self(), {:count, 3})
    for _ <- 1..2 do
      receive do
        {:text, <<first, _::binary>>} -> IO.inspect({:first, first})
        {:count, n} -> IO.inspect({:count, n})
      end
    end
  end
end

FnPatterns.main()
