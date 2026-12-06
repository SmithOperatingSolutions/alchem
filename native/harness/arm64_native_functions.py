#!/usr/bin/env python3
"""Native functions on Linux ARM64 (spec/alchem-native.md, spec/arm64.md).

On an ARM64 machine this is native_functions with the compiler built for
ARM64: alchem and its programs run as they are, the system's C compiler
builds the libraries, and conform.exs must print what Elixir prints.

On another machine there is no C compiler or C library of ARM64 to build
and load a library with, so only what needs neither is held: alchem for
ARM64, run under QEMU (scripts/fetch-arm64-tools.sh), builds a program that
loads a library as an ARM64 program that asks for the system's loader, and
one that loads none as the static program it was, which runs.
"""
from importlib.util import module_from_spec, spec_from_file_location
import os
from pathlib import Path
import subprocess
import sys
import tempfile

import native_functions
from run import ARM64_RUN, ROOT

LOADER = b'/lib/ld-linux-aarch64.so.1\0'


def verify(compiler):
    spec = spec_from_file_location('build_arm64', ROOT / 'scripts/build-arm64.py')
    arm64 = module_from_spec(spec)
    spec.loader.exec_module(arm64)
    build = native_functions.builder()
    with tempfile.TemporaryDirectory(prefix='alchem-arm64-native-functions-') as top:
        base = Path(top)
        arm = base / 'alchem-compiler-arm64'
        arm64.build(compiler, arm)
        alchem = base / 'alchem'
        build.build(arm, alchem, arm64=True)
        if os.uname().machine == 'aarch64':
            lines, asked = native_functions.held(alchem, native_functions.c_compiler(), base, LOADER)
            native_functions.passed('arm64_native_functions', 'on this ARM64 machine ', lines, asked)
            return
        (base / 'built.alc').write_text(native_functions.BUILT)
        (base / 'plain.alc').write_text(native_functions.PLAIN)
        for name, dynamic in (('built', True), ('plain', False)):
            built = subprocess.run([*ARM64_RUN, str(alchem), 'build', '-o', name, name + '.alc'], cwd=base, capture_output=True, timeout=600)
            assert built.returncode == 0, (name, built.stderr.decode(errors='replace')[-1000:])
            image = (base / name).read_bytes()
            assert image[:4] == b'\x7fELF' and image[18:20] == b'\xb7\x00' and (LOADER in image) == dynamic, name
        ran = subprocess.run([*ARM64_RUN, str(base / 'plain')], cwd=base, capture_output=True, timeout=300)
        assert (ran.stdout, ran.returncode) == (b'plain\n', 0), (ran.stdout, ran.returncode, ran.stderr.decode(errors='replace')[-1000:])
    print('PASS arm64_native_functions: alchem for ARM64 builds a program that loads a library as one that asks for the loader, and one that loads none as the static program it was; the calls themselves are held on an ARM64 machine, where there is a C compiler and library of ARM64')


if __name__ == '__main__':
    verify(Path(sys.argv[1]).resolve())
