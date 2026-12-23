"""Whole modules as mix format writes them, for the formatter's checks
(harness/check_format.py): the shapes real files have between their
functions, which no list of expressions holds.

alchem fmt keeps every declaration and every comment of a module where it was
written, with the spelling it had. Each of SHAPES is its own answer: fmt
leaves it as it is to the byte, as a script and as a .alc file, and so does
mix format (scripts/nested-forms.exs says "mix").
"""

SHAPES = {
    'header': '''\
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: 2026 Someone

defmodule Shapes.Header do
  @moduledoc false

  use GenServer

  import Bitwise
  alias Shapes.{First, Second}
  require Logger
  alias Shapes.Third, as: T

  @limit 3
  @names [:a, :b]

  def limit(), do: @limit
  def names(), do: @names
end
''',
    'use_before_the_doc': '''\
defmodule Shapes.Task do
  use Mix.Task

  import Shapes.Helpers, only: [format: 1, status: 1]

  @shortdoc "Lists what there is"
  @recursive true

  @moduledoc """
  Lists what there is.

      mix shapes.list
  """

  @switches [all: :boolean, force: :boolean]

  @impl true
  def run(args) do
    format(args)
  end
end
''',
    'attributes': '''\
defmodule Shapes.Attributes do
  @moduledoc "One \\d and \\\\d and \\"quotes\\"."

  @doc false
  @deprecated "Use g/1 instead"
  def f(x), do: g(x)

  @spec g(integer) :: integer
  @doc """
  Doubles.
  """
  def g(x), do: x * 2

  @doc "Three times."
  @spec h(integer) :: integer
  def h(x) when x > 0 do
    x * 3
  end

  def h(x), do: x

  # The next one has no doc.
  @spec i(integer, integer) :: integer
  def i(x, y), do: x + y

  @default 7
  def j(x \\\\ @default), do: x
  @other 8
  def k(x), do: x + @other
end
''',
    'comments': '''\
# Before it all.

# And once more.
defmodule Shapes.Comments do
  # Above an attribute.
  @a 1

  ## Section

  # Above a function,
  # on two lines.
  def f(x) do
    # Within it.
    x + @a
  end

  # Alone.

  def g(x), do: x
  # Right below.
  def h(x), do: x

  # Before the end.
end

# After it all.
''',
    'types': '''\
defmodule Shapes.Types do
  @type name :: String.t()
  @type size :: integer

  defstruct [:name, size: 0]

  def new(name), do: %__MODULE__{name: name}

  @typedoc "Which way."
  @type way :: :left | :right

  @spec turn(way) :: way
  def turn(:left), do: :right
  def turn(:right), do: :left

  @opaque inner :: {:ok, integer}

  def last(), do: :ok
end
''',
    'nested': '''\
defmodule Shapes.Outer do
  @moduledoc false

  defmodule Inner do
    @moduledoc false
    alias Shapes.Types

    # A comment of the inner one.
    def f(x), do: x
  end

  alias Shapes.Outer.Inner

  def f(x), do: Inner.f(x)

  defmodule Last do
    use GenServer
    @limit 2
    def init(x), do: {:ok, x + @limit}
  end
end
''',
    'tests': '''\
defmodule Shapes.CaseTest do
  use ExUnit.Case, async: true

  import ExUnit.CaptureIO
  @moduletag :capture_log
  @moduletag timeout: 5000

  setup do
    :ok
  end

  # The slow one.
  @tag :slow
  @tag timeout: 100, kind: "a"
  test "adds" do
    assert 1 + 1 == 2
  end

  test "takes away" do
    assert 2 - 1 == 1
  end

  describe "a group" do
    # Of two.
    setup do
      :ok
    end

    @tag :first
    test "of one" do
      assert_receive {:done, _}
    end

    @tag "second"
    test "of the other" do
      assert_raise ArgumentError, fn -> raise ArgumentError end
      send(self(), {:done, 1})
      IO.inspect(assert_receive({:done, _}, 100))
      assert elem(assert_received({:done, _}), 1) == 1
      n = {refute_receive({:gone, _}, 10), [refute_received(:gone)]}
      assert n == {false, [false]}
    end
  end

  defp helper(x), do: x
end
''',
    'layouts': '''\
defmodule Shapes.Layouts do
  def heads(args, name) do
    if "--listeners-of-the-program" in args or
         ("--no-listeners" not in args and "--no-check-at-all" not in args) do
      Mix.raise("""
      Unused in #{name}:

      #{Enum.map_join(args, "\\n", fn arg -> "  * " <> arg end)}
      """)
    end

    for app <- applications(name),
        # Quick, and first.
        is_nil(spec(app, :vsn)),
        :code.lib_dir(app) == {:error, :bad_name} do
      app
    end
  end

  def values(args) do
    first =
      args

    text = """
    one
    """

    Enum.each(args, & &1.clean())

    Shapes.shell().error(
      "a line that is as long as the ones a program has to say to the one that reads them all day"
    )

    Shapes.each(args, first, text, fn arg ->
      # What is within it may be too long for its line, and the head stays where it is.
      Shapes.shell().info("""
      a text that no bracket of the call around it makes any shorter, whose line is over the hundred
      """)

      arg
    end)
  end

  def text,
    do: """
    two
    """
end
''',
}


def cases():
    """The shapes, by name."""
    return {f'shape__{name}': text for name, text in SHAPES.items()}
