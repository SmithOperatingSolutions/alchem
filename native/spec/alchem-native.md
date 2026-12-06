# Native functions

A program calls the functions of a library written in C, or in anything
else that keeps the C calling convention, the way an Elixir program calls a
NIF's: the module is written as Elixir writes one, and the library against
`nif/alchem_nif.h`. `harness/native_functions.py` builds
`tests/native/conform.c` with the system's C compiler and holds
`alchem conform.exs` to what Elixir prints for the same script with the same
source built for the BEAM.

Linux x86-64 with glibc so far. On the other systems a program that loads a
library is refused when it is built.

## The module

```elixir
defmodule Adder do
  @on_load :load

  def load do
    :erlang.load_nif(~c"./adder", 0)
  end

  @spec add(integer, integer) :: integer
  def add(_a, _b), do: :erlang.nif_error(:nif_not_loaded)
end
```

- `:erlang.load_nif(path, info)` loads the library at `path` with the
  system's suffix (`.so`) and gives `:ok`. The path is a string or a
  `~c` charlist.
- A native function is a `@spec` with, after it, a `def` of the same name
  whose body is `:erlang.nif_error(reason)`, on its line or in a `do` block
  of one line. The `@spec` is the function's type: there is nothing to infer
  one from.
- `@on_load` names the function that loads the library.

The types a `@spec` may write, and what the library's function takes and
gives for each:

| `@spec` | Letter | C |
| --- | --- | --- |
| `integer`, `non_neg_integer`, `pos_integer`, `neg_integer` | `i` | `int64_t` |
| `float` | `f` | `double` |
| `boolean` | `b` | `bool` |
| `binary`, `String.t()` | `s` | `const alchem_binary *`; as the result `alchem_binary *` |
| `:ok`, as the result only | `v` | `void` |

A function takes at most five arguments that are not floats, and eight
floats. A `@spec` with another type leaves the lines as they were, and the
program is refused at the `@spec`.

## The library

```c
#include "alchem_nif.h"

static int64_t add(alchem_env *env, int64_t a, int64_t b) { return a + b; }

static const alchem_nif_entry entries[] = {
    {"add", "ii:i", add},
};
ALCHEM_NIF_INIT(Elixir.Adder, entries)
```

Every function takes an `alchem_env *` first. An entry is the function's
name in the module, its types (a letter for each argument, a colon, one for
the result) and the function. The types are compared with the `@spec` when
the function is first called, and a function declared otherwise fails there
with both, so that a program and a library that disagree do not run.

- `alchem_new_binary(env, size)` and `alchem_make_binary(env, data, size)`
  make the binary a function returns; `alchem_alloc(env, size)` gives room
  that lasts until the program has taken the result. The first megabyte of a
  call comes from room the program keeps, more from `malloc`, given back
  before the next call.
- An argument's bytes are the program's: a function must not write them or
  keep their address.
- `alchem_raise(env, message)` makes the call fail in the program, as
  `enif_raise_exception` does: `Erlang error: "message"`.

Built with `ALCHEM_NIF_BEAM` defined (and `erl_nif.h` on the include path),
the same source is a NIF library of the BEAM that Elixir loads with the
same module: each function is called through one that reads its arguments
from the BEAM's terms by the entry's types. A library is then written once
for both, and Elixir is what its tests compare with. For Linux and macOS,
at most 64 functions.

## The program

A program that calls `:erlang.load_nif` is a dynamically linked executable:
it needs the system's loader and C library where it runs, which a program
without native functions does not. `alchem` adds two pages to the image the
compiler made, which stays where it was (`native_linked`, `tools/alchem.alc`):

| Address | What |
| --- | --- |
| `0x3FE000` | Read only: the program headers (`PT_PHDR`, `PT_INTERP`, the loads, `PT_DYNAMIC`), the loader's path, the names `libc.so.6`, `libdl.so.2`, `dlopen`, `dlsym`, `dlerror`, their symbols, an empty hash table and three relocations |
| `0x3FF000` | Read-write: the three words the loader binds to `dlopen`, `dlsym` and `dlerror`, the dynamic section at `0x100`, and the library's words from `0x800` |

The loader maps the C library, binds the three words and starts the program
at its own entry, as before.

The words from `0x3FF800` (`library/Kernel.alc`, `_nif_`): `0x800` the top
of the stack native code runs on (8 MB, mapped at the first load), `0x808`
the table of the functions loaded (the module, the name, the types and the
address of each), `0x810` how many, `0x818` the room of a call's result,
`0x900` the eight floats a call is given and `0x940` the one it gives,
`0x980` the binaries a call is given, `0xA00` the `alchem_env`.

`Sys.native(address, a, b, c, d, e, f)` (`native-system.alc`) is the call:
the arguments in RDI, RSI, RDX, RCX, R8 and R9, XMM0 to XMM7 loaded from
`0x3FF900`, the stack pointer changed to the word at `0x3FF800` and kept
there twice, which leaves it a multiple of 16; after the call it is
restored and XMM0 stored at `0x3FF940`. A program's processes are
coroutines with small stacks, which a C function would run off.

The front end writes the module before it is checked
(`AlchemModules.native_text`): `@on_load` leaves an empty line,
`:erlang.load_nif(` becomes `Kernel._nif_load(`, and a `@spec` with its stub
becomes one `def` with the types of the `@spec`, whose body finds the
function (`Kernel._nif_fn`, which runs the `@on_load` function when the
module's functions are not loaded yet), gives it its arguments
(`Kernel._nif_call0` to `5`) and reads what it gave. Every line stays where
it was.

## Where it differs from Elixir

- **The `@on_load` function runs at the first call of a native function**,
  not when the module is defined. A program sees the difference only where
  the function does something else than load the library.
- **A library that cannot be loaded fails the program** with the loader's
  reason where `:erlang.load_nif` stands. Elixir's gives
  `{:error, {:load_failed, text}}`, and the module is then not loaded.
- **A library is written against `alchem_nif.h`**, not `erl_nif.h`: a
  function takes C values of the types its `@spec` writes, where a NIF of
  the BEAM takes terms of any type. An existing NIF library is ported, and
  the same source then serves both.
- **A native function runs to its end before any process goes on.** A
  program is one thread; there are no dirty schedulers.
- Not yet: lists, tuples, maps and atoms as arguments or results, resources
  (memory a library owns that the program holds), more than five arguments
  that are not floats, and the other systems.
