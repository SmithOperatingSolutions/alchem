#!/usr/bin/env python3
"""Every quick gate is run by the jobs of .github/workflows/native.yml.

The gates of scripts/verify-quick.py run once on a pull request, in the jobs
without Go or Rust, shared out over their parts (--shard K/N). This requires:

- those jobs' parts to be 1/N to N/N, each run with no filter on the gates;
- the parts to hold every gate that needs neither Go nor Rust, each once;
- every gate that takes the seed's Go frontend or Rust backend (run only
  with --seed) to be run by the complete suite, scripts/verify-local.sh,
  which the x86-64 job runs nightly and on request.

A gate added to verify-quick.py that none of these would run fails here.
"""
import importlib.util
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


def problems(workflow, suite, gates, shard):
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
    return said


def examples(module, workflow, suite):
    """The check itself fails where it should."""
    gates = dict(module.GATES)
    assert not problems(workflow, suite, gates, module.shard)
    more = dict(gates, a_new_gate='verify(frontend,backend,compiler)')
    assert any('a_new_gate takes the seed' in p for p in problems(workflow, suite, more, module.shard))
    half = lambda names, k, n: module.shard(names, k, n)[1:]
    assert any('is run 0 times' in p for p in problems(workflow, suite, gates, half))
    one = workflow.replace('shard: [1/2, 2/2]', 'shard: [1/2]')
    assert any('not 1/N to N/N' in p for p in problems(one, suite, gates, module.shard))
    filtered = workflow.replace('--shard "${{ matrix.shard }}"', '--shard "${{ matrix.shard }}" maps')
    assert any('no filter' in p for p in problems(filtered, suite, gates, module.shard))


def main():
    module = quick()
    workflow = (ROOT.parent / '.github/workflows/native.yml').read_text()
    suite = (ROOT / 'scripts/verify-local.sh').read_text()
    examples(module, workflow, suite)
    said = problems(workflow, suite, module.GATES, module.shard)
    if said:
        sys.exit('\n'.join(said))
    seeded = sum('frontend' in c or 'backend' in c for c in module.GATES.values())
    print(f'every gate is run: {len(module.GATES) - seeded} by the jobs without Go or Rust, {seeded} by the complete suite')


if __name__ == '__main__':
    main()
