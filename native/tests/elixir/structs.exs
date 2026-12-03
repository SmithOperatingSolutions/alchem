defmodule User do
  defstruct name: "", age: 0, admin: false, tags: []

  @type t :: %__MODULE__{name: String.t(), age: integer, admin: boolean, tags: list(String.t())}

  def new(name), do: %__MODULE__{name: name}

  def birthday(user), do: %User{user | age: user.age + 1}

  def describe(%User{name: name, admin: true}), do: name <> " (admin)"
  def describe(%User{name: name}), do: name
end

defmodule Point do
  defstruct [:x, :y]
end

defmodule NotFound do
  defexception message: "not found", id: 0
end

defmodule Structs do
  def find(id) do
    if id > 10, do: raise(NotFound, message: "no item #{id}", id: id), else: "item #{id}"
  end

  def main do
    u = User.new("ann")
    IO.inspect(u)
    older = User.birthday(u)
    IO.puts older.age
    IO.puts User.describe(%User{u | admin: true})
    IO.puts User.describe(older)
    p = %Point{x: 1, y: 2}
    IO.inspect(p)
    %Point{x: x} = p
    IO.puts x
    IO.inspect(%{p | y: 5})
    IO.puts find(3)
    try do
      find(12)
    rescue
      e in NotFound -> IO.puts("#{e.message} (#{e.id})")
    end
    try do
      raise NotFound
    rescue
      e in NotFound -> IO.puts(e.message)
    end
  end
end

Structs.main()
