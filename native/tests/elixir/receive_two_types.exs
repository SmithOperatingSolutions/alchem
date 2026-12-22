# One tag sent with values of two types: a receive runs into its after where
# nothing comes, takes a fitting message that comes late, and leaves those
# its guard or its pin does not take for the one that does.
defmodule Main do
  def main() do
    me = self()
    IO.puts(text(10))
    IO.inspect(number(10))
    send(me, {:v, "a"})
    IO.puts(text(10))

    spawn(fn ->
      send(me, {:other, 1})
      Process.sleep(20)
      send(me, {:v, "late"})
    end)

    IO.puts(text(2000))
    IO.inspect(other())
    IO.puts(text(5))

    spawn(fn ->
      send(me, {:v, 1})
      send(me, {:v, 2})
      Process.sleep(20)
      send(me, {:v, "after two numbers"})
    end)

    IO.puts(waited_text())
    IO.inspect(number(10))
    IO.inspect(number(10))
    IO.inspect(number(10))

    send(me, {:r, 2, "two"})
    send(me, {:r, 1, 10})
    IO.inspect(reply(1))
    IO.puts(words(2))
    IO.puts(words(3))
  end

  def text(ms) do
    receive do
      {:v, text} -> text <> "!"
    after
      ms -> "none"
    end
  end

  def number(ms) do
    receive do
      {:v, n} when is_integer(n) -> n + 1
    after
      ms -> 0
    end
  end

  def waited_text() do
    receive do
      {:v, text} when is_binary(text) -> text <> "!"
    end
  end

  def other() do
    receive do
      {:other, n} -> n
    end
  end

  def reply(ref) do
    receive do
      {:r, ^ref, v} -> v + 1
    after
      200 -> 0
    end
  end

  def words(ref) do
    receive do
      {:r, ^ref, v} -> v <> "!"
    after
      20 -> "none"
    end
  end
end

Main.main()
