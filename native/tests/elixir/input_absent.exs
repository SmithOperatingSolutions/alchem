defmodule InputAbsent do
  defp check(true), do: :ok
  defp check(false), do: raise("assertion failed")

  def main() do
    check(System.argv() == [])
    check(IO.read(:line) == :eof)
    check(IO.read(:eof) == :eof)
    check(unreadable("no-such-file-for-this-fixture.txt"))
    check(unreadable("."))
    IO.puts("no input")
  end

  def unreadable(path) do
    case File.read(path) do
      {:ok, _} -> false
      {:error, _} -> true
    end
  end
end

InputAbsent.main()
