defmodule BareTemplates do
  # A call written without brackets whose first argument is a string that
  # interpolates, as scripts write IO.puts.
  def shown(n) do
    String.upcase "n#{n}"
  end

  def failing(n) do
    try do
      raise "bad #{n}"
    rescue
      e in RuntimeError -> e.message
    end
  end

  def main do
    n = 2
    IO.puts "n is #{n}"
    IO.puts "#{n + 1} follows"
    IO.inspect "next #{n + 1}"
    IO.puts shown(n)
    IO.puts "#{n}" <> "!"
    IO.write "a#{n}\n"
    IO.puts failing(n)
    IO.puts String.duplicate "#{n}-", 2
  end
end

BareTemplates.main()
