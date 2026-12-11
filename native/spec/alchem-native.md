# Native functions

A program calls the functions of a library written in C, or in anything
else that keeps the C calling convention, the way an Elixir program calls a
NIF's: the module is written as Elixir writes one, and the library against
`nif/alchem_nif.h`. `harness/native_functions.py` builds
`tests/native/conform.c` with the system's C compiler and holds
`alchem conform.exs` to what Elixir prints for the same script with the same
source built for the BEAM.

Every system a program is built for: Linux on x86-64 and ARM64 (with
glibc), macOS on ARM64 and Windows on x64. `harness/arm64_native_functions.py`
is the same gate on an ARM64 machine, `scripts/verify-darwin.py` runs
`native_functions` on macOS, and the Windows job of CI builds the
conformance library as a DLL with the runner's C compiler and holds
`alchem.exe conform.exs` to the same lines.

## The module

```elixir
defmodule Adder do
  @on_load :load

  def load do
    NIF.load("./adder")
  end

  @spec add(integer, integer) :: integer
  def add(_a, _b), do: NIF.error(:nif_not_loaded)
end
```

- `NIF.load(path)` loads the library at `path` with the system's suffix
  (`.so`) and gives `:ok`, or as Erlang's `{:error, {:load_failed, text}}`
  where it cannot be loaded and `{:error, {:bad_lib, text}}` where it was
  not made with `alchem_nif.h` (`Binary.nif_loaded`). A native function of
  a module whose library did not load fails when it is called, with the
  text.
- A native function is a `@spec` with, after it, a `def` of the same name
  whose body is `NIF.error(reason)`, on its line or in a `do` block of one
  line. The `@spec` is the function's type: there is nothing to infer one
  from.
- `@on_load` names the function that loads the library.

`NIF` is a module of the library (`library/NIF.alc`). Erlang's functions are
its: `:erlang.load_nif(path, 0)` is `NIF.load(path, 0)`, whose second
argument is passed over, and `:erlang.nif_error(reason)` is
`NIF.error(reason)` (`AlchemParse.erlang_alias`), with the path a string or
a `~c` charlist. So a module of native functions written for Elixir is
taken as it is, and `tests/native/conform.exs` is written so, for Elixir to
run it. An Elixir program that writes `NIF` needs a module of that name
with the two functions.

The types a `@spec` may write, and what the library's function takes and
gives for each:

| `@spec` | Letters | C |
| --- | --- | --- |
| `integer`, `non_neg_integer`, `pos_integer`, `neg_integer` | `i` | `int64_t` |
| `float` | `f` | `double` |
| `boolean` | `b` | `bool` |
| `binary`, `String.t()` | `s` | `const alchem_binary *`; as the result `alchem_binary *` |
| `atom`, `module()` | `a` | `const alchem_binary *`, the atom's name |
| `[t]`, `list(t)` | `[t]` | `const alchem_list *`; as the result `alchem_list *` |
| `{t, u}` | `{tu}` | `const alchem_list *`, an item for each element |
| `%{k => v}`, with `optional(k)` or `required(k)` | `%{kv}` | `const alchem_map *`; as the result `alchem_map *` |
| `reference()` | `r` | `void *`, a resource's data |
| `:ok`, as the result only | `v` | `void` |

Inside a list, a tuple or a map each value is an `alchem_item`, one word
read as its type says (`.i`, `.f`, `.s`, `.l`, `.m`; a boolean is 0 or 1 in
`.i`), so `[{atom, [integer]}]` is `[{a[i]}]` and its items' `.l` are
tuples whose second item's `.l` is a list of `.i`. A function takes at most
31 arguments, its `alchem_env` being the 32nd, eight of them floats at
most. With five that are not floats or fewer (a list, a tuple, a map, a
string or an atom is one), those go in the registers after the
`alchem_env` and the floats in theirs (`Kernel._nif_call0` to
`_nif_call5`); with more, every argument is a word in its order, placed as
a system's function's are (`Kernel._nif_callv`, "A system's libraries"),
so the ones past the registers go on the stack. On macOS such an argument
takes eight bytes, as there. `conform.c`'s `spread` takes twelve integers
and `many` twelve arguments of every kind. A `@spec` of a native function
that writes another type, or more arguments, is refused where it stands,
with the type:

