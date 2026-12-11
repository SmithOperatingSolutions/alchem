#!/usr/bin/env python3
"""Every quick gate is run by the jobs of .github/workflows/native.yml.

The gates of scripts/verify-quick.py run once on a pull request, in the jobs
without Go or Rust, shared out over their parts (--shard K/N). This requires:

- those jobs' parts to be 1/N to N/N, each run with no filter on the gates;
- the parts to hold every gate that needs neither Go nor Rust, each once;
- every gate that takes the seed's Go frontend or Rust backend (run only
  with --seed) to be run by the complete suite, scripts/verify-local.sh,
  which the x86-64 job runs nightly and on request.

Some gates run only where a file they read has changed (verify-quick.py's
WHEN), and in the runs that run every gate. For those it requires:

- each to be a gate of those jobs, and each of its patterns to match a file
  (one that matches none would never run its gate);
- those jobs to run every gate in the nightly and requested runs
  (ALCHEM_EVERY_GATE), which is what a release is verified by, and on a
  pull request to know what it changed: the checkout holds the commit the
  pull request is merged into (fetch-depth: 2), and the change is measured
  from it (ALCHEM_CHANGED_SINCE); where git cannot say, verify-quick.py
  runs every gate;
- the ARM64 job to ask for the ARM64 gates by name, which runs them
  whatever changed: arm64 is checked from x86-64 only where its files
  changed, and on an ARM64 machine on every pull request;
- the first part of front_end to name every file its programs
  (scripts/*-dump.alc) import.

A gate added to verify-quick.py that none of these would run fails here.
"""
import importlib.util
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def quick():
    spec = importlib.util.spec_from_file_location('verify_quick', ROOT / 'scripts/verify-quick.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def job(workflow, name):
    """The text of one job of the workflow: from its key to the next job's."""
    found = re.search(rf'^  {re.escape(name)}:\n(.*?)(?=^  [\w-]+:\n|\Z)', workflow, re.S | re.M)
    if not found:
        sys.exit(f'native.yml has no job {name}')
    return found.group(1)


EVERY = "ALCHEM_EVERY_GATE: ${{ github.event_name != 'pull_request' && '1' || '' }}"
SINCE = "ALCHEM_CHANGED_SINCE: ${{ github.event_name == 'pull_request' && 'HEAD^1' || '' }}"
DUMPS = ('lexer-dump', 'parser-dump', 'format-dump', 'module-dump')
# Whether a pattern matches a file of the repository: asked once.
MATCHED = {}


def imports(entries):
    """The files the programs entries import, and those they import: from
    the repository's root."""
    seen, todo = [], [Path(e) for e in entries]
    while todo:
        path = todo.pop().resolve()
        name = str(path.relative_to(ROOT.parent))
        if name in seen:
            continue
        seen.append(name)
        todo += [path.parent / found for found in re.findall(r'^\s*import "([^"]+\.alc)"', path.read_text(), re.M) if '://' not in found and (path.parent / found).exists()]
    return sorted(seen)


def problems(workflow, suite, gates, shard, when, files, imported, touched):
    said = []
    seeded = [g for g in gates if 'frontend' in gates[g] or 'backend' in gates[g]]
    plain = [g for g in gates if g not in seeded]
    text = job(workflow, 'without-go')
    listed = re.search(r'^\s+shard: \[([^\]]*)\]', text, re.M)
    parts = [p.strip() for p in listed.group(1).split(',')] if listed else []
    count = len(parts)
    if not parts or parts != [f'{k}/{count}' for k in range(1, count + 1)]:
        said.append(f'the jobs without Go or Rust run the parts {parts}, not 1/N to N/N')
        return said
    runs = re.findall(r'verify-quick\.py([^\n]*)', text)
    if len(runs) != 1 or runs[0].split() != ['--jobs', '4', '--shard', '"${{', 'matrix.shard', '}}"']:
        said.append(f'the jobs without Go or Rust run verify-quick.py as {runs}: one run of a part, with no filter on the gates')
    ran = [g for k in range(1, count + 1) for g in shard(plain, k, count)]
    for g in plain:
        if ran.count(g) != 1:
            said.append(f'{g} is run {ran.count(g)} times by the parts of the jobs without Go or Rust')
    for g in seeded:
        if f'harness/{g}.py' not in suite:
            said.append(f'{g} takes the seed and scripts/verify-local.sh does not run it')
    x86 = job(workflow, 'native')
    if 'verify-local.sh --with-source' not in x86:
        said.append('the x86-64 job does not run the complete suite (scripts/verify-local.sh --with-source)')
    # The gates run only where their files changed.
    for g, patterns in when.items():
        if g not in gates:
            said.append(f'{g} is run where its files changed, and is no gate')
        elif g in seeded:
            said.append(f'{g} takes the seed, which only the complete suite runs: it cannot be run where its files changed')
        for pattern in patterns:
            if pattern not in MATCHED:
                MATCHED[pattern] = pattern.startswith('!') or bool(touched([pattern], files))
            if not MATCHED[pattern]:
                said.append(f'{g} is run where {pattern} changed, which no file is')
    if when and EVERY not in text:
        said.append(f'the jobs without Go or Rust do not run every gate in the nightly and requested runs: {EVERY}')
    if when and (SINCE not in text or 'fetch-depth: 2' not in text):
        said.append(f'the jobs without Go or Rust do not know what a pull request changed: fetch-depth: 2 and {SINCE}')
    arm = x86.partition('- name: ARM64\n')[2].partition('- name:')[0].partition('defaults:')[0]
    for g in when:
        if 'arm64' in g and not re.search(r'^\s+gates: arm64$', arm, re.M):
            said.append(f'the ARM64 job does not ask for the gates named arm64, which runs them whatever changed: {g} would run only where its files changed')
    if 'front_end' in when:
        for name in imported:
            if not touched(when['front_end'], [name]):
                said.append(f'the first part of front_end runs programs that import {name}, and does not run where it changed')
    return said


def examples(module, workflow, suite, files, imported):
    """The check itself fails where it should."""
    gates = dict(module.GATES)
    when = dict(module.WHEN)
    said = lambda **changed: problems(**dict(dict(workflow=workflow, suite=suite, gates=gates, shard=module.shard, when=when, files=files, imported=imported, touched=module.touched), **changed))
    assert not said()
    more = dict(gates, a_new_gate='verify(frontend,backend,compiler)')
    assert any('a_new_gate takes the seed' in p for p in said(gates=more))
    half = lambda names, k, n: module.shard(names, k, n)[1:]
    assert any('is run 0 times' in p for p in said(shard=half))
    one = workflow.replace('shard: [1/2, 2/2]', 'shard: [1/2]')
    assert any('not 1/N to N/N' in p for p in said(workflow=one))
    filtered = workflow.replace('--shard "${{ matrix.shard }}"', '--shard "${{ matrix.shard }}" maps')
    assert any('no filter' in p for p in said(workflow=filtered))
    # The gates run only where their files changed: one whose files are
    # none can never run so; one that is no gate; and the runs that must
    # run them all, which the workflow has to ask for.
    assert any('maps is run where native/nowhere/* changed, which no file is' in p for p in said(when=dict(when, maps=['native/nowhere/*'])))
    assert any('gone is run where its files changed, and is no gate' in p for p in said(when=dict(when, gone=['native/tools/*'])))
    assert any('alchem_compiler takes the seed' in p and 'where its files changed' in p for p in said(when=dict(when, alchem_compiler=['native/tools/*'])))
    assert any('nightly and requested runs' in p for p in said(workflow=workflow.replace(EVERY, '')))
    assert any('what a pull request changed' in p for p in said(workflow=workflow.replace(SINCE, '')))
    assert any('what a pull request changed' in p for p in said(workflow=workflow.replace('fetch-depth: 2', 'fetch-depth: 1')))
    assert any('the ARM64 job' in p for p in said(workflow=workflow.replace('gates: arm64', 'gates: floats')))
    # The first part of front_end runs where what its programs are made of
    # changed: a tool they import that it does not name.
    assert any('native/tools/alchem-new.alc' in p for p in said(imported=imported + ['native/tools/alchem-new.alc'], when=dict(when, front_end=[w for w in when['front_end'] if w != 'native/tools/*'] + ['native/tools/alchem-parse.alc'])))


def main():
    module = quick()
    workflow = (ROOT.parent / '.github/workflows/native.yml').read_text()
    suite = (ROOT / 'scripts/verify-local.sh').read_text()
    files = []
    for folder, folders, names in os.walk(ROOT):
        if folder == str(ROOT):
            folders[:] = [f for f in folders if f != 'build']
        files += [os.path.relpath(os.path.join(folder, name), ROOT.parent) for name in names]
    imported = imports(ROOT / 'scripts' / (name + '.alc') for name in DUMPS)
    examples(module, workflow, suite, files, imported)
    said = problems(workflow, suite, module.GATES, module.shard, module.WHEN, files, imported, module.touched)
    if said:
        sys.exit('\n'.join(said))
    seeded = sum('frontend' in c or 'backend' in c for c in module.GATES.values())
    print(f'every gate is run: {len(module.GATES) - seeded} by the jobs without Go or Rust ({len(module.WHEN)} of them where their files changed, and in the nightly and requested runs: {", ".join(module.WHEN)}), {seeded} by the complete suite')


if __name__ == '__main__':
    main()
