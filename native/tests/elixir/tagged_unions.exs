defmodule TaggedUnions do
  @moduledoc """
  Unions of atoms and tagged tuples declared with @type, as Elixir writes them.
  """

  @typedoc """
  What a counter is asked.
  """
  @type request :: :read | {:add, integer} | {:add, integer, String.t()} | :reset
  @type count :: integer()
  @typep shade ::
          :light
          | {:mixed, list(integer())}
          | {:named, String.t(), boolean}

  @spec handle(request, count) :: count
  def handle(:read, total) do
    total
  end

  def handle({:add, n}, total) do
    total + n
  end

  def handle({:add, n, _why}, total) do
    total + n
  end

  def handle(:reset, _total) do
    0
  end

  @spec parse(String.t()) :: request
  defp parse(text) do
    case Integer.parse(text) do
      {n, _} -> {:add, n}
      :error -> if text == "reset", do: :reset, else: :read
    end
  end

  @spec describe(shade) :: String.t()
  defp describe(shade) do
    case shade do
      :light -> "light"
      {:mixed, parts} -> "mixed of #{length(parts)}"
      {:named, name, true} -> "named #{name}"
      {:named, _, false} -> "unnamed"
    end
  end

  @spec fetch(boolean) :: {:ok, request} | {:error, String.t()}
  defp fetch(found) do
    if found do
      {:ok, {:add, 2, "found"}}
    else
      {:error, "missing"}
    end
  end

  def main() do
    asked = Enum.map(["3", "x", "reset"], &parse/1)
    IO.inspect(asked)
    IO.puts("total #{Enum.reduce(asked, 10, &handle/2)}")
    first = {:add, 1, "why"}
    IO.inspect(first)
    true = first == {:add, 1, "why"} and first != :read
    IO.inspect(fetch(true))
    IO.inspect(fetch(false))
    case fetch(true) do
      {:ok, {:add, n, why}} -> IO.puts("#{why} #{n}")
      {:ok, _} -> IO.puts("other")
      {:error, reason} -> IO.puts(reason)
    end
    shades = [:light, {:mixed, [1, 2]}, {:named, "sky", true}, {:named, "", false}]
    Enum.each(shades, fn shade -> IO.puts(describe(shade)) end)
    by_name = %{"a" => :read, "b" => {:add, 4}}
    IO.inspect(by_name)
    IO.puts(inspect({:add, 7}))
  end
end

TaggedUnions.main()
