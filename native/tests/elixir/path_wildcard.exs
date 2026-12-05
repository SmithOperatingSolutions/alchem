defmodule PathWildcard do
  def main() do
    top = Path.join(System.tmp_dir!(), "path_wildcard_program")
    File.rm_rf!(top)
    File.mkdir_p!(Path.join(top, "sub/deep"))
    File.mkdir_p!(Path.join(top, ".dot"))
    Enum.each(["a.txt", "b.txt", "c.md", ".hidden", "sub/d.txt", "sub/.e.txt", "sub/deep/f.txt", ".dot/g.txt", "[x].txt"], fn name -> File.write!(Path.join(top, name), "") end)
    File.cd!(top)
    Enum.each(["*", "*.txt", "?.txt", ".*", "**/*.txt", "**", "sub/*", "{a,b}.txt", "{a,c}.*", "[ab].txt", "[a-c].*", "*/", "sub/**/*.txt", "*/*.txt", "nothing", "a.txt", "sub", "./*.md", "\\[x\\].txt", "**/", "s*/d*/*", "[!a].txt", "*.{txt,md}", "sub/../*.md", "*/../*.md", ".*", ".dot/*", ".hidden", "sub/.e*", "[a,c].*", "[]x[].txt", "[a", "*.t?t", "**/deep/*", "**/**", "a*", "*a*", "***", "sub//d.txt", "./sub/*", "../path_wildcard_program/*.md", "/", ".", "./.", "./a.txt", "sub/./*", "./././*.md", "sub/.", "sub/./d.txt", "*/./d.txt", "sub/deep/../*"], fn pattern ->
      IO.inspect({pattern, Path.wildcard(pattern)})
      IO.inspect({pattern, Path.wildcard(pattern, match_dot: true)})
    end)
    IO.inspect(Enum.map(Path.wildcard(Path.join(top, "*.md")), fn p -> Path.basename(p) end))
    IO.inspect(Path.relative_to("/a/b", "/a/c/d", force: true))
    IO.inspect(Path.relative_to("/a/b", "/x", force: false))
    IO.inspect(Path.relative_to("a/b", "/x", force: true))
    File.cd!("/")
    File.rm_rf!(top)
  end
end

PathWildcard.main()
