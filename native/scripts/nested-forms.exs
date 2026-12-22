# elixir nested-forms.exs ORIGINAL FORMATTED: a line for each file of the
# second, its name and what Elixir reads in it beside the first's: "same", the same
# syntax tree; "mix", that and the text mix format writes; "apart", another
# tree; "refused", no program. What mix format changes itself (not (a in b),
# a body in brackets) is the same.
defmodule NestedForms do
  def tree(text) do
    case Code.string_to_quoted(text, emit_warnings: false) do
      {:ok, quoted} ->
        {:ok,
         Macro.postwalk(quoted, fn
           {:__block__, _, [only]} -> only
           {op, meta, args} when is_list(meta) -> {op, [], args}
           node -> node
         end)}

      {:error, _} ->
        :refused
    end
  end

  def compare(path, original) do
    text = File.read!(Path.join(original, Path.basename(path)))
    made = File.read!(path)

    case tree(made) do
      :refused ->
        "refused"

      read ->
        mix = IO.iodata_to_binary([Code.format_string!(text), "\n"])

        cond do
          made == mix -> "mix"
          read in [tree(text), tree(mix)] -> "same"
          true -> "apart"
        end
    end
  end
end

[original, formatted] = System.argv()

Path.wildcard(Path.join(formatted, "*.exs"))
|> Task.async_stream(&{Path.basename(&1, ".exs"), NestedForms.compare(&1, original)}, timeout: 60_000)
|> Enum.each(fn {:ok, {name, said}} -> IO.puts("#{name} #{said}") end)
