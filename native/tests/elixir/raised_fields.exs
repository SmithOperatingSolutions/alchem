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
      try do
        File.read!("/nonexistent/zz")
        "no failure"
      rescue
        e in File.Error -> inspect({e.reason, e.path, e.action, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        File.read!("/nonexistent/zz")
        "no failure"
      rescue
        e -> inspect({e.__struct__, e.reason, e.path})
      end
    end)
    show(fn ->
      try do
        File.rm!("/nonexistent/zz")
        "no failure"
      rescue
        e in File.Error -> inspect({e.reason, e.path, e.action})
      end
    end)
    show(fn ->
      try do
        File.mkdir!("/nonexistent/zz/y")
        "no failure"
      rescue
        e in File.Error -> inspect({e.reason, e.path, e.action})
      end
    end)
    show(fn ->
      try do
        File.ls!("/nonexistent/zz")
        "no failure"
      rescue
        e in File.Error -> inspect({e.reason, e.path, e.action})
      end
    end)
    show(fn ->
      try do
        File.write!("/nonexistent/zz/f", "x")
        "no failure"
      rescue
        e in File.Error -> inspect({e.reason, e.path, e.action})
      end
    end)
    show(fn ->
      try do
        File.stat!("/nonexistent/zz")
        "no failure"
      rescue
        e in File.Error -> inspect({e.reason, e.path, e.action})
      end
    end)
    show(fn ->
      try do
        File.read!("/nonexistent/a \"b\" c")
        "no failure"
      rescue
        e in File.Error -> inspect({e.path, e.reason})
      end
    end)
    show(fn ->
      try do
        File.cp!("/nonexistent/zz", "/nonexistent/y")
        "no failure"
      rescue
        e in File.CopyError -> inspect({e.reason, e.source, e.destination, e.action})
      end
    end)
    show(fn ->
      try do
        File.rename!("/nonexistent/zz", "/nonexistent/y")
        "no failure"
      rescue
        e in File.RenameError -> inspect({e.reason, e.source, e.destination, e.action})
      end
    end)
    :ok
  end

  def part2() do
    show(fn ->
      try do
        File.ln_s!("/nonexistent/zz", "/nonexistent/y/z")
        "no failure"
      rescue
        e in File.LinkError -> inspect({e.reason, e.existing, e.new, e.action})
      end
    end)
    show(fn ->
      try do
        File.cp!("/nonexistent/zz", "/nonexistent/y")
        "no failure"
      rescue
        e -> inspect({e.__struct__, e.source, e.destination})
      end
    end)
    show(fn ->
      try do
        System.fetch_env!("ALCHEM_NOPE_ZZ")
        "no failure"
      rescue
        e in System.EnvError -> inspect({e.env, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        System.fetch_env!("ALCHEM_NOPE_ZZ")
        "no failure"
      rescue
        e -> inspect({e.__struct__, e.env})
      end
    end)
    show(fn ->
      try do
        JSON.decode!("[1, x]")
        "no failure"
      rescue
        e in JSON.DecodeError -> inspect({e.offset, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        JSON.decode!("[1, ")
        "no failure"
      rescue
        e -> inspect({e.__struct__, e.offset})
      end
    end)
    show(fn ->
      try do
        Enum.fetch!([1, 2], 5)
        "no failure"
      rescue
        e in Enum.OutOfBoundsError -> inspect({e.index, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        Enum.fetch!([1, 2], -7)
        "no failure"
      rescue
        e -> inspect({e.__struct__, e.index})
      end
    end)
    show(fn ->
      try do
        String.slice("abc", -7, -7)
        "no failure"
      rescue
        e in FunctionClauseError -> inspect({e.module, e.function, e.arity, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        String.slice("abc", -7, -7)
        "no failure"
      rescue
        e -> inspect({e.__struct__, e.module, e.function, e.arity})
      end
    end)
    :ok
  end

  def part3() do
    show(fn ->
      try do
        m = Map.get(%{a: %{b: 1}}, :c)
        m.b
        "no failure"
      rescue
        e in BadMapError -> inspect({e.term, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        l = [%{a: 1}]
        Enum.at(l, 4).a
        "no failure"
      rescue
        e in BadMapError -> inspect(e.term)
      end
    end)
    show(fn ->
      try do
        Version.parse!("x")
        "no failure"
      rescue
        e in Version.InvalidVersionError -> inspect({e.version, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        Version.parse_requirement!("== == 1")
        "no failure"
      rescue
        e in Version.InvalidRequirementError -> inspect({e.requirement, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        URI.new!(":")
        "no failure"
      rescue
        e in URI.Error -> inspect({e.action, e.reason, e.part, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        URI.new!(":")
        "no failure"
      rescue
        e -> inspect({e.__struct__, e.reason, e.part})
      end
    end)
    show(fn ->
      try do
        raise "boom"
        "no failure"
      rescue
        e -> inspect(try do e.reason rescue k in KeyError -> Exception.message(k) end)
      end
    end)
    show(fn ->
      try do
        l = [1, 2]
        [h] = l
        h
        "no failure"
      rescue
        e in MatchError -> inspect({e.term, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        m = %{a: [1, 2, 3]}
        %{a: [h]} = m
        h
        "no failure"
      rescue
        e in MatchError -> inspect({e.term, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        with {:ok, v} <- {:error, 3} do
          v
        else
          {:error, 4} -> 0
        end
        "no failure"
      rescue
        e -> inspect({e.__struct__, Exception.message(e)})
      end
    end)
    :ok
  end

  def part4() do
    show(fn ->
      try do
        l = [1, 2]
        with [a] <- l do
          a
        else
          [] -> 0
        end
        "no failure"
      rescue
        e in WithClauseError -> inspect(Exception.message(e))
      end
    end)
    show(fn ->
      try do
        with 1 <- 2 do
          :a
        else
          3 -> :b
        end
        "no failure"
      rescue
        e in WithClauseError -> inspect({e.__struct__, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        m = %{k: [1, 2]}
        with %{k: [x]} <- m do
          x
        else
          %{k: []} -> 0
        end
        "no failure"
      rescue
        e in WithClauseError -> inspect(Exception.message(e))
      end
    end)
    show(fn ->
      try do
        l = [1, 2]
        with [a] <- l do
          a
        else
          [] -> 0
          [_, _] -> 7
        end
        "no failure"
      rescue
        e -> inspect({e.__struct__, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        x = "long"
        with "short" <- x do
          1
        else
          "other" -> 2
        end
        "no failure"
      rescue
        e in WithClauseError -> inspect(Exception.message(e))
      end
    end)
    show(fn ->
      try do
        x = Enum.at([1, 2], 0)
        case x do
          7 -> :a
        end
        "no failure"
      rescue
        e in CaseClauseError -> inspect({e.term, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        t = {:a, "b"}
        case t do
          {:c, _} -> :a
          {:d, s} -> String.to_atom(s)
        end
        "no failure"
      rescue
        e in CaseClauseError -> inspect(e.term)
      end
    end)
    show(fn ->
      try do
        l = [1, 2, 3]
        case l do [] -> 0; [x] -> x end
        "no failure"
      rescue
        e in CaseClauseError -> inspect({e.term, e.__struct__})
      end
    end)
    show(fn ->
      try do
        m = %{a: [1, 2]}
        case m do
          %{a: []} -> 0
        end
        "no failure"
      rescue
        e in CaseClauseError -> inspect({e.term, Exception.message(e)})
      end
    end)
    show(fn ->
      try do
        x = Enum.at([true], 4)
        x and true
        "no failure"
      rescue
        e in BadBooleanError -> inspect({e.operator, Exception.message(e)})
      end
    end)
    :ok
  end

  def part5() do
    show(fn ->
      try do
        Enum.map(Enum.at([[1]], 3), fn x -> x end)
        "no failure"
      rescue
        e in Protocol.UndefinedError -> inspect(e.protocol)
      end
    end)
    :ok
  end

  def main() do
    part1()
    part2()
    part3()
    part4()
    part5()
  end
end

Main.main()
