defprotocol Describable do
  def describe(value)
end
defimpl Describable, for: Integer do
  def describe(n), do: "integer #{n}"
end
defimpl Describable, for: BitString do
  def describe(s), do: "string #{s}"
end
defimpl Describable, for: List do
  def describe(l), do: "list of #{length(l)}"
end

defmodule SweepProtocol do
  def main do
    IO.puts(Describable.describe(42))
    IO.puts(Describable.describe("hi"))
    IO.puts(Describable.describe([1, 2]))
  end
end

SweepProtocol.main()
