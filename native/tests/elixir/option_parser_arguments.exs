defmodule Main do
  # What OptionParser takes for a switch, its value and an argument, and how
  # split parts a line. A name no atom has is a switch nothing knows.
  def part_1 do
    IO.inspect(OptionParser.parse(["--foo", "bar", "baz"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--foo", "bar", "--x", "y"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--foo=bar", "baz"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["-f", "bar", "baz"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--no-foo", "bar"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--x"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--x", "--y"], strict: [x: :string, y: :boolean]))
    IO.inspect(OptionParser.parse(["--x", "1"], strict: [x: :integer]))
    IO.inspect(OptionParser.parse(["--x", "a", "b"], strict: [x: :integer]))
    IO.inspect(OptionParser.parse(["--foo", "bar", "baz"], switches: [x: :string]))
    IO.inspect(OptionParser.parse(["--foo", "--bar", "baz"], switches: [x: :string]))
    IO.inspect(OptionParser.parse(["--foo", "bar"], strict: []))
    IO.inspect(OptionParser.parse(["--", "--foo", "x"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["a", "--", "--foo", "x"], strict: [foo: :string]))
    IO.inspect(OptionParser.parse(["--foo", "-1"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--x", "-1"], strict: [x: :integer]))
    IO.inspect(OptionParser.parse(["--x", "-1"], strict: [x: :string]))
    IO.inspect(OptionParser.parse_head(["--foo", "bar", "--x", "y"], strict: [x: :string]))
    IO.inspect(OptionParser.parse_head(["--x", "1", "b", "--x", "y"], strict: [x: :string]))

    try do
      IO.inspect(OptionParser.parse!(["--foo", "bar"], strict: [x: :string]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(OptionParser.parse!(["--x", "bar"], strict: [x: :integer]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(
      OptionParser.parse(["-abc"], strict: [a: :boolean, b: :boolean], aliases: [a: :a, b: :b])
    )

    IO.inspect(OptionParser.parse(["--x", "1", "--x", "2"], strict: [x: :keep]))

    IO.inspect(
      OptionParser.parse(["-v", "-v"], strict: [verbose: :count], aliases: [v: :verbose])
    )

    IO.inspect(OptionParser.next(["--foo", "bar", "baz"], strict: [x: :string]))
  end

  def part_2 do
    IO.inspect(OptionParser.next(["--x", "bar", "baz"], strict: [x: :string]))
    IO.inspect(OptionParser.next(["bar", "baz"], strict: [x: :string]))

    try do
      IO.inspect(OptionParser.split("a 'unclosed"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    try do
      IO.inspect(OptionParser.split("a \"unclosed"))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(OptionParser.split("a 'b c' d"))
    IO.inspect(OptionParser.split("a \"b 'c\" d"))
    IO.inspect(OptionParser.split("a b\\ c"))
    IO.inspect(OptionParser.split("a \\"))
    IO.inspect(OptionParser.split(""))
    IO.inspect(OptionParser.split("  a   b "))
    IO.inspect(OptionParser.split("a'b'c"))
    IO.inspect(OptionParser.split("''"))
    IO.inspect(OptionParser.to_argv(foo: "a", bar: true, baz: false))
    IO.inspect(OptionParser.to_argv(foo_bar: 1))
    IO.inspect(OptionParser.parse(["--never-seen", "bar", "baz"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--never-seen", "bar", "baz"], switches: [x: :string]))
    IO.inspect(OptionParser.parse(["--never-seen", "--x", "baz"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--never-seen", "-1", "baz"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--verbose", "file.txt"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--verbose", "true"], switches: []))
    IO.inspect(OptionParser.parse(["--x=true"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--b=true", "--c=no"], strict: [b: :boolean, c: :boolean]))
    IO.inspect(OptionParser.parse(["--no-b=true"], strict: [b: :boolean]))
    IO.inspect(OptionParser.parse(["--no-b"], strict: [b: :boolean]))
    IO.inspect(OptionParser.parse(["-n5"], strict: [n: :integer], aliases: [n: :n]))
  end

  def part_3 do
    IO.inspect(OptionParser.parse(["-n=5"], strict: [n: :integer], aliases: [n: :n]))
    IO.inspect(OptionParser.parse(["-q", "x"], strict: [n: :integer], aliases: [n: :n]))
    IO.inspect(OptionParser.parse(["-5", "x"], strict: [n: :integer]))
    IO.inspect(OptionParser.parse(["--f", "1"], strict: [f: :float]))
    IO.inspect(OptionParser.parse(["--f", "1.5e3"], strict: [f: :float]))
    IO.inspect(OptionParser.parse(["--f", "1.5x"], strict: [f: :float]))
    IO.inspect(OptionParser.parse(["--f"], strict: [f: :float]))
    IO.inspect(OptionParser.parse(["--i=+5"], strict: [i: :integer]))
    IO.inspect(OptionParser.parse(["--i", "5_0"], strict: [i: :integer]))
    IO.inspect(OptionParser.parse(["--x=a=b"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--x", ""], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--my_opt", "1"], strict: [my_opt: :string]))
    IO.inspect(OptionParser.parse(["--my-opt", "1"], strict: [my_opt: :string]))
    IO.inspect(OptionParser.parse(["-v", "--v"], strict: [v: :count], aliases: [v: :v]))
    IO.inspect(OptionParser.parse(["--v", "--x", "1", "--v"], strict: [v: :count, x: :string]))
    IO.inspect(OptionParser.parse(["--v=2"], strict: [v: :count]))
    IO.inspect(OptionParser.parse(["-"], strict: [v: :count]))
    IO.inspect(OptionParser.parse(["- x"], strict: [v: :count]))
    IO.inspect(OptionParser.parse(["--x", "-"], strict: [x: :string]))
    IO.inspect(OptionParser.parse(["--x", "- y"], strict: [x: :string]))
    IO.inspect(OptionParser.parse([], strict: [x: :string]))

    try do
      IO.inspect(OptionParser.parse(["--foo"], strict: [x: :string], switches: [y: :string]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(OptionParser.next([], strict: [x: :string]))
    IO.inspect(OptionParser.next(["--"], strict: [x: :string]))
    IO.inspect(OptionParser.next(["--x"], strict: [x: :string]))
  end

  def part_4 do
    IO.inspect(OptionParser.next(["--never-seen2", "a"], strict: [x: :string]))

    IO.inspect(
      OptionParser.next(["-xy", "a"], strict: [x: :boolean, y: :boolean], aliases: [x: :x, y: :y])
    )

    IO.inspect(OptionParser.next(["--x=5", "a"], strict: [x: :integer]))
    IO.inspect(OptionParser.parse_head(["--never-seen", "bar", "--x", "y"], strict: [x: :string]))

    try do
      IO.inspect(OptionParser.parse!(["--never-seen", "bar"], strict: [x: :string]))
    rescue
      e -> IO.puts(inspect(e.__struct__) <> ": " <> Exception.message(e))
    end

    IO.inspect(OptionParser.split("a\tb  c"))
    IO.inspect(OptionParser.split("a \\\"b\\\" c"))
    IO.inspect(OptionParser.split("'a\\'b' c"))
    IO.inspect(OptionParser.split("\"a\\nb\""))
  end

  def main do
    part_1()
    part_2()
    part_3()
    part_4()
  end
end

Main.main()
