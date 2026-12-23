# A value passed through many functions none of whose types is written, each
# called with what the one before gives: what each gives is learned where it
# is called, to the end of the chain in one walk.
defmodule Report do
  def run(text) do
    text
    |> lines()
    |> trimmed()
    |> nonempty()
    |> fields()
    |> named()
    |> priced()
    |> totals()
    |> grouped()
    |> summed()
    |> sorted()
    |> top()
    |> labelled()
    |> padded()
    |> joined()
    |> framed()
    |> sized()
    |> checked()
    |> opened()
    |> split()
    |> lengths()
    |> halves()
    |> total()
    |> rounded()
    |> kind()
    |> said()
    |> repeated()
    |> counted()
    |> kept()
    |> found()
    |> shown()
    |> String.upcase()
  end

  def lines(t), do: String.split(t, "\n")
  def trimmed(ls), do: Enum.map(ls, &String.trim/1)
  def nonempty(ls), do: Enum.reject(ls, &(&1 == ""))
  def fields(ls), do: Enum.map(ls, &String.split(&1, ","))

  def named(rows) do
    Enum.map(rows, fn [n, q, p] ->
      %{name: n, qty: String.to_integer(q), price: String.to_float(p)}
    end)
  end

  def priced(rows), do: Enum.filter(rows, fn r -> r.price > 0.5 end)
  def totals(rows), do: Enum.map(rows, fn r -> {r.name, r.qty * r.price} end)
  def grouped(pairs), do: Enum.group_by(pairs, &elem(&1, 0), &elem(&1, 1))
  def summed(groups), do: Enum.map(groups, fn {k, v} -> {k, Enum.sum(v)} end)
  def sorted(pairs), do: Enum.sort_by(pairs, &elem(&1, 1), :desc)
  def top(pairs), do: Enum.take(pairs, 2)
  def labelled(pairs), do: Enum.map(pairs, fn {k, v} -> "#{k}: #{v}" end)
  def padded(ls), do: Enum.map(ls, &String.pad_trailing(&1, 12))
  def joined(ls), do: Enum.join(ls, "|")
  def framed(s), do: "[" <> s <> "]"
  def sized(s), do: {String.length(s), s}
  def checked({n, s}), do: if(n > 3, do: {:ok, s}, else: {:error, "short"})
  def opened({:ok, s}), do: s
  def opened({:error, why}), do: why
  def split(s), do: String.split(s, "|")
  def lengths(ls), do: Enum.map(ls, &String.length/1)
  def halves(ns), do: Enum.map(ns, fn n -> n / 2 end)
  def total(fs), do: Enum.sum(fs)
  def rounded(f), do: round(f)
  def kind(n) when n > 10, do: {:big, n}
  def kind(n), do: {:small, n}
  def said({:big, n}), do: "big #{n}"
  def said({:small, n}), do: "small #{n}"
  def repeated(s), do: List.duplicate(s, 3)
  def counted(ls), do: Enum.frequencies(ls)
  def kept(m), do: Map.put(m, "other", 1)
  def found(m), do: Enum.find(m, {"none", 0}, fn {_, n} -> n == 3 end)
  def shown({k, n}), do: "#{k} x #{n}"
end

defmodule Main do
  def main() do
    IO.puts(Report.run("a,1,2.5\n b,2,1.5\n\na,3,1.0\nc,1,0.25"))
    summed()
    bound()
    IO.inspect(doubling(1))
    IO.inspect({ends(1), ends(12)})
  end

  # Each function of a sum, and each bound name, is one more link.
  def summed() do
    IO.inspect(
      s1(1) + s2(2) + s3(3) + s4(4) + s5(5) + s6(6) + s7(7) + s8(8) + s9(9) + s10(10) + s11(11) +
        s12(12) + s13(13) + s14(14) + s15(15) + s16(16)
    )
  end

  def bound() do
    a = s2(1)
    b = s3(a)
    c = s4(b)
    d = "#{s5(c)}"
    e = t1(d)
    f = t2(e)
    g = t3(f)
    h = t4(g)
    i = t5(h)
    j = t6(i)
    k = t7(j)
    l = t8(k)
    m = t9(l)
    n = t10(m)
    IO.inspect(n)
  end

  def s1(x), do: x + 1
  def s2(x), do: x + 2
  def s3(x), do: x + 3
  def s4(x), do: x + 4
  def s5(x), do: x + 5
  def s6(x), do: x + 6
  def s7(x), do: x + 7
  def s8(x), do: x + 8
  def s9(x), do: x + 9
  def s10(x), do: x + 10
  def s11(x), do: x + 11
  def s12(x), do: x + 12
  def s13(x), do: x + 13
  def s14(x), do: x + 14
  def s15(x), do: x + 15
  def s16(x), do: x + 16

  def t1(s), do: {s, String.length(s)}
  def t2({s, n}), do: [s | List.duplicate("-", n)]
  def t3(l), do: Enum.with_index(l)
  def t4(l), do: Map.new(l)
  def t5(m), do: Map.values(m)
  def t6(l), do: Enum.max(l)
  def t7(n), do: n * 1.5
  def t8(f), do: %{value: f, odd: true}
  def t9(m), do: if(m.odd, do: m.value, else: 0.0)
  def t10(f), do: {:done, f}

  # Two calls a level: each level is walked once, not twice for each.
  def doubling(x), do: d1(x) + d1(x + 1)
  def d1(x), do: d2(x) + d2(x + 1)
  def d2(x), do: d3(x) + d3(x + 1)
  def d3(x), do: d4(x) + d4(x + 1)
  def d4(x), do: d5(x) + d5(x + 1)
  def d5(x), do: d6(x) + d6(x + 1)
  def d6(x), do: d7(x) + d7(x + 1)
  def d7(x), do: d8(x) + d8(x + 1)
  def d8(x), do: d9(x) + d9(x + 1)
  def d9(x), do: d10(x) + d10(x + 1)
  def d10(x), do: d11(x) + d11(x + 1)
  def d11(x), do: x * 2

  # Functions that call each other, at the end of a chain.
  def ends(n),
    do:
      n
      |> s1()
      |> s2()
      |> s3()
      |> s4()
      |> s5()
      |> s6()
      |> s7()
      |> s8()
      |> s9()
      |> s10()
      |> s11()
      |> s12()
      |> s13()
      |> even?()

  def even?(0), do: true
  def even?(n), do: odd?(n - 1)
  def odd?(0), do: false
  def odd?(n), do: even?(n - 1)
end

Main.main()