```
adder.exs:8:3: the @spec of the native function add writes pid: a native function takes and gives integers, floats, booleans, binaries (String.t()), atoms, resources (reference()), and lists, tuples and maps of them, and may give :ok
```

A `@spec` that is not a native function's is refused as before.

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

- `alchem_new_binary(env, size)`, `alchem_make_binary(env, data, size)`
  and `alchem_make_string(env, text)` make a binary or an atom a function
  returns, `alchem_new_list(env, count)` a list or a tuple and
  `alchem_new_map(env, count)` a map, whose items it fills (a map's keys
  each once); `alchem_alloc(env, size)` gives room
  that lasts until the program has taken the result. The first megabyte of a
  call comes from room the program keeps, more from `malloc`, given back
  before the next call.
- An argument's bytes are the program's: a function must not write them or
  keep their address.
- A **resource** is memory a library owns that the program holds, Elixir's
  `reference()`: `alchem_new_resource(env, &type, size)` gives its data, zero,
  which the function fills and returns; `alchem_resource_of(data, &type)`
  gives it back where an argument is a resource of that type, NULL where it
  is not. A type is a name and a destructor:

  ```c
  static void closed(void *data) { fclose(*(FILE **)data); }
  static const alchem_resource_type file_type = {"file", closed};
  ```

  Once the program holds no value of the resource's, the destructor runs and
  the memory is given back. A resource made is returned, or it is never
  given back.
- `alchem_raise(env, message)` makes the call fail in the program, as
  `enif_raise_exception` does: `Erlang error: "message"`.

Built with `ALCHEM_NIF_BEAM` defined (and `erl_nif.h` on the include path),
the same source is a NIF library of the BEAM that Elixir loads with the
same module: each function is called through one that reads its arguments
from the BEAM's terms by the entry's types, lists, tuples and maps item by
item, and makes the BEAM's term of what it gives. A library is then written once
for both, and Elixir is what its tests compare with. For Linux and macOS,
at most 64 functions.

## The program

