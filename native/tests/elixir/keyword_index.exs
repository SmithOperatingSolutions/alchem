defmodule KeywordIndex do
  # list[:key] of a keyword list is the value of the first pair with the
  # key, or nil where none has it: of a list written there and of what a
  # function gives, as of a name.
  def options(), do: [a: 1, b: 2, a: 3]

  def main() do
    IO.inspect([a: 1][:b])
    IO.inspect([a: 1][:a])
    IO.inspect([a: "x", b: "y"][:b])
    IO.inspect(options()[:a])
    IO.inspect(options()[:c])
    IO.puts("[#{[a: 1][:b]}]")
    IO.inspect([flag: true][:flag])
    kw = [a: 1]
    IO.inspect(kw[:b])
  end
end

KeywordIndex.main()
