defmodule FormatCheck do
  def tree(path) do
    File.read!(path)
    |> Code.string_to_quoted!(file: path, emit_warnings: false)
    |> Macro.postwalk(fn
      # Parentheses around not or ! can leave a one-expression block.
      # Keep the operator and its argument, ignoring only that wrapper.
      {:__block__, _, [{op, _, [_]} = inner]} when op in [:not, :!] -> inner
      {op, meta, args} when is_list(meta) -> {op, [], args}
      node -> node
    end)
  end
end

[original, formatted] = System.argv()
different = for path <- Path.wildcard(Path.join(original, "*.exs")),
                FormatCheck.tree(path) !== FormatCheck.tree(Path.join(formatted, Path.basename(path))),
                do: Path.basename(path)
if different != [], do: raise("formatting changed Elixir syntax trees in #{inspect(different, limit: :infinity)}")