A program that calls `NIF.load` is a dynamically linked executable:
it needs the system's loader and C library where it runs, which a program
without native functions does not. `alchem` adds one segment to the image
the compiler made, which stays as it was (`native_linked`,
`tools/alchem.alc`): the program headers written again with the loader's
(`PT_PHDR`, `PT_INTERP`, `PT_DYNAMIC`), the loader's path, the names
`libc.so.6` and `libdl.so.2`, an empty symbol table with its hash table, and
the dynamic section, which names the two libraries and has a word for the
loader (`DT_DEBUG`). The segment is read and written, 64 KB after the image
in the file, as a system's pages may be that large, and as far from where
the program's first segment is loaded as it is from the start of the file:
a loader that takes the headers to stand at the first segment's address
plus their place in the file (QEMU's) finds them there too.

The loader maps the C library, writes where its record of what it mapped is
into the `DT_DEBUG` word and starts the program at its own entry, as before.
Nothing is bound for the program: it has no relocations. It finds `dlopen`,
`dlsym` and `dlerror` itself at the first load (`Kernel._nif_system`): the
auxiliary vector after the environment gives its program headers, those its
dynamic section where it was loaded, the `DT_DEBUG` word the chain of
libraries, and each library's `DT_GNU_HASH` table says whether it defines a
name and where. So nothing depends on where a program is loaded.

What a call needs is in a block of memory the library maps at the first
load and keeps in the word at 144 of its own (`Sys.state`;
`library/Kernel.alc`, `_nif_`): at 0 the six words a function is given, at
48 its eight floats, at 112 the float it gives, at 120 the top of the stack
native code runs on (8 MB), at 128 the table of the functions loaded (the
module, the name, the types and the address of each), at 136 how many, at
144 the room of a call's result, at 160 the binaries a call is given and at
256 the `alchem_env`.

`Sys.native(function, block)` (`native-system.alc`) is the call: RDI, RSI,
RDX, RCX, R8 and R9 are loaded from the block's first six words and XMM0 to
XMM7 from its floats, the stack pointer is changed to the word at 120 with
the old one and the block's address kept there, which leaves it a multiple
of 16; after the call it is restored and XMM0 stored at 112. A program's
processes are coroutines with small stacks, which a C function would run
off. Nothing in it is an address of the program's own, so that a system
that loads a program where it chooses can have the same.

On macOS a program is one dyld links already: `_dlopen`, `_dlsym` and
`_dlerror` are among the functions of libSystem it binds
(`DARWIN_IMPORTS`, scripts/x86-to-arm64.py), and `Sys.call(9003, which)`
gives where dyld bound the one asked for (0, 1, 2). On Linux 9003 is no
call (`-ENOSYS`), and the library looks in what the loader mapped instead
(`Kernel._nif_found`). A library is still named with `.so`, as Erlang names
one on macOS.

On Windows (spec/windows.md) a library is a DLL, named with `.dll` as
Erlang names one there, and 9003 gives functions of the layer's
(`nif_dlopen`, `nif_dlsym`, `nif_dlerror` in `spec/windows-layer.c`) that
are `LoadLibraryW` (the path in UTF-16, with backslashes), `GetProcAddress`
and the text `FormatMessageW` gives for what failed.

Where a program's code is not run as x86-64 Linux runs it, the call is the
system layer's: `Sys.native` is the system call of number 9001 with the
function and the block, and the routine every system call goes through
does the same with the registers of that system's convention. On ARM64
(`x86_native`, scripts/x86-to-arm64.py) X0 to X5 and D0 to D7 are loaded
from the block, and R11 to R15, which C does not keep there, are kept
around the call. On macOS (`xd_native`) the routine's frame keeps them
already, and X18, the system's, is left alone, as C leaves it.

On Windows a system call is an instruction that faults, and the layer's
handler makes the call (spec/windows.md). A native function is not run in
the handler: for 9001 it sets RCX to where the program goes on and RIP to
`nw_native` (`spec/windows-x86_64.s`), and the program runs on into it.
`nw_native` switches to the native stack, names it in the TEB for the
call, and calls with Windows' convention, which places each of the first
four arguments by its place, a float or not: the library writes the
arguments in the order of the function's types from 512 of the block, the
`alchem_env` first and a float as its bits (`Kernel._nif_ordered`), and
`nw_native` puts each of the first four both in RCX, RDX, R8 or R9 and in
XMM0 to XMM3, and the others on the stack above 32 bytes of room. It keeps
every register but RAX, RCX and R11, as a system call does, and goes on
where RCX says.

The front end writes the module before it is checked
(`AlchemModules.native_text`): `@on_load` leaves an empty line, and a
`@spec` with its stub becomes one `def` with the types of the `@spec`, whose
body finds the function (`Kernel._nif_fn`, which runs the `@on_load`
function when the module's functions are not loaded yet), gives it its
arguments (`Kernel._nif_call0` to `5`) and reads what it gave. Every line
stays where it was. `NIF.load` is the library's (`Kernel._nif_load`), and
`NIF.error` where it is not a stub's body fails with its reason.

## A system's libraries

A library that was not written for Alchem (`user32.dll`, libSystem, libc,
any C library) is called with no wrapper: the module names it for each
system with `use NIF`, and each function's `@spec` writes the C types.

```elixir
defmodule User32 do
  use NIF, windows: "user32.dll", macos: "/usr/lib/libSystem.B.dylib", linux: "libc.so.6"

  @native "MessageBoxW"
  @spec message_box(NIF.pointer(), NIF.wide(), NIF.wide(), NIF.u32()) :: NIF.i32()
  def message_box(_owner, _text, _caption, _flags), do: NIF.error(:nif_not_loaded)
end
```

- `use NIF` takes `linux:`, `macos:` and `windows:`, each a name the
  system's loader takes as it is (`dlopen`, `LoadLibraryW`): no suffix is
  added. A system it does not name fails at the first call.
- `@native "Symbol"` names the C function for the `@spec` that follows;
  without it the function's own name is.
- In a module that uses `NIF` every stub is such a function, and there is
  no `@on_load`: the library is loaded and the function found at its first
  call (`Kernel._nif_direct`), and kept.

| `@spec` | C | In the program |
| --- | --- | --- |
| `NIF.i8()` to `NIF.i64()`, `NIF.u8()` to `NIF.u64()`, `integer` | the integer of that width | `integer`; a result of fewer bits is its low bits, with or without the sign |
| `NIF.f32()`, `NIF.f64()`, `float` | `float`, `double` | `float` |
| `boolean` | C's `bool` (for Win32's `BOOL` write `NIF.i32()`) | `boolean` |
| `NIF.pointer()` | any pointer | `integer`, 0 for `NULL` |
| `NIF.cstring()` | `const char *`, UTF-8 with a zero byte | `String.t()`; a result is read up to its zero byte, `""` for `NULL` |
| `NIF.wide()` | `const wchar_t *` of Windows, UTF-16 | `String.t()`, both ways |
| `binary` | `const void *` to a copy of its bytes | an argument only: a struct the function reads |
| `NIF.buffer()` | `void *` to memory the function writes | a `NIF.Buffer`, an argument only |
| `:ok` | `void` | a result only |

A struct is a binary the program writes with Elixir's bit syntax and
passes as `binary`; one the function fills is a `NIF.buffer(size)`, read
afterwards with `NIF.read(buffer)`; a struct that points to memory the
program holds, such as a string, takes `NIF.address(buffer)` of a buffer
(`NIF.wide_buffer(text)` for a UTF-16 string), good while the program holds
the buffer. `NIF.bytes(address, count)` and
`NIF.string(address)` read memory a function gave the address of.
Structs passed by value, variadic functions (`printf`) and unions are not
taken. Nothing checks a declaration against the library: a wrong `@spec`
is a crash, as a wrong C prototype is.

The arguments are words in their order, a float as its bits (an `f32` as
its 32), with a letter for each saying whether it is a float
(`Kernel._nif_invoke`). The library places them as the system's
convention does: on Windows each by its place (`nw_native`), elsewhere the
others in the integer registers (six on x86-64, eight on ARM64, the last
two in X6 and X7 from 680 of the block), the floats in eight, and what is
left on the stack, in order (from 704, how many at 696), which each
system's `Sys.native` copies there. So `CreateWindowExW`'s twelve
arguments, and a function of nine floats, are taken on every system. An
argument on the stack takes a word of its own on x86-64, Windows and
Linux's ARM64; on macOS each takes its size at a place of that size, as
Apple's convention packs them (a `bool`, `i8` or `u8` one byte, an `i16`
or `u16` two, an `i32`, `u32` or `f32` four, any other eight;
`Kernel._nif_stacked`), so the letter of each argument says its size: `f`
a float of 64 bits, `g` one of 32, `1`, `2` and `4` an integer or boolean of
that many bytes, `i` any other word. A function of `alchem_nif.h` with
more than five arguments that are not floats is placed the same way, a
`boolean` as one byte.

