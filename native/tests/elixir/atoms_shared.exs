defmodule Atoms do
  def status(code) do
    case code do
      200 ->
        :ok
      404 ->
        :not_found
      _ ->
        :error
    end
  end

  def describe(:ok) do
    "fine"
  end

  def describe(other) do
    "problem: #{other}"
  end

  def main() do
    IO.puts(inspect(status(200)))
    IO.puts(describe(status(404)))
    IO.puts(inspect(({:ok, 1} == {:ok, 1})))
    counts = %{:red => 1, :blue => 2}
    IO.puts(inspect(Enum.sort(Map.to_list(Map.put(counts, :green, 3)))))
    options = [verbose: true, dry_run: false]
    IO.puts(inspect(options))
    IO.puts(inspect(Enum.sort([:pear, :apple])))
    result = case {:error, "boom"} do
      {:ok, value} ->
        value
      {:error, reason} ->
        ("failed: " <> reason)
      {_, _} ->
        "other"
    end
    IO.puts(result)
    send(self(), :ping)
    received = receive do
      m -> m
    after
      10 -> nil
    end
    IO.puts(inspect(received))
    IO.puts("#{inspect(Keyword.get(options, :verbose))} #{inspect(Keyword.put(options, :dry_run, true))} #{inspect(Enum.sort(Map.to_list(Map.new(options))))}")
    IO.puts("#{Atom.to_string(:done)} #{(String.to_atom("ok") == :ok)} #{(:a < :b)}")
  end
end

Atoms.main()
