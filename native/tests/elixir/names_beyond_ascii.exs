# Names beyond ASCII, as Elixir's tokenizer reads them: variables,
# parameters, functions (with ? and !), module attributes, a map's and a
# struct's fields, keys, fn parameters, comprehension and case bindings,
# and a name written with the micro sign or not in normalization form C,
# which is the name Elixir reads it as.
defmodule Punto do
  defstruct [:año, mañana: 0]
end

defmodule Main do
  @tarifa_é 3
  @größe [1, 2]

  def café(x), do: x + 1
  def señal(año, ñ \\ 2), do: año * ñ
  def válido?(n), do: n > 0
  def doble!(n) when is_integer(n), do: n * 2
  defp privé(ü), do: ü - 1
  def sólo(n) when n > 0, do: n

  def main() do
    é = 1
    IO.puts(é)
    m = %{é: 5, b: "n"}
    IO.inspect(m.é)
    IO.inspect(m.b)
    IO.inspect(café(é))
    IO.inspect(señal(4))
    IO.inspect(señal(4, 3))
    IO.inspect(válido?(é))
    IO.inspect(doble!(21))
    IO.inspect(privé(10))
    IO.inspect(@tarifa_é)
    IO.inspect(@größe)
    größe = fn ü -> ü * 2 end
    IO.inspect(größe.(21))
    IO.inspect(Enum.map([1, 2], &café/1))
    for ö <- [1, 2], do: IO.inspect(ö)
    case {1, 2} do
      {π, _} -> IO.inspect(π)
    end
    p = %Punto{año: 2026}
    IO.inspect(p.año)
    IO.inspect(p.mañana)
    IO.inspect(%{p | mañana: 1}.mañana)
    kw = [día: 1, noche: 2]
    IO.inspect(kw[:día])
    IO.inspect(Keyword.get(kw, :noche))
    %{é: got} = m
    IO.inspect(got)
    naïve = "texto"
    IO.puts("#{naïve}!")
    IO.inspect(%{"é": 7, n: :x}.é)
    µ = 3
    IO.inspect(μ)
    ét = 4
    IO.inspect(ét)
    IO.inspect(:é == :é)
    try do
      sólo(-1)
    rescue
      e -> IO.puts(Exception.message(e))
    end
  end
end

Main.main()
