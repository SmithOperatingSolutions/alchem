defmodule Point do
  defstruct x: 0, y: 0
end

defmodule CoreLibrary do
  require Integer

  def check(true), do: :ok
  def check(false), do: raise("assertion failed")

  def main() do
    check((((((abs(-5) == 5) and (abs(2.5) == 2.5)) and (abs(-2.5) == 2.5)) and (min(3, 7) == 3)) and (max("a", "b") == "b")))
    check(((((((div(7, 2) == 3) and (rem(-7, 2) == -1)) and (round(2.5) == 3)) and (trunc(-2.9) == -2)) and (ceil(2.1) == 3)) and (floor(-2.1) == -3)))
    check((((((hd([1, 2, 3]) == 1) and (tl([1, 2, 3]) == [2, 3])) and (to_string(42) == "42")) and (to_string(1.5) == "1.5")) and (to_string(true) == "true")))
    check((((then(5, &((&1 * 2))) == 10) and (tap(5, &((&1 * 2))) == 5)) and (Function.identity("x") == "x")))
    check(((map_size(%{"a" => 1}) == 1) and (byte_size("héllo") == 6)))
    check((((List.first([1, 2]) == 1) and (List.last([1, 2]) == 2)) and (List.first([9], 0) == 9)))
    empty = []
    check(((((List.first(empty) == nil) and (List.last(empty, 7) == 7)) and (List.first!([4]) == 4)) and (List.last!([4, 5]) == 5)))
    check(((List.flatten([[1], [2, 3]]) == [1, 2, 3]) and (List.foldl([1, 2, 3], "", fn n, acc ->
      (acc <> to_string(n))
    end) == "123")))
    check((List.foldr([1, 2, 3], "", fn n, acc ->
      (acc <> to_string(n))
    end) == "321"))
    check((((List.delete([1, 2, 1], 1) == [2, 1]) and (List.delete_at([1, 2, 3], -1) == [1, 2])) and (List.delete_at([1], 5) == [1])))
    check((((List.duplicate("a", 3) == ["a", "a", "a"]) and (List.insert_at([1, 2], 1, 9) == [1, 9, 2])) and (List.insert_at([1, 2], -1, 9) == [1, 2, 9])))
    check(((List.replace_at([1, 2, 3], 1, 0) == [1, 0, 3]) and (List.update_at([1, 2, 3], -1, &((&1 * 10))) == [1, 2, 30])))
    check(((List.pop_at([1, 2, 3], 1) == {2, [1, 3]}) and (List.pop_at([1], 4) == {nil, [1]})))
    check(((List.starts_with?([1, 2, 3], [1, 2]) and List.ends_with?([1, 2, 3], [2, 3])) and (not List.starts_with?([1], [1, 2]))))
    scores = %{"ada" => 3, "bo" => 7}
    check((((Map.get(scores, "ada") == 3) and (Map.get(scores, "cy") == nil)) and (Map.get(scores, "cy", 0) == 0)))
    check((((Map.fetch(scores, "bo") == {:ok, 7}) and (Map.fetch!(scores, "bo") == 7)) and Map.has_key?(scores, "ada")))
    check(((Map.get_lazy(scores, "cy", fn ->
      99
    end) == 99) and (Map.put(scores, "cy", 1) == %{"ada" => 3, "bo" => 7, "cy" => 1})))
    check(((Map.put_new(scores, "ada", 100) == scores) and (Map.put_new_lazy(scores, "dee", fn ->
      4
    end) == Map.put(scores, "dee", 4))))
    check(((Map.drop(scores, ["ada", "zz"]) == %{"bo" => 7}) and (Map.take(scores, ["ada", "zz"]) == %{"ada" => 3})))
    check(((Map.new([{"a", 1}, {"b", 2}]) == %{"a" => 1, "b" => 2}) and (Map.new([1, 2], fn n ->
      {n, (n * n)}
    end) == %{1 => 1, 2 => 4})))
    check(((Map.from_keys(["x", "y"], 0) == %{"x" => 0, "y" => 0}) and (Map.to_list(scores) == [{"ada", 3}, {"bo", 7}])))
    check(((Map.filter(scores, fn {_, score} ->
      (score > 5)
    end) == %{"bo" => 7}) and (Map.reject(scores, fn {_, score} ->
      (score > 5)
    end) == %{"ada" => 3})))
    check((Map.split(scores, ["ada"]) == {%{"ada" => 3}, %{"bo" => 7}}))
    check((Map.split_with(scores, fn {name, _} ->
      (name == "bo")
    end) == {%{"bo" => 7}, %{"ada" => 3}}))
    check(((Map.update(scores, "ada", 0, &((&1 + 1))) == %{"ada" => 4, "bo" => 7}) and (Map.update(scores, "cy", 0, &((&1 + 1))) == Map.put(scores, "cy", 0))))
    check(((Map.update!(scores, "bo", &((&1 * 2))) == %{"ada" => 3, "bo" => 14}) and (Map.replace(scores, "zz", 1) == scores)))
    check(((Map.replace(scores, "ada", 9) == %{"ada" => 9, "bo" => 7}) and (Map.replace!(scores, "ada", 9) == %{"ada" => 9, "bo" => 7})))
    check(((Map.pop(scores, "ada") == {3, %{"bo" => 7}}) and (Map.pop(scores, "zz", 0) == {0, scores})))
    check((Map.merge(scores, %{"bo" => 1, "cy" => 2}, fn _, left, right ->
      (left + right)
    end) == %{"ada" => 3, "bo" => 8, "cy" => 2}))
    check(((Map.intersect(scores, %{"bo" => 0, "cy" => 0}) == %{"bo" => 0}) and Map.equal?(scores, %{"bo" => 7, "ada" => 3})))
    odds = MapSet.new([1, 3, 5, 3])
    small = MapSet.new((1..3))
    check(((((MapSet.size(odds) == 3) and MapSet.member?(odds, 3)) and (not MapSet.member?(odds, 2))) and (5 in odds)))
    check(((MapSet.to_list(MapSet.union(odds, small)) == [1, 2, 3, 5]) and (MapSet.to_list(MapSet.intersection(odds, small)) == [1, 3])))
    check(((MapSet.to_list(MapSet.difference(odds, small)) == [5]) and (MapSet.to_list(MapSet.symmetric_difference(odds, small)) == [2, 5])))
    check(((MapSet.subset?(MapSet.new([1, 3]), odds) and (not MapSet.subset?(small, odds))) and MapSet.disjoint?(odds, MapSet.new([2, 4]))))
    check(((MapSet.equal?(odds, MapSet.new([5, 3, 1])) and (odds == MapSet.new([5, 1, 3]))) and (odds != small)))
    check((((MapSet.put(odds, 7) |> MapSet.delete(1)) |> MapSet.to_list()) == [3, 5, 7]))
    check(((MapSet.filter(small, &((&1 > 1))) == MapSet.new([2, 3])) and (MapSet.reject(small, &((&1 > 1))) == MapSet.new([1]))))
    check((MapSet.split_with(small, &((&1 == 2))) == {MapSet.new([2]), MapSet.new([1, 3])}))
    check((((MapSet.new(["a", "bb"], &(String.length(&1))) == MapSet.new([1, 2])) and (Enum.sum(odds) == 9)) and (Enum.map(small, &((&1 * 2))) == [2, 4, 6])))
    nothing = MapSet.new()
    check(((MapSet.size(nothing) == 0) and (MapSet.put(nothing, "x") == MapSet.new(["x"]))))
    check((((String.at("héllo", 1) == "é") and (String.at("abc", -1) == "c")) and (String.at("abc", 9) == nil)))
    check((((String.first("abc") == "a") and (String.last("abc") == "c")) and (String.first("") == nil)))
    check((((String.capitalize("hELLO wORLD") == "Hello world") and (String.codepoints("hé") == ["h", "é"])) and (String.graphemes("ab") == ["a", "b"])))
    check(((String.contains?("alchem", "che") and String.starts_with?("alchem", "al")) and String.ends_with?("alchem", "em")))
    check((((String.duplicate("ab", 3) == "ababab") and (String.pad_leading("7", 3, "0") == "007")) and (String.pad_trailing("ab", 5) == "ab   ")))
    check(((String.pad_leading("abc", 2) == "abc") and (String.pad_leading("x", 4, "ab") == "abax")))
    check((((String.split("  a  b\tc ") == ["a", "b", "c"]) and (String.split_at("héllo", 2) == {"hé", "llo"})) and (String.split_at("abc", -1) == {"ab", "c"})))
    check((((String.to_integer("-42") == -42) and (String.to_integer("ff", 16) == 255)) and (String.to_float("2.5") == 2.5)))
    check((((String.trim_leading("  x ") == "x ") and (String.trim_trailing("  x ") == "  x")) and (String.trim("xxhixx", "x") == "hi")))
    check(((String.trim_leading("xxhix", "x") == "hix") and (String.trim_trailing("xhixx", "x") == "xhi")))
    check(((String.replace_prefix("unhappy", "un", "") == "happy") and (String.replace_suffix("file.txt", ".txt", ".md") == "file.md")))
    check(((String.replace_leading("aabc", "a", "x") == "xxbc") and (String.replace_trailing("abcc", "c", "z") == "abzz")))
    check(((String.valid?("ok") and String.printable?("ok\n")) and (String.count("banana", "an") == 2)))
    check(((String.next_codepoint("éa") == {"é", "a"}) and (String.next_codepoint("") == nil)))
    check((((Integer.to_string(255, 16) == "FF") and (Integer.parse("ff", 16) == {255, ""})) and (Integer.digits(123) == [1, 2, 3])))
    check((((Integer.digits(5, 2) == [1, 0, 1]) and (Integer.undigits([1, 2, 3]) == 123)) and (Integer.undigits([1, 0, 1], 2) == 5)))
    check(((((Integer.pow(2, 10) == 1024) and (Integer.gcd(12, 18) == 6)) and (Integer.gcd(-4, 6) == 2)) and (Integer.extended_gcd(240, 46) == {2, -9, 47})))
    check(((((Integer.mod(-7, 3) == 2) and (Integer.floor_div(-7, 2) == -4)) and (Integer.ceil_div(7, 2) == 4)) and (div(-7, 2) == -3)))
    check(((Integer.is_even(4) and Integer.is_odd(7)) and (not Integer.is_odd(0))))
    check((((((Float.round(2.5) == 3.0) and (Float.round(3.14159, 2) == 3.14)) and (Float.floor(3.19, 1) == 3.1)) and (Float.ceil(3.11, 1) == 3.2)) and (Float.pow(2.0, 3.0) == 8.0)))
    check(((((Bitwise.band(12, 10) == 8) and (Bitwise.bor(12, 10) == 14)) and (Bitwise.bxor(12, 10) == 6)) and (Bitwise.bnot(0) == -1)))
    check(((((Bitwise.bsl(1, 4) == 16) and (Bitwise.bsr(-16, 2) == -4))) and (Bitwise.bsl(16, -2) == 4)))
    check(((((Base.encode16("hi") == "6869") and (Base.decode16("6869") == {:ok, "hi"})) and (Base.decode16("zz") == :error)) and (Base.decode16!("6869") == "hi")))
    check((((Base.encode64("hello") == "aGVsbG8=") and (Base.decode64("aGVsbG8=") == {:ok, "hello"})) and (Base.decode64("!!") == :error)))
    check(((((Base.url_encode64("a?b>") == "YT9iPg==") and (Base.url_decode64!("YT9iPg==") == "a?b>")) and (Base.encode32("hi") == "NBUQ====")) and (Base.decode32("NBUQ====") == {:ok, "hi"})))
    check((((Path.join("a", "b/c.txt") == "a/b/c.txt") and (Path.join(["a", "b", "c"]) == "a/b/c")) and (Path.basename("a/b/c.txt") == "c.txt")))
    check((((Path.basename("a/b/c.txt", ".txt") == "c") and (Path.dirname("a/b/c.txt") == "a/b")) and (Path.extname("a/b/c.tar.gz") == ".gz")))
    check((((Path.rootname("a/c.txt") == "a/c") and (Path.rootname("a/c.txt", ".txt") == "a/c")) and (Path.split("a/b/c") == ["a", "b", "c"])))
    check(((Path.relative_to("/usr/local/bin", "/usr") == "local/bin") and String.ends_with?(Path.expand("x/../y"), "/y")))
    check((((File.mkdir_p("core_fixture/nested") == File.mkdir_p(".")) and File.dir?("core_fixture/nested")) and (not File.regular?("core_fixture"))))
    File.write!("core_fixture/a.txt", "alpha")
    check((((File.read!("core_fixture/a.txt") == "alpha") and File.exists?("core_fixture/a.txt")) and File.regular?("core_fixture/a.txt")))
    check(((File.cp("core_fixture/a.txt", "core_fixture/b.txt") == File.mkdir_p(".")) and (File.rename("core_fixture/b.txt", "core_fixture/c.txt") == File.mkdir_p("."))))
    check(((File.touch("core_fixture/d.txt") == File.mkdir_p(".")) and (Enum.sort(File.ls!("core_fixture")) == ["a.txt", "c.txt", "d.txt", "nested"])))
    check((Path.wildcard("core_fixture/*.txt") == ["core_fixture/a.txt", "core_fixture/c.txt", "core_fixture/d.txt"]))
    check(((File.ls("core_fixture/nested") == {:ok, []}) and (File.rm("core_fixture/d.txt") == File.mkdir_p("."))))
    File.rm!("core_fixture/c.txt")
    check((File.rm("core_fixture/absent.txt") != File.mkdir_p(".")))
    removed = case File.rm_rf("core_fixture") do
      {:ok, _} -> true
      {:error, _, _} -> false
    end
    check((removed and (not File.exists?("core_fixture"))))
    case File.cwd() do
      {:ok, directory} ->
        check(((directory == File.cwd!()) and (directory == System.cwd!())))
      {:error, _} ->
        check(false)
    end
    System.put_env("ALCHEM_CORE_FIXTURE", "yes")
    check(((System.get_env("ALCHEM_CORE_FIXTURE") == "yes") and (System.get_env("ALCHEM_CORE_ABSENT", "no") == "no")))
    check((((System.user_home() != nil) and (System.tmp_dir() != nil)) and (String.to_integer(System.pid()) > 0)))
    check((System.find_executable("alchem-no-such-program") == nil))
    point = %Point{x: 1, y: -2}
    check((((inspect(point) == "%Point{x: 1, y: -2}") and (inspect([1, 2]) == "[1, 2]")) and (inspect({1, "a", 2.5, true}) == "{1, \"a\", 2.5, true}")))
    check((((inspect(scores) == "%{\"ada\" => 3, \"bo\" => 7}") and (inspect(odds) == "MapSet.new([1, 3, 5])")) and (inspect(1) == "1")))
    check((inspect([point]) == "[%Point{x: 1, y: -2}]"))
    missing = nil
    failed = {:error, "no"}
    check((((inspect(missing) == "nil") and (inspect(failed) == "{:error, \"no\"}")) and (inspect("q\"t") == "\"q\\\"t\"")))
    shown = IO.inspect(%{1 => [point]})
    check((map_size(shown) == 1))
    IO.warn("core warning")
    IO.puts("core ready")
    System.halt(0)
    IO.puts("never printed")
  end
end

CoreLibrary.main()
