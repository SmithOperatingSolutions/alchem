# Build and run the self-hosted Alchem compiler

Requires Linux x86-64 and [mise](https://mise.jdx.dev), which installs the
Python of the repository's mise.toml. A build needs nothing else:

```sh
mise install python
mise run build
```

On other hosts (for example Apple Silicon) run the same step in the linux/amd64
container: `mise run linux:build`. Emulated x86-64 can build and run the
compiler but cannot pass the ptrace/strace gates of the full suite.

The build downloads the released compiler `pinned-compiler.json` names, once,
and checks its sum. That compiler builds the current source (A1), A1 builds it
again (A2) and A2 once more (A3); the three must be the same bytes. A3 is then
published as build/native/alchem-compiler ([self-hosting](self-hosting.md)).
Generated binaries are ignored build artifacts.

## Compile with Alchem

```sh
build/native/alchem-compiler < examples/alchem-byte-compiler-demo.alc > /tmp/demo
chmod 700 /tmp/demo
/tmp/demo
echo "$?"  # 42
```

The saved compiler is written/built in Alchem and runs with an empty PATH. It
reads one source, with no imports, and writes a native ELF executable; a
program it refuses gets one message ([the source
profile](../spec/alchem-source-profile.md)). `alchem` (below) is what takes a
project as people write it: it bundles the files, checks them with the front
end, which names the place of an error, and calls the compiler.

Programs split across files use `import "path.alc"`; bundle them first, since
the compiler itself opens no files (see [modules](../spec/alchem-modules.md)):

```sh
build/native/alchem-bundle app.alc | build/native/alchem-compiler > /tmp/app
```

The compiler reads stdin and writes binary stdout; the shell creates/chmods the
file. Redirect through a temporary file and rename after success if preserving
an existing executable matters. Direct redirection can truncate on source error.

## The `alchem` command

The build also makes `build/native/alchem`: the command line (`test`, `run`,
`build`, `check`, `fmt`, `new` and the rest) in one executable that holds the
bundler, the front end and the compiler and calls them, so no other program
needs to be in `PATH`
(see [the commands](../spec/alchem-testing-gen.md)):

```sh
build/native/alchem new my-app && cd my-app
../build/native/alchem run main.alc Ada    # Hello, Ada!
../build/native/alchem test test
../build/native/alchem build -o my-app main.alc
```

`python3 scripts/build-alchem.py --compiler COMPILER --output alchem` makes it
with any compiler of this tree.

## Rebuild without host compilers

```sh
env -i PATH= build/native/alchem-compiler < build/native/compiler-source.alc > /tmp/rebuilt
chmod 700 /tmp/rebuilt
cmp build/native/alchem-compiler /tmp/rebuilt
```

No other compiler, Python or linker is needed for that rebuild.
compiler-source.alc is the exact assembled distribution; self-host.json records
the hashes of the source, of A0 and of each stage. The builder also keeps A0,
the pinned release's compiler, as alchem-compiler-bootstrap. Individual publication files are atomic; failed rebuild checks preserve the
previous publication.

## Verify and measure

```sh
python3 scripts/benchmark-self-host.py \
  --compiler build/native/alchem-compiler --source build/native/compiler-source.alc \
  --samples 10 --warmups 2 --output /tmp/self-build.json
```

For iteration, `mise run verify:quick` (scripts/verify-quick.py) takes A0 from the pinned release,
requires the A1==A2 fixpoint and runs every gate once against A2 in parallel.
Pass name filters to narrow it (`mise run verify:quick -- maps graphemes`;
`--list` shows gates). Before a pull request, `bash scripts/check.sh` runs
what its CI checks, with CI's settings; [testing](testing.md) says what each
check covers and where it runs.

The gates hold the compiler to Elixir's recorded answers, and to its own where
a program is no Elixir program, and check refusals and memory limits. Ptrace/strace permission
is needed for fault injection and register measurements; skips are not passes.
See [the initial baseline](self-hosting-benchmarks.md).

Try examples/alchem-collections-demo.alc for integer and string lists,
`Enum.map`, `Enum.filter` and `Enum.reduce`, sorted map keys and library
output. The compiler's own byte buffers are written `b[...]`, as in the byte
demo above: a form the compiler alone takes, not `alchem`.