`tests/native/direct.c` is plain C with no `alchem_nif.h`, and
`direct.exs` calls each of its functions: twelve integers, fifteen
arguments of mixed types, results of 8, 16 and 32 bits, floats of 32 bits,
C and UTF-16 strings, a struct read and one filled.

## Callbacks

A library calls the program back through a function pointer: a window
procedure, a comparator, a hook, a timer. In a module that uses `NIF`, a
`@spec` of C's types followed by a `def` whose body is the program's is
such a function, and `NIF.callback(&Module.name/arity)` is the pointer C
takes, from that module or any other:

```elixir
# libc.alc
defmodule LibC do
  use NIF, linux: "libc.so.6", macos: "/usr/lib/libSystem.B.dylib", windows: "msvcrt.dll"

  @spec qsort(NIF.buffer(), NIF.u64(), NIF.u64(), NIF.pointer()) :: :ok
  def qsort(_base, _count, _size, _compare), do: NIF.error(:nif_not_loaded)

  @spec compare(NIF.pointer(), NIF.pointer()) :: NIF.i32()
  def compare(a, b) do
    <<x::little-signed-32>> = NIF.bytes(a, 4)
    <<y::little-signed-32>> = NIF.bytes(b, 4)

    cond do
      x < y -> -1
      x > y -> 1
      true -> 0
    end
  end
end
```

