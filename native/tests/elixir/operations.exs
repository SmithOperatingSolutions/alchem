defmodule Operations do
  defp check(true), do: :ok
  defp check(false), do: raise("assertion failed")

  def double(n), do: n * 2
  def positive(n), do: n > 0
  def step(n, acc), do: acc * 10 + n
  def text(n), do: if(n > 0, do: "yes", else: "no")
  def explode(n), do: div(n, 0)

  def visit(n) do
    IO.puts("visit")
    n
  end

  def note(label, n) do
    IO.puts(label)
    n
  end

  def key(label) do
    IO.puts(label)
    "same"
  end

  def guard(n) do
    IO.puts("guard")
    n > 0
  end

  def apply_to(f, n), do: f.(n)
  def pipeline(xs, f), do: Enum.map(xs, f)
  def collect(n, acc), do: acc ++ [n]
  def make_record(n), do: %{"n" => n}
  def choose(), do: &double/1

  def main() do
    base = [1, 2]
    xs = [0 | base] |> Enum.concat([3])
    check(xs == [0, 1, 2, 3] and base == [1, 2])
    [_ | tail] = base
    check(Enum.concat(tail, [3]) == [2, 3] and base == [1, 2])
    check([1 | []] == [1])
    ys = xs |> Enum.map(&double/1) |> Enum.filter(&positive/1)
    check(ys == [2, 4, 6])
    check(Enum.reduce([1, 2, 3], 0, &step/2) == 123)
    empty = []
    check(Enum.map(empty, &explode/1) == [])
    check(Enum.map([], &explode/1) == [])
    check(Enum.reduce([1, 2], [], &collect/2) == [1, 2])
    records = Enum.map([1, 2], &make_record/1)
    check(Enum.at(records, 1)["n"] == 2)
    check(records == [%{"n" => 1}, %{"n" => 2}])
    picked = choose()
    check(picked.(4) == 8)
    functions = %{"double" => &double/1}
    %{"double" => captured} = functions
    check(captured.(5) == 10)
    check(Enum.filter(empty, &positive/1) == [])
    check(Enum.reduce(empty, 7, &step/2) == 7)
    check(Enum.concat(empty, empty) == [])
    check(Enum.map([-1, 1], &text/1) == ["no", "yes"])
    callback = &double/1
    check(callback.(3) == 6 and apply_to(callback, 4) == 8)
    check(pipeline([1, 2], callback) == [2, 4])
    check(Enum.map([1, 2], &visit/1) == [1, 2])
    data = %{"count" => 3, "zero" => 0}
    changed = data |> Map.put("count", 4) |> Map.put("extra", 9)
    check(data["count"] == 3 and changed["count"] == 4)
    check(map_size(data) == 2 and map_size(changed) == 3)
    check(Map.has_key?(data, "zero") and not Map.has_key?(data, "absent"))
    check(Map.get(data, "absent", 7) == 7)
    check(Map.get(data, "count", note("default-eager", 9)) == 3)
    check(data == %{"zero" => 0, "count" => 3})
    none = %{}
    check(none == %{} and %{} == none)
    check(Map.put(none, "a", 1) == %{"a" => 1} and map_size(none) == 0)
    nested = %{"xs" => []}
    check(nested["xs"] == [])
    check(Map.put(nested, "xs", [1, 2])["xs"] == [1, 2])
    check(nested == %{"xs" => []})
    bools = %{true => "yes", false => "no"}
    check(bools[true] == "yes")
    ints = %{1 => true, 2 => false}
    check(ints[1])
    ordered = %{key("key-one") => note("value-one", 1), key("key-two") => note("value-two", 2)}
    check(map_size(ordered) == 1 and ordered["same"] == 2)
    %{"count" => count} = changed
    check(count == 4)

    case changed do
      %{"absent" => _} -> check(false)
      %{"count" => n} when n < 0 -> check(false)
      %{"count" => n} -> if guard(n), do: check(n == 4), else: check(false)
    end

    case [1, 2] do
      [h | _t] when h < 0 -> check(false)
      [h | t] when length(t) == 1 -> check(h == 1)
      _ -> check(false)
    end

    case -1 do
      n when n > 0 -> check(false)
      n when n < 0 -> check(n == -1)
      _ -> check(false)
    end

    case nested do
      %{"xs" => [_h | _t]} -> check(false)
      %{"xs" => []} -> check(true)
      %{} -> check(false)
    end

    IO.puts("operations ready")
  end
end

Operations.main()
