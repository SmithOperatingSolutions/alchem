# A power of floats is the C library's pow, as Elixir's :math.pow is, to the
# last bit: Float.pow, ** and :math.pow give one float. :math.sqrt is the
# square root rounded once, which the power of 0.5 is not always.
defmodule Main do
  def show(x, y) do
    IO.puts(inspect(x) <> " ** " <> inspect(y) <> " = " <> inspect(Float.pow(x, y)) <> " " <> inspect(x ** y) <> " " <> inspect(:math.pow(x, y)))
  end

  def main() do
    pairs = [
      {1.3436424411240122, 6.9486747387446535}, {3.939097394207747e57, -3.0566503706315116},
      {2.0229983301971335e-41, 1.0686305165918482}, {1.391665733536887, -514.0727669940289},
      {5.09013319834187e-309, 0.8867301525019559}, {0.6533407371650723, 200.0},
      {-55.28595762929651, -16.0}, {1.000000000220468, 2973813180.218462},
      {663.7581410861759, -7.47811771213341e-7}, {569.9993338763802, 3.0},
      {0.9999999999992405, 19670867878507.945}, {1.523185987002052, 627.906303048143},
      {1.0000000000000007, 4.890586063101366e16}, {0.8070691503676264, -0.5},
      {-2.0, 3.0}, {-0.0, 3.0}, {0.0, 0.0}, {10.0, -320.0}, {2.0, -1075.0}, {5.0e-324, 0.5}
    ]
    Enum.each(pairs, fn {x, y} -> show(x, y) end)
    Enum.each([1.1538166326838923e-238, 2.071095612679545e-22, 1.2050754756893555e246, 1.0e-310, -0.0], fn x ->
      IO.puts("sqrt " <> inspect(x) <> " = " <> inspect(:math.sqrt(x)) <> ", to the power 0.5 " <> inspect(:math.pow(x, 0.5)))
    end)
    Enum.each([{1.0e300, 2.0}, {-2.0, 0.5}, {0.0, -1.0}], fn {x, y} ->
      try do
        IO.puts(inspect(:math.pow(x, y)))
      rescue
        e -> IO.puts(inspect(x) <> " ** " <> inspect(y) <> ": " <> inspect(e.__struct__) <> " " <> Exception.message(e))
      end
    end)
  end
end

Main.main()
