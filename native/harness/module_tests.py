#!/usr/bin/env python3
"""Every function of a library module is called in the module's test file.

tests/fixtures/<module>_module_test.alc (io_ansi_module_test.alc for
IO.ANSI), or the same name in native/tests/fixtures for a module whose
results follow Elixir where the frozen Go reference's do not, holds a
module's tests: what each function gives, at its bounds
and where it fails, as docs/library-reference.md says and the pinned
compiler's programs give it. The fixtures run under both compilers, so a
test is also a comparison of the two.

Here: every function the reference documents for a module that has such a
file is called in it, by its full name. A module without a file yet is
named in WITHOUT, which only gets shorter: a module there that has a file,
or one that is nowhere, fails.

A function no test file can call is named in ELSEWHERE with the gate whose
programs call it, which is checked. One the native compiler has and the
frozen Go reference does not is tested against Elixir instead, in the
programs of tests/elixir (elixir_programs).
"""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
# The modules that have no test file of their own yet.
WITHOUT = []

# The functions a test file cannot call, each with the gate whose programs
# call it: one reads the standard input of the test run itself,
# System.stop ends it, NIF.wait needs a library of C with a thread, and
# NIF.bytes an address a library gave.
ELSEWHERE = {'NIF.wait': 'native_functions', 'NIF.bytes': 'native_functions', 'NIF.callback': 'native_functions', 'IO.gets': 'system', 'IO.read_line': 'io_input', 'IO.read_all': 'io_input', 'IO.stream': 'system',
             'System.stop': 'processes', 'Process.alive?': 'elixir_programs',
             **{f'Supervisor.{name}': 'elixir_programs' for name in ('child_spec', 'count_children', 'delete_child', 'init', 'restart_child', 'start_child', 'terminate_child', 'which_children')},
             'DynamicSupervisor.init': 'elixir_programs', 'Task.child_spec': 'elixir_programs', 'Agent.child_spec': 'elixir_programs',
             'Registry.lock': 'elixir_programs', 'Path.relative_to_cwd': 'elixir_programs', 'IO.binwrite': 'elixir_programs', 'OptionParser.parse!': 'elixir_programs', 'OptionParser.parse_head!': 'elixir_programs', 'IO.getn': 'elixir_programs', 'Version.compile_requirement': 'elixir_programs', 'System.at_exit': 'elixir_programs', 'System.unique_integer': 'elixir_programs', 'System.schedulers': 'elixir_programs', 'System.schedulers_online': 'elixir_programs',
             **{f'Logger.{name}': 'elixir_programs' for name in ('notice', 'critical', 'alert', 'emergency')}}


def gate_text(gate):
    """What a gate's programs are: its harness file, for elixir_programs
    the programs of tests/elixir, and for native_functions the scripts of
    tests/native."""
    text = (ROOT / 'harness' / f'{gate}.py').read_text()
    if gate == 'elixir_programs':
        text += ''.join(path.read_text() for path in sorted((ROOT / 'tests/elixir').rglob('*.alc')))
    if gate == 'native_functions':
        text += ''.join(path.read_text() for path in sorted((ROOT / 'tests/native').glob('*.exs')))
    return text


def documented():
    """{module: its documented functions}, from the reference's headings."""
    found = {}
    for name in re.findall(r'^#+ `?([A-Z][A-Za-z.]*\.[a-z_0-9?!]+)', (REPOSITORY / 'docs/library-reference.md').read_text(), re.M):
        module, function = name.rsplit('.', 1)
        found.setdefault(module, set()).add(function)
    return found


def test_file(module):
    name = module.lower().replace('.', '_') + '_module_test.alc'
    native = ROOT / 'tests/fixtures' / name
    return native if native.exists() else REPOSITORY / 'tests/fixtures' / name


def verify(compiler=None):
    modules = documented()
    assert all(name.rsplit('.', 1)[1] in modules.get(name.rsplit('.', 1)[0], ()) for name in ELSEWHERE), ELSEWHERE
    stale = [module for module in WITHOUT if module not in modules or test_file(module).exists()]
    assert not stale, ('named in WITHOUT, but they have a test file or are no module', stale)
    lacking = [module for module in modules if module not in WITHOUT and not test_file(module).exists()]
    assert not lacking, ('modules with no test file, not named in WITHOUT', lacking)
    covered = 0
    for module in sorted(modules):
        if module in WITHOUT:
            continue
        text = test_file(module).read_text()
        called = lambda function, where: re.search(r'(?<![\w.])' + re.escape(f'{module}.{function}') + r'\(', where)
        uncalled = sorted(function for function in modules[module] if f'{module}.{function}' not in ELSEWHERE and not called(function, text))
        assert not uncalled, (test_file(module).name, 'calls none of', uncalled)
        for function in modules[module]:
            gate = ELSEWHERE.get(f'{module}.{function}')
            if gate:
                assert not called(function, text), (f'{module}.{function}', 'is called in its test file, and named in ELSEWHERE')
                assert called(function, gate_text(gate)), (f'{module}.{function}', 'is not called in harness', gate)
        covered += sum(f'{module}.{function}' not in ELSEWHERE for function in modules[module])
    total = sum(map(len, modules.values()))
    print(f'module_tests: {len(modules) - len(WITHOUT)} of {len(modules)} modules have a test file that calls every function of theirs ({covered} of {total} functions)')


if __name__ == '__main__':
    verify()
