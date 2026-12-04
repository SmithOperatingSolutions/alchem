defmodule PathMore do
  def main() do
    IO.inspect(Path.absname("foo", "bar"))
    IO.inspect(Path.absname("../x", "bar"))
    IO.inspect(Path.absname("/abs/x", "bar"))
    IO.inspect(Path.absname("a/./b", "/r"))
    IO.inspect(Path.absname("a//b/", "/r"))
    IO.inspect(Path.absname("../x") == File.cwd!() <> "/../x")
    IO.inspect(Path.absname("a/./b") == File.cwd!() <> "/a/b")
    IO.inspect(Path.expand("x", "/a/b"))
    IO.inspect(Path.expand("../x", "/a/b"))
    IO.inspect(Path.expand("/abs/../y", "/a/b"))
    IO.inspect(Path.expand("./x/../z", "/a/b/"))
    IO.inspect(Path.expand("x", "rel") == Path.join(File.cwd!(), "rel/x"))
    IO.inspect(Path.relative("/usr/local/bin"))
    IO.inspect(Path.relative("usr/local/bin"))
    IO.inspect(Path.relative("../usr/local/bin"))
    IO.inspect(Path.relative("/"))
    IO.inspect(Path.relative_to_cwd(Path.join(File.cwd!(), "lib/a.ex")))
    IO.inspect(Path.relative_to_cwd("/definitely/elsewhere"))
    IO.inspect(Path.relative_to_cwd("lib/a.ex"))
    {:ok, req} = Version.parse_requirement("~> 1.2")
    IO.inspect(Version.match?("1.2.5", Version.compile_requirement(req)))
    IO.inspect(Version.match?("2.0.0", Version.compile_requirement(req)))
  end
end

PathMore.main()
