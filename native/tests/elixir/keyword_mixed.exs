defmodule KeywordMixed do
  def describe(opts) do
    name = Keyword.get(opts, :name, "none")
    size = Keyword.get(opts, :size, 0)
    IO.puts("#{name} is #{size * 2}")
    if opts[:verbose], do: IO.puts("loud")
    IO.puts(String.upcase(name))
  end
  def main do
    kw = [name: "x", size: 3, verbose: true, mode: :fast, ratio: 1.5]
    IO.inspect(kw)
    IO.inspect(kw[:name])
    IO.inspect(Keyword.get(kw, :size))
    IO.inspect(kw[:missing])
    IO.inspect(Keyword.keys(kw))
    IO.inspect(Keyword.has_key?(kw, :mode))
    IO.puts("mode #{kw[:mode]} ratio #{kw[:ratio]}")
    describe(kw)
    describe(name: "y", size: 10)
    IO.inspect(Keyword.put(kw, :size, 4)[:size])
    IO.inspect(length(kw))
    for {k, v} <- kw, do: IO.puts("#{k}=#{v}")
    IO.inspect(OptionParser.to_argv([a: nil, b: 1.5, c: "two words"]))
    IO.inspect(kw[:mode] == :fast)
    try do
      IO.puts(String.upcase(kw[:size]))
    rescue
      FunctionClauseError -> IO.puts("not a string")
    end
    IO.inspect(kw[:size] == 3)
    IO.inspect(kw[:name] == "y")
    IO.inspect(Keyword.get(kw, :size) > 2)
    IO.inspect(kw[:size] + 1)
    IO.inspect(kw[:name] <> "!")
    IO.inspect(kw[:none] == nil)
    nums = [a: 1, b: 2]
    IO.inspect(Keyword.pop(nums, :a))
    IO.inspect(Keyword.pop(nums, :z))
    IO.inspect(Keyword.pop(nums, :z, 9))
    IO.inspect(Keyword.get_and_update(nums, :a, fn v -> {v, v * 10} end))
    IO.inspect(Keyword.fetch(nums, :z))
  end
end

KeywordMixed.main()
