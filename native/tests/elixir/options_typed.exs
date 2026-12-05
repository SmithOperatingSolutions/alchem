defmodule OptionsTyped do
  def main() do
    argv = ["--name", "Ann", "--count", "2", "-v", "--ratio", "1.5", "file.txt", "--other"]
    {opts, args, invalid} = OptionParser.parse(argv, strict: [name: :string, count: :integer, verbose: :boolean, ratio: :float], aliases: [v: :verbose])
    IO.inspect(opts)
    IO.inspect(args)
    IO.inspect(invalid)
    name = Keyword.get(opts, :name, "world")
    count = Keyword.get(opts, :count, 1)
    IO.puts("hello #{name}")
    IO.puts(String.upcase(name))
    IO.puts(count + 1)
    IO.puts(count > 1)
    Enum.each(1..count, fn i -> IO.puts("#{i}: #{name}") end)
    if Keyword.get(opts, :verbose, false) do IO.puts("verbose") end
    IO.puts(Keyword.get(opts, :ratio, 0.0) * 2)
    if opts[:verbose] do IO.puts("held") end
    if opts[:quiet] do IO.puts("quiet") end
    IO.inspect(opts[:name])
    IO.inspect(opts[:missing])
    IO.inspect(Keyword.fetch!(opts, :count) == 2)
    IO.inspect(OptionParser.to_argv(opts))
    IO.inspect(OptionParser.to_argv([name: "a", debug: true, n: 3]))
    keys = [a: 1, b: 2]
    IO.inspect(keys[:a])
    IO.inspect(keys[:zz])
    IO.puts(keys[:b] + 1)
    IO.inspect(keys[:zz] || 9)
    IO.inspect(OptionParser.parse_head(["--a", "x", "--b"], switches: [a: :boolean]))
    IO.inspect(OptionParser.parse(["--unknown", "1", "--no-color", "--flag"], switches: [color: :boolean]))
  end
end

OptionsTyped.main()
