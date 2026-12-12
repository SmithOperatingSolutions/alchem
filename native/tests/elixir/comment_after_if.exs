defmodule CommentAfterIf do
  # A comment line after an if written on one line, with do: (and else:),
  # where another statement follows: the comment is no part of the if.
  def told(n) do
    if n > 0, do: IO.puts("positive")
    # the comment after the if
    IO.puts("told #{n}")
  end

  def trailing(n) do
    if n > 0, do: IO.puts("trailing positive") # a comment on the if's line
    IO.puts("trailing #{n}")
  end

  def otherwise(n) do
    if n > 0, do: IO.puts("yes"), else: IO.puts("no")
    # after an if with an else
    n
  end

  def bound(n) do
    x = if n > 0, do: :pos, else: :neg
    # after an if bound to a name
    x
  end

  def not_so(n) do
    unless n > 0, do: IO.puts("not positive")
    # after an unless
    n * 2
  end

  def several(n) do
    if n > 0, do: IO.puts("several")
    # one
    # two

    # three after a blank line
    n + 1
  end

  def ends_the_block(n) do
    if n > 0, do: IO.puts("ending")
    # the last line of the function
  end

  def in_fn(n) do
    f = fn x ->
      if x > 0, do: IO.puts("in fn #{x}")
      # within an fn's body
      x * 3
    end

    f.(n)
  end

  def hashed(n) do
    if n > 0, do: IO.puts("a # in a string")
    # then a comment
    n
  end

  def main() do
    told(1)
    told(0)
    trailing(2)
    IO.inspect(otherwise(1))
    IO.inspect(otherwise(-1))
    IO.inspect(bound(1))
    IO.inspect(bound(-1))
    IO.inspect(not_so(0))
    IO.inspect(several(4))
    IO.inspect(ends_the_block(1))
    IO.inspect(ends_the_block(0))
    IO.inspect(in_fn(2))
    IO.inspect(hashed(1))
  end
end

CommentAfterIf.main()
