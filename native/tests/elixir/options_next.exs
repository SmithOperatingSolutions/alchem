defmodule OptionsNext do
  def each(argv, opts) do
    case OptionParser.next(argv, opts) do
      {:ok, key, value, rest} ->
        IO.puts("ok #{key}=#{value}")
        each(rest, opts)
      {:invalid, switch, value, rest} ->
        IO.puts("invalid #{switch} #{inspect(value)}")
        each(rest, opts)
      {:undefined, switch, _value, rest} ->
        IO.puts("undefined #{switch}")
        each(rest, opts)
      {:error, rest} ->
        IO.inspect(rest, label: "left")
    end
  end

  def main do
    opts = [strict: [name: :string, n: :integer, on: :boolean, verbose: :count], aliases: [v: :verbose, n: :n]]
    each(["--name", "x", "--n", "seven", "--on", "-v", "--what", "-z", "k", "--n=4", "--no-on", "file", "--name", "y"], opts)
    each(["-n", "2", "--", "--name", "z"], opts)
    IO.inspect(OptionParser.next(["--n=9", "a"], opts))
    IO.inspect(OptionParser.next(["--what=1", "a"], opts))
    IO.inspect(OptionParser.next(["-z", "a"], opts))
    IO.inspect(OptionParser.next(["--name"], opts))
    IO.inspect(OptionParser.next(["-5", "a"], opts))
    IO.inspect(OptionParser.next([], opts))
    IO.inspect(OptionParser.next(["--flag", "--other"], switches: [n: :integer]))
  end
end

OptionsNext.main()
