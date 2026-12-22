defmodule Main do
  # The atoms a program has: those its text writes and those it has made.
  def part_1 do
    IO.inspect(String.to_existing_atom("ok"))

    try do
      IO.inspect(String.to_existing_atom("never_seen_zz1"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(List.to_float(~c"1"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(List.to_float(~c"1e3"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(List.to_float(~c"+1.5"))
    IO.inspect(String.to_existing_atom("name_written_here") == :name_written_here)

    try do
      IO.inspect(String.to_existing_atom("Elixir.Never.Seen"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(String.to_existing_atom("Elixir.String"))
    IO.inspect(String.to_existing_atom("Elixir.Main"))
    IO.inspect(String.to_existing_atom("part_1"))
    IO.inspect(String.to_existing_atom("") |> Atom.to_string())
    _ = String.to_atom("made_" <> "later")
    IO.inspect(String.to_existing_atom("made_later"))

    try do
      IO.inspect(Enum.map(["ok", "never_seen_zz3"], &String.to_existing_atom/1))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect("error" |> String.to_existing_atom())
    IO.inspect(String.to_existing_atom("a key"))
    IO.inspect(%{"a key": 1})
    _ = ~w(one_word two_words)a
    IO.inspect(Enum.map(["one_word", "two_words"], &String.to_existing_atom/1))

    try do
      IO.inspect(String.to_existing_atom(String.duplicate("a", 256)))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    Enum.each(1..300, fn n -> String.to_atom("made_#{n}") end)
    IO.inspect(Enum.map([1, 150, 300], fn n -> String.to_existing_atom("made_#{n}") end))

    try do
      Enum.each(1..3, fn n -> List.to_atom(String.to_charlist("list_#{n}")) end)
      IO.inspect({String.to_existing_atom("list_3"), String.to_existing_atom("list_4")})
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end
  end

  def main do
    part_1()
  end
end

Main.main()
