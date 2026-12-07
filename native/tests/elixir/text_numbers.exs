defmodule TextNumbers do
  def check(true), do: :ok
  def check(false), do: raise("assertion failed")

  def area(radius) do
    ((3.5 * radius) * radius)
  end

  def classify(value) do
    case value do
      0.0 ->
        "zero"
      v when (v < 0.0) ->
        "negative"
      _ ->
        "positive"
    end
  end

  def greet(name, count) do
    "hello #{name}, you have #{(count + 1)} items (#{(count > 0)})"
  end

  def main() do
    check(((1.5 + 2.25) == 3.75))
    check(((((10.0 / 4.0) == 2.5) and ((2.0 * -1.5) == -3.0)) and ((5.0 - 0.5) == 4.5)))
    check((((1.5 < 2.0) and (2.0 >= 2.0)) and (1.0 != 1.5)))
    check((area(2.0) == 14.0))
    check((((classify(0.0) == "zero") and (classify(-2.5) == "negative")) and (classify(1000.0) == "positive")))
    check((Float.pow(16.0, 0.5) == 4.0))
    check(((trunc(3.99) == 3) and (trunc(-3.99) == -3)))
    check((((round(2.5) == 3) and (round(-2.5) == -3)) and (round(2.4) == 2)))
    check(((Float.floor(2.7) == 2.0) and (Float.ceil(2.1) == 3.0)))
    check((((Float.to_string(1.0) == "1.0") and (Float.to_string(0.1) == "0.1")) and (Float.to_string(-12.5) == "-12.5")))
    check(((Float.to_string(1.0e21) == "1.0e21") and (Float.to_string(1.5e-7) == "1.5e-7")))
    check((Enum.sort([2.5, 1.5]) == [1.5, 2.5]))
    check((Integer.to_string(-42) == "-42"))
    check((("al" <> "chem") == "alchem"))
    check((("a" < "b") and ("abc" >= "abc")))
    check((greet("Ada", 2) == "hello Ada, you have 3 items (true)"))
    check(("#{1.5}|#{"nested #{"deep"}"}|\#{literal}" == "1.5|nested deep|\#{literal}"))
    check((String.length("héllo") == 5))
    check(((String.upcase("abc") == "ABC") and (String.downcase("ABC") == "abc")))
    check(((String.trim("  x  ") == "x") and (String.reverse("héllo") == "olléh")))
    check(((String.contains?("alchem", "che") and String.starts_with?("alchem", "al")) and String.ends_with?("alchem", "em")))
    check((String.split("a,b,,c", ",") == ["a", "b", "", "c"]))
    check((Enum.join(["a", "b"], "-") == "a-b"))
    check((String.replace("a.b.c", ".", "/") == "a/b/c"))
    check((((String.slice("héllo", 1, 3) == "éll") and (String.slice("abc", 2, 10) == "c")) and (String.slice("abc", 5, 1) == "")))
    words = (((("the quick brown fox" |> String.split(" ")) |> Enum.map(&String.reverse/1)) |> Enum.map(&String.reverse/1)) |> Enum.map(fn word ->
      String.upcase(word)
    end))
    check((words == ["THE", "QUICK", "BROWN", "FOX"]))
    IO.puts("text #{Enum.join(words, " ")} #{Float.to_string(area(1.0))}")
  end
end

TextNumbers.main()
