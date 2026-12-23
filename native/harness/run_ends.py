#!/usr/bin/env python3
"""What becomes of a program when the alchem that runs it is ended.

    run_ends.py [--only WORD] ALCHEM        every case, about a minute
    verify(COMPILER)                        one or two of each kind (BRIEF),
                                            as the gates run them

`alchem run FILE` and `alchem FILE` become the program: one process, whose
number, exit status, signals, terminal and standard input are the
program's. `alchem test` and `alchem alx`, which go on after a program,
pass the signal that ends them on to it, wait for it and end after it, by
that signal; and where they are killed, which nothing can catch, their
programs are still ended.

Each command is ended by each signal, with a program that ends at once, one
that computes without a pause, one that takes its time over the signal, one
that ignores it, and one with a process of its own. After each, no process
of it is left (all have a word in their environment) and nothing in its
temporary directory.

A program written in Alchem cannot catch a signal; a library of its own can
(TRAP, built with the system's C compiler).
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import argparse
import itertools
import os
import pty
import re
import resource
import shutil
import signal
import subprocess
import sys
import tempfile
import time

HEADER = Path(__file__).resolve().parents[1] / 'nif'
TRAP = r'''#include "alchem_nif.h"
#include <signal.h>
static volatile sig_atomic_t seen, times;
static void on(int s) { seen = s; times++; }
static int64_t trap(alchem_env *env, int64_t how) {
  int all[] = {SIGTERM, SIGHUP, SIGINT, SIGQUIT};
  for (int i = 0; i < 4; i++) signal(all[i], how ? on : SIG_IGN);
  return 0;
}
static int64_t got(alchem_env *env, int64_t unused) { return seen; }
static int64_t count(alchem_env *env, int64_t unused) { return times; }
static const alchem_nif_entry entries[] = {{"trap", "i:i", trap}, {"got", "i:i", got}, {"count", "i:i", count}};
ALCHEM_NIF_INIT(Elixir.Trap, entries)
'''
# What the program does is in ENDS_MODE; it says that it is ready, and what
# it did, in files of the directory ENDS_AT.
MODULE = '''defmodule Trap do
%s
  def at(name), do: System.get_env("ENDS_AT", "") <> "/" <> name

  def ready() do
    File.write!(at("ready.new"), System.pid())
    File.rename(at("ready.new"), at("ready"))
  end

  def act() do
    case System.get_env("ENDS_MODE", "quick") do
      "quick" ->
        ready()
        Process.sleep(600_000)

      "busy" ->
        ready()
        spin(0)
%s
      "parent" ->
        ready()
        System.cmd("sleep", ["600"])

      "deaf-parent" ->
        ready()
        System.cmd("sh", ["-c", "trap '' TERM HUP INT QUIT; while :; do sleep 1; done"])

      "ends" ->
        System.halt(9)

      _ ->
        IO.puts("said")
    end

    0
  end

  def spin(n), do: spin(n + 1)
end
'''
# What a program that catches signals has more (the modes slow and deaf).
CATCHES = '''  @on_load :load

  def load do
    NIF.load("%s")
  end

  @spec trap(integer) :: integer
  def trap(_how), do: NIF.error(:nif_not_loaded)

  @spec got(integer) :: integer
  def got(_unused), do: NIF.error(:nif_not_loaded)

  @spec count(integer) :: integer
  def count(_unused), do: NIF.error(:nif_not_loaded)

  def slow() do
    if got(0) == 0 do
      Process.sleep(10)
      slow()
    else
      Process.sleep(800)
      File.write!(at("ended"), "#{got(0)} #{count(0)}")
      System.halt(7)
    end
  end
'''
CAUGHT = '''
      "slow" ->
        trap(1)
        ready()
        slow()

      "deaf" ->
        trap(0)
        ready()
        Process.sleep(600_000)
'''
PLAIN = MODULE % ('', '')
MAIN = '''defmodule Main do
  import "trap.alc"

  def main() do
    Trap.act()
  end
end
'''
TEST = '''defmodule %sTest do
  import "trap.alc"

  test "acts" do
    assert Trap.act() == 0
  end
end
'''
# The cases of a pull request: each command, each way of ending, and each
# kind of program at least once.
BRIEF = {'run quick TERM', 'run busy KILL', 'run slow INT', 'run deaf TERM', 'script slow TERM', 'script quick KILL',
         'test quick TERM', 'test slow HUP', 'test slow KILL', 'test deaf-parent TERM', 'test deaf KILL', 'test parent TERM',
         'tests at once slow TERM', 'tests at once deaf KILL', 'fixtures slow TERM', 'fixtures quick KILL', 'alx slow TERM', 'alx quick KILL'}
GRACE = 10  # seconds a program has once the signal is passed on
MAC = sys.platform == 'darwin'


def processes(word):
    """The processes whose environment has the word: number -> command."""
    found = {}
    if MAC:
        for line in subprocess.run(['ps', '-axEww', '-o', 'pid=,stat=,command='], capture_output=True, text=True, errors='replace').stdout.splitlines():
            number, state, command = line.split(None, 2) if len(line.split(None, 2)) == 3 else (line.split()[0], 'Z', '')
            if word in command and 'Z' not in state:
                found[int(number)] = command[:120]
        return found
    for entry in Path('/proc').iterdir():
        if entry.name.isdigit():
            try:
                if word.encode() in (entry / 'environ').read_bytes():
                    found[int(entry.name)] = (entry / 'cmdline').read_bytes().replace(b'\0', b' ').decode(errors='replace')[:120]
            except OSError:
                pass
    return found


class Case:
    """A command started, its program ready, then ended by a signal."""
    numbers = itertools.count()
    catches = ''

    def __init__(self, base, alchem, arguments, mode, files, *, stdin=subprocess.DEVNULL, prefix=(), ready=True, **settings):
        self.at = base / f'case{next(Case.numbers):04}'
        self.word = f'ENDS_AT={self.at}'
        self.work = self.at / 'work'
        self.temporary = self.at / 'tmp'
        for directory in (self.at, self.work, self.temporary, self.at / 'home'):
            directory.mkdir()
        for name, text in files.items():
            # (The library only where it is used: it takes longer to compile.)
            (self.work / name).write_text(text if mode in ('slow', 'deaf') else text.replace(Case.catches, PLAIN))
        self.environment = {'PATH': os.environ['PATH'], 'HOME': str(self.at / 'home'), 'TMPDIR': str(self.temporary), 'ENDS_AT': str(self.at), 'ENDS_MODE': mode,
                            'ALCHEM_CACHE': str(base / 'cache'), 'LANG': 'C.UTF-8', **settings}
        self.out = (self.at / 'out').open('wb')
        self.process = subprocess.Popen([*prefix, str(alchem), *arguments], cwd=self.work, env=self.environment, stdin=stdin, stdout=self.out, stderr=subprocess.STDOUT)
        if ready:
            self.started()

    def started(self):
        """The program says that it is ready; its command ends before only
        where something is wrong."""
        self.until(lambda: (self.at / 'ready').exists() or self.process.poll() is not None, 90, 'the program did not start')
        assert (self.at / 'ready').exists(), ('it ended before it was ready', self.process.returncode, self.said())

    def until(self, what, seconds, why):
        started = time.monotonic()
        while not what():
            waited = time.monotonic() - started
            assert waited < seconds, (why, self.said(), processes(self.word))
            time.sleep(0.03 if waited < 2 else 0.3)

    def said(self):
        return (self.at / 'out').read_text(errors='replace')

    def program(self):
        return int((self.at / 'ready').read_text())

    def end(self, number):
        """The status of the command, how long it took to end, and whether
        its program was still there then."""
        started = time.monotonic()
        os.kill(self.process.pid, number)
        status = self.process.wait(timeout=40)
        left = self.program() in processes(self.word) if (self.at / 'ready').exists() else False
        return status, time.monotonic() - started, left

    def gone(self, seconds=2.0):
        """No process is left, and nothing in the temporary directory."""
        try:
            self.until(lambda: not processes(self.word), seconds, 'processes are left')
            self.until(lambda: not list(self.temporary.iterdir()), 1, f'left in the temporary directory: {list(self.temporary.iterdir())}')
            left = [name.name for name in self.work.iterdir() if name.name.startswith('.alchem')]
            assert not left, ('left in the directory', left)
        finally:
            self.over()

    def over(self):
        """Nothing of the test's own is left, whatever failed."""
        for number in processes(self.word):
            try:
                os.kill(number, signal.SIGKILL)
            except OSError:
                pass
        if self.process.poll() is None:
            self.process.kill()
        self.process.wait()
        self.out.close()


