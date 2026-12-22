defmodule Main do
  # Task.async gives a struct, Task.start a pid.
  def main do
    t = Task.async(fn -> 1 end)
    IO.inspect({is_pid(t), is_map(t), is_struct(t)})
    {:ok, p} = Task.start(fn -> 1 end)
    IO.inspect({is_pid(p), is_map(p), is_struct(p)})
    {:ok, l} = Task.start_link(fn -> 1 end)
    IO.inspect(is_pid(l))
    IO.inspect(is_map(Task.completed(1)))

    case Task.start(fn -> 2 end) do
      {:ok, q} when is_pid(q) -> IO.puts("a pid")
      _ -> IO.puts("another")
    end

    IO.puts(if is_struct(t), do: "a struct", else: "none")
    Task.await(t)
  end
end

Main.main()
