defmodule NumberBrackets do
  # Arithmetic on a number that is an integer or a float, in brackets of
  # its own: a range's end, an argument, an operand.
  def next(n), do: (n + 1)

  def main do
    x = hd([1, 2.5])
    h = hd([2.5, 1])
    IO.inspect(Enum.to_list(1..(x + 2)))
    IO.puts(Integer.to_string((x + 1)))
    {opts, _, _} = OptionParser.parse(["--port", "4010"], strict: [port: :integer])
    port = if opts[:port] == nil, do: 4000, else: opts[:port]
    IO.inspect(Enum.to_list(port..(port + 2)))
    IO.inspect({next(x), next(h), 2 * (h + 1), (x - 1) + (x * 2)})
    IO.inspect([(x + 1), (h + 1)])
    IO.puts("#{(x + 1)} and #{(h * 2)}")
    IO.inspect(max((x + 1), 3))
  end
end

NumberBrackets.main()
