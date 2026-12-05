defmodule Versions do
  def main do
    IO.inspect(Version.parse("1.2.3-rc.1+b5"))
    {:ok, v} = Version.parse("2.0.1-alpha.3")
    IO.inspect(v.pre)
    IO.inspect(v)
    IO.inspect(Version.parse_requirement("~> 1.2"))
    IO.inspect(Version.match?("1.2.5", "~> 1.2"))
    IO.inspect(Version.compare("1.0.0-rc.1", "1.0.0"))
    IO.puts(to_string(v))
    IO.puts("v#{v}")
    IO.inspect(Version.parse("1.2"))
    IO.inspect(Version.parse!("1.2.3"))
    IO.inspect(Version.parse_requirement("nope"))
    IO.inspect(Version.parse!("1.2.3-rc.1").pre)
    IO.inspect(Version.parse!("1.2.3+b5").build)
    IO.puts(inspect(Version.parse!("3.0.0")))
    IO.inspect(Version.parse_requirement!(">= 1.0.0"))
    IO.inspect(v.pre == ["alpha", 3])
    {:ok, r} = Version.parse_requirement(">= 1.0.0 and < 2.0.0")
    IO.inspect(Version.match?("1.5.0", r))
    IO.inspect([Version.parse!("1.0.0"), Version.parse!("1.0.1-a")])
  end
end

Versions.main()
