defmodule Tree do
  defstruct value: nil, left: nil, right: nil
  @type t :: %__MODULE__{value: integer, left: t | nil, right: Tree.t() | nil}
end
defmodule User do
  defstruct name: "", nick: nil
  @type t :: %__MODULE__{name: String.t(), nick: nil | String.t()}
end

defmodule NilFields do
  def main do
    t = %Tree{value: 5, left: %Tree{value: 3}}
    IO.inspect(t.left.value)
    IO.inspect(t)
    IO.inspect(t.right)
    u = %User{name: "a"}
    IO.inspect(u)
    v = %User{u | nick: "n"}
    IO.puts("hi #{v.nick}")
    m = %{name: "ann", age: 3}
    IO.inspect(m[:zz] || "d")
    IO.inspect(m[:name] || "d")
    IO.inspect(m[:age] || 0)
    IO.inspect(nil || 5)
    x = "a"
    IO.puts(x || "b")
    IO.inspect(String.length(m[:name] || "") + 1)
    IO.inspect(Map.get(%{"a" => 1}, "b") || 9)
  end
end

NilFields.main()
