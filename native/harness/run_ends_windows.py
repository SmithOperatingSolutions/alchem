#!/usr/bin/env python3
"""What becomes of a program on Windows when the alchem.exe that runs it is
ended (harness/run_ends.py is the same for Linux and macOS).

    run_ends_windows.py ALCHEM [LIBRARY]

By TerminateProcess, which nothing sees, by Ctrl+Break and by Ctrl+C, which
each program of a console gets: alchem run, test and alx. The program ends
at once, or has a process of its own, or takes its time over the event
(LIBRARY: trap.dll, made of TRAP by a C compiler; without it that is left
out). No process is left, and nothing in %TEMP% where alchem could put it
away. A program that leaves another one to go on, on purpose, may.

A process counts as started by another only if it was created no earlier:
Windows gives the number of a process that has ended to a new one, and the
system's own processes, started by one long gone, would else be taken for
the case's and ended with it.

Each case is named as it starts, and a run that has not ended in ten
minutes (one takes two or three) writes where every thread stands and ends
with a failure: a wait that never ends says which case it is and where.
"""
from pathlib import Path
import ctypes
import faulthandler
from ctypes import wintypes
import itertools
import os
import signal
import subprocess
import sys
import tempfile
import time

TRAP = r'''#include "alchem_nif.h"
#include <windows.h>
static volatile LONG seen;
static BOOL WINAPI on(DWORD kind) { InterlockedExchange(&seen, (LONG)kind + 1); return TRUE; }
static int64_t trap(alchem_env *env, int64_t unused) { return SetConsoleCtrlHandler(on, TRUE); }
static int64_t got(alchem_env *env, int64_t unused) { return seen; }
static const alchem_nif_entry entries[] = {{"trap", "i:i", trap}, {"got", "i:i", got}};
ALCHEM_NIF_INIT(Elixir.Act, entries)
'''
ACT = '''defmodule Act do
%s
  def at(name), do: System.get_env("ENDS_AT", "") <> "/" <> name

  def ready() do
    own = at("ready." <> System.pid() <> ".new")
    File.write!(own, System.pid())
    File.rename(own, at("ready"))
  end

  def act() do
    case System.get_env("ENDS_MODE", "") do
      "quick" ->
        ready()
        Process.sleep(600_000)

      "busy" ->
        ready()
        spin(0)

      "parent" ->
        ready()
        System.cmd("ping", ["-n", "600", "127.0.0.1"])

      "leaves" ->
        System.cmd("powershell", ["-NoProfile", "-Command", "Start-Process ping -ArgumentList '-n','60','127.0.0.1' -WindowStyle Hidden"])
%s
      _ ->
        IO.puts("said")
    end

    0
  end

  def spin(n), do: spin(n + 1)
end
'''
CATCHES = '''  @on_load :load

  def load do
    NIF.load("%s")
  end

  @spec trap(integer) :: integer
  def trap(_unused), do: NIF.error(:nif_not_loaded)

  @spec got(integer) :: integer
  def got(_unused), do: NIF.error(:nif_not_loaded)

  def slow() do
    if got(0) == 0 do
      Process.sleep(10)
      slow()
    else
      Process.sleep(800)
      File.write!(at("ended"), "#{got(0)}")
      System.halt(7)
    end
  end
'''
CAUGHT = '''
      "slow" ->
        trap(0)
        ready()
        slow()
'''
MAIN = 'defmodule Main do\n  import "act.alc"\n\n  def main() do\n    Act.act()\n  end\nend\n'
TEST = 'defmodule %sTest do\n  import "act.alc"\n\n  test "acts" do\n    assert Act.act() == 0\n  end\nend\n'
BROKEN = 0xC000013A  # the status of a program that Ctrl+C or Ctrl+Break ended
numbers = itertools.count()


class Entry(ctypes.Structure):
    _fields_ = [('size', wintypes.DWORD), ('usage', wintypes.DWORD), ('number', wintypes.DWORD), ('heap', ctypes.c_void_p), ('module', wintypes.DWORD),
                ('threads', wintypes.DWORD), ('parent', wintypes.DWORD), ('priority', wintypes.LONG), ('flags', wintypes.DWORD), ('name', ctypes.c_wchar * 260)]


