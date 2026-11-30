#!/usr/bin/env python3
"""Every function of a library module is called in the module's test file.

tests/fixtures/<module>_module_test.alc (io_ansi_module_test.alc for
IO.ANSI) holds a module's tests: what each function gives, at its bounds
and where it fails, as docs/library-reference.md says and the pinned
compiler's programs give it. The fixtures run under both compilers, so a
test is also a comparison of the two.

Here: every function the reference documents for a module that has such a
file is called in it, by its full name. A module without a file yet is
named in WITHOUT, which only gets shorter: a module there that has a file,
or one that is nowhere, fails.
"""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
REPOSITORY = ROOT.parent
# The modules that have no test file of their own yet.
WITHOUT = ['Agent', 'Atom', 'Base', 'Binary', 'Bitwise', 'Calendar', 'Crypto', 'Date', 'DateTime', 'DiskStore', 'DynamicSupervisor',
           'Enum', 'File', 'Float', 'Gen', 'HTTP', 'IO', 'Integer', 'JSON', 'List', 'Logger', 'Map', 'MapSet', 'Markup',
           'NaiveDateTime', 'Node', 'OptionParser', 'Path', 'Port', 'Process', 'Range', 'Regex', 'Registry', 'Server', 'Stream',
           'String', 'Supervisor', 'System', 'TCP', 'Task', 'Task.Supervisor', 'Time', 'UDP', 'Version', 'WebSocket']


def documented():
    """{module: its documented functions}, from the reference's headings."""
    found = {}
    for name in re.findall(r'^#+ `?([A-Z][A-Za-z.]*\.[a-z_0-9?!]+)', (REPOSITORY / 'docs/library-reference.md').read_text(), re.M):
        module, function = name.rsplit('.', 1)
        found.setdefault(module, set()).add(function)
    return found


def test_file(module):
    return REPOSITORY / 'tests/fixtures' / (module.lower().replace('.', '_') + '_module_test.alc')


def verify(compiler=None):
    modules = documented()
    stale = [module for module in WITHOUT if module not in modules or test_file(module).exists()]
    assert not stale, ('named in WITHOUT, but they have a test file or are no module', stale)
    lacking = [module for module in modules if module not in WITHOUT and not test_file(module).exists()]
    assert not lacking, ('modules with no test file, not named in WITHOUT', lacking)
    covered = 0
    for module in sorted(modules):
        if module in WITHOUT:
            continue
        text = test_file(module).read_text()
        uncalled = sorted(function for function in modules[module] if not re.search(r'(?<![\w.])' + re.escape(f'{module}.{function}') + r'\(', text))
        assert not uncalled, (test_file(module).name, 'calls none of', uncalled)
        covered += len(modules[module])
    total = sum(map(len, modules.values()))
    print(f'module_tests: {len(modules) - len(WITHOUT)} of {len(modules)} modules have a test file that calls every function of theirs ({covered} of {total} functions)')


if __name__ == '__main__':
    verify()
