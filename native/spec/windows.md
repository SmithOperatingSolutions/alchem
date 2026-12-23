# Windows x64

`alchem build -target windows/amd64` is to make a program for Windows that
does what the pinned compiler's `-target windows/amd64` program does. This
file is the design and the state of the port (issues #75, #77).

## One source, three compilers

As for ARM64 (spec/arm64.md), the target is a constant of the build:
`nc_win()` (native-windows.alc) is 0 in the source and 1 in the compiler
`scripts/build-windows.py` makes. It builds two:

- `build/dev/alchem-compiler-windows-cross`: the source with `nc_win()` 1,
  compiled by A2. A Linux program that makes Windows programs.
- `build/dev/alchem-compiler-windows.exe`: the same source compiled by the
  cross compiler. On Windows it must make itself again byte for byte.

The Linux compiler takes the other branch everywhere, so the code it emits
stays byte for byte what it was. The library is one for every system: a
program that uses a function with a branch for Windows carries it, and
local time carries the zone database (spec/alchem-time-zones.md).

## The code is the Linux code

A Windows program is the x86-64 image the Linux compiler makes, at the
same addresses, with one change: every system call instruction (`syscall`,
0F 05) is `ud2` (0F 0B), which has the same length. Nothing else moves, so
every offset, jump and fixed address of the Linux image holds.

- An emitter writes the second byte of a system call as `nc_sc()`.
- A runtime assembled from `spec/*-x86_64.s` is assembled a second time
  with `syscall` defined as a macro for `ud2`
  (scripts/windows_sites.py); the offsets where the two differ go into
  the generated literal as `nc_os(code, sites)`, which patches them in the
  Windows compiler and returns the code as it is otherwise.

## The PE file

ImageBase is 0x380000, and nothing is relocated (no `DYNAMIC_BASE`):

| RVA | Address | Section | |
| --- | --- | --- | --- |
| 0 | 0x380000 | headers | |
| 0x1000 | 0x381000 | `.wtext`, RX | the Windows layer's code, the import tables |
| 0x10000 | 0x390000 | `.wdata`, RW | its data, the import address table |
| 0x80000 | 0x400000 | `.text`, RX | the image: the ELF header and code of Linux |

The bytes before the image are a constant, `nw_prefix()`
(native-windows-data.alc, made by scripts/generate-windows-runtime.py);
`nw_pe` fills in the three header fields that depend on the image's size.
The image keeps its 128-byte ELF header, so the entry stays at 0x400080,
the words at 0x400420 to 0x400478 and the function table at 0x400480.

## The Windows layer

`spec/windows-x86_64.s`, about 3 KiB of code, and `spec/windows-layer.c`,
which the assembly gives each call first (`layer_call`) and which makes the
calls written in C, or gives the call back for the assembly to make.
scripts/generate-windows-runtime.py compiles the C freestanding (no C
library, no red zone, no SSE; Windows functions are `ms_abi` pointers in
the import address table) and links the two with a linker script that puts
code, read-only data and the import tables in `.wtext` and data, the import
address table and zeroed data in `.wdata`. It writes the import tables
itself, from every `imp_NAME` the two files use (`DLLS` gives the DLL of
those not in KERNEL32).

- **Entry.** The PE entry adds a vectored exception handler, keeps the
  stack Windows started the thread with, builds a Linux initial stack and
  jumps to 0x400080. The arguments come from `GetCommandLineW`, split as
  Go's `os` package splits it on Windows, and the environment from
  `GetEnvironmentStringsW`, both in UTF-8; an empty command line gives
  the program's path as the one argument (`GetModuleFileNameW`), as Go's
  `os.Args` there. 64 KiB of stack lie below that
  block, for the exception records Windows pushes there until the program
  has switched to its own stack.
- **System calls.** `ud2` raises an illegal-instruction exception. The
  handler finds `0F 0B` at RIP, makes the Linux call in RAX with kernel32
  on the Windows stack, and continues after it with the result in RAX,
  RCX the address after the call and R11 the flags, every other register
  kept: the Linux contract. A call it does not make writes
  `E_RUNTIME_WINDOWS: unsupported system call 0x...` to standard error and
  returns -ENOSYS.
- **Memory.** Anonymous memory stands at 4 GiB or above, as Linux puts it:
  a comparator below 4 GiB is code to call, so an arena Windows placed at
  about 2 GiB had its first function values called as code. `mmap` of up
  to 4 GiB is reserved and committed; a larger
  one (the 16 GiB arena), and one asked for with `MAP_NORESERVE` (the arena,
  and the collector's tables beside it, about a seventh of its size), is
  only reserved, and the handler commits 64 KiB around an address when
  touching it faults. A process so commits about what Linux would give it
  memory for; with the tables committed whole, every process committed
  2.3 GiB, and eight at once used up a runner's commit (#104). A buffer the
  kernel reads or writes for a call is committed first, since Windows does
  not fault it in for the kernel as Linux does.
- **Stacks** grow as Windows grows a thread's. A Windows program maps its
  main stack and each process's with `MAP_STACK`; the layer reserves it
  whole, commits its top 64 KiB, and puts 68 KiB of guard pages below
  them. The kernel commits a guard page when it is touched and moves the
  guard down, while the TEB names the stack (`StackBase`, `StackLimit`,
  `DeallocationStack`): the program sets them when it starts on its stack
  and at each switch of processes (`nw_stack_teb`, `nw_stack_keep`), and
  the stack's first page keeps its limit and top while another runs.
  Windows writes the record of an exception on the stack that faulted, so
  a stack could not be grown by the handler; and the collector and other
  routines go deep without a function's check, as the kernel lets them on
  Linux. The stack guarantee (64 KiB, `SetThreadStackGuarantee`) keeps the
  band that deep; a function with a frame of more than 32 KiB touches its
  pages from the top down first (`nw_probe`, as `__chkstk`). The handler
  runs on the thread's own stack, 512 KiB of which are committed at the
  start.
- **Faults.** The SIGSEGV handler `rt_sigaction` installs (`zf_guard`) is
  called as Linux would, with the address in its siginfo and RIP in its
  ucontext; if it moves RIP the program goes on there.

- **Descriptors.** A table of 1024 handles; 0 to 2 are the standard
  handles until a handle is set there, and a new descriptor is the lowest
  free from 3. A failed call gives the Linux errno that stands for the
  Windows error (`errno_map`; any other is EIO), and keeps the Windows
  error (`last_error`).
- **Paths** are UTF-8, given to the `...W` calls in UTF-16; `/dev/null` is
  no path, as for the pinned programs (`NUL` is). A directory opens with `FILE_FLAG_BACKUP_SEMANTICS`, and a file
  created without write permission is read-only. A file is shared for
  reading and writing, not for deleting, as Go's `syscall.Open` opens it:
  one that is open cannot be removed or renamed over, as for the pinned
  programs; an empty path is `ERROR_FILE_NOT_FOUND`, as there.

The calls made so far:

- memory and signals: `mmap`, `munmap`, `madvise` (`MADV_DONTNEED` and
  `MADV_FREE` decommit), `rt_sigaction`, `rt_sigprocmask`, `sigaltstack`;
- descriptors: `read`, `write`, `open`, `openat`, `close`, `lseek`,
  `fstat`, `stat`, `lstat`, `newfstatat` (a link is followed, or told as
  one of no size, as `os.Stat` and `os.Lstat`; a directory opened for
  writing is `EISDIR`, as Go's `syscall.Open` makes of the refusal);
- the file system: `getcwd`, `chdir`, `mkdir`, `mkdirat`, `rmdir`,
  `unlink`, `unlinkat`, `rename`, `renameat`, `renameat2`;
- time and the process: `clock_gettime`, `nanosleep`, `getrandom`,
  `getpid`, `exit`, `exit_group`, and `ppoll` (no descriptors: a sleep;
  sockets: `WSAPoll`; any other descriptor is taken as ready);
- in C: `pread64` and `pwrite64` (an offset read or write, the position
  kept), `ftruncate`, `fsync`, `fdatasync`, `getdents64`
  (`FileFullDirectoryInfo`), `link`, `symlink`, `chmod` and `fchmodat`
  (read-only or not, as Go's os.Chmod), `readlink` and `readlinkat` (the
  reparse point, as `os.Readlink`), `utimensat`, `unlink` as the file's
  half of `os.Remove` (a link to a directory, a file that may not be
  written), `memfd_create` (a temporary file
  deleted on close), `mremap` (a new mapping and a copy), `mmap` of a file
  (its bytes read into new memory: the library maps files only privately
  to read), `dup`, `dup2`, `dup3` and `fcntl`, and the `*at` calls on a
  directory descriptor: the path is joined to the directory's
  (`GetFinalPathNameByHandleW`) and the call made as from the working
  directory, the program's registers put back after (`layer_restore`);
- sockets, in C over Winsock: `socket`, `bind`, `listen`, `accept`,
  `accept4`, `connect`, `sendto`, `recvfrom`, `shutdown`, `getsockname`,
  `getpeername`, `setsockopt`, `getsockopt`, and `read`, `write`, `close`,
  `fstat`, `fcntl` and `ioctl` on a socket. Addresses are laid out alike
  but for AF_INET6 (10, 23); options and errors are mapped to Winsock's,
  `SO_REUSEADDR` is not set (Go sets nothing on a Windows listener), and
  a non-blocking connect's `WSAEWOULDBLOCK` is `EINPROGRESS`. A connect to
  the machine itself asks for no SYN retransmission
  (`SIO_TCP_INITIAL_RTO`), as Go's net does, so that a closed port is
  refused at once rather than after 2 s; a connect to the zero address
  (`0.0.0.0`, `::`) is one to the machine itself, as Go dials it there; `ppoll` asks `select` of a
  socket waiting to be written to, as `WSAPoll` may not tell of a failed
  connect.

## Processes

- **Starting a program** is a pseudo call (1000104, `sys_spawn`) in place
  of fork and execve: `CreateProcessW` with the command line Go's
  `syscall.EscapeArg` makes of the arguments, the environment block of
  `os/exec` (each name once, its last value, in either case; `SYSTEMROOT`
  kept), the directory, and pipes whose child ends alone are inherited
  (`System.cmd`: output, and errors with it or where the program's go;
  `Port`: input too, errors with the output, to `NUL` or where the
  program's go; and for `alchem.exe`, errors to a file, an end at a
  deadline, or the program's own three handles). `wait4` waits on the process (with `WNOHANG`, not), and
  gives the whole 32-bit exit code in a word, as Go's `ExitCode` has it
  there; `kill` with SIGKILL is `TerminateProcess` (exit code 1, as Go's
  `Process.Kill`), and Windows has no other signal to send. `pipe2` is an
  anonymous pipe of 1 MiB.
- **Ending with it.** `alchem.exe` puts itself in a job object with
  `KILL_ON_JOB_CLOSE` before it starts a program (pseudo call 1000110,
  `sys_join`): the job's one handle is this process's, so however it ends
  Windows ends the programs, and theirs. A program may leave the job by
  its own flag (`BREAKAWAY_OK`). At the end of a command the limit is taken
  off, so what a program left to go on goes on, but not after Ctrl+C or
  Ctrl+Break, which some programs (`ping`) do not end by. While a program runs
  Ctrl+C, Ctrl+Break and the closing of the console are kept (1000111,
  `sys_console`: `SetConsoleCtrlHandler`): each program of the console gets
  them itself, and alchem ends after its own does (`0xC000013A`).
- **Finding it** is Go's `exec.LookPath` for Windows (`Sys._wwhich`):
  `PATHEXT`, the working directory first and refused when it is what is
  found (`ErrDot`), `filepath.SplitList`'s quotes, and `executable file
  not found in %PATH%`; `exec.Command`'s rules for a name with a separator
  or an absolute one (`Sys._wcommand`).
- **ppoll** waits on sockets with `WSAPoll` and looks at pipes with
  `PeekNamedPipe`, each millisecond on the high-resolution timer while a
  pipe is waited for, so a `Port` does not hold the one thread up.
- **A copy of the program.** The library forks for one thing: a failing
  process has a copy of the program fail in earnest, its errors on a pipe,
  for the trace. `fork` here returns 0 and the program goes on as the
  copy, with the parent kept: its CONTEXT, the descriptor table (a close
  only leaves the table; what the copy opens is closed after), the stack
  it runs on from just below its pointer up (copied whole: Windows writes
  its exception records on the stack that faults: all of the stack, since
  the copy goes deeper than where it was made and pages a deeper call left
  committed there must take those records), and every other page of
  the program's memory, made read-only and copied the first time the copy
  writes to it (`copy_fault`, and `commit_range` for what the layer
  writes). Pages the copy commits are decommitted after, as free memory
  must be zero. When the copy exits, the layer puts that back on a stack of
  its own (`copy_resume`: Windows' records of the exception lie on the
  program's) and resumes the parent with `RtlRestoreContext`, its fork
  giving the copy's number, which `wait4` reaps. What the copy writes to a
  pipe is kept and written by a thread once the program runs again: the
  program reads the pipe only then, and a trace longer than the pipe would
  wait for it for ever. `copy_file_range` is not made (`ENOSYS`: the
  library reads and writes). The memory is the
  program's regions: what `mmap` and the layer map for it, and the block
  of the initial stack (1024 at most).
- **The clock while a copy runs.** Making the copy and having it fail takes
  about 25 ms here (microseconds on Linux), more when the machine is busy.
  The monotonic clock (`clock_gettime` but for the real-time and CPU
  clocks) leaves that time out (`frozen_ticks`): a process that sleeps
  50 ms while a supervisor starts a failed server again would otherwise
  wake before the server is there, as one run in some hundreds of the
  processes gate's program for it did. CI runs that program a thousand
  times, eight at once.

## The library's view of Windows

What Go's packages do differently on Windows, the library does when
`Sys.windows()` is 1: a primitive the compiler makes a constant
(`nc_win()`), so the Linux and macOS programs have nothing of it but a
branch never taken.

- **Paths.** `library/Path.alc` ends in Go's path/filepath for Windows
  (`_wvlen` volumeNameLen, `_wabs` IsAbs, `_wclean` Clean with
  postClean, `_wjoin` Join, `_wbase`, `_wdir`, `_wext`, `_wrel` Rel with
  parts compared in either case, `_wtype` pathType). The Path functions use
  them there and give back `/` for `\` where the pinned library does
  (`filepath.ToSlash`). `Path.expand`, `absname` and `Sys.abs` make a path
  whole with `GetFullPathNameW` (pseudo call 1000102).
- **Directories.** `File.cwd` is `GetCurrentDirectoryW` with `/` (no
  `PWD`), `System.user_home` is `USERPROFILE`, `System.tmp_dir` is
  `GetTempPathW` without its last `\` (pseudo call 1000103).
- **A file one program has** (pseudo call 1000109, `sys_turn`), by which
  programs take turns to write `alchem.lock` where Linux and macOS have
  `flock`: `CreateFileW` with no sharing, `OPEN_ALWAYS` and
  `FILE_FLAG_DELETE_ON_CLOSE`, `-EAGAIN` while another program has it open.
  Windows closes it, and so deletes it, when that program ends.
- **Processors.** `alchem test`'s default `-jobs` is `GetSystemInfo`'s
  processor count (pseudo call 1000108), where Linux reads
  `sched_getaffinity` and macOS `sysconf(_SC_NPROCESSORS_ONLN)` (the
  layer's call 9008).
- **Local time** (`Date.dl`, Logger's times) is the system's zone, as
  Go's `time.Local` there (pseudo call 1000105): `GetTimeZoneInformation`,
  one zone without summer time, else two with their transitions for the
  hundred years around now (`pseudoUnix`), and the abbreviations from Go's
  table of Windows zone names (the pinned toolchain's
  `zoneinfo_abbrs_windows.go`, which the generator compiles in), else from
  the table under the zone's English name in the registry, else the
  capitals of its name. `$TZ` plays no part, as for Go.
- **Names of hosts** are Windows' to resolve, as Go's net leaves them to
  `GetAddrInfoW` there (pseudo call 1000107, `TCP._wresolve`): it reads
  the system's hosts file and knows `localhost`; there is no
  `/etc/hosts` or `/etc/resolv.conf` to read.
- **The environment.** `System.get_env` finds a name in either case
  (ASCII), as `GetEnvironmentVariableW` does: the Windows compiler's
  `na_get_env` is assembled with `WINDOWS` defined
  (scripts/generate-library-runtime.py writes both).
- **Errors.** The layer keeps, for each errno it gives, the Windows error
  behind it; `Sys.errno` and the file runtime's messages are then Windows'
  text for it (pseudo call 1000101: `FormatMessageW` in US English, as
  Go's `syscall.Errno.Error`; `winapi error #N` when Windows has none).
  An errno the library makes itself has Go's invented text, but `ENOENT`
  and `ENOTDIR`, which Go's syscall names for `ERROR_FILE_NOT_FOUND` and
  `ERROR_PATH_NOT_FOUND`. The file runtime of the Windows compiler is
  assembled with `WINDOWS` defined to ask for it
  (scripts/generate-file-read-runtime.py). The texts stay Go's, as the
  reference has them; the atoms Elixir's functions give are Elixir's on
  Windows (`File._posix_part`): `ERROR_PATH_NOT_FOUND`, which the layer
  gives as `ENOTDIR`, is `:enoent`, as the BEAM there gives it for a path
  with a directory missing or one under a file; a file listed is
  `:enotdir` and a directory read `:eisdir`, as on Linux and macOS. A socket error names the call
  Go's net makes on Windows (`connectex`, `wsarecv`, `wsasend`,
  `acceptex`, `wsasendto`: `TCP._sysop`).

## alchem.exe

`scripts/build-alchem.py --windows --compiler build/dev/alchem-compiler-windows-cross`
builds the `alchem` command (tools/alchem.alc) with the compiler that makes
Windows programs inside, as a Windows program: its `test`, `run`, `build`,
`check` and `new` work on Windows, and take `-target windows/amd64` (each
`alchem` builds for the system it runs on, as the one for macOS does). There
it names what it builds as the pinned command does (`.exe`), and starts
programs without `/bin/sh` (`wexec`, the layer's spawn): `run` gives the
program its own input, output and errors; a fixture's input is `NUL`, its
errors go to a file and it is ended at its deadline (a timer of the timer
queue calls `TerminateProcess`). CI runs its `test`, `build` and `run` on
Windows.

## Checking

`scripts/run-windows PROGRAM.exe` runs a program under Wine with a seccomp
filter that ends it (SIGSYS) at a system call made from its image. Under
Wine a `syscall` left in the image would make a Linux call and seem to
work; on Windows it would be taken for a Windows one. Any other PE file
runs without the filter.

The reference is the pinned compiler's own windows/amd64 program
(`alchem build -target windows/amd64`), which also runs under Wine. Under
Wine, the Windows compiler builds itself to the same bytes, and of the
upstream examples (scripts/upstream-examples.py) whose reference program
succeeds, 856 of 857 print what it prints. The other is `File.ln`, whose
reference read another example's file in the shared temporary directory.

Wine's error texts are its own (`File not found.`, and none for Winsock's
errors); the reference for them is Windows (CI). CI's Windows job
(`.github/workflows/native.yml`, `windows-2025`) runs the Windows compiler
a Linux job builds: it must make itself again byte for byte, and build
every upstream example and every program of the gates that print the same
on Linux and Windows into one that prints there what was frozen on Linux,
standard error too (`scripts/windows-examples.py`: `prepare` on Linux,
`check` on Windows, or `check --wine` under Wine): 2,915 programs, 2,051
of them the gates'. A gate's record has one of four forms (with an
environment, standard input and the files of its directory); one of
another form is an error. What Windows gives otherwise (`SKIPPED`,
`GATE_SKIPPED`: Windows' error texts, Unix programs and places) is not
passed over: the job builds each also with the pinned compiler there
(`pinned` builds it for Windows on Linux; the Go toolchain it builds with
is set up on the runner) and both programs must print the same, output and
errors, neither timing out (`reference`): 66 programs, with those of
`REFERENCE_PROGRAMS`, which are there for what the layer and the library
were once found to do otherwise than Go on Windows (a failing process
below a deep call, a trace longer than its pipe, links, `put_env` in
another case, a large environment).

## Still to do

- The gates whose checks are code of their own rather than programs with
  their frozen results: they drive the Linux compilers and tools
  (`scripts/limited`, `/bin/sh`, `/proc`, `ptrace`), and run on Linux.
  Of the gates that keep programs, CI's Windows job runs 34; speed and
  memory_reclaim measure, testing runs test files with `alchem` (CI runs
  `alchem.exe test`), and the 12 programs of several files (macros,
  protocols) are bundled where they are compiled.
- The layer's table of mappings (1024) only lets go what `mremap` moved:
  `munmap` decommits a mapping and keeps its entry. A program that maps
  more often than that ran as it should in the reference program for it,
  but a copy made after would not keep what it wrote to the later ones.
- `read` and `write` give Windows a count of 32 bits: one of 4 GiB or more
  is cut. `renameat` with two directory descriptors takes the second path
  from the working directory. Nothing of the library reaches either.
