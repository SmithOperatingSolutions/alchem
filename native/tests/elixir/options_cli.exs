defmodule OptionsCli do
  # A command line read as an Elixir program reads one: the switches with
  # their defaults, the arguments after them, and a summary written out.
  def run(args) do
    {opts, files, invalid} = OptionParser.parse(args, strict: [jobs: :integer, name: :string, verbose: :boolean, rate: :float, quiet: :boolean], aliases: [j: :jobs, v: :verbose])
    jobs = opts[:jobs] || 1
    name = opts[:name] || "world"
    rate = opts[:rate] || 1.0
    IO.puts("Hello, #{name}")
    IO.puts("jobs: #{jobs}, twice: #{jobs * 2}, at most 4: #{min(jobs, 4)}")
    IO.puts("rate: #{rate * 2}")
    if opts[:verbose] do IO.puts("verbose") end
    IO.inspect(opts[:quiet] && "quiet")
    IO.inspect(opts[:verbose] && "loud" || "calm")
    IO.puts(Enum.join(Keyword.values(opts), " "))
    IO.inspect(Enum.map(Keyword.values(opts), &to_string/1))
    IO.inspect(Enum.max([opts[:jobs], opts[:name]]))
    if jobs + 1 > 3 do IO.puts("many") else IO.puts("few") end
    IO.inspect(files)
    IO.inspect(length(invalid))
  end

  def main() do
    run(System.argv())
    run(["-j", "3", "--name", "ada", "-v", "a.txt", "--rate", "0.25", "b.txt"])
    run(["--no-quiet", "--jobs", "8", "--bad"])
  end
end

OptionsCli.main()
