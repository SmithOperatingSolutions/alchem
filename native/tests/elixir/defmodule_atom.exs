send(self(), :defmodule)

receive do
  :defmodule -> IO.puts("got")
end

IO.inspect([:defmodule, :def])