```elixir
# main.alc
defmodule Main do
  import "libc.alc"

  def main() do
    numbers = NIF.buffer_from(<<3::little-32, 1::little-32, 2::little-32>>)
    LibC.qsort(numbers, 3, 4, NIF.callback(&LibC.compare/2))
    IO.inspect(NIF.read(numbers))
  end
end
```

`alchem run main.alc` prints the numbers sorted, `<<1, 0, 0, 0, 2, 0, 0, 0,
3, 0, 0, 0>>`. Within its own module's file `NIF.callback` makes the pointer
where it is written; elsewhere it calls a function the callback's module
has for it (`compare__callback2`, its name and arity), so that a module
need not know the C types of another's callback.

A callback takes and gives the types a function of a system's library
does, but `binary` and `NIF.buffer()`, and gives no string; at most six
arguments that are not floats and eight floats (on Windows ten arguments
in all). It is made at most 2008
times in a program.

**Synchronous**: C calls it on the program's thread while a native call is
going on (`qsort`, `DispatchMessageW` calling a window procedure). The
program runs it then, and C gets what it gives:

1. Each native call keeps a record in the block (from 1088, 96 bytes a
   call deep): the program's stack pointer and the registers it keeps
   (RBX, RBP, R12 to R15), where its code goes on, and C's stack where C
   called back.
2. The callback's code (below) keeps C's registers on C's stack, puts the
   arguments in the block (2696) with the callback's number (2688), and
   goes on in the program where the native call would have returned, with
   the call's record: to the program, the call came back.
3. The library sees the callback waiting (`Kernel._nif_serve`), runs the
   program's function as any other code of the program, on the process's
   own stack, and calls `Sys.native(0, block)` with what it gave (2808).
   That keeps where the program is now in the call's record and goes back
   to C's stack, gives C back its registers, and returns to C.
4. When the native call returns at last, the program goes on from the
   record: where it last gave C back a callback's result.

A callback that makes a native call (a window procedure calling
`DefWindowProcW`, which calls it again) makes it a record deeper, on the
native stack below C's frames, so callbacks nest to any depth. The room of
a call's arguments is kept while one is going on, since the outer C still
reads it. A callback that raises gives C 0, and the failure is raised when
the native call is over: C's frames are never left unfinished. A callback
must not wait (`receive`, `Process.sleep`): another process's native call
would then be made on top of C's frames that are waiting.

