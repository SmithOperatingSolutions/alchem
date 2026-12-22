# Multi-file modules

An executable starts at one `.alc` entry file. A file usually defines one module. The entry module supplies the only `main/0`; imported files contain typed functions and may not define `main` (`imported modules cannot define main`).

```elixir
# math.alc
defmodule Math do
  def double(n: integer): integer do
    n * 2
  end
end

defmodule Application do
  import "math.alc"

  def main() do
    value = Math.double(3)
    assert(value == 6)
  end
end
```

The example import must declare `defmodule Math` in `math.alc`; filenames do not rename modules. A file may hold several modules, as Elixir's files do, and importing it gives all of them, those named in several parts (`defmodule Tui.Canvas`) and those defined within another (`Shop.Item`) included. Imports may stand anywhere among a module's declarations, usually after `@moduledoc`, and resolve relative to the importing file, including `../` paths. Imports are not transitive: a file names every module it uses. Imports introduce a module namespace, not unqualified function names. Qualified calls and `&Module.function` references require a direct import; transitively loaded modules are not implicitly visible (`module Deep is not imported`). Functions in the same module may use unqualified calls/references and forward or recursive calls. Functions declared with `def` are public; `defp` functions are private to their module.

Loading canonicalizes absolute paths, sorts dependency visits, loads shared dependencies once, and rejects missing/invalid files, import cycles, duplicate module names, duplicate functions and imported entry points. The library's module names, such as `IO`, `List`, `Map`, `String`, `Integer`, `Float`, `File`, `System`, `Time`, `Process`, `Supervisor`, `Server`, `Enum` and `Date`, are reserved (`reserved module name String`), except for the modules that are moving to packages, below. The entire reachable graph is type-checked before an executable is written. Semantic errors identify the defining file; import errors retain the import chain. Unreachable files outside the graph are not compiled.

Each function keeps its source file for runtime errors and frames. The compiler writes the executable itself, with the runtime it carries: building a project downloads no runtime and needs no other toolchain. Output is staged beside its destination and replaced only after successful compilation.

Run `alchem check examples/system/main.alc`, `alchem build -o system examples/system/main.alc`, then `./system` (`system.exe` on Windows). The example imports a typed actor worker and uses supervision, immutable messages and orderly shutdown.

## Module contents

After its imports a module may declare, in any order, `struct` and `type` declarations and functions. Types declared in a module are named `Module.Type` from other modules that import it directly. A `defp` function, including every clause of it, can be called and referenced only inside its own module; a qualified call from elsewhere is the compile error `Module.name is private to its module`. All types are public.

## Remote packages

An import may name a file inside a versioned package instead of a relative path:

```elixir fragment
import "github.com/example/mathlib@v1.2.0/lib/math.alc"
```

The text before `@` is the package path, the version is an exact tag, and the rest is the file inside the package. `alchem` fetches packages itself, with no Go installed, by the Go module proxy protocol: they come from the configured `GOPROXY` (`https://proxy.golang.org` by default), are verified against the Go checksum database, are kept in alchem's own cache (a package already in the Go module cache is taken from there), and honour `GOPRIVATE` and related settings for private hosts. A package needs no `go.mod`.

Files inside a package import each other with ordinary relative paths, which may not leave the package directory. One program may use only one version of a package; two different versions are the compile error `conflicting versions`. `alchem check`, `alchem build` and `alchem run` contact the network only when a program has remote imports whose packages are not already cached.

### Private repositories

Set `ALCHEM_PRIVATE` to comma-separated patterns naming private hosts or owners:

```sh
export ALCHEM_PRIVATE='github.com/owner/*,git.example.com'
```

A matching package is fetched with git from its own host, using the credentials git already has, and nothing about it (its name included) is sent to the public Go proxy or checksum database. The patterns are added to Go's `GOPRIVATE`, which works as well when it is already set. Without either, the index and the database are asked about the package by name. They do not have it, so it is then fetched as the next section says, and what `alchem` prints names the pattern to set.

### Packages the index does not have

A public version may be missing from the index, or not be there yet. Where the index and its checksum database both answer plainly that they do not have it (404 or 410), `alchem` fetches it with git from its own host, as it does a private one, and says so once on standard error:

```
github.com/example/mathlib v1.2.0 is not in the public index. It was fetched from its own host, without the index's check. alchem.lock now holds it to this content. If it is private, set ALCHEM_PRIVATE=github.com/example/*: the index is then not asked about it.
```

The first download is taken as it is, and its content hash goes into `alchem.lock`. Every later download has to match that, with `--locked` too, so commit the lock. The hash is made as the index makes it: when the index has the version later, nothing changes.

Only that answer counts, and it takes both. These stay errors:

- Where the checksum database has the version, its hash decides, wherever the content came from.
- Where the index has the version and its checksum database says it does not, nothing is taken unchecked.
- A hash that differs, a signature or proof that does not hold, an answer that makes no sense, any other status, and a server that cannot be reached or does not answer are errors.
- `GOPROXY` decides who is asked and whether the host is. Without `direct` in it nothing is fetched from the host. With `direct` alone no index is asked, and the database's word is not enough.

