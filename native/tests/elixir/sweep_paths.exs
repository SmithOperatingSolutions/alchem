defmodule Path2 do
  def join(parts), do: Enum.join(parts, "/")
  def ext(path), do: path |> String.split(".") |> List.last()
  def base(path), do: path |> String.split("/") |> List.last()
end

defmodule SweepPaths do
  def main do
    IO.puts(Path2.join(["usr", "local", "bin"]))
    IO.puts(Path2.ext("report.final.pdf"))
    IO.puts(Path2.base("/tmp/x/notes.txt"))
    IO.puts(Path.basename("/tmp/x/notes.txt", ".txt"))
    IO.puts(Path.extname("a/b.tar.gz"))
    IO.inspect(Path.split("/a/b/c"))
  end
end

SweepPaths.main()
