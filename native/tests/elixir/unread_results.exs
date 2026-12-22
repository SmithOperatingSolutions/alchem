defmodule UnreadResults do
  @moduledoc "A function whose result no caller reads may end in values of any types."

  def countdown(n) do
    if n == 0 do
      {:done, n}
    else
      countdown(n - 1)
    end
  end

  def even(n), do: if(n == 0, do: File.write("/nope/x", "a"), else: odd(n - 1))
  def odd(n), do: if(n == 0, do: nil, else: even(n - 1))

  def outer(key) do
    IO.puts("outer " <> key)
    inner(key)
  end

  def inner(key) do
    case key do
      "a" -> Integer.parse("12x")
      _ -> IO.puts("inner " <> key)
    end
  end

  # What this one gives is read once, so it is kept.
  def read(key) do
    if key == "a", do: {:ok, key}, else: :error
  end

  def fails(key) do
    if key == "a" do
      raise "stopped"
    else
      Map.fetch(%{"a" => 1}, key)
    end
  end

  def go1(key) do
    if key == "a" do
      File.write("/nope/x", key)
    else
      nil
    end
  end

  def go2(key) do
    if key == "a" do
      Integer.parse(key)
    else
      String.length(key)
    end
  end

  def go3(key) do
    if key == "a" do
      Map.fetch(%{"a" => 1}, key)
    else
      IO.puts(key)
    end
  end

  def go4(key) do
    if key == "a" do
      Agent.start(fn -> key end)
    else
      Map.fetch(%{"a" => 1}, key)
    end
  end

  def go5(key) do
    if key == "a" do
      String.length(key)
    else
      nil
    end
  end

  def go6(key) do
    if key == "a" do
      IO.puts(key)
    else
      String.length(key)
    end
  end

  def go7(key) do
    if key == "a" do
      {:ok, key}
    else
      IO.puts(key)
    end
  end

  def go8(key) do
    if key == "a" do
      send(self(), {:x, key})
    else
      Map.fetch(%{"a" => 1}, key)
    end
  end

  def go9(key) do
    case key do
      "a" -> File.write("/nope/x", key)
      _ -> String.length(key)
    end
  end

  def go10(key) do
    case key do
      "a" -> Integer.parse(key)
      _ -> IO.puts(key)
    end
  end

  def go11(key) do
    case key do
      "a" -> Map.fetch(%{"a" => 1}, key)
      _ -> nil
    end
  end

  def go12(key) do
    case key do
      "a" -> Agent.start(fn -> key end)
      _ -> nil
    end
  end

  def go13(key) do
    case key do
      "a" -> String.length(key)
      _ -> nil
    end
  end

  def go14(key) do
    case key do
      "a" -> IO.puts(key)
      _ -> nil
    end
  end

  def go15(key) do
    case key do
      "a" -> {:ok, key}
      _ -> Map.fetch(%{"a" => 1}, key)
    end
  end

  def go16(key) do
    case key do
      "a" -> send(self(), {:x, key})
      _ -> nil
    end
  end

  def go17(key) do
    cond do
      key == "a" -> File.write("/nope/x", key)
      true -> IO.puts(key)
    end
  end

  def go18(key) do
    cond do
      key == "a" -> Integer.parse(key)
      true -> Map.fetch(%{"a" => 1}, key)
    end
  end

  def go19(key) do
    cond do
      key == "a" -> Map.fetch(%{"a" => 1}, key)
      true -> nil
    end
  end

  def go20(key) do
    cond do
      key == "a" -> Agent.start(fn -> key end)
      true -> String.length(key)
    end
  end

  def go21(key) do
    cond do
      key == "a" -> String.length(key)
      true -> IO.puts(key)
    end
  end

  def go22(key) do
    cond do
      key == "a" -> IO.puts(key)
      true -> Map.fetch(%{"a" => 1}, key)
    end
  end

  def go23(key) do
    cond do
      key == "a" -> {:ok, key}
      true -> nil
    end
  end

  def go24(key) do
    cond do
      key == "a" -> send(self(), {:x, key})
      true -> String.length(key)
    end
  end

  def go25(key) do
    with "a" <- key do
      File.write("/nope/x", key)
    else
      _ -> Map.fetch(%{"a" => 1}, key)
    end
  end

  def go26(key) do
    with "a" <- key do
      Integer.parse(key)
    else
      _ -> nil
    end
  end

  def go27(key) do
    with "a" <- key do
      Map.fetch(%{"a" => 1}, key)
    else
      _ -> String.length(key)
    end
  end

  def go28(key) do
    with "a" <- key do
      Agent.start(fn -> key end)
    else
      _ -> IO.puts(key)
    end
  end

  def go29(key) do
    with "a" <- key do
      String.length(key)
    else
      _ -> Map.fetch(%{"a" => 1}, key)
    end
  end

  def go30(key) do
    with "a" <- key do
      IO.puts(key)
    else
      _ -> nil
    end
  end

  def go31(key) do
    with "a" <- key do
      {:ok, key}
    else
      _ -> String.length(key)
    end
  end

  def go32(key) do
    with "a" <- key do
      send(self(), {:x, key})
    else
      _ -> IO.puts(key)
    end
  end

  def go33(key) do
    try do
      File.write("/nope/x", key)
    rescue
      _ -> nil
    end
  end

  def go34(key) do
    try do
      Integer.parse(key)
    rescue
      _ -> String.length(key)
    end
  end

  def go35(key) do
    try do
      Map.fetch(%{"a" => 1}, key)
    rescue
      _ -> IO.puts(key)
    end
  end

  def go36(key) do
    try do
      Agent.start(fn -> key end)
    rescue
      _ -> Map.fetch(%{"a" => 1}, key)
    end
  end

  def go37(key) do
    try do
      String.length(key)
    rescue
      _ -> nil
    end
  end

  def go38(key) do
    try do
      IO.puts(key)
    rescue
      _ -> String.length(key)
    end
  end

  def go39(key) do
    try do
      {:ok, key}
    rescue
      _ -> IO.puts(key)
    end
  end

  def go40(key) do
    try do
      send(self(), {:x, key})
    rescue
      _ -> Map.fetch(%{"a" => 1}, key)
    end
  end

  def main() do
    countdown(1_000_000)
    even(3001)
    outer("a")
    outer("b")
    Enum.each(["a", "b"], fn key -> inner(key) end)
    read("b")
    IO.inspect(read("a"))
    IO.inspect(read("b"))

    try do
      fails("b")
      fails("a")
    rescue
      e -> IO.puts(Exception.message(e))
    end

    Enum.each(["a", "b"], fn key ->
      go1(key)
      go2(key)
      go3(key)
      go4(key)
      go5(key)
      go6(key)
      go7(key)
      go8(key)
      go9(key)
      go10(key)
      go11(key)
      go12(key)
      go13(key)
      go14(key)
      go15(key)
      go16(key)
      go17(key)
      go18(key)
      go19(key)
      go20(key)
      go21(key)
      go22(key)
      go23(key)
      go24(key)
      go25(key)
      go26(key)
      go27(key)
      go28(key)
      go29(key)
      go30(key)
      go31(key)
      go32(key)
      go33(key)
      go34(key)
      go35(key)
      go36(key)
      go37(key)
      go38(key)
      go39(key)
      go40(key)
    end)

    :ok
  end
end

UnreadResults.main()
