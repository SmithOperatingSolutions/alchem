defmodule OptionsStrict do
  def attempt(argv) do
    try do
      {opts, rest} = OptionParser.parse!(argv, strict: [limit: :integer, name: :string, verbose: :boolean, k: :keep, f: :float], aliases: [l: :limit, q: :verbose])
      IO.inspect(opts)
      IO.inspect(rest)
    rescue
      e in OptionParser.ParseError -> IO.puts(e.message)
    end
    :ok
  end

  def main() do
    attempt(["--limit", "3", "a", "-q"])
    attempt(["--other"])
    attempt(["--limit", "x"])
    attempt(["--limit"])
    attempt(["--other", "--limit", "x", "-z"])
    IO.inspect(OptionParser.parse_head!(["--limit", "2", "x", "--name", "n"], strict: [limit: :integer, name: :string]))
  end
end

OptionsStrict.main()
