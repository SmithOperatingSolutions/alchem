# How Elixir nests each expression of a file, a line each, as JSON: an
# operator and its operands. For harness/check_format.py.
defmodule OperatorTrees do
  def tree({{:., _, [_, name]}, _, []}), do: Atom.to_string(name)
  def tree({:@, _, [{name, _, _}]}), do: Atom.to_string(name)
  def tree({:__block__, _, [inside]}), do: tree(inside)
  def tree({name, _, args}) when is_atom(args) or args == [], do: Atom.to_string(name)
  def tree({op, _, args}), do: [Atom.to_string(op) | Enum.map(args, &tree/1)]
end

System.argv()
|> hd()
|> File.read!()
|> String.split("\n")
|> Enum.each(fn line ->
  line
  |> Code.string_to_quoted!(emit_warnings: false)
  |> OperatorTrees.tree()
  |> JSON.encode!()
  |> IO.puts()
end)
