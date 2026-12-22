defmodule RawColons do
  @moduledoc "Texts that hold what would be an atom or a key as code: #608."

  @doc ~S"""
  Before anything else: a:\"b\" and :/ and "{\"type\":\"render\"}".
  """
  def pair?(text) do
    Regex.match?(~r/:/, text)
  end

  @doc ~S"""
  Twice the number, \#{not_read} :+ or :do.
  """
  def twice(n) do
    n * 2
  end

  @doc ~s"""
  A key such as a@b: or +: and :|| too.
  """
  def bars?(text), do: Regex.match?(~r|:|, text) or String.contains?(text, ":/")

  def shown(text), do: IO.inspect(text)

  def main() do
    IO.inspect({pair?("a:b"), twice(2), bars?("x:/y"), bars?("xy")})

    shown(~S"""
    a:\"b\"
    """)

    shown(~s"""
    a:\"b\" :+ x
    """)

    shown("""
    a:\"b\" :+ x: y
    """)

    raw = ~S"""
    :/ x: 1
      :do z, a@b: 2
    é: :é \#{x}
    """

    shown(raw)
    IO.inspect(%{raw => 1, "k" => 2} |> map_size())
    IO.inspect(l: ~S(:/ a: 1), k: ~s(:+ b), m: ~S[a:/], n: ~s|x :- y: z|)
    IO.inspect([{~S(:>= 1), :>=}, {~S"+: 3", :+}, {~s'q: :do', :do}])
    IO.inspect(~~~: 1, +: 2, a@b: 3, é: 4)
    IO.inspect(~w(:/ a: :do))
    IO.inspect(~c"a:/ b: c")
    IO.inspect(~C(:+ d: e))

    IO.inspect(~c"""
    :do f: g
    """)

    IO.inspect(Regex.run(~r{:(/+)}, "a://b"))
    :ok
  end
end

RawColons.main()
