defmodule DocForms do
  @moduledoc ~s"""
  Module text.
  """

  @doc ~s"""
  Lower \"quoted\" and tab\there.
  """
  def a, do: 1

  @doc ~S"""
  Raw plain text.
  """
  def b, do: 1

  @doc ~S"One line, raw \d."
  def c, do: 1

  @doc ~s(One line, parens "q".)
  def d, do: 1

  @doc "Plain \"q\" line."
  def e, do: 1

  @doc """
  Plain with \"q\" and tab\there.
  """
  def f, do: 1

  @doc ~S"""
  Raw \#{x} and \d.
  """
  def g, do: 1

  def main() do
    IO.inspect({a(), b(), c(), d(), e(), f(), g()})
  end
end

DocForms.main()
