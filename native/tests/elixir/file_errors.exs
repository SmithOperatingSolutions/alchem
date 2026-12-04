defmodule Main do
  def describe(path) do
    case File.read(path) do
      {:ok, text} -> "read #{byte_size(text)} bytes"
      {:error, :enoent} -> "missing"
      {:error, :eisdir} -> "a directory"
      {:error, reason} -> "failed: #{reason}"
    end
  end

  def main do
    IO.inspect(File.read("missing.txt"))
    IO.inspect(File.rm("missing.txt"))
    IO.inspect(File.ls("missing"))
    IO.inspect(File.stat("missing.txt"))
    IO.inspect(File.rmdir("missing"))
    IO.inspect(File.mkdir("missing/deeper"))
    IO.inspect(File.cd("missing"))
    IO.inspect(File.rename("missing.txt", "other.txt"))
    IO.inspect(File.cp("missing.txt", "other.txt"))

    IO.inspect(File.write("made.txt", "hello"))
    :ok = File.mkdir("made")
    IO.inspect(File.mkdir("made"))
    IO.inspect(File.mkdir("made.txt"))
    IO.inspect(File.read("made"))
    IO.inspect(File.ls("made.txt"))
    IO.inspect(File.rmdir("made.txt"))

    IO.puts(describe("made.txt"))
    IO.puts(describe("made"))
    IO.puts(describe("missing.txt"))

    with {:ok, text} <- File.read("made.txt"),
         :ok <- File.write("copy.txt", text),
         {:ok, copied} <- File.read("copy.txt") do
      IO.puts(copied)
    end

    case "missing.txt" |> File.read() do
      {:ok, _} -> IO.puts("read")
      {:error, reason} -> IO.puts(reason)
    end

    {:error, why} = File.rm("made")
    IO.inspect(why in [:eperm, :eisdir])
    :ok = File.rm("made.txt")
    :ok = File.rm("copy.txt")
    :ok = File.rmdir("made")
    IO.inspect(File.rm("made.txt"))
  end
end

Main.main()