def verify(compiler):
    from importlib.util import module_from_spec, spec_from_file_location
    spec = spec_from_file_location('build_alchem', Path(__file__).resolve().parents[1] / 'scripts/build-alchem.py')
    builder = module_from_spec(spec)
    spec.loader.exec_module(builder)
    with tempfile.TemporaryDirectory(prefix='alchem-ends-tool-') as directory:
        alchem = Path(directory) / 'alchem'
        compiler = Path(compiler).resolve()
        builder.build(compiler, alchem, builder.platform_of(compiler).startswith('darwin/'))
        print('PASS run_ends: ' + ended(alchem))


def ended(alchem, only=None):
    """Every case whose name has the word, or those of BRIEF."""
    alchem = Path(alchem).resolve()
    # SIGQUIT asks for a core, which a machine that gives them to a program
    # (|/usr/lib/...) takes minutes to write out: the memory a program
    # reserves is 16 GiB. A limit of one byte asks for none.
    resource.setrlimit(resource.RLIMIT_CORE, (1, 1))
    compiler = shutil.which('cc')
    assert compiler, 'no C compiler: a program that catches a signal needs one'
    names = {signal.SIGTERM: 'TERM', signal.SIGHUP: 'HUP', signal.SIGINT: 'INT', signal.SIGQUIT: 'QUIT', signal.SIGKILL: 'KILL'}
    with tempfile.TemporaryDirectory(prefix='alchem-ends-') as given:
        base = Path(given).resolve()
        (base / 'trap.c').write_text(TRAP)
        library = base / 'trap.so'  # (as NIF.load names one, on macOS too)
        subprocess.run([compiler, '-shared', '-fPIC', '-O1', f'-I{HEADER}', '-o', str(library), str(base / 'trap.c')], check=True)
        module = Case.catches = MODULE % (CATCHES % (base / 'trap'), CAUGHT)
        run = {'trap.alc': module, 'main.alc': MAIN}
        script = {'main.exs': module + '\nTrap.act()\n'}
        tests = {'trap.alc': module, 'a_test.alc': TEST % 'A'}
        two = {**tests, 'b_test.alc': TEST % 'B'}
        fixtures = {'trap.alc': module, 'fixtures/a.alc': MAIN.replace('"trap.alc"', '"../trap.alc"'), 'fixtures/a.stdout': 'said\n'}
        cases = []

        def case(name):
            def held(function):
                cases.append((name, function))
                return function
            return held

        # What the program itself does with each signal is what the command
        # does: it is the program.
        for word, arguments, files in (('run', ['run', 'main.alc'], run), ('script', ['main.exs'], script)):
            for number, name in names.items():
                for mode in ('quick', 'busy') if word == 'run' else ('quick',):
                    @case(f'{word} {mode} {name}')
                    def one(arguments=arguments, files=files, number=number, mode=mode):
                        c = Case(base, alchem, arguments, mode, files)
                        assert c.program() == c.process.pid, 'the program is a process of its own'
                        assert len(processes(c.word)) == 1, processes(c.word)
                        # (Not even while it runs.)
                        assert not list(c.temporary.iterdir()), list(c.temporary.iterdir())
                        status, _, left = c.end(number)
                        assert status == -number and not left, (status, left)
                        c.gone()
                if number == signal.SIGKILL:
                    continue

                @case(f'{word} slow {name}')
                def one(arguments=arguments, files=files, number=number):
                    c = Case(base, alchem, arguments, 'slow', files)
                    status, took, _ = c.end(number)
                    assert (status, (c.at / 'ended').read_text()) == (7, f'{int(number)} 1') and took > 0.7, (status, took)
                    c.gone()

                @case(f'{word} deaf {name}')
                def one(arguments=arguments, files=files, number=number):
                    c = Case(base, alchem, arguments, 'deaf', files)
                    os.kill(c.process.pid, number)
                    time.sleep(0.5)
                    assert c.process.poll() is None, 'a signal the program ignores ended it'
                    assert c.end(signal.SIGKILL)[0] == -signal.SIGKILL
                    c.gone()

        @case('run: the exit status, the arguments, standard input and output')
        def one():
            text = 'defmodule Echo do\n  def main() do\n    IO.write(IO.read(:eof))\n    IO.puts(:stderr, Enum.join(System.argv(), "|"))\n    System.halt(5)\n  end\nend\n'
            c = Case(base, alchem, ['run', 'echo.alc', '--', 'a b', '--c'], '', {'echo.alc': text}, stdin=subprocess.PIPE, ready=False)
            c.process.stdin.write(b'given')
            c.process.stdin.close()
            assert (c.process.wait(timeout=60), c.said()) == (5, 'givena b|--c\n'), c.said()
            c.gone()

        @case('run: a terminal is the program\'s, with its keys')
        def one():
            # (Ctrl+C: the terminal's own signal, to all that are in front.)
            ours, theirs = pty.openpty()
            c = Case(base, alchem, ['run', 'main.alc'], 'slow', run, stdin=theirs, prefix=[sys.executable, '-c', 'import fcntl, os, sys, termios; os.setsid(); fcntl.ioctl(0, termios.TIOCSCTTY, 0); os.execv(sys.argv[1], sys.argv[1:])'])
            os.close(theirs)
            os.write(ours, b'\x03')
            assert c.process.wait(timeout=20) == 7 and (c.at / 'ended').read_text() == '2 1', (c.at / 'ended').read_text()
            os.close(ours)
            c.gone()

        @case('run: no cache to keep the program in')
        def one():
            c = Case(base, alchem, ['run', 'main.alc'], 'quick', run, ALCHEM_CACHE='/dev/null/none')
            assert c.program() == c.process.pid
            c.until(lambda: len(processes(c.word)) == 1 and not list(c.temporary.iterdir()), 2, 'the program is not alone')
            assert c.end(signal.SIGTERM)[0] == -signal.SIGTERM
            c.gone()

        @case('run: a kept program that cannot be started is built again')
        def one():
            c = Case(base, alchem, ['run', 'main.alc'], '', run, ready=False, ALCHEM_CACHE=str(base / 'spoiled'))
            assert c.process.wait(timeout=60) == 0, c.said()
            for kept in (base / 'spoiled/programs').rglob('*'):
                if kept.is_file():
                    kept.chmod(0o600)
            c.over()
            c = Case(base, alchem, ['run', 'main.alc'], '', run, ready=False, ALCHEM_CACHE=str(base / 'spoiled'))
            assert (c.process.wait(timeout=60), c.said()) == (0, 'said\n'), c.said()
            c.gone()

        @case('run: ended while it compiles')
        def one():
            # (At a different moment each time: a folder of its own is there
            # from early on.)
            functions = ''.join(f'  def f{i}(x: integer): integer do\n    if x > {i} do x * {i} + f{max(i - 1, 0)}(x - 1) else x end\n  end\n' for i in range(600))
            big = {'main.alc': 'defmodule Main do\n' + functions + '  def main() do\n    IO.puts(f599(3))\n  end\nend\n'}
            for number in (signal.SIGTERM, signal.SIGKILL):
                for arguments in (['run', 'main.alc'], ['check', 'main.alc']):
                    c = Case(base, alchem, arguments, '', big, ready=False, ALCHEM_CACHE=str(c_cache(base)))
                    c.until(lambda: list(c.temporary.iterdir()) or c.process.poll() is not None, 60, 'no folder was made')
                    assert c.process.poll() is None, c.said()
                    assert c.end(number)[0] == -number
                    c.gone()

        # A command that goes on after its programs.
        for word, arguments, files, inputs in (('test', ['test', 'a_test.alc'], tests, None), ('tests at once', ['test', '--jobs', '2', '.'], two, None),
                                               ('fixtures', ['test', 'fixtures'], fixtures, None), ('alx', ['alx'], {'trap.alc': module}, b'import "trap.alc"\nTrap.act()\n')):
            def started(mode, arguments=arguments, files=files, inputs=inputs, **settings):
                placed = {name: text for name, text in files.items() if '/' not in name}
                c = Case.__new__(Case)
                stdin = subprocess.PIPE if inputs else subprocess.DEVNULL
                prefix = ()
                if len(placed) != len(files):
                    # The directory of fixtures is made by a shell before alchem is.
                    prefix = [sys.executable, '-c', 'import os, sys; from pathlib import Path; Path("fixtures").mkdir(); [Path(n.replace("__", "/")).write_text(Path(n).read_text()) for n in os.listdir(".") if "__" in n]; os.execv(sys.argv[1], sys.argv[1:])']
                    placed = {name.replace('/', '__'): text for name, text in files.items()}
                c.__init__(base, alchem, arguments, mode, placed, stdin=stdin, prefix=prefix, ready=False, **settings)
                if inputs:
                    c.process.stdin.write(inputs)
                    c.process.stdin.flush()
                c.started()
                return c
            for number, name in names.items():
                @case(f'{word} quick {name}')
                def one(started=started, number=number):
                    c = started('quick')
                    status, took, left = c.end(number)
                    assert status == -number and took < 5, (status, took)
                    # (Killed, it is not there to wait.)
                    assert number == signal.SIGKILL or not left, 'it ended before its program'
                    c.gone()
                if name in ('HUP', 'QUIT') and word != 'test':
                    continue

                @case(f'{word} slow {name}')
                def one(started=started, number=number):
                    c = started('slow')
                    status, took, left = c.end(number)
                    assert status == -number, status
                    if number == signal.SIGKILL:
                        c.until(lambda: (c.at / 'ended').exists(), 5, 'the program was not given its time')
                        assert (c.at / 'ended').read_text().split()[0] == str(int(signal.SIGTERM))
                    else:
                        assert not left and took > 0.7 and (c.at / 'ended').read_text() == f'{int(number)} 1', (left, took, (c.at / 'ended').read_text())
                    c.gone()
                if name not in ('TERM', 'KILL'):
                    continue
                for mode in ('deaf', 'parent', 'deaf-parent'):
                    if mode == 'deaf-parent' and word != 'test':
                        continue

                    @case(f'{word} {mode} {name}')
                    def one(started=started, number=number, mode=mode):
                        c = started(mode)
                        if 'parent' in mode:
                            c.until(lambda: any('sleep' in command for command in processes(c.word).values()), 5, 'no process of its own')
                        status, took, left = c.end(number)
                        assert status == -number, status
                        if number != signal.SIGKILL:
                            assert not left and (took > GRACE - 1) == ('deaf' in mode), (left, took)
                        c.gone(GRACE + 8)

        @case('tests at once: more files than are run at a time')
        def one():
            many = {'trap.alc': module, **{f't{i}_test.alc': TEST % f'T{i}' for i in range(5)}}
            c = Case(base, alchem, ['test', '--jobs', '2', '.'], 'quick', many)
            status, took, left = c.end(signal.SIGTERM)
            assert status == -signal.SIGTERM and took < 5 and not left, (status, took, left)
            c.gone()

        @case('test: Ctrl+C at a terminal reaches the program once')
        def one():
            ours, theirs = pty.openpty()
            c = Case(base, alchem, ['test', 'a_test.alc'], 'slow', tests, stdin=theirs, prefix=[sys.executable, '-c', 'import fcntl, os, sys, termios; os.setsid(); fcntl.ioctl(0, termios.TIOCSCTTY, 0); os.execv(sys.argv[1], sys.argv[1:])'])
            os.close(theirs)
            os.write(ours, b'\x03')
            assert c.process.wait(timeout=20) == -signal.SIGINT and (c.at / 'ended').read_text() == '2 1', (c.at / 'ended').read_text()
            os.close(ours)
            c.gone()

        @case('test: a signal it was started to ignore is ignored')
        def one():
            # nohup, and a command put behind by a script's &.
            c = Case(base, alchem, ['test', 'a_test.alc'], 'quick', tests, prefix=['nohup'])
            os.kill(c.process.pid, signal.SIGHUP)
            time.sleep(0.5)
            assert c.process.poll() is None and c.program() in processes(c.word), 'nohup did not hold'
            assert c.end(signal.SIGTERM)[0] == -signal.SIGTERM
            c.gone()

        @case('test: stopped and gone on with, as Ctrl+Z and fg do')
        def one():
            # (In a group of its own, as a shell gives a command: one whose
            # session has nobody to go on with it is not stopped.)
            state = lambda number: subprocess.run(['ps', '-o', 'stat=', '-p', str(number)], capture_output=True, text=True).stdout.strip()[:1]
            group = [sys.executable, '-c', 'import os, sys; os.setpgid(0, 0); os.execv(sys.argv[1], sys.argv[1:])']
            plain = subprocess.Popen([*group, shutil.which('sleep'), '30'])
            time.sleep(1)
            os.kill(plain.pid, signal.SIGTSTP)
            time.sleep(0.3)
            stops = state(plain.pid) == 'T'
            plain.kill()
            plain.wait()
            if not stops:
                print('(Ctrl+Z not tried: nothing is stopped by it here)')
                return
            c = Case(base, alchem, ['test', 'a_test.alc'], 'busy', tests, prefix=group)
            os.kill(c.process.pid, signal.SIGTSTP)
            c.until(lambda: state(c.process.pid) == 'T' and state(c.program()) == 'T', 3, 'not both are stopped')
            os.kill(c.process.pid, signal.SIGCONT)
            c.until(lambda: state(c.process.pid) != 'T' and state(c.program()) != 'T', 3, 'not both go on')
            assert c.end(signal.SIGTERM)[0] == -signal.SIGTERM
            c.gone()

        @case('test: a program that ends by itself, and one that a signal ends')
        def one():
            c = Case(base, alchem, ['test', 'a_test.alc'], '', tests, ready=False)
            assert c.process.wait(timeout=60) == 0 and '1 test, 0 failures' in c.said(), c.said()
            # (At once: nothing is left to tidy when it has ended.)
            assert not processes(c.word) and not list(c.temporary.iterdir()), processes(c.word)
            c.gone()
            c = Case(base, alchem, ['test', 'a_test.alc'], 'quick', tests)
            os.kill(c.program(), signal.SIGKILL)
            assert c.process.wait(timeout=20) == 1 and 'stopped before finishing its tests: signal: killed' in c.said(), c.said()
            c.gone()
            c = Case(base, alchem, ['test', 'a_test.alc'], 'ends', tests, ready=False)
            assert c.process.wait(timeout=60) == 1 and 'stopped before finishing its tests: exit status 9' in c.said(), c.said()
            c.gone()

        @case('test: killed together with its watcher')
        def one():
            # (Linux ends the program then; nothing is left to put its
            # folder away.)
            if MAC:
                return
            c = Case(base, alchem, ['test', 'a_test.alc'], 'quick', tests)
            ours = [number for number, command in processes(c.word).items() if number != c.program()]
            assert len(ours) == 2, processes(c.word)
            for number in ours:
                os.kill(number, signal.SIGSTOP)
            for number in ours:
                os.kill(number, signal.SIGKILL)
            c.until(lambda: not processes(c.word), 3, 'the program is left')
            c.over()

        @case('test: the watcher gone')
        def one():
            c = Case(base, alchem, ['test', 'a_test.alc'], 'slow', tests)
            for number in processes(c.word):
                if number not in (c.process.pid, c.program()):
                    os.kill(number, signal.SIGKILL)
            os.kill(c.program(), signal.SIGTERM)
            assert c.process.wait(timeout=20) == 1 and 'exit status 7' in c.said(), c.said()
            c.gone()

        @case('alx: ended while it waits for a line')
        def one():
            for number in (signal.SIGTERM, signal.SIGKILL):
                c = Case(base, alchem, ['alx'], '', {'trap.alc': module}, stdin=subprocess.PIPE, ready=False)
                c.process.stdin.write(b'1 + 1\n')
                c.process.stdin.flush()
                c.until(lambda: 'alx(2)> ' in c.said(), 30, 'no answer')
                assert c.end(number)[0] == -number
                c.gone()

        @case('a package being fetched')
        def one():
            # (A git that never answers.)
            for number in (signal.SIGTERM, signal.SIGKILL):
                tools = Path(tempfile.mkdtemp(prefix='tools-', dir=base))
                (tools / 'git').write_text('#!/bin/sh\nmkdir -p "$TMPDIR/of-git" && rmdir "$TMPDIR/of-git"\necho $$ > "$ENDS_AT/ready.new"\nmv "$ENDS_AT/ready.new" "$ENDS_AT/ready"\nexec sleep 600\n')
                (tools / 'git').chmod(0o755)
                text = MAIN.replace('trap.alc', 'github.com/owner/some@v1.0.0/trap.alc')
                c = Case(base, alchem, ['run', 'main.alc'], '', {'main.alc': text}, PATH=f'{tools}:{os.environ["PATH"]}', ALCHEM_PRIVATE='github.com/owner/*', ALCHEM_CACHE=str(c_cache(base)))
                status, took, left = c.end(number)
                assert status == -number and took < 5 and (number == signal.SIGKILL or not left), (status, took, left)
                c.gone()

        @case('under timeout, by each of its signals')
        def one():
            if not shutil.which('timeout'):
                return
            for arguments, files in ((['run', 'main.alc'], run), (['test', 'a_test.alc'], tests)):
                for given_signal, status in (('TERM', 124), ('KILL', 137)):
                    c = Case(base, alchem, arguments, 'quick', files, prefix=['timeout', '-s', given_signal, '4'])
                    got = c.process.wait(timeout=60)
                    assert got in (status, status - 256, -9), (arguments, given_signal, got)
                    c.gone()

        assert not BRIEF - {name for name, _ in cases}, BRIEF - {name for name, _ in cases}
        chosen = [(name, function) for name, function in cases if (name in BRIEF or ': ' in name or name.startswith(('under ', 'a '))) and only is None or only is not None and only in name]

        def tried(job):
            name, function = job
            try:
                function()
                return name, None
            except (AssertionError, OSError, subprocess.TimeoutExpired) as why:
                print(f'FAIL {name}: {repr(why)[:600]}', file=sys.stderr, flush=True)
                return name, repr(why)[:600]
        with ThreadPoolExecutor(6) as pool:
            results = list(pool.map(tried, chosen))
        failed = [(name, why) for name, why in results if why]
        # Whatever a failed case left is not left by the test.
        for number in processes(f'ENDS_AT={base}'):
            try:
                os.kill(number, signal.SIGKILL)
            except OSError:
                pass
        assert not failed, f'{len(failed)} of {len(results)} cases:\n' + '\n'.join(f'  {name}: {why}' for name, why in failed)
    return f'{len(results)} cases of a command that is ended while its program runs: the program is the command\'s own process, or ends before it, is given its time, and nothing is left'


def c_cache(base):
    """A cache with nothing in it, so that the program is compiled."""
    return Path(tempfile.mkdtemp(prefix='empty-', dir=base))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('--only', default='')
    parser.add_argument('alchem')
    given = parser.parse_args()
    print('PASS run_ends: ' + ended(given.alchem, given.only))
