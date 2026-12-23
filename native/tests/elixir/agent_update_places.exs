# Agent.update is made for its effect wherever it stands as a statement, and
# gives :ok wherever its value is taken, as Elixir's does: alone on a line or
# not, in an if of one line or written `, do:`, in the arm of a case or of a
# cond, twice on a line, in an fn, within a text and after `and`. Each
# function is asked twice, so that both ways through it are taken.
defmodule Main do
  def fresh() do
    {:ok, shelf} = Agent.start(fn -> [1000] end)
    shelf
  end

  def held(shelf) do
    Agent.get(shelf, fn s -> s end)
  end

  def put(shelf, x) do
    Agent.update(shelf, fn s -> [x | s] end)
  end

  def put_k(shelf, x), do: Agent.update(shelf, fn s -> [x | s] end)

  def stmt_line(shelf, i) do
    Agent.update(shelf, fn s -> [i | s] end)
    i + 1
  end

  def stmt_if_lines(shelf, i) do
    if rem(i, 2) == 0 do
    Agent.update(shelf, fn s -> [i | s] end)
    end
    i + 1
  end

  def stmt_if_one_line(shelf, i) do
    if rem(i, 2) == 0 do Agent.update(shelf, fn s -> [i | s] end) end
    i + 1
  end

  def stmt_if_keyword(shelf, i) do
    if rem(i, 2) == 0, do: Agent.update(shelf, fn s -> [i | s] end)
    i + 1
  end

  def stmt_if_else_one_line(shelf, i) do
    if rem(i, 2) == 0 do Agent.update(shelf, fn s -> [i | s] end) else :no end
    i + 1
  end

  def stmt_if_else_keyword(shelf, i) do
    if rem(i, 2) == 0, do: Agent.update(shelf, fn s -> [i | s] end), else: :no
    i + 1
  end

  def stmt_unless_one_line(shelf, i) do
    unless rem(i, 2) == 1 do Agent.update(shelf, fn s -> [i | s] end) end
    i + 1
  end

  def stmt_case_one_line(shelf, i) do
    case i do 0 -> Agent.update(shelf, fn s -> [i | s] end); _ -> :no end
    i + 1
  end

  def stmt_case_lines(shelf, i) do
    case i do
    0 -> Agent.update(shelf, fn s -> [i | s] end)
    _ -> :no
    end
    i + 1
  end

  def stmt_case_arm_below(shelf, i) do
    case i do
    0 ->
    Agent.update(shelf, fn s -> [i | s] end)
    _ ->
    :no
    end
    i + 1
  end

  def stmt_cond_lines(shelf, i) do
    cond do
    i == 0 -> Agent.update(shelf, fn s -> [i | s] end)
    true -> :no
    end
    i + 1
  end

  def stmt_each_one_line(shelf, i) do
    Enum.each([1, 2], fn x -> Agent.update(shelf, fn s -> [x + i | s] end) end)
    i + 1
  end

  def stmt_each_lines(shelf, i) do
    Enum.each([1, 2], fn x ->
    Agent.update(shelf, fn s -> [x + i | s] end)
    end)
    i + 1
  end

  def stmt_each_if(shelf, i) do
    Enum.each([1, 2], fn x -> if x > 1 do Agent.update(shelf, fn s -> [x + i | s] end) end end)
    i + 1
  end

  def stmt_each_if_keyword(shelf, i) do
    Enum.each([1, 2], fn x -> if x > 1, do: Agent.update(shelf, fn s -> [x + i | s] end) end)
    i + 1
  end

  def stmt_for(shelf, i) do
    for x <- [1, 2] do
    Agent.update(shelf, fn s -> [x + i | s] end)
    end
    i + 1
  end

  def stmt_semicolon(shelf, i) do
    Agent.update(shelf, fn s -> [i | s] end); i + 1
  end

  def stmt_two_on_line(shelf, i) do
    Agent.update(shelf, fn s -> [i | s] end); Agent.update(shelf, fn s -> [9 | s] end)
    i + 1
  end

  def stmt_and(shelf, i) do
    rem(i, 2) == 0 and Agent.update(shelf, fn s -> [i | s] end) == :ok
    i + 1
  end

  def stmt_piped(shelf, i) do
    shelf |> Agent.update(fn s -> [i | s] end)
    i + 1
  end

  def stmt_try(shelf, i) do
    try do
    Agent.update(shelf, fn s -> [i | s] end)
    rescue
    _ -> :no
    end
    i + 1
  end

  def stmt_with(shelf, i) do
    with 0 <- i do
    Agent.update(shelf, fn s -> [i | s] end)
    end
    i + 1
  end

  def value_last(shelf, i) do
    Agent.update(shelf, fn s -> [i | s] end)
  end

  def value_bound(shelf, i) do
    r = Agent.update(shelf, fn s -> [i | s] end)
    r
  end

  def value_bound_lines(shelf, i) do
    r =
    Agent.update(shelf, fn s -> [i | s] end)
    r
  end

  def value_inspect(shelf, i) do
    IO.inspect(Agent.update(shelf, fn s -> [i | s] end))
    i
  end

  def value_tuple(shelf, i) do
    {Agent.update(shelf, fn s -> [i | s] end), i}
  end

  def value_list(shelf, i) do
    [Agent.update(shelf, fn s -> [i | s] end), :b]
  end

  def value_compared(shelf, i) do
    Agent.update(shelf, fn s -> [i | s] end) == :ok
  end

  def value_if_lines_last(shelf, i) do
    if rem(i, 2) == 0 do
    Agent.update(shelf, fn s -> [i | s] end)
    else
    :no
    end
  end

  def value_if_lines_bound(shelf, i) do
    r = if rem(i, 2) == 0 do
    Agent.update(shelf, fn s -> [i | s] end)
    else
    :no
    end
    r
  end

  def value_if_one_line_last(shelf, i) do
    if rem(i, 2) == 0 do Agent.update(shelf, fn s -> [i | s] end) else :no end
  end

  def value_if_keyword_last(shelf, i) do
    if rem(i, 2) == 0, do: Agent.update(shelf, fn s -> [i | s] end), else: :no
  end

  def value_if_no_else_last(shelf, i) do
    if rem(i, 2) == 0 do
    Agent.update(shelf, fn s -> [i | s] end)
    end
  end

  def value_if_no_else_keyword(shelf, i) do
    if rem(i, 2) == 0, do: Agent.update(shelf, fn s -> [i | s] end)
  end

  def value_case_lines_last(shelf, i) do
    case i do
    0 -> Agent.update(shelf, fn s -> [i | s] end)
    _ -> :no
    end
  end

  def value_case_arm_below_last(shelf, i) do
    case i do
    0 ->
    Agent.update(shelf, fn s -> [i | s] end)
    _ ->
    :no
    end
  end

  def value_case_bound(shelf, i) do
    r = case i do
    0 ->
    Agent.update(shelf, fn s -> [i | s] end)
    _ ->
    :no
    end
    r
  end

  def value_cond_last(shelf, i) do
    cond do
    i == 0 ->
    Agent.update(shelf, fn s -> [i | s] end)
    true ->
    :no
    end
  end

  def value_fn_lines(shelf, i) do
    f = fn x ->
    Agent.update(shelf, fn s -> [x | s] end)
    end
    f.(i)
  end

  def value_fn_one_line(shelf, i) do
    f = fn x -> Agent.update(shelf, fn s -> [x | s] end) end
    f.(i)
  end

  def value_map_lines(shelf, i) do
    Enum.map([1, 2], fn x ->
    Agent.update(shelf, fn s -> [x + i | s] end)
    end)
  end

  def value_map_one_line(shelf, i) do
    Enum.map([1, 2], fn x -> Agent.update(shelf, fn s -> [x + i | s] end) end)
  end

  def value_piped_last(shelf, i) do
    shelf |> Agent.update(fn s -> [i | s] end)
  end

  def value_piped_on(shelf, i) do
    shelf
    |> Agent.update(fn s -> [i | s] end)
    |> then(fn r -> {r, 1} end)
  end

  def value_try_last(shelf, i) do
    try do
    Agent.update(shelf, fn s -> [i | s] end)
    rescue
    _ -> :no
    end
  end

  def value_block_bound(shelf, i) do
    r = (
    Agent.update(shelf, fn s -> [i | s] end)
    )
    r
  end

  def value_after_statement(shelf, i) do
    IO.puts("a")
    Agent.update(shelf, fn s -> [i | s] end)
  end

  def value_for(shelf, i) do
    for x <- [1, 2] do
    Agent.update(shelf, fn s -> [x + i | s] end)
    end
  end

  def value_timeout(shelf, i) do
    Agent.update(shelf, fn s -> [i | s] end, 5000)
  end

  def value_helper(shelf, i) do
    put(shelf, i)
  end

  def value_helper_keyword(shelf, i) do
    put_k(shelf, i)
  end

  def value_interpolated(shelf, i) do
    "#{Agent.update(shelf, fn s -> [i | s] end)}"
  end

  def value_and_last(shelf, i) do
    rem(i, 2) == 0 and Agent.update(shelf, fn s -> [i | s] end)
  end

  def main() do
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_line, stmt_line(a, 0), held(a), stmt_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_if_lines, stmt_if_lines(a, 0), held(a), stmt_if_lines(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_if_one_line, stmt_if_one_line(a, 0), held(a), stmt_if_one_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_if_keyword, stmt_if_keyword(a, 0), held(a), stmt_if_keyword(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_if_else_one_line, stmt_if_else_one_line(a, 0), held(a), stmt_if_else_one_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_if_else_keyword, stmt_if_else_keyword(a, 0), held(a), stmt_if_else_keyword(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_unless_one_line, stmt_unless_one_line(a, 0), held(a), stmt_unless_one_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_case_one_line, stmt_case_one_line(a, 0), held(a), stmt_case_one_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_case_lines, stmt_case_lines(a, 0), held(a), stmt_case_lines(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_case_arm_below, stmt_case_arm_below(a, 0), held(a), stmt_case_arm_below(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_cond_lines, stmt_cond_lines(a, 0), held(a), stmt_cond_lines(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_each_one_line, stmt_each_one_line(a, 0), held(a), stmt_each_one_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_each_lines, stmt_each_lines(a, 0), held(a), stmt_each_lines(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_each_if, stmt_each_if(a, 0), held(a), stmt_each_if(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_each_if_keyword, stmt_each_if_keyword(a, 0), held(a), stmt_each_if_keyword(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_for, stmt_for(a, 0), held(a), stmt_for(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_semicolon, stmt_semicolon(a, 0), held(a), stmt_semicolon(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_two_on_line, stmt_two_on_line(a, 0), held(a), stmt_two_on_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_and, stmt_and(a, 0), held(a), stmt_and(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_piped, stmt_piped(a, 0), held(a), stmt_piped(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_try, stmt_try(a, 0), held(a), stmt_try(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:stmt_with, stmt_with(a, 0), held(a), stmt_with(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_last, value_last(a, 0), held(a), value_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_bound, value_bound(a, 0), held(a), value_bound(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_bound_lines, value_bound_lines(a, 0), held(a), value_bound_lines(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_inspect, value_inspect(a, 0), held(a), value_inspect(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_tuple, value_tuple(a, 0), held(a), value_tuple(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_list, value_list(a, 0), held(a), value_list(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_compared, value_compared(a, 0), held(a), value_compared(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_if_lines_last, value_if_lines_last(a, 0), held(a), value_if_lines_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_if_lines_bound, value_if_lines_bound(a, 0), held(a), value_if_lines_bound(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_if_one_line_last, value_if_one_line_last(a, 0), held(a), value_if_one_line_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_if_keyword_last, value_if_keyword_last(a, 0), held(a), value_if_keyword_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_if_no_else_last, value_if_no_else_last(a, 0), held(a), value_if_no_else_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_if_no_else_keyword, value_if_no_else_keyword(a, 0), held(a), value_if_no_else_keyword(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_case_lines_last, value_case_lines_last(a, 0), held(a), value_case_lines_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_case_arm_below_last, value_case_arm_below_last(a, 0), held(a), value_case_arm_below_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_case_bound, value_case_bound(a, 0), held(a), value_case_bound(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_cond_last, value_cond_last(a, 0), held(a), value_cond_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_fn_lines, value_fn_lines(a, 0), held(a), value_fn_lines(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_fn_one_line, value_fn_one_line(a, 0), held(a), value_fn_one_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_map_lines, value_map_lines(a, 0), held(a), value_map_lines(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_map_one_line, value_map_one_line(a, 0), held(a), value_map_one_line(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_piped_last, value_piped_last(a, 0), held(a), value_piped_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_piped_on, value_piped_on(a, 0), held(a), value_piped_on(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_try_last, value_try_last(a, 0), held(a), value_try_last(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_block_bound, value_block_bound(a, 0), held(a), value_block_bound(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_after_statement, value_after_statement(a, 0), held(a), value_after_statement(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_for, value_for(a, 0), held(a), value_for(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_timeout, value_timeout(a, 0), held(a), value_timeout(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_helper, value_helper(a, 0), held(a), value_helper(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_helper_keyword, value_helper_keyword(a, 0), held(a), value_helper_keyword(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_interpolated, value_interpolated(a, 0), held(a), value_interpolated(b, 1), held(b)})
    a = fresh()
    b = fresh()
    IO.inspect({:value_and_last, value_and_last(a, 0), held(a), value_and_last(b, 1), held(b)})
  end
end

Main.main()
