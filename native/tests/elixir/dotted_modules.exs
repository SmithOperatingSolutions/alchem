defmodule Tui.Canvas do
  defstruct width: 80, height: 24

  def width(), do: 80

  def area(c), do: c.width * c.height

  def name(), do: __MODULE__
end

defmodule Tui.Widgets.Label do

  def render(text), do: String.pad_trailing(text, Tui.Canvas.width() - 70) <> "|"
end

defmodule Main do
  alias Tui.Canvas
  alias Tui.Widgets.Label, as: L

  def main() do
    IO.puts(Tui.Canvas.width())
    IO.puts(Canvas.width())
    c = %Tui.Canvas{height: 10}
    IO.inspect(c)
    IO.puts(Canvas.area(c))
    IO.puts(Tui.Canvas.area(%Canvas{}))
    IO.inspect(Canvas.name())
    IO.inspect(Tui.Canvas)
    IO.puts(L.render("hi"))
    IO.puts(Tui.Widgets.Label.render("ok"))
  end
end

Main.main()
