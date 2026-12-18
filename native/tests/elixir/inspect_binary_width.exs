defmodule Main do
  def main() do
    IO.inspect(<<255, 1, 2, 3>>, width: 10)
    IO.inspect(<<255, 1>>, width: 9)
    IO.inspect({:ok, <<255, 1, 2, 3>>}, width: 14)
    IO.inspect([<<255, 1, 2>>, <<254, 3, 4>>], width: 12)
    IO.inspect(["<<a,b>>", "<<x>>"], width: 10)
  end
end

Main.main()
