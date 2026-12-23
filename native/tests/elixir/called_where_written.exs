# A function called where it is written, (fn x -> IO.puts(x) end).("a"), is
# a statement like any other call, and a value: first and last in a function,
# in an if, the arm of a case or of a cond, an fn, a for and a try, with
# arguments, written with & and chosen by an if. Each function is asked
# twice, so that both ways through it are taken.
defmodule Main do
  def stmt_first(i) do
    (fn -> IO.puts("a") end).()
    i + 1
  end

  def stmt_last(i) do
    IO.puts("z")
    (fn -> IO.puts("a") end).()
  end

  def stmt_args(i) do
    (fn x -> IO.puts(x) end).("b")
    i + 1
  end

  def stmt_two_args(i) do
    (fn x, y -> IO.puts(x <> y) end).("b", "c")
    i + 1
  end

  def stmt_lines(i) do
    (fn ->
    IO.puts("a")
    IO.puts("b")
    end).()
    i + 1
  end

  def stmt_captures_i(i) do
    (fn -> IO.puts(i) end).()
    i + 1
  end

  def stmt_capture_op(i) do
    (&IO.puts/1).("c")
    i + 1
  end

  def stmt_capture_short(i) do
    (&IO.puts(&1)).("c")
    i + 1
  end

  def stmt_if_one_line(i) do
    if i == 0 do (fn -> IO.puts("a") end).() end
    i + 1
  end

  def stmt_if_lines(i) do
    if i == 0 do
    (fn -> IO.puts("a") end).()
    end
    i + 1
  end

  def stmt_case_arm(i) do
    case i do
    0 -> (fn -> IO.puts("a") end).()
    _ -> :no
    end
    i + 1
  end

  def stmt_cond(i) do
    cond do
    i == 0 -> (fn -> IO.puts("a") end).()
    true -> :no
    end
    i + 1
  end

  def stmt_each(i) do
    Enum.each([1, 2], fn x -> (fn y -> IO.puts(y + i) end).(x) end)
    i + 1
  end

  def stmt_gives_value(i) do
    (fn -> i + 5 end).()
    i + 1
  end

  def stmt_twice(i) do
    (fn -> IO.puts("a") end).(); (fn -> IO.puts("b") end).()
    i + 1
  end

  def stmt_named_var(i) do
    f = fn -> IO.puts("a") end
    f.()
    i + 1
  end

  def stmt_bracketed_var(i) do
    f = fn -> IO.puts("a") end
    (f).()
    i + 1
  end

  def stmt_if_chosen(i) do
    f = fn -> IO.puts("a") end
    g = fn -> IO.puts("b") end
    (if i == 0 do f else g end).()
    i + 1
  end

  def stmt_try(i) do
    try do
    (fn -> IO.puts("a") end).()
    rescue
    _ -> :no
    end
    i + 1
  end

  def stmt_called_twice(i) do
    (fn -> fn x -> IO.puts(x + i) end end).().(5)
    i + 1
  end

  def stmt_bracketed_capture_var(i) do
    f = &IO.puts/1
    (f).("d")
    i + 1
  end

  def stmt_for(i) do
    for x <- [1, 2] do
    (fn y -> IO.puts(y + i) end).(x)
    end
    i + 1
  end

  def value_last(i) do
    (fn -> i + 5 end).()
  end

  def value_bound(i) do
    r = (fn -> i + 5 end).()
    r * 2
  end

  def value_args(i) do
    (fn x, y -> x + y + i end).(1, 2)
  end

  def value_in_call(i) do
    Integer.to_string((fn -> i + 5 end).())
  end

  def value_in_list(i) do
    [(fn -> i + 5 end).(), 1]
  end

  def value_if(i) do
    if i == 0 do (fn -> :yes end).() else :no end
  end

  def value_case(i) do
    case i do
    0 -> (fn -> :yes end).()
    _ -> :no
    end
  end

  def value_capture(i) do
    (&(&1 + 5)).(i)
  end

  def value_text(i) do
    "#{(fn -> i + 5 end).()}"
  end

  def value_and(i) do
    i == 0 and (fn -> true end).()
  end

  def value_called_twice(i) do
    (fn -> fn x -> x + i end end).().(5)
  end

  def main() do
    IO.inspect({:stmt_first, stmt_first(0), stmt_first(1)})
    IO.inspect({:stmt_last, stmt_last(0), stmt_last(1)})
    IO.inspect({:stmt_args, stmt_args(0), stmt_args(1)})
    IO.inspect({:stmt_two_args, stmt_two_args(0), stmt_two_args(1)})
    IO.inspect({:stmt_lines, stmt_lines(0), stmt_lines(1)})
    IO.inspect({:stmt_captures_i, stmt_captures_i(0), stmt_captures_i(1)})
    IO.inspect({:stmt_capture_op, stmt_capture_op(0), stmt_capture_op(1)})
    IO.inspect({:stmt_capture_short, stmt_capture_short(0), stmt_capture_short(1)})
    IO.inspect({:stmt_if_one_line, stmt_if_one_line(0), stmt_if_one_line(1)})
    IO.inspect({:stmt_if_lines, stmt_if_lines(0), stmt_if_lines(1)})
    IO.inspect({:stmt_case_arm, stmt_case_arm(0), stmt_case_arm(1)})
    IO.inspect({:stmt_cond, stmt_cond(0), stmt_cond(1)})
    IO.inspect({:stmt_each, stmt_each(0), stmt_each(1)})
    IO.inspect({:stmt_gives_value, stmt_gives_value(0), stmt_gives_value(1)})
    IO.inspect({:stmt_twice, stmt_twice(0), stmt_twice(1)})
    IO.inspect({:stmt_named_var, stmt_named_var(0), stmt_named_var(1)})
    IO.inspect({:stmt_bracketed_var, stmt_bracketed_var(0), stmt_bracketed_var(1)})
    IO.inspect({:stmt_if_chosen, stmt_if_chosen(0), stmt_if_chosen(1)})
    IO.inspect({:stmt_try, stmt_try(0), stmt_try(1)})
    IO.inspect({:stmt_called_twice, stmt_called_twice(0), stmt_called_twice(1)})
    IO.inspect({:stmt_bracketed_capture_var, stmt_bracketed_capture_var(0), stmt_bracketed_capture_var(1)})
    IO.inspect({:stmt_for, stmt_for(0), stmt_for(1)})
    IO.inspect({:value_last, value_last(0), value_last(1)})
    IO.inspect({:value_bound, value_bound(0), value_bound(1)})
    IO.inspect({:value_args, value_args(0), value_args(1)})
    IO.inspect({:value_in_call, value_in_call(0), value_in_call(1)})
    IO.inspect({:value_in_list, value_in_list(0), value_in_list(1)})
    IO.inspect({:value_if, value_if(0), value_if(1)})
    IO.inspect({:value_case, value_case(0), value_case(1)})
    IO.inspect({:value_capture, value_capture(0), value_capture(1)})
    IO.inspect({:value_text, value_text(0), value_text(1)})
    IO.inspect({:value_and, value_and(0), value_and(1)})
    IO.inspect({:value_called_twice, value_called_twice(0), value_called_twice(1)})
  end
end

Main.main()
