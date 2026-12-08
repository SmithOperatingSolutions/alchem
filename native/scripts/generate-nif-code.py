#!/usr/bin/env python3
"""Write the machine code of native calls and callbacks from its sources
(spec/alchem-native.md, "Callbacks"):

- spec/nif-call-x86_64.s, Sys.native on Linux x86-64, into nh_native of
  implementations/alchem/native-system.alc, as byte literals (64 bytes
  each, which the compiler's profile takes);
- spec/nif-entry-x86_64.s, spec/nif-entry-windows.s and spec/nif-entry-arm64.s
  (once as it is, for Linux, and once with DARWIN, for macOS), a callback's
  common entry, into Kernel._nif_entry_code of library/Kernel.alc, and
  spec/nif-take-x86_64.s, spec/nif-take-windows.s and spec/nif-take-arm64.s,
  the queue's take, into Kernel._nif_take_code, and spec/nif-dirty-x86_64.s,
  spec/nif-dirty-windows.s and spec/nif-dirty-arm64.s (for Linux, and with
  DARWIN for macOS), a dirty call's thread, into Kernel._nif_dirty_code, and
  spec/nif-worker-x86_64.s and spec/nif-worker-arm64.s, Linux's pooled thread
  for dirty calls, into Kernel._nif_worker_code, as
  strings of bytes.

On ARM64 the native call is the system layer's (scripts/x86-to-arm64.py),
made with that layer's runtime. Needs GNU as for x86-64 and for ARM64
(scripts/fetch-arm64-tools.sh); run in the container.
"""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
spec = spec_from_file_location('arm64_runtime', ROOT / 'scripts/arm64_runtime.py')
arm64_runtime = module_from_spec(spec)
spec.loader.exec_module(arm64_runtime)


def x86(name):
    with tempfile.TemporaryDirectory(prefix='alchem-nif-') as top:
        work = Path(top)
        subprocess.run(['as', '--64', '-o', str(work / 'code.o'), str(ROOT / 'spec' / name)], check=True)
        subprocess.run(['objcopy', '-O', 'binary', '-j', '.text', str(work / 'code.o'), str(work / 'code.bin')], check=True)
        return (work / 'code.bin').read_bytes()


def arm64(name, darwin=False):
    tools = arm64_runtime.TOOLS
    with tempfile.TemporaryDirectory(prefix='alchem-nif-') as top:
        work = Path(top)
        defines = ['--defsym', 'DARWIN=1'] if darwin else []
        subprocess.run([str(tools / 'aarch64-linux-gnu-as'), *defines, '-o', str(work / 'code.o'), str(ROOT / 'spec' / name)], check=True)
        subprocess.run([str(tools / 'aarch64-linux-gnu-objcopy'), '-O', 'binary', '-j', '.text', str(work / 'code.o'), str(work / 'code.bin')], check=True)
        return (work / 'code.bin').read_bytes()


def text(code):
    return ''.join(f'\\x{b:02X}' for b in code)


def literal(code):
    parts = [code[i:i + 64] for i in range(0, len(code), 64)]
    made = 'b[%s]' % ','.join(map(str, parts[0]))
    for part in parts[1:]:
        made = 'Enum.concat(%s,b[%s])' % (made, ','.join(map(str, part)))
    return made


def chosen(codes, darwin):
    """The body of _nif_entry_code or _nif_take_code: the code of the system
    a, Sys.arm() (0, 1, 3) or -1 on Windows."""
    return ('    if a == 0 do "%s" else\n'
            '      if a == -1 do "%s" else\n'
            '        if a == 3 do "%s" else "%s" end\n'
            '      end\n'
            '    end') % (text(codes['x86']), text(codes['windows']), text(codes['darwin' if darwin else 'arm']), text(codes['arm']))


def replaced(path, pattern, new):
    source = path.read_text()
    found = re.search(pattern, source, re.S)
    assert found, (path, pattern)
    path.write_text(source[:found.start(1)] + new + source[found.end(1):])


def main():
    system = ROOT / 'implementations/alchem/native-system.alc'
    replaced(system, r'if nc_a64\(\)\+nc_win\(\) > 0 do Enum\.concat\(b\[94,95,184,41,35,0,0\],gm_syscall\(\)\) else\n      (.*?)\n    end\n  end', literal(x86('nif-call-x86_64.s')))
    kernel = ROOT / 'library/Kernel.alc'
    entries = {'x86': x86('nif-entry-x86_64.s'), 'windows': x86('nif-entry-windows.s'), 'arm': arm64('nif-entry-arm64.s'), 'darwin': arm64('nif-entry-arm64.s', True)}
    takes = {'x86': x86('nif-take-x86_64.s'), 'windows': x86('nif-take-windows.s'), 'arm': arm64('nif-take-arm64.s')}
    assert all(len(code) <= 512 for code in entries.values()), 'an entry runs into the take at 512'
    kernel.write_text(re.sub(r'(  def _nif_entry_code\(a: integer\): string do\n).*?(\n  end\n)', lambda m: m.group(1) + chosen(entries, True) + m.group(2), kernel.read_text(), count=1, flags=re.S))
    kernel.write_text(re.sub(r'(  def _nif_take_code\(a: integer\): string do\n).*?(\n  end\n)', lambda m: m.group(1) + chosen(takes, False) + m.group(2), kernel.read_text(), count=1, flags=re.S))
    dirties = {'x86': x86('nif-dirty-x86_64.s'), 'windows': x86('nif-dirty-windows.s'), 'arm': arm64('nif-dirty-arm64.s'), 'darwin': arm64('nif-dirty-arm64.s', True)}
    assert all(len(code) <= 256 for code in takes.values()), 'a take runs into the dirty calls\' code at 768'
    assert all(len(code) <= 256 for code in dirties.values()), 'a dirty call\'s code runs into the callbacks\' entries at 1024'
    kernel.write_text(re.sub(r'(  def _nif_dirty_code\(a: integer\): string do\n).*?(\n  end\n)', lambda m: m.group(1) + chosen(dirties, True) + m.group(2), kernel.read_text(), count=1, flags=re.S))
    # A pooled thread for dirty calls, on Linux only: macOS runs them on
    # libdispatch's threads and Windows on its own pool.
    workers = {'x86': x86('nif-worker-x86_64.s'), 'windows': b'', 'arm': arm64('nif-worker-arm64.s'), 'darwin': b''}
    assert all(len(code) <= 256 for code in workers.values()), 'a pooled thread runs past the callbacks\' code at 65536'
    kernel.write_text(re.sub(r'(  def _nif_worker_code\(a: integer\): string do\n).*?(\n  end\n)', lambda m: m.group(1) + chosen(workers, True) + m.group(2), kernel.read_text(), count=1, flags=re.S))
    print('wrote the native calls\' and callbacks\' machine code')


if __name__ == '__main__':
    main()
