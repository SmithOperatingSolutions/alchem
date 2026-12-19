defmodule PathJoin do
  def main() do
    pairs = [{"", "a"}, {"", "/a"}, {"", ""}, {"a", ""}, {"a/", ""}, {"/", ""}, {"//", ""}, {"/", "a"}, {"/", "/a"}, {"a//b/", "//c//d/"}, {"a", "../b"}, {"a/./b", "."}, {"", "/"}, {"a", "/"}, {"//a", "b"}, {".", ""}, {"a/..", "b/"}, {"", "//"}, {"a/b", ".."}, {"src/", "/main.alc"}]
    Enum.each(pairs, fn {left, right} -> IO.inspect(Path.join(left, right)) end)
    lists = [[""], ["a"], ["a/"], ["/"], ["", "a"], ["a", "", "b"], ["a", "/", "b"], ["/a/", "/b/"], ["a", "..", "b"], ["", "", ""], ["a//b"], ["//a//"]]
    Enum.each(lists, fn parts -> IO.inspect(Path.join(parts)) end)
    IO.inspect(Path.expand(Path.join("/a/b", "../c")))
    IO.inspect(Path.dirname(Path.join("a/..", "b")))
    IO.inspect(Path.split(Path.join("a/.", "b")))
    empty = Enum.drop([""], 1)
    IO.inspect(try do Path.join(empty) rescue e in FunctionClauseError -> Exception.message(e) end)
  end
end

PathJoin.main()
