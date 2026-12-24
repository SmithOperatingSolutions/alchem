defmodule KeywordKinds do
  @defaults [count: 1, name: "x", rest: nil]

  # A list whose values' kinds are not written where it is read.
  def counted(opts) do
    Keyword.get(opts, :count, 7)
  end

  # A keyword list written with values of several kinds, read with a
  # default: the value that is there, whatever its kind, as Elixir gives it.
  def main() do
    opts = [a: 1, b: "x", c: nil, d: 2.5, e: true]
    IO.inspect(Keyword.get(opts, :a, 7))
    IO.inspect(Keyword.get(opts, :b, 7))
    IO.inspect(Keyword.get(opts, :c, 7))
    IO.inspect(Keyword.get(opts, :d, 7))
    IO.inspect(Keyword.get(opts, :e, 7))
    IO.inspect(Keyword.get(opts, :zz, 7))
    IO.inspect(Keyword.get(opts, :a, "none"))
    IO.inspect(Keyword.get(opts, :b, "none"))
    IO.inspect(Keyword.get(opts, :c, "none"))
    IO.inspect(Keyword.get(opts, :zz, "none"))
    IO.inspect(Keyword.get(opts, :c, false))
    IO.inspect(Keyword.get(opts, :e, false))
    IO.inspect(Keyword.get(opts, :d, 0.5))
    IO.inspect(Keyword.get(opts, :a, 0.5))
    IO.inspect(Keyword.get(opts, :a, 7) + 1)
    IO.inspect(Keyword.get(opts, :zz, 7) + 1)
    IO.puts(Keyword.get(opts, :b, "none") <> "!")
    two = [n: 1, c: nil]
    IO.inspect(Keyword.get(two, :c, 7))
    IO.inspect(Keyword.get(two, :n, 7))
    twice = [k: "first", k: 2]
    IO.inspect(Keyword.get(twice, :k, 0))
    IO.inspect(Keyword.get(opts, :c, 7) || 9)
    IO.inspect(Keyword.get([a: 1, b: "x", c: nil], :c, 7))
    IO.inspect(Keyword.get([a: 1, b: "x", c: nil], :b, 7))
    IO.inspect(counted([count: "many", name: "x"]))
    IO.inspect(counted([count: nil, name: "x"]))
    IO.inspect(counted([count: 3, name: "x"]))
    IO.inspect(counted([name: "x", ratio: 2.5]))
    IO.inspect(Keyword.get(@defaults, :name, 7))
    IO.inspect(Keyword.get(@defaults, :rest, 7))
    merged = Keyword.merge([count: 2, name: "ada"], [ratio: 0.5])
    IO.inspect(Keyword.get(merged, :name, 7))
    count = Keyword.get(merged, :count, 1)
    IO.puts("hello #{Keyword.get(merged, :name, "none")} x#{count}")
    IO.puts(String.duplicate("ab", count))
    IO.inspect(Keyword.get(merged, :ratio, 1.5) * 2)
    # In arithmetic and in order, list[key] is the value it holds.
    options = [n: 1, f: 2.5, s: "x"]
    IO.inspect(options[:n] + options[:f])
    IO.inspect(options[:f] - options[:n])
    IO.inspect(options[:n] + options[:n])
    IO.inspect(options[:n] / options[:f])
    IO.inspect(options[:n] * 2.0)
    IO.inspect(options[:f] / 2)
    IO.inspect(options[:n] < options[:f])
    IO.inspect(options[:n] < options[:s])
    IO.inspect(options[:s] > options[:other])
    IO.inspect(options[:other] > 2)
    IO.inspect(options[:s] < 2)
    failed = try do
      options[:other] + 1
    rescue
      e in ArithmeticError -> Exception.message(e)
    end
    IO.inspect(failed)
  end
end

KeywordKinds.main()
