defmodule Taken do
  # Values of any type matched where the caller's types are not known.
  def second(xs) do
    [_, b | _] = xs
    b
  end

  def tail(x) do
    [_ | rest] = x
    rest
  end
end

defmodule FailedMatches do
  # What a match that fails says: the value, as Elixir's message has it.
  def f(n), do: if(n > 0, do: {:ok, n}, else: {:error, "no user #{n}"})
  def one([]), do: "none"
  def one([_ | rest]) when rest == [], do: "one"
  def two(%{a: 1}, b) when b > 0, do: b
  def led(<<"x", rest::binary>>), do: rest
  def led(<<"y", rest::binary>>), do: rest
  def cut(<<"x", rest::binary>>, n), do: {rest, n}

  def bindings() do
    said(fn -> {:ok, v} = f(0); v end)
    said(fn -> {:ok, {a, 1}} = {:ok, {5, String.length("ab")}}; a end)
    said(fn -> [h | _] = Enum.filter([1], fn x -> x > 3 end); h end)
    said(fn -> [a, _] = String.split("a b c"); byte_size(a) end)
    said(fn -> 1 = String.length("ab") end)
    said(fn -> "a" = String.upcase("a"); 0 end)
    said(fn -> :ok = String.to_atom("not ok"); 0 end)
    said(fn -> x = 1; ^x = String.length("ab") end)
    said(fn -> %{a: 1} = %{a: String.length("ab")}; 0 end)
    said(fn -> "ab" <> rest = String.duplicate("x", 3); byte_size(rest) end)
    said(fn -> <<a, _, _>> = String.duplicate("x", 2); a end)
    said(fn -> {:ok, v} = Map.fetch(%{a: 1}, String.to_atom("b")); v end)
    said(fn -> 1 = Map.get(%{a: 1}, String.to_atom("b")); 0 end)
    said(fn -> {n, ""} = Integer.parse("x"); n end)
    said(fn -> 1.5 = 1.0 * String.length("ab"); 0 end)
    said(fn -> ~D[2024-01-01] = Date.new!(2024, 1, String.length("ab")); 0 end)
    said(fn -> [:é, _] = Enum.drop([:ü, :é], 1); 0 end)
    said(fn -> [] = Enum.map(1..4, fn i -> {:some_long_key_name, i * 100_000_000} end); 0 end)
    said(fn -> [] = Enum.to_list(1..250); 0 end)
    said(fn -> hd(Enum.map([0], fn n -> {:ok, v} = f(n); v end)) end)
    said(fn -> hd(for n <- [0] do {:ok, v} = f(n); v end) end)
    said(fn -> Taken.second([1]) end)
    said(fn -> byte_size(Taken.second(["a"])) end)
    said(fn -> length(Taken.tail(Enum.drop([1], 1))) end)
    said(fn -> length(Taken.tail(Enum.drop([a: 1.5], 1))) end)
  end

  def arms() do
    said(fn -> case f(0) do {:ok, v} -> v end end)
    said(fn -> case Map.fetch(%{a: 1}, String.to_atom("b")) do {:ok, v} -> v end end)
    said(fn -> case Enum.map(1..4, fn i -> {:some_long_key_name, i * 100_000_000} end) do [] -> 0 end end)
    said(fn -> with {:ok, v} <- f(0) do v else {:error, "x"} -> 1 end end)
    said(fn -> with {:ok, a} <- f(1), {:ok, b} <- f(a - 1) do a + b else {:error, "x"} -> 1 end end)
    said(fn -> with {:ok, v} when v > 5 <- f(2) do v else {:error, "x"} -> 1 end end)
    said(fn -> try do f(0) rescue _ -> 1 else {:ok, v} -> v end end)
    said(fn -> k = fn {:ok, v} -> v end; k.(f(0)) end)
    said(fn -> k = fn {:ok, v}, 1 -> v; {:error, _}, 2 -> 0 end; k.(f(0), 3) end)
    said(fn -> k = fn <<"x", r::binary>> -> byte_size(r) end; k.(String.duplicate("z", 2)) end)
    said(fn -> byte_size(one([1, 2])) end)
    said(fn -> two(%{a: String.length("ab")}, 3) end)
    said(fn -> byte_size(led(String.duplicate("z", 2))) end)
    said(fn -> elem(cut(String.duplicate("z", 2), 3), 1) end)
    m = %{:a => 1, "b" => String.length("ab")}
    said(fn -> case m do %{"b" => 5} -> 0 end end)
  end

  # A with's clause that is a fetch, or may be nil: {:ok, value}, :error,
  # the value or nil, and which of them where two clauses are of one type.
  def fetches(m, k) do
    said(fn -> with {:ok, 5} <- Map.fetch(m, k) do 1 else {:ok, 3} -> 0 end end)
    said(fn -> with {:ok, 1} <- Map.fetch(m, :a), {:ok, 5} <- Map.fetch(m, k) do 1 else {:ok, 3} -> 0 end end)
    said(fn -> with {:ok, [9]} <- Map.fetch(%{a: [97, 7]}, k) do 1 else {:ok, []} -> 0 end end)
    said(fn -> with x when x == 5 <- Map.get(m, k) do 5 else nil -> 0 end end)
  end

  # The exception itself.
  def of_match() do
    try do
      {:ok, v} = f(0)
      IO.inspect(v)
    rescue
      e in MatchError -> IO.inspect(e)
    end
  end

  def of_else() do
    try do
      IO.inspect(try do f(0) rescue _ -> 1 else {:ok, v} -> v end)
    rescue
      e in TryClauseError -> IO.inspect(e)
    end
  end

  def long_term() do
    try do
      [] = Enum.to_list(1..40)
      IO.puts("empty")
    rescue
      e -> IO.inspect(e)
    end
  end

  def of_fn() do
    try do
      k = fn {:ok, v} -> v end
      IO.inspect(k.(f(0)))
    rescue
      e -> IO.inspect(e)
    end
  end

  def said(f), do: IO.puts(try do Integer.to_string(f.()) rescue e -> Exception.message(e) end)

  def main() do
    bindings()
    arms()
    fetches(%{a: 1}, :a)
    fetches(%{a: 1}, String.to_atom("b"))
    of_match()
    of_else()
    long_term()
    of_fn()
  end
end

FailedMatches.main()
