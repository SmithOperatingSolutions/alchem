# A window of Windows' own, whose window procedure is the program's: Windows
# calls it while the program is in CreateWindowExW, DispatchMessageW and
# DestroyWindow, which it calls from inside the procedure
# (spec/alchem-native.md, "Callbacks"). Windows only.
defmodule Win do
  use NIF, windows: "user32.dll"

  @native "RegisterClassW"
  @spec register_class(binary) :: NIF.u16()
  def register_class(_class), do: NIF.error(:nif_not_loaded)

  @native "CreateWindowExW"
  @spec create(NIF.u32(), NIF.wide(), NIF.wide(), NIF.u32(), NIF.i32(), NIF.i32(), NIF.i32(), NIF.i32(), NIF.pointer(), NIF.pointer(), NIF.pointer(), NIF.pointer()) :: NIF.pointer()
  def create(_ex, _class, _title, _style, _x, _y, _w, _h, _parent, _menu, _instance, _param), do: NIF.error(:nif_not_loaded)

  @native "DefWindowProcW"
  @spec default(NIF.pointer(), NIF.u32(), NIF.pointer(), NIF.pointer()) :: NIF.pointer()
  def default(_window, _message, _w, _l), do: NIF.error(:nif_not_loaded)

  @native "PostMessageW"
  @spec post(NIF.pointer(), NIF.u32(), NIF.pointer(), NIF.pointer()) :: NIF.i32()
  def post(_window, _message, _w, _l), do: NIF.error(:nif_not_loaded)

  @native "GetMessageW"
  @spec get_message(NIF.buffer(), NIF.pointer(), NIF.u32(), NIF.u32()) :: NIF.i32()
  def get_message(_message, _window, _first, _last), do: NIF.error(:nif_not_loaded)

  @native "DispatchMessageW"
  @spec dispatch(NIF.buffer()) :: NIF.pointer()
  def dispatch(_message), do: NIF.error(:nif_not_loaded)

  @native "DestroyWindow"
  @spec destroy(NIF.pointer()) :: NIF.i32()
  def destroy(_window), do: NIF.error(:nif_not_loaded)

  @native "PostQuitMessage"
  @spec quit(NIF.i32()) :: :ok
  def quit(_code), do: NIF.error(:nif_not_loaded)

  @spec procedure(NIF.pointer(), NIF.u32(), NIF.pointer(), NIF.pointer()) :: NIF.pointer()
  def procedure(window, message, w, l) do
    cond do
      message == 1 ->
        IO.puts("WM_CREATE")
        0
      message == 16 ->
        IO.puts("WM_CLOSE")
        destroy(window)
        0
      message == 2 ->
        IO.puts("WM_DESTROY")
        quit(3)
        0
      true -> default(window, message, w, l)
    end
  end
end

defmodule Kernel32 do
  use NIF, windows: "kernel32.dll"

  @native "GetModuleHandleW"
  @spec module_handle(NIF.pointer()) :: NIF.pointer()
  def module_handle(_name), do: NIF.error(:nif_not_loaded)
end

defmodule Main do
  def loop(message, n) do
    got = Win.get_message(message, 0, 0, 0)
    if got > 0 do
      Win.dispatch(message)
      loop(message, n + 1)
    else
      <<_::binary-size(16), code::little-64, _::binary>> = NIF.read(message)
      {got, code}
    end
  end

  def main do
    instance = Kernel32.module_handle(0)
    name = NIF.wide_buffer("AlchemWindow")
    procedure = NIF.callback(&Win.procedure/4)
    class = <<0::little-32, 0::32, procedure::little-64, 0::little-32, 0::little-32, instance::little-64,
              0::64, 0::64, 0::64, 0::64, NIF.address(name)::little-64>>
    IO.inspect(Win.register_class(class) != 0)
    window = Win.create(0, "AlchemWindow", "Alchem", 13_565_952, 0, 0, 200, 100, 0, 0, instance, 0)
    IO.inspect(window != 0)
    Win.post(window, 16, 0, 0)
    IO.inspect(loop(NIF.buffer(48), 0))
  end
end
