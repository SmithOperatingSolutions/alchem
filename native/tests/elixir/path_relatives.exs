defmodule Main do
  # Paths that stay within a directory, and paths made relative to one.
  def part_1 do
    IO.inspect(Path.safe_relative("/base/a", "/base"))
    IO.inspect(Path.safe_relative("/a"))
    IO.inspect(Path.safe_relative("a/../b"))
    IO.inspect(Path.safe_relative("../a"))
    IO.inspect(Path.safe_relative("a/../../b"))
    IO.inspect(Path.safe_relative("a", "/base"))
    IO.inspect(Path.safe_relative("a/../..", "/base"))
    IO.inspect(Path.safe_relative("a/./b"))
    IO.inspect(Path.safe_relative(""))
    IO.inspect(Path.safe_relative("."))
    IO.inspect(Path.safe_relative(".."))
    IO.inspect(Path.safe_relative("a/"))
    IO.inspect(Path.safe_relative("a//b"))
    IO.inspect(Path.safe_relative("/", "/"))
    IO.inspect(Path.safe_relative("~/a"))
    IO.inspect(Path.relative_to("/base/a", "/base"))
    IO.inspect(Path.relative_to("/other/a", "/base"))
    IO.inspect(Path.relative_to("/base", "/base"))
    IO.inspect(Path.relative_to("a/b", "a"))
    IO.inspect(Path.relative_to("a/b", "/base"))
    IO.inspect(Path.relative_to("/base/../x", "/base"))
    IO.inspect(Path.relative_to("/base/a", "/base/b"))
    IO.inspect(Path.relative_to("/base/a", "/base/b", force: true))
    IO.inspect(Path.relative("/a/b"))
    IO.inspect(Path.relative("a/b"))
  end

  def part_2 do
    IO.inspect(Path.relative("/"))
    IO.inspect(Path.type("/a"))
    IO.inspect(Path.type("a"))
    IO.inspect(Path.split("/a/b"))
    IO.inspect(Path.split(""))
    IO.inspect(Path.join("a", "/b"))
    IO.inspect(Path.join(["a", "b", ".."]))
    IO.inspect(Path.expand("/a/../b"))
    IO.inspect(Path.absname("a", "/b"))
    IO.inspect(Path.basename("/a/b.ex", ".ex"))
    IO.inspect(Path.rootname("a.b.c"))
    IO.inspect(Path.extname(".bashrc"))
    IO.inspect(Path.dirname("/a"))
    IO.inspect(Path.dirname("a"))
    IO.inspect(Path.dirname("a/"))
  end

  def main do
    part_1()
    part_2()
  end
end

Main.main()
