defmodule UnreadValues do
  @moduledoc "A function whose result nothing reads may end in values of any types: #609."

  def registered() do
    started = Registry.start_link(keys: :duplicate, name: UnreadNames)
    IO.inspect(elem(started, 0))

    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        Registry.register(UnreadNames, key, 1)
      end
    end)

    IO.puts(Integer.to_string(Registry.count(UnreadNames)))
  end

  def short() do
    Enum.each(["a", "b"], fn key -> if key == "a", do: File.write("/nope/x", "a") end)
    Enum.each(["a", "b"], fn key -> unless key == "a", do: Integer.parse(key) end)

    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> if String.length(key) == 1, do: nil
        _ -> String.length(key)
      end
    end)

    Enum.each(["a", "b"], fn key ->
      x = if key == "a", do: 1
      IO.inspect(x)
      if key == "a", do: {:kept, x}
    end)
  end

  def each1() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        File.write("/nope/x", key)
      else
        nil
      end
    end)
  end

  def each2() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        Integer.parse(key)
      else
        String.length(key)
      end
    end)
  end

  def each3() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        Map.fetch(%{"a" => 1}, key)
      else
        IO.puts(key)
      end
    end)
  end

  def each4() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        Agent.start(fn -> key end)
      else
        Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each5() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        Map.get(%{"a" => 1}, key)
      else
        nil
      end
    end)
  end

  def each6() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        String.length(key)
      else
        nil
      end
    end)
  end

  def each7() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        IO.puts(key)
      else
        nil
      end
    end)
  end

  def each8() do
    Enum.each(["a", "b"], fn key ->
      if key == "a" do
        {:ok, key}
      else
        Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each9() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> File.write("/nope/x", key)
        _ -> String.length(key)
      end
    end)
  end

  def each10() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> Integer.parse(key)
        _ -> IO.puts(key)
      end
    end)
  end

  def each11() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> Map.fetch(%{"a" => 1}, key)
        _ -> nil
      end
    end)
  end

  def each12() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> Agent.start(fn -> key end)
        _ -> nil
      end
    end)
  end

  def each13() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> Map.get(%{"a" => 1}, key)
        _ -> String.length(key)
      end
    end)
  end

  def each14() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> String.length(key)
        _ -> IO.puts(key)
      end
    end)
  end

  def each15() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> IO.puts(key)
        _ -> Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each16() do
    Enum.each(["a", "b"], fn key ->
      case key do
        "a" -> {:ok, key}
        _ -> nil
      end
    end)
  end

  def each17() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> File.write("/nope/x", key)
        true -> IO.puts(key)
      end
    end)
  end

  def each18() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> Integer.parse(key)
        true -> Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each19() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> Map.fetch(%{"a" => 1}, key)
        true -> nil
      end
    end)
  end

  def each20() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> Agent.start(fn -> key end)
        true -> String.length(key)
      end
    end)
  end

  def each21() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> Map.get(%{"a" => 1}, key)
        true -> IO.puts(key)
      end
    end)
  end

  def each22() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> String.length(key)
        true -> Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each23() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> IO.puts(key)
        true -> nil
      end
    end)
  end

  def each24() do
    Enum.each(["a", "b"], fn key ->
      cond do
        key == "a" -> {:ok, key}
        true -> String.length(key)
      end
    end)
  end

  def each25() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        File.write("/nope/x", key)
      else
        _ -> Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each26() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        Integer.parse(key)
      else
        _ -> nil
      end
    end)
  end

  def each27() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        Map.fetch(%{"a" => 1}, key)
      else
        _ -> String.length(key)
      end
    end)
  end

  def each28() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        Agent.start(fn -> key end)
      else
        _ -> IO.puts(key)
      end
    end)
  end

  def each29() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        Map.get(%{"a" => 1}, key)
      else
        _ -> Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each30() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        String.length(key)
      else
        _ -> nil
      end
    end)
  end

  def each31() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        IO.puts(key)
      else
        _ -> String.length(key)
      end
    end)
  end

  def each32() do
    Enum.each(["a", "b"], fn key ->
      with "a" <- key do
        {:ok, key}
      else
        _ -> IO.puts(key)
      end
    end)
  end

  def each33() do
    Enum.each(["a", "b"], fn key ->
      try do
        File.write("/nope/x", key)
      rescue
        _ -> nil
      end
    end)
  end

  def each34() do
    Enum.each(["a", "b"], fn key ->
      try do
        Integer.parse(key)
      rescue
        _ -> String.length(key)
      end
    end)
  end

  def each35() do
    Enum.each(["a", "b"], fn key ->
      try do
        Map.fetch(%{"a" => 1}, key)
      rescue
        _ -> IO.puts(key)
      end
    end)
  end

  def each36() do
    Enum.each(["a", "b"], fn key ->
      try do
        Agent.start(fn -> key end)
      rescue
        _ -> Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def each37() do
    Enum.each(["a", "b"], fn key ->
      try do
        Map.get(%{"a" => 1}, key)
      rescue
        _ -> nil
      end
    end)
  end

  def each38() do
    Enum.each(["a", "b"], fn key ->
      try do
        String.length(key)
      rescue
        _ -> nil
      end
    end)
  end

  def each39() do
    Enum.each(["a", "b"], fn key ->
      try do
        IO.puts(key)
      rescue
        _ -> nil
      end
    end)
  end

  def each40() do
    Enum.each(["a", "b"], fn key ->
      try do
        {:ok, key}
      rescue
        _ -> Map.fetch(%{"a" => 1}, key)
      end
    end)
  end

  def main() do
    registered()
    short()
    each1()
    each2()
    each3()
    each4()
    each5()
    each6()
    each7()
    each8()
    each9()
    each10()
    each11()
    each12()
    each13()
    each14()
    each15()
    each16()
    each17()
    each18()
    each19()
    each20()
    each21()
    each22()
    each23()
    each24()
    each25()
    each26()
    each27()
    each28()
    each29()
    each30()
    each31()
    each32()
    each33()
    each34()
    each35()
    each36()
    each37()
    each38()
    each39()
    each40()
    :ok
  end
end

UnreadValues.main()