| Setting | Effect |
| --- | --- |
| `ALCHEM_PRIVATE=github.com/owner/*` | what matches is fetched from its host; nothing about it is asked of the index or its database |
| `ALCHEM_FALLBACK=on` | the default: what neither has is fetched from its host, as above |
| `ALCHEM_FALLBACK=off` | what neither has is an error, also where the package cache has it from before |

With `check --json` and `build --json`, which write their diagnostics on standard error, the line there is an object with one field: `{"note": "..."}`.

### Documentation of a package

`alchem doc` takes a package path, written as an import writes it:

```sh
alchem doc github.com/example/mathlib@v1.2.0/lib/math.alc
```

It shows the file's `@moduledoc`, `@doc` and `@typedoc` text.

Inside a project, `alchem doc Math`, `alchem doc Math.double` and `alchem doc --search text` also cover the project's own `.alc` files and the packages they import, each result naming the file it came from. A package is read from the module cache only, so it appears once a `check`, `build` or `run` has fetched it; looking something up never contacts the network. When the project imports a module that takes the place of a library module of the same name, such as `DiskStore` or `WebSocket` from a package, these show the imported module, since that is the one the program is built with; outside such a project they show the library's.

### Running a file of a package

`run`, `build` and `check` take the same path, for a program a package carries or a module of one:

```sh
alchem run github.com/example/mathlib@v1.2.0/tools/table.alc -- 10
alchem check github.com/example/mathlib@v1.2.0/lib/math.alc
```

The package is fetched where it is not in the cache yet. A file of a package has no `alchem.lock`: its version is in its path, and what is fetched is verified as every package is.

### The release a package needs

```elixir
require "alchem" "v0.4.0"
```

In any module, this names the oldest Alchem release the file works with. An older compiler stops with `this file needs Alchem v0.4.0 or newer, and this is v0.3.9: upgrade alchem to build it` at that line. A compiler built from source has no release number and accepts every requirement. The line adds nothing to the build and nothing to the lock file. Releases before v0.3.8 do not know it. `require` takes no other package: one that names another is refused, with the `import` to write in its place.

### Library modules that are moving to packages

The library keeps what a package could not build for itself: the language's own types, processes, files, the network, JSON and the like. Modules that need none of that are moving to [alchem-packages](https://github.com/SmithOperatingSolutions/alchem-packages), where they are released on their own schedule. The builtins were announced to go in v0.4.0 and are still in the library:

| Builtin | Package file | Module |
| --- | --- | --- |
| `DiskStore` | `disk_store/disk_store.alc` | `DiskStore`, same functions; the type is `DiskStore.Store` |
| `Crypto.hash_password`, `Crypto.verify_password` | `password/password.alc` | `Password.hash`, `Password.verify` |
| `WebSocket` | `websocket/websocket.alc` | `WebSocket`, same functions; the type is `WebSocket.Socket` |
| `Version` | `version/version.alc` | `Version`, same functions and types |
| `OptionParser` | `option_parser/option_parser.alc` | `OptionParser`, same functions; arguments are a list |

A builtin module's name is otherwise reserved, but a program may import a module with one of these names: its calls then reach that module, its types take the place of the builtin's, and a program without one keeps using the builtin. So a program moves by adding the import, and by writing `DiskStore.Store` where it wrote the type `disk_store` and `WebSocket.Socket` where it wrote `websocket`.

The WebSocket package differs from the builtin in three ways, each because it is built on a TCP socket of the library:

- When the process that owns a socket ends, the connection is dropped without a closing handshake, so the other end sees code 1006 where the builtin sent 1001. A handler that wants the other end told calls `WebSocket.close` before it returns.
- Pings and the closing handshake are answered while the socket is being read, by `WebSocket.recv` or an active socket, not between reads.
- `WebSocket.setopts(ws, [active: ...])` sends events to the process that calls it, and `WebSocket.controlling_process` takes a `pid[WebSocket.Event]`.

What made these packages possible is in the library for any package to use: `HTTP.take_over` gives a handler its request's connection as a TCP socket, `TCP.connect_tls` opens an encrypted one, and a function may be [defined for arguments of several types](language-spec.md#functions-for-arguments-of-several-types).

A module may name its functions `put`, `get`, `has_key`, `map`, `filter`, `reduce`, `prepend` and `concat`. Inside such a module a bare call means its own function; without one a bare call is refused, since the library's are written `Map.put`, `Enum.map` and so on (`map/2 is no function of Elixir: write Enum.map(enumerable, fun)`).

## Lock file

A program that uses remote packages gets an `alchem.lock` beside its entry file. It records the content hash of each remote package. Commit it. The programs and test files of one folder share its lock.

- A remote package whose fetched content differs from its locked hash fails with `module@version does not match alchem.lock`.
- `check`, `build`, `run` and `test` add the packages of the program that the lock does not have yet, each at its version, and leave every other line as it is. No command removes an entry: one that nothing in the folder imports any more stays until you delete its line, as `mix.lock` keeps one.
- A module without `main` is held to the lock in its folder when `check` reads it, and adds to it, but does not make one where there is none: the lock that counts is beside the program that imports it.
- `--locked` on `check`, `build` or `run` writes nothing and fails if the lock lacks an entry the program needs (`alchem.lock has no entry for module@version; run without --locked to update it`). Use it in CI.

The lock pins content, not just versions, so it also protects packages from hosts outside the Go checksum database (`GONOSUMDB`, `GOPRIVATE`).