def running():
    """Every process: number -> (its parent's, its name)."""
    kernel = ctypes.WinDLL('kernel32')
    kernel.CreateToolhelp32Snapshot.restype = wintypes.HANDLE
    kernel.CreateToolhelp32Snapshot.argtypes = [wintypes.DWORD, wintypes.DWORD]
    for call in (kernel.Process32FirstW, kernel.Process32NextW):
        call.argtypes = [wintypes.HANDLE, ctypes.POINTER(Entry)]
    kernel.CloseHandle.argtypes = [wintypes.HANDLE]
    snapshot = kernel.CreateToolhelp32Snapshot(2, 0)
    entry, found = Entry(), {}
    entry.size = ctypes.sizeof(Entry)
    more = kernel.Process32FirstW(snapshot, ctypes.byref(entry))
    while more:
        found[entry.number] = (entry.parent, entry.name)
        more = kernel.Process32NextW(snapshot, ctypes.byref(entry))
    kernel.CloseHandle(snapshot)
    return found


def born(number):
    """When a process was created (100 ns since 1601); None for one that cannot be asked, which is the system's or has ended."""
    kernel = ctypes.WinDLL('kernel32')
    kernel.OpenProcess.restype = wintypes.HANDLE
    kernel.OpenProcess.argtypes = [wintypes.DWORD, wintypes.BOOL, wintypes.DWORD]
    kernel.GetProcessTimes.argtypes = [wintypes.HANDLE] + [ctypes.POINTER(wintypes.FILETIME)] * 4
    kernel.CloseHandle.argtypes = [wintypes.HANDLE]
    handle = kernel.OpenProcess(0x1000, False, number)  # PROCESS_QUERY_LIMITED_INFORMATION
    if not handle:
        return None
    created, ended, system, user = (wintypes.FILETIME() for _ in range(4))
    asked = kernel.GetProcessTimes(handle, ctypes.byref(created), ctypes.byref(ended), ctypes.byref(system), ctypes.byref(user))
    kernel.CloseHandle(handle)
    return (created.dwHighDateTime << 32) + created.dwLowDateTime if asked else None


def below(number):
    """The processes a process started, and theirs.

    Windows keeps with each process the number of the one that started it,
    and gives that number to a new process once its owner has ended: a
    process is below another only if it was created no earlier. (Else
    winlogon.exe and csrss.exe, whose starter ended long ago, stand below
    whichever process was given its number, are found left when the case
    ends, and are then ended with what the case started.)
    """
    everyone, found, new, births = running(), {}, {number}, {number: born(number)}
    while new:
        children = {}
        for n, (parent, _) in everyone.items():
            if parent in new and n not in found and n != number:
                at = born(n)
                if at is not None and births[parent] is not None and at >= births[parent]:
                    children[n] = at
        births.update(children)
        new = set(children)
        found.update({n: everyone[n][1] for n in new})
    return found


def until(what, seconds, why):
    end = time.monotonic() + seconds
    while not what():
        assert time.monotonic() < end, why() if callable(why) else why
        time.sleep(0.05)


def case(base, alchem, act, arguments, mode, how, inputs=None):
    """One command ended one way: its status."""
    at = base / f'case{next(numbers)}'
    (at / 'temp').mkdir(parents=True)
    (at / 'act.alc').write_text(act, newline='\n')
    (at / 'main.alc').write_text(MAIN, newline='\n')
    (at / 'tests').mkdir()
    for name in 'AB':
        (at / 'tests' / f'{name}_test.alc').write_text(TEST.replace('act.alc', '../act.alc') % name, newline='\n')
    environment = {**os.environ, 'ENDS_AT': at.as_posix(), 'ENDS_MODE': mode, 'TEMP': str(at / 'temp'), 'TMP': str(at / 'temp'), 'ALCHEM_CACHE': str(base / 'cache')}
    told = ('ended by', how, arguments, mode)
    print('case', at.name, *told, flush=True)
    with (at / 'out').open('wb') as out:
        command = [str(alchem), *arguments]
        if how == 'Ctrl+C':
            # A console of its own, whose every program gets the event but
            # the one that asks for it.
            command = [sys.executable, str(Path(__file__).resolve()), '--in-console', str(at / 'ready'), *command]
        process = subprocess.Popen(command, cwd=at, env=environment, stdin=subprocess.PIPE if inputs else subprocess.DEVNULL, stdout=out, stderr=subprocess.STDOUT,
                                   creationflags=subprocess.CREATE_NEW_CONSOLE if how == 'Ctrl+C' else subprocess.CREATE_NEW_PROCESS_GROUP)
        if inputs:
            process.stdin.write(inputs)
            process.stdin.flush()
        said = lambda: (told, (at / 'out').read_text(errors='replace')[-600:])
        started = {}
        if how:
            until(lambda: (at / 'ready').exists(), 90, said)
            if mode == 'parent':
                until(lambda: any(name.lower() == 'ping.exe' for name in below(process.pid).values()), 10, said)
            started = below(process.pid)
            # (Each program writes its number to a file of its own before
            # it is named ready: two test files run at once, -jobs 2, wrote
            # to one, and their numbers written over each other, 10236 and
            # 264 as 26436, are no process's.)
            # (Read again where Windows refuses it: a second program, at
            # that moment putting its own file in its place, has it held.)
            read = []

            def reads():
                try:
                    read.append((at / 'ready').read_text())
                except PermissionError:
                    return False
                return True
            until(reads, 10, said)
            held = read[-1]
            assert held.isdigit() and int(held) in started, (told, 'ready holds', held, started)
        if how == 'TerminateProcess':
            process.kill()
        elif how == 'Ctrl+Break':
            process.send_signal(signal.CTRL_BREAK_EVENT)
        status = process.wait(timeout=60) & 0xFFFFFFFF
        ended_after = (at / 'ended').exists() if mode == 'slow' else True
        try:
            assert how == 'TerminateProcess' or ended_after, (told, 'alchem ended before its program')
            def left():
                now = running()
                return {n: name for n, name in started.items() if n in now and now[n][1] == name}
            until(lambda: not left(), 3, lambda: (told, 'left', left()))
        finally:
            for number in started:
                subprocess.run(['taskkill', '/F', '/PID', str(number)], capture_output=True)
    if how != 'TerminateProcess' or arguments[0] == 'run':
        assert not list((at / 'temp').iterdir()), (told, 'in %TEMP%', list((at / 'temp').iterdir()))
    return status, (at / 'out').read_text(errors='replace')


