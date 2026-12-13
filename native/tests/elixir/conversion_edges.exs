# What String.to_float takes as a float's text, and code points that are
# no character given to List.to_string and List.to_charlist.
defmodule Main do
  def main() do
    for s <- ["42", "42.0", "4.2e1", "42e1", "42.", ".5", "-1.5", "+1.5", "1.5e+3", "1.5E3", "1.5e", " 1.5", "1_000.0", "inf", "1.5x", "1.5e-07"] do
      r = try do inspect(String.to_float(s)) rescue e -> "raise " <> inspect(e.__struct__) <> " " <> Exception.message(e) end
      IO.puts(inspect(s) <> " " <> r)
    end
    for l <- [[-1, 0], [1114112], [55296], [97, 233]] do
      r = try do inspect(List.to_string(l)) rescue e -> "raise " <> inspect(e.__struct__) <> " " <> Exception.message(e) end
      IO.puts(r)
    end
    for l <- [[-7, 0], [1114112], [97]] do
      r = try do inspect(List.to_charlist(l)) rescue e -> "raise " <> inspect(e.__struct__) <> " " <> Exception.message(e) end
      IO.puts(r)
    end
  end
end

Main.main()
