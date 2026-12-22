defmodule TextsKept do
  @moduledoc "Text that reads as code is printed as it is written, in every kind of string."

  @doc ~S"""
  Says &IO.puts/1, & &1 and
  def f(x), do: x
  @spec f(integer) :: integer
  """
  def template(name) do
    """
    defmodule #{name} do
      import "nowhere.alc"
      @impl true
      @spec area(integer) :: integer
      def area(n), do: n * 2

      def main do
        IO.puts("made by #{Enum.map_join([1, 2], "-", & &1)}")
        refute_receive({:done, _}, 10)
        assert_received :done
      end
    end

    #{name}.main()
    """
  end

  def main() do
    # def g(x), do: &is_nil/1
    IO.puts("use &IO.puts/1 here, or &IO.write/1")
    IO.puts("use &is_nil/1, (& &1), &+/2 and &-/1")
    IO.puts("&match?({:ok, _}, &1)")
    IO.puts("a |> Kernel.==(b)")
    IO.puts("Enum.zip(a) |> Enum.map(&Tuple.to_list/1)")
    IO.puts("fn i -> if i > 2, do: i end)")
    IO.puts("{port, {:data, x}} and {p, {:exit_status, x}} Port.")
    IO.puts("def f(x), do: x")

    IO.puts(~S"""
    @spec f(integer) :: integer
    def f(x), do: &<>/2
    import Enum
    require Logger
    for name <- [First, Second] do
      defmodule name do
      end
    end
    """)

    IO.puts(~s"""
    @impl true
    def wait do #{inspect(Enum.map([1, 2], & &1))} end
    """)

    IO.puts(~S|def f(x), do: "#{x}"|)
    IO.puts(~S"Kernel._gets_file_line/2 and Kernel._unfetched/1")
    IO.puts(~s(Kernel._unfetched/1 is #{Enum.sum([1, 2])}))
    IO.inspect(~w(Kernel._gets_file/2))
    IO.inspect(~w(&is_nil/1 &IO.puts/1))
    IO.inspect(~c"&+/2")
    IO.inspect(%{"def f(x), do: x" => "& &1"})
    IO.puts("#{Enum.map_join([1, 2], ",", &(&1 + 1))} and &+/2 of #{Enum.reduce([1, 2], &+/2)}")
    IO.write(template("Made"))
    :ok
  end
end

TextsKept.main()
