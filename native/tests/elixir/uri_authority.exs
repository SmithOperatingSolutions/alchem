defmodule Main do
  def main() do
    IO.inspect(URI.parse("http://e.com/a?b=1"))
    IO.inspect(URI.parse("//user:p@[::1]:8080/"))
    IO.inspect(URI.parse("file:///tmp"))
    IO.inspect(URI.parse("a"))
    IO.inspect(URI.new!("http://e.com/a?b=1"))
    IO.inspect({URI.parse("//example.com"), URI.new("http://example.com")})
    IO.inspect(URI.new!("http://example.com") == URI.parse("http://example.com"))
  end
end

Main.main()