**Asynchronous**: C calls it on a thread of its own. The callback's code
puts the call in a queue (4096 calls; its lock taken with `xchg`), writes
a byte down a pipe and gives C 0 at once. A process of the library's,
started with the first callback, waits for the pipe as a socket's reader
does, takes what the queue holds (the queue's own `take`, under its lock)
and runs each function. One that fails writes its failure to standard
error. The process leaves when it is asked to stop, as every process is
when `main` ends.

**The callbacks' code** is made at the first callback (`Kernel._nif_pool`):
64 KB the library writes and then makes code, with the common entry at 0,
the queue's `take` at 512, and from 1024 an entry of 32 bytes for each
callback that gives the common one the block and the callback's number:

| System | An entry | Made code by | The thread |
| --- | --- | --- | --- |
| Linux x86-64 | `movabs r10, block; mov eax, n; jmp common` | `mprotect` | `fs:[0]` |
| Linux ARM64 | `ldr x16, block; movz w17, n; b common` | `mprotect`, then the caches made to agree (9004: `dc cvau`, `ic ivau`) | `tpidr_el0` |
| macOS ARM64 | the same | memory for code made at run time (9005: `MAP_JIT`, writable on this thread), then 9004: `pthread_jit_write_protect_np` and `sys_icache_invalidate` | `tpidrro_el0` |
| Windows x64 | as on Linux x86-64 | `VirtualProtect` (the layer's `mprotect`) | `gs:[0x30]` |

The common entry tells the program's thread from another by the thread
register, which each native call notes (1032). The entries' machine code
is in `library/Kernel.alc` as strings of bytes (`_nif_entry_code`,
`_nif_take_code`), and the x86-64 native call in `nh_native`, generated by
`scripts/generate-nif-code.py` from `spec/nif-*.s`; CI's derived files hold
them to what it makes. On ARM64 a native
call's record is 192 bytes (SP, X22 to X29, D8 to D15), so calls made from
callbacks nest 8 deep; the routine of each system (`x86_native` of Linux,
`xd_native` of macOS) keeps and restores it. On macOS the asynchronous
entry writes to the pipe with libSystem's `write`, which 9003 gives (3).

On Windows a native call is a system call, which keeps every register but
RAX, RCX and R11, so a call's record (512 bytes a call deep from 4096 of
the block, which is 16 KB) holds all the program's registers, the XMM ones
too, and the stack the TEB names; `nw_native` (`spec/windows-x86_64.s`)
keeps and restores it, and names the native stack in the TEB while C runs.
A callback's arguments are kept by their place, as Windows' convention
passes them (RCX, RDX, R8, R9, then XMM0 to XMM3, then six from C's stack,
`Kernel._nif_places`). The asynchronous entry wakes the program with the
layer's `nif_notify` (9003, 4), `WriteFile` to the pipe, and the queue's
process waits for the pipe before it reads it, since a read of an empty
pipe there waits.

`tests/native/window.exs` is a window of Windows' own whose window
procedure is the program's: Windows calls it while the program is in
`CreateWindowExW` (`WM_CREATE`, and the messages before it, which it gives
`DefWindowProcW`), in `DispatchMessageW` (`WM_CLOSE`), and in
`DestroyWindow`, which the procedure itself calls (`WM_DESTROY`, which
posts the quit message that ends the loop). The class is a struct written
with Elixir's bit syntax, its name a `NIF.wide_buffer` whose address
(`NIF.address`) it holds. The native stack's top is 4 KB below the end of
its mapping, since a function may read a little above its own frame
(Wine's `PostMessageW` does).

Every system: `tests/native/callbacks.c` passes on Linux x86-64, on ARM64
(under QEMU here, and on CI's ARM64 runner) and on Windows (under Wine
here, and on CI's Windows runner), and on CI's macOS runners. `tests/native/callbacks.c` calls back once, for
each of a list, from inside another callback, with mixed arguments, through
libc's own `qsort`, with a failure, and from a thread of its own.

## Signals: a library's own threads

A library may run threads of its own (a window system's event loop, a
system's callbacks, a device). The program is one thread, and a value of
the program's is never made by another, so such a thread does not send
messages: it keeps what happened in a queue of the library's own, with a
lock of its own, and notifies a **signal**; the program waits for the
signal and asks a native function for what the queue holds, with the types
its `@spec` writes.

```c
static alchem_signal *events;   /* alchem_new_signal(env), returned as r */
/* on the library's thread: */
pthread_mutex_lock(&lock); queue_push(&queue, event); pthread_mutex_unlock(&lock);
alchem_notify(events);
```

```elixir
def relay(signal, to) do
  NIF.wait(signal)
  Enum.each(Native.drain(signal), fn event -> send(to, event) end)
  relay(signal, to)
end
```

A signal is a resource holding a pipe whose ends do not block.
`alchem_notify` writes a byte to it, from any thread. On Windows the pipe is
one of Windows' own (`CreatePipe`, `WriteFile`): the first `NIF.wait` takes
its reading end as a descriptor of the program's (system call 9006 of the
layer, which gives the handle a descriptor) and keeps, in the signal, the
descriptor and how to close it (`nif_close`, 9003 with 5), which the
signal's destructor calls when the signal goes. `NIF.wait(signal)`
reads it empty and gives `:ok`; while it is empty the process waits for it
as a socket's reader does (`Process._fdwait`), so the other processes run,
and the scheduler polls it with the program's other descriptors when none
can. Notifies that came before a wait are one. `tests/native/ticker.c` is a
library whose thread does so fifty times while another process runs.

## Dirty calls

A native function holds every process until it returns: the program is one
thread. A function of a system's library that takes long (a read from a
device, a compression, a query, a sleep) is marked `@dirty`, as Elixir marks
a NIF that runs on a dirty scheduler, and runs on a thread of its own while
the program's other processes go on:

```elixir
defmodule Archive do
  use NIF, linux: "libz.so.1", macos: "/usr/lib/libz.dylib", windows: "zlib1.dll"

  @native "compress2"
  @dirty :cpu_bound
  @spec compress(NIF.buffer(), NIF.buffer(), binary, NIF.u64(), NIF.i32()) :: NIF.i32()
  def compress(_out, _size, _data, _length, _level), do: NIF.error(:nif_not_loaded)
end
```

- `@dirty true`, `@dirty :io_bound` and `@dirty :cpu_bound` mark the
  `@spec` that follows, before or after its `@native`; the three are the
  same here, since every dirty call runs on a thread of a pool that grows
  as calls need it. `@dirty false`
  takes the mark back. Both are attributes as Elixir writes them, one value
  each, and `alchem fmt` keeps them above their `@spec`.
- The process that makes the call waits for it as a receive waits: the
  other processes run, and the scheduler waits for the call's end with the
  program's other descriptors when none can.
- The arguments and the result are those of any function of a system's
  library. What the call's room holds for it (C strings, the bytes of a
  `binary`, UTF-16 strings) is moved into the call's own memory, since the
  next native call takes the room; a `NIF.buffer()` is the program's, held
  by the waiting process, and the collector never moves a value, so the
  function writes it in place.
- A function that calls the program back from a dirty call does so from
  another thread: the callback is asynchronous (C gets 0 at once, and the
  library's process runs it).
- **What a window system wants on its main thread** (AppKit, a Win32
  window's messages, which go to the thread that made the window) is never
  dirty: every other native call is made on the program's own thread, which
  is the process's main thread.
- `@dirty` is refused on a callback, and on a function of a library written
  against `alchem_nif.h`, whose functions build what they give with the
  `alchem_env`, which is the program's thread's: such a library runs what is
  slow on a thread of its own and notifies a signal (below).

How it is made (`Kernel._nif_dirty`):

1. The call is placed in a job of its own (a page or more), laid out as the
   block is for a native call: the integers from 0 (X6 and X7 at 680), the
   floats from 48, how many words go on the stack at 696 and they from 704
   (on Windows each argument by its place from 704), the function at 1024.
   The room's bytes are copied after 2048, and the words that pointed into
   the room point there; the blocks past the room are the job's until it is
   over.
2. A pipe of the job's own (its write end at 1008), and a thread of a pool
   that runs the code at 768 of the callbacks' code
   (`Kernel._nif_dirty_code`, from `spec/nif-dirty-*.s`) with the job
   (`Kernel._nif_started`; what runs it is found with `dlsym` once and kept
   at 3216 and 3224 of the block):
   - on Windows, the layer's own (`nif_post`, 9003 with 7, in
     `spec/windows-layer.c`): threads made with `CreateThread` that wait
     on a semaphore for jobs from a ring, as Linux's below do on a pipe
     (Windows' own pool, `QueueUserWorkItem`, took a job and never ran it
     in such a program);
   - on macOS, libdispatch's (`dispatch_async_f` on the global queue);
   - on Linux, the program's own (from 3232 of the block): the job's address
     goes down a pipe, whose read end does not block, and a thread is
     started (`pthread_create` and `pthread_detach`) when none is waiting.
     Each runs `Kernel._nif_worker_code` (from `spec/nif-worker-*.s`, at
     65280 of the callbacks' code): it waits up to 100 ms for a job, runs
     it, and waits again; a thread that waits that long with none ends, so
     that a program that makes no more dirty calls holds no thread for
     them. A waiting thread counts itself out before its last look at the
     pipe, and the program writes the job before it reads the count, so a
     job is never left with no thread to take it.
3. The thread takes none of the program's signals (Linux), places the
   arguments, calls the function, keeps what it gave (120, and the float
   register at 112), writes a byte down the pipe (a system call on Linux,
   libSystem's `write` on macOS, the layer's `nif_notify` on Windows, at
   1016) and, last of all it does with the job, marks it done (1000).
4. The process waits for the pipe (`NIF._waited`), then for the mark, and
   only then closes the pipe and gives back the job: the thread touches
   nothing of it after the mark.

A thread has the system's stack for a thread: 8 MB on Linux, 512 KB on
macOS, 1 MB on Windows.

**The program's end is the process's.** When the program ends (its main
process returns or fails, `System.halt`, `System.stop`, an exit that
reaches the main process, a failure of the runtime's own), the process
ends at once with the program's status, whatever other thread still runs:
a dirty call another process waits for, the pool's waiting threads, a
thread a library made for itself. No thread is waited for and none
outlives it. On Linux every exit the compiler writes is `exit_group`
(231), which ends every thread; `exit` (60) ends the calling thread alone,
and a program that ended with it while a dirty call ran stayed until the
call came back, lost its status, and, its other threads taking no signal,
could be ended by `SIGKILL` alone. macOS (`_exit`) and Windows
(`ExitProcess`) end the process for either number.
`tests/native/ending.exs` ends each way with a thread of each kind still
running for a minute, and `ending.ways` has the status of each, which is
Elixir's.

`tests/native/dirty.c` and `dirty.exs` sleep in a dirty call while
another process runs, make four at once, make a call that is not dirty for
contrast (it holds the others), keep a string given while other native
calls are made, fill a buffer, read a struct, give back every type, make
twenty one after another on the threads they share, and thirty at once, on
every system.

## Resources

The program holds a resource as a `NIF.Resource` (`library/NIF.alc`): a
string of three words made for the handle alone, a mark, a number and where
the resource is (`Kernel._nif_resource`). The library keeps a table of the
handles in the block, each by the complement of its address, so that the
collector, which takes the library's mapped blocks for roots, does not hold
them. A resource's own 32 bytes before its data are a mark, its type, the
library's function that gives it back and how many handles hold it.

Before a native call after a collection (`Kernel._nif_sweep`, the
collections the collector counts), each handle is looked at where the
collector keeps its bits (`spec/alchem-memory.md`): it is held while its
value still starts there (S), is not a free range (F), and holds its mark
and number, which a value made there since would not. A handle that is gone
is taken out of the table and its resource's function runs, which runs the
type's destructor once no handle is left. So a resource the program drops
is given back after the next collection, at the next native call; one
dropped by a program that calls no native function again keeps its memory
until the program ends, and its destructor does not run. The collector
takes any word that could be an address for one, so a handle may be held a
collection longer than a program needs it, never shorter.

With `ALCHEM_NIF_BEAM` a resource is one of the BEAM's, of a type the
library opens when it is loaded, whose destructor is the type's.

## Where it differs from Elixir

- **The `@on_load` function runs at the first call of a native function**,
  not when the module is defined. A program sees the difference only where
  the function does something else than load the library.
- **A module whose library did not load** is loaded all the same: its
  native functions fail when they are called, with the reason, where
  Elixir's module is not loaded and its functions are undefined. The text
  of `{:error, {:load_failed, text}}` is a string, where Erlang's is a
  charlist.
- **A library is written against `alchem_nif.h`**, not `erl_nif.h`: a
  function takes C values of the types its `@spec` writes, where a NIF of
  the BEAM takes terms of any type. An existing NIF library is ported, and
  the same source then serves both.
- **A native function runs to its end before any process goes on**, but
  one marked `@dirty`, which runs on a thread of its own ("Dirty calls").
  A program is one thread; Elixir marks a dirty NIF in its C function
  table, where Alchem marks the function in the program, and only a
  function of a system's library.
- **A library's thread does not send messages** (`enif_send`): it calls a
  callback, which runs in the library's process with the types its `@spec`
  writes, or notifies a signal the program waits for with `NIF.wait` and
  then takes what the library keeps with a native function. Either way every
  value the program receives has a type that was written. Neither has an
  Elixir counterpart.
- **A resource is given back after a collection, at the next native call**,
  where the BEAM gives it back when the process that held it collects.
- **A system's libraries and callbacks** (`use NIF`, `@native`,
  `NIF.callback`) are the program's own: Elixir reaches C only through a
  NIF library. They are Alchem's answer to what Rust's `extern` or Zig's
  C imports do.
- **A function of `alchem_nif.h` takes 31 arguments at most**, eight of
  them floats, where a NIF of the BEAM takes any number (its argv).
