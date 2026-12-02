words = ["nil", "true", "false", "foo?", "foo!", "foo?x", "+", "++", "..", "...", "::", "//", "\\\\", "Elixir", "Elixir.Foo.bar", "Elixir.Foo.Bar", "Elixir.foo", "Foo", "Foo.Bar", "foo.bar", "a b", "a\"b", "é", "a@b", "@", "_", "_x", "1a", "", "&", "%", "%{}", "{}", "<<>>", "[]", "|>", "^", "->", "=>", "|", "=", "!", "not", "and", "when", "in", "<-", "\\", "~>>", "<~>", "Abc?", "aB_c9", "ü", "Ünï"]

Enum.each(words, fn w ->
  a = String.to_atom(w)
  IO.puts(inspect(a) <> "   " <> inspect([{a, 1}]) <> "   " <> inspect(%{a => 1}))
end)

IO.inspect([{:a, 1}, {String.to_atom("Elixir.Foo"), 2}])
IO.inspect([{String.to_atom("a b"), 1}, {:a, 2}])
IO.inspect(%{:a => [b: :nil]})
IO.inspect({:true, [x: :false]})
IO.inspect(%{String.to_atom("Elixir.Foo") => 1})
IO.inspect(%{"x" => 1})
IO.puts(Atom.to_string(String.to_atom("Elixir.Foo")))
IO.inspect([:"hello world", :"Elixir.Counter", :"a\"b", :"ok"])
IO.inspect({:"ok" == :ok, String.to_atom("a b") == :"a b"})
case String.to_atom("Elixir.Counter") do
  :"Elixir.Counter" -> IO.puts("a module's atom")
  _ -> IO.puts("another atom")
end