def in_console(ready, command):
    """The command in this console, and Ctrl+C once it is ready."""
    kernel = ctypes.WinDLL('kernel32')
    kernel.SetConsoleCtrlHandler(None, False)
    process = subprocess.Popen(command, stdin=sys.stdin)
    kernel.SetConsoleCtrlHandler(None, True)
    until(lambda: Path(ready).exists(), 90, 'not ready')
    time.sleep(0.5)
    kernel.GenerateConsoleCtrlEvent(0, 0)
    return process.wait(timeout=60)


def main():
    if sys.argv[1] == '--in-console':
        status = in_console(sys.argv[2], sys.argv[3:])
        os._exit(status - (1 << 32) if status >> 31 else status)
    faulthandler.dump_traceback_later(600, exit=True)
    alchem = Path(sys.argv[1]).resolve()
    library = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else None
    count = 0
    with tempfile.TemporaryDirectory(prefix='alchem-ends-', ignore_cleanup_errors=True) as given:
        base = Path(given).resolve()
        plain = ACT % ('', '')
        catching = ACT % (CATCHES % library.with_suffix('').as_posix(), CAUGHT) if library else None
        commands = [(['run', 'main.alc'], None), (['test', 'tests/A_test.alc'], None), (['test', '-jobs', '2', 'tests'], None), (['alx'], b'import "act.alc"\nAct.act()\n')]
        for arguments, inputs in commands:
            for how in ('TerminateProcess', 'Ctrl+Break', 'Ctrl+C'):
                modes = ['quick'] + (['busy', 'parent'] if arguments[0] == 'run' or arguments[1:2] == ['tests/A_test.alc'] else []) + (['slow'] if library and how != 'TerminateProcess' else [])
                for mode in modes:
                    status, said = case(base, alchem, catching if mode == 'slow' else plain, arguments, mode, how, inputs)
                    if how != 'TerminateProcess':
                        wanted = 7 if mode == 'slow' and arguments[0] == 'run' else BROKEN
                        assert status == wanted, (arguments, mode, how, hex(status), said[-600:])
                    count += 1
        # Ended by itself: its status, its output, and what it left to go on.
        status, said = case(base, alchem, plain, ['run', 'main.alc'], '', None)
        assert (status, said.strip()) == (0, 'said'), (status, said)
        before = {n for n, (_, name) in running().items() if name.lower() == 'ping.exe'}
        case(base, alchem, plain, ['run', 'main.alc'], 'leaves', None)
        time.sleep(1)
        after = {n for n, (_, name) in running().items() if name.lower() == 'ping.exe'} - before
        assert after, 'a program left to go on was ended with alchem'
        for number in after:
            subprocess.run(['taskkill', '/F', '/PID', str(number)], capture_output=True)
        count += 2
    print(f'PASS run_ends_windows: {count} cases of alchem.exe ended while its program runs{"" if library else " (none that catches the event: no C compiler)"}')


if __name__ == '__main__':
    main()
