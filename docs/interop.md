# `extern` is out of the language

`extern` gave an Alchem name to a Go function, method or type:

```elixir refused
defmodule Example do
  extern sqrt(value: float): float = "math.Sqrt"
  # refused: extern is no longer in the language: sqrt was bound to the Go function "math.Sqrt", and a program is not built with Go; use :math.sqrt(value)

  def main() do
    IO.inspect(sqrt(2.0))
  end
end
```

It could only mean something while a program was compiled to Go, as the first implementation compiled it. `alchem` compiles a program itself ([native/](../native/README.md)), with no Go to call, so `extern` and `extern type` are gone, and with them Go packages beside a program.

`alchem` refuses a program with an `extern`, at the declaration, and names the library function to use where there is one. An `extern type` is refused the same way: `Buffer named the Go type "*bytes.Buffer", and a program is not built with Go`.

## What to write instead

| Go function | Alchem |
| --- | --- |
| `strconv.Atoi` | `Integer.parse` |
| `strconv.ParseFloat` | `Float.parse` |
| `strconv.Itoa` | `Integer.to_string` |
| `os.LookupEnv`, `os.Getenv` | `System.get_env` |
| `os.Setenv` | `System.put_env` |
| `os.ReadFile`, `os.WriteFile` | `File.read`, `File.write` |
| `strings.ToUpper`, `strings.ToLower` | `String.upcase`, `String.downcase` |
| `strings.TrimSpace` | `String.trim` |
| `strings.Contains` | `String.contains?` |
| `strings.HasPrefix`, `strings.HasSuffix` | `String.starts_with?`, `String.ends_with?` |
| `strings.Split`, `strings.Join` | `String.split`, `Enum.join` |
| `strings.Repeat` | `String.duplicate` |
| `strings.ReplaceAll` | `String.replace` |
| `math.Sqrt` | `:math.sqrt(value)` |
| `math.Pow`, `math.Floor`, `math.Ceil`, `math.Abs` | `Float.pow`, `Float.floor`, `Float.ceil`, `abs` |

The [library reference](library-reference.md) has the rest: files, the environment, time, JSON, HTTP, TCP and TLS, cryptography, processes. A program that needs another program's work runs it with `System.cmd` or `Port`. What the library does not have is written in Alchem, in the program or in a [package](modules.md).

## Calling C

A program calls code in another language as an Elixir program does, through a module of native functions loaded with `NIF.load` (Erlang's `:erlang.load_nif`): the library is C, or anything with the C calling convention, written against `alchem_nif.h` (`native/nif/alchem_nif.h`). Each native function is a `@spec` with a `def` after it whose body is `NIF.error`.

A function of a library the system already has needs no C written. `use NIF` names the library for each system, `@native` names the C function, and the `@spec` writes C's types:

```elixir
defmodule C do
  use NIF, linux: "libc.so.6", macos: "/usr/lib/libSystem.B.dylib", windows: "msvcrt.dll"

  @native "abs"
  @spec absolute(NIF.i32()) :: NIF.i32()
  def absolute(_n), do: NIF.error(:nif_not_loaded)
end

defmodule Example do
  def main() do
    assert(C.absolute(-7) == 7)
  end
end
```

`alchem doc NIF` lists the functions, and [native/spec/alchem-native.md](../native/spec/alchem-native.md) has the types, callbacks and threads. On Linux, macOS and Windows.
