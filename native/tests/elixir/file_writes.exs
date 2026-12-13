# A write to a file gives :ok and fails as Elixir's does once the file is
# closed, whichever way the file was opened and wherever the function that
# writes is given.
defmodule Main do
  def say(f, text) do
    f.(text)
  end

  def main() do
    path = "file_writes.txt"
    {:ok, file} = File.open(path, [:write])
    IO.inspect(IO.write(file, "a"))
    IO.inspect(IO.puts(file, "b"))
    IO.inspect(IO.binwrite(file, "c\n"))
    w = fn t -> IO.write(file, t) end
    IO.inspect(w.("d"))
    IO.inspect(say(fn t -> IO.puts(file, t) end, "e"))
    run = fn g -> g.("f") end
    IO.inspect(run.(fn t -> IO.write(file, t) end))
    IO.inspect(Enum.map(["g", "h"], fn t -> IO.write(file, t) end))
    IO.inspect(File.close(file))
    IO.inspect(File.close(file))
    IO.inspect(File.read(path))

    try do
      IO.write(file, "late")
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      w.("late")
    rescue
      e -> IO.puts(Exception.message(e))
    end

    try do
      say(fn t -> IO.puts(file, t) end, "late")
    rescue
      e -> IO.puts(Exception.message(e))
    end

    IO.inspect(File.open(path, [:append], fn f -> IO.write(f, "i") end))
    IO.inspect(File.read(path))
    IO.inspect(File.write(path, "j"))
    IO.inspect(File.write!(path, "k"))
    IO.inspect(File.read(path))
    IO.inspect(File.write("no_such_dir/x.txt", "j"))
    IO.inspect(File.rm(path))
  end
end

Main.main()
