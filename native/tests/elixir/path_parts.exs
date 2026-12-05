defmodule PathParts do
  def main() do
    paths = ["", "a", "a/", "/", "//", "/a", "/a/", "a/b", "a/b/", "a//b", "a/../b", "a/./b", "./a", "../a", "a/..", "a/.", "/a/b/c", "//a//b//", ".", "..", "a.txt", "a/b.tar.gz", ".hidden", "a/.hidden", "a.b/c", "a/b."]
    Enum.each(paths, fn p -> IO.inspect({p, Path.dirname(p), Path.basename(p), Path.split(p), Path.extname(p), Path.rootname(p), Path.type(p)}) end)
    Enum.each(paths, fn p -> IO.inspect({p, Path.relative_to(p, "a"), Path.relative_to(p, "/a"), Path.relative(p), Path.basename(p, ".txt"), Path.rootname(p, ".gz")}) end)
    paths = ["", "a", "a/", "/", "/a", "/a/b", "a/b", "a/b/c", "a/../b", "./a", "../a", "a/..", "/a/../b", "/..", "/a/b/../../..", "a.txt", "a/b.tar.gz", "..", ".", "/a/./b/", "b/a", "x/../../y"]
    froms = ["", "/a", "/a/b", ".", "/", "b", "/a/b/c/d", "x/y"]
    Enum.each(paths, fn p -> Enum.each(froms, fn f -> IO.inspect({p, f, Path.relative_to(p, f)}) end) end)
    Enum.each(paths, fn p -> IO.inspect({p, Path.basename(p, ".txt"), Path.basename(p, "b"), Path.rootname(p, ".txt"), Path.rootname(p, "b"), Path.expand(p, "/x/y"), Path.absname(p, "/x/y"), Path.safe_relative(p)}) end)
    Enum.each(paths, fn p -> IO.inspect({p, Path.safe_relative(p, "/x"), Path.expand("/q/" <> p)}) end)
  end
end

PathParts.main()
