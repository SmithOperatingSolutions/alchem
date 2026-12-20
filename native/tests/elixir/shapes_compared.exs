defmodule Main do
  def show(f) do
    try do
      IO.puts(f.())
    rescue
      e -> IO.inspect({e.__struct__, Exception.message(e)})
    end
  end

  def part1() do
    show(fn ->
      m = %{a: 1}
      inspect(:error == Map.fetch(m, :b))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(Map.fetch(m, :b) == :error)
    end)
    show(fn ->
      m = %{a: 1}
      inspect(:error != Map.fetch(m, :b))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(:error === Map.fetch(m, :b))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(:error !== Map.fetch(m, :b))
    end)
    show(fn ->
      m = %{a: 1}
      inspect({:ok, 1} == Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(Map.fetch(m, :a) == {:ok, 1})
    end)
    show(fn ->
      m = %{a: 1}
      inspect({:ok, 2} != Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect({:ok, 1} === Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect({:ok, 1} !== Map.fetch(m, :a))
    end)
    :ok
  end

  def part2() do
    show(fn ->
      m = %{a: 1}
      inspect(nil == Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(Map.fetch(m, :a) == nil)
    end)
    show(fn ->
      m = %{a: 1}
      inspect(nil != Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(nil === Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(:ok == Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(Map.fetch(m, :a) == :ok)
    end)
    show(fn ->
      m = %{a: 1}
      inspect({:ok, "x"} == Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(1 == Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      inspect(Map.fetch(m, :a) == 1)
    end)
    show(fn ->
      m = %{a: 1}
      inspect({:error, 1} == Map.fetch(m, :a))
    end)
    :ok
  end

  def part3() do
    show(fn ->
      m = %{a: 1}
      x = :error
      inspect(x == Map.fetch(m, :b))
    end)
    show(fn ->
      m = %{a: 1}
      x = :error
      inspect(Map.fetch(m, :b) == x)
    end)
    show(fn ->
      m = %{a: 1}
      x = {:ok, 1}
      inspect(x == Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      x = {:ok, 1}
      inspect(Map.fetch(m, :a) == x)
    end)
    show(fn ->
      m = %{a: 1}
      x = {:ok, 1}
      inspect(x != Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      x = {:ok, 1}
      inspect(x === Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      x = nil
      inspect(x == Map.fetch(m, :a))
    end)
    show(fn ->
      m = %{a: 1}
      x = :ok
      inspect(x == Map.fetch(m, :a))
    end)
    show(fn ->
      x = :ok
      inspect(x == File.mkdir_p("shapes_dir"))
    end)
    show(fn ->
      x = :ok
      inspect(File.mkdir_p("shapes_dir") == x)
    end)
    :ok
  end

  def part4() do
    show(fn ->
      inspect(:ok == File.mkdir_p("shapes_dir"))
    end)
    show(fn ->
      inspect(File.mkdir_p("shapes_dir") == :ok)
    end)
    show(fn ->
      inspect(:ok != File.mkdir_p("shapes_dir"))
    end)
    show(fn ->
      x = :ok
      inspect(x == File.rm("/nonexistent/shapes"))
    end)
    show(fn ->
      x = :ok
      inspect(x != File.rm("/nonexistent/shapes"))
    end)
    show(fn ->
      inspect({:error, :enoent} == File.rm("/nonexistent/shapes"))
    end)
    show(fn ->
      inspect(File.rm("/nonexistent/shapes") == {:error, :enoent})
    end)
    show(fn ->
      x = {:error, :enoent}
      inspect(x == File.rm("/nonexistent/shapes"))
    end)
    show(fn ->
      x = {:error, :enoent}
      inspect(File.rm("/nonexistent/shapes") == x)
    end)
    show(fn ->
      inspect({:error, :enoent} == File.read("/nonexistent/shapes"))
    end)
    :ok
  end

  def part5() do
    show(fn ->
      inspect(File.read("/nonexistent/shapes") == {:error, :enoent})
    end)
    show(fn ->
      inspect({:ok, "x"} == File.read("/nonexistent/shapes"))
    end)
    show(fn ->
      x = {:ok, "x"}
      inspect(x == File.read("/nonexistent/shapes"))
    end)
    show(fn ->
      x = {:ok, "x"}
      inspect(x != System.fetch_env("ALCHEM_SHAPES_NOPE"))
    end)
    show(fn ->
      x = {:ok, "x"}
      inspect(System.fetch_env("ALCHEM_SHAPES_NOPE") != x)
    end)
    show(fn ->
      inspect(:error == System.fetch_env("ALCHEM_SHAPES_NOPE"))
    end)
    show(fn ->
      x = :error
      inspect(x == System.fetch_env("ALCHEM_SHAPES_NOPE"))
    end)
    show(fn ->
      x = {:ok, 3}
      inspect(x == Version.parse("1.2.3"))
    end)
    show(fn ->
      x = {:ok, 3}
      inspect(Version.parse("1.2.3") == x)
    end)
    show(fn ->
      inspect(:error == Version.parse("x"))
    end)
    :ok
  end

  def part6() do
    show(fn ->
      inspect(Version.parse("x") == :error)
    end)
    show(fn ->
      x = :error
      inspect(x == Version.parse("x"))
    end)
    show(fn ->
      inspect(:error == Integer.parse("x"))
    end)
    show(fn ->
      inspect(Integer.parse("x") == :error)
    end)
    show(fn ->
      inspect({12, ""} == Integer.parse("12"))
    end)
    show(fn ->
      inspect(Integer.parse("12") == {12, ""})
    end)
    show(fn ->
      x = {12, ""}
      inspect(x == Integer.parse("12"))
    end)
    show(fn ->
      x = :error
      inspect(x == Integer.parse("x"))
    end)
    show(fn ->
      x = :error
      inspect(x != Float.parse("x"))
    end)
    show(fn ->
      inspect({1.5, ""} == Float.parse("1.5"))
    end)
    :ok
  end

  def part7() do
    show(fn ->
      inspect(:error == Base.decode64("*"))
    end)
    show(fn ->
      inspect({:ok, "a"} == Base.decode64("YQ=="))
    end)
    show(fn ->
      x = {:ok, "a"}
      inspect(x == Base.decode64("YQ=="))
    end)
    show(fn ->
      x = {:ok, "a"}
      inspect(x === Base.decode16("61"))
    end)
    show(fn ->
      inspect({:error, :invalid_date} == Date.new(2020, 13, 1))
    end)
    show(fn ->
      inspect(Date.new(2020, 13, 1) == {:error, :invalid_date})
    end)
    show(fn ->
      x = {:error, :invalid_date}
      inspect(x == Date.new(2020, 13, 1))
    end)
    show(fn ->
      inspect({:ok, ~D[2020-01-01]} == Date.new(2020, 1, 1))
    end)
    show(fn ->
      x = {:ok, ~D[2020-01-01]}
      inspect(x == Date.new(2020, 1, 1))
    end)
    show(fn ->
      inspect({:error, :invalid_format} == Date.from_iso8601("x"))
    end)
    :ok
  end

  def part8() do
    show(fn ->
      x = {:error, :invalid_format}
      inspect(x == Time.from_iso8601("x"))
    end)
    show(fn ->
      inspect({:error, :invalid_format} == NaiveDateTime.from_iso8601("x"))
    end)
    show(fn ->
      inspect({:error, :invalid_format} == DateTime.from_iso8601("x"))
    end)
    show(fn ->
      x = {:error, :invalid_format}
      inspect(x == DateTime.from_iso8601("x"))
    end)
    show(fn ->
      inspect({:error, :invalid_time} == Time.new(25, 0, 0))
    end)
    show(fn ->
      inspect({:error, ":"} == URI.new(":"))
    end)
    show(fn ->
      inspect(URI.new(":") == {:error, ":"})
    end)
    show(fn ->
      x = {:error, ":"}
      inspect(x == URI.new(":"))
    end)
    show(fn ->
      inspect(:error == Enum.fetch([1], 5))
    end)
    show(fn ->
      inspect({:ok, 1} == Enum.fetch([1], 0))
    end)
    :ok
  end

  def part9() do
    show(fn ->
      x = {:ok, 1}
      inspect(x == Enum.fetch([1], 0))
    end)
    show(fn ->
      inspect(:error == Keyword.fetch([a: 1], :b))
    end)
    show(fn ->
      inspect({:ok, 1} == Keyword.fetch([a: 1], :a))
    end)
    show(fn ->
      x = :ok
      inspect(x == File.write("shapes_dir/f", "x"))
    end)
    show(fn ->
      inspect(:ok == File.write("shapes_dir/f", "x"))
    end)
    show(fn ->
      inspect({:ok, "x"} == File.read("shapes_dir/f"))
    end)
    show(fn ->
      x = {:ok, "x"}
      inspect(x == File.read("shapes_dir/f"))
    end)
    show(fn ->
      x = :ok
      inspect(x == File.rm("shapes_dir/f"))
    end)
    show(fn ->
      x = :ok
      inspect(x == File.rmdir("shapes_dir"))
    end)
    show(fn ->
      inspect(:error == Path.safe_relative("/x"))
    end)
    :ok
  end

  def part10() do
    show(fn ->
      inspect({:ok, "a"} == Path.safe_relative("a"))
    end)
    show(fn ->
      inspect({:error, :enoent} == File.ls("/nonexistent/shapes"))
    end)
    show(fn ->
      inspect({:error, :enoent} == File.stat("/nonexistent/shapes"))
    end)
    show(fn ->
      x = {:error, :enoent}
      inspect(x == File.stat("/nonexistent/shapes"))
    end)
    show(fn ->
      inspect({:error, :enoent} == File.cp("/nonexistent/shapes", "/nonexistent/shapes2"))
    end)
    show(fn ->
      inspect({:error, :enoent} == File.rename("/nonexistent/shapes", "/nonexistent/shapes2"))
    end)
    show(fn ->
      x = :ok
      inspect(x == File.touch("/nonexistent/shapes/x/y"))
    end)
    show(fn ->
      inspect({:error, :enoent} == File.rm_rf("/nonexistent/shapes"))
    end)
    show(fn ->
      inspect({:ok, []} == File.rm_rf("/nonexistent/shapes"))
    end)
    show(fn ->
      x = :error
      inspect(x == Date.new(2020, 13, 1))
    end)
    :ok
  end

  def part11() do
    show(fn ->
      x = :error
      inspect(x == File.rm("/nonexistent/shapes"))
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
    part4()
    part5()
    part6()
    part7()
    part8()
    part9()
    part10()
    part11()
  end
end

Main.main()
