#!/usr/bin/env python3
"""The time the gates take is a budget, and it only goes down.

The time is what a gate and everything it runs take of the processors, in
seconds (verify-quick.py prints it beside each gate's time by the clock:
'N.NNs pass name, Ns of the processors'). A job's time by the clock is that
sum over its processors; a gate's own time by the clock moves with the
gates that happen to run beside it, and the processors' time much less.

scripts/gate-seconds.json holds it for each gate of scripts/verify-quick.py:
the median over several runs of the pull request jobs
(.github/workflows/native.yml, the jobs without Go or Rust, four gates at a
time on a runner of four processors). scripts/gate-budget.json holds two
sums no change may pass:

- pull_request: the gates every pull request runs;
- every: those and the gates run only where their files changed
  (verify-quick.py's WHEN), which the nightly and requested runs all run.

This requires, before anything is built (verify-quick.py runs it first):

- every gate to have its time, and no time to be of a gate that is gone: a
  new gate comes with what it takes;
- the times to add up to no more than the two sums: a change that adds
  time takes it from somewhere, by making a gate faster, joining two that
  do the same work or removing one that no longer earns its time;
- the two sums to be no more than they were where the change left the main
  branch: the budget is not raised;
- time to come off only by measuring again: a gate gone, or a time lowered,
  needs the times measured in the same change (--refresh writes the
  budget's measured), for a gate's work may have gone to another gate,
  whose time only a run shows.

And where the gates were run on those runners (ALCHEM_GATE_BUDGET=1),
verify-quick.py fails a run in which a gate took far more than its time, or
the gates together far more than theirs (over). One run spreads widely (a
gate to 1.29 times its median, as the runner and the gates beside it go),
so a smaller rise is found over several: the nightly run audits the last
five runs of pull requests (--audit), whose medians spread far less.

    gate-budget.py                      the check
    gate-budget.py --refresh LOG...     gate-seconds.json from the logs of
                                        three or more runs of those jobs
                                        (gh api repos/OWNER/REPO/actions/jobs/ID/logs),
                                        the median of each gate; the sums
                                        of gate-budget.json are lowered to
                                        the new ones, never raised
    gate-budget.py --refresh --least N LOG...
                                        the same from fewer runs of a gate
                                        than three (a gate just changed)
    gate-budget.py --audit LOG...       the medians of five runs or more
                                        against the times (audit)
"""
import hashlib
import importlib.util
import json
import re
import statistics
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SECONDS = ROOT / 'scripts/gate-seconds.json'
BUDGET = ROOT / 'scripts/gate-budget.json'


def quick():
    spec = importlib.util.spec_from_file_location('verify_quick', ROOT / 'scripts/verify-quick.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def timed(gates):
    """The gates that have a time: those that take neither the Go frontend
    nor the Rust backend, which only the complete suite runs."""
    return [g for g in gates if 'frontend' not in gates[g] and 'backend' not in gates[g]]


def sums(seconds, gates, when):
    """(what every pull request runs, what a run of every gate runs), in seconds."""
    names = timed(gates)
    return sum(seconds.get(g, 0) for g in names if g not in when), sum(seconds.get(g, 0) for g in names)


def problems(seconds, budget, before, gates, when, before_seconds=None):
    """What is wrong with the times and the sums; before is the budget
    where the change left the main branch and before_seconds the times
    there, or None where that is not known."""
    said = []
    if before is not None and before_seconds is not None and budget.get('measured') == before.get('measured'):
        # Time comes off only by measuring again (--refresh): a gate's work
        # may have gone to another gate, whose time only a run shows.
        for g in sorted(before_seconds):
            if g not in seconds:
                said.append(f'{g} is gone from scripts/gate-seconds.json and the times are not measured again (gate-budget.py --refresh): its work may be counted where it went')
            elif seconds[g] < before_seconds[g]:
                said.append(f'{g} is lowered from {before_seconds[g]} s to {seconds[g]} s and the times are not measured again (gate-budget.py --refresh)')
    names = timed(gates)
    for g in names:
        if not isinstance(seconds.get(g), int) or seconds[g] < 0:
            said.append(f'{g} has no time in scripts/gate-seconds.json: a gate comes with the seconds it takes')
    for g in seconds:
        if g not in names:
            said.append(f'scripts/gate-seconds.json has a time for {g}, which is no gate')
    always, every = sums(seconds, gates, when)
    for key, total, what in (('pull_request', always, 'the gates every pull request runs'), ('every', every, 'all the gates')):
        if total > budget[key]:
            said.append(f'{what} take {total} s, {total - budget[key]} s over the budget of {budget[key]} s (scripts/gate-budget.json, {key}): take the time from another gate')
        if before is not None and budget[key] > before[key]:
            said.append(f'the budget {key} is raised from {before[key]} s to {budget[key]} s: it only goes down')
    return said


def over(took, seconds=None):
    """What a run's gates took (name: seconds) that is far over their times:
    a gate of a minute or more half again and half a minute over, a smaller
    one twice and a minute, the sum a seventh and a minute. One run of the
    pull request jobs spreads that far on its own (a gate to 1.29 times its
    median, the sum to 1.05 times, over the CI runs of 2026-12-09 and 10);
    a smaller rise kept over several runs is audit's."""
    seconds = seconds if seconds is not None else json.loads(SECONDS.read_text())
    said = []
    for g, t in sorted(took.items()):
        allowed = seconds.get(g, 60)
        if t > (1.5 * allowed + 30 if allowed >= 60 else max(2 * allowed, allowed + 60)):
            said.append(f'{g} took {t:.0f} s, its time is {allowed} s (scripts/gate-seconds.json)')
    allowed = sum(seconds.get(g, 60) for g in took)
    if sum(took.values()) > allowed * 1.15 + 60:
        said.append(f'the gates took {sum(took.values()):.0f} s together, their times add up to {allowed} s')
    return said


def audit(logs, seconds=None, least=5):
    """A rise kept over the last runs (the logs of five or more runs of the
    pull request jobs): a gate of a minute or more whose median is a sixth
    and ten seconds over its time, or the medians of the gates every run
    holds a fourteenth over the sum of their times: a gate a tenth and five
    seconds over. Over five runs at a time of the CI runs of 2026-12-09 and
    10, neither was ever reached with nothing changed (the sum's medians to
    1.04 times), and a gate fifteen per cent slower all along is caught in
    half of them, every gate so in all. The nightly run audits the last
    runs of pull requests (native.yml)."""
    seconds = seconds if seconds is not None else json.loads(SECONDS.read_text())
    if len(logs) < least:
        raise ValueError(f'{len(logs)} runs: an audit takes {least} or more')
    seen = [dict(re.findall(r'\d+\.\d+s pass (\w+), (\d+)s of the processors', text)) for text in logs]
    held = sorted(set.intersection(*(set(s) for s in seen)) & set(seconds))
    medians = {g: statistics.median(float(s[g]) for s in seen) for g in held}
    said = []
    for g in held:
        if seconds[g] >= 60 and medians[g] > seconds[g] * 1.1 + 5:
            said.append(f'{g} takes {medians[g]:.0f} s over the last {len(logs)} runs, its time is {seconds[g]} s (scripts/gate-seconds.json)')
    total, allowed = sum(medians.values()), sum(seconds[g] for g in held)
    if total > allowed * 1.07:
        said.append(f'the gates take {total:.0f} s together over the last {len(logs)} runs, their times add up to {allowed} s')
    return said


def medians(logs, least=3):
    """Each gate's median over the logs' lines 'N.NNs pass name, Ns of the
    processors', a whole number of seconds; a gate must be in three logs or
    more (least)."""
    seen = {}
    for text in logs:
        for name, spent in re.findall(r'\d+\.\d+s pass (\w+), (\d+)s of the processors', text):
            seen.setdefault(name, []).append(float(spent))
    few = sorted(g for g, v in seen.items() if len(v) < least)
    if few:
        raise ValueError(f'fewer than {least} runs of {", ".join(few)}')
    return {g: round(statistics.median(v)) for g, v in sorted(seen.items())}


def examples():
    """The check itself fails where it should."""
    gates = {'a': 'verify(compiler)', 'b': 'verify(compiler)', 'big': 'verify(compiler)', 'seeded': 'verify(frontend,backend,compiler)'}
    when = {'big': ['x']}
    seconds = {'a': 10, 'b': 20, 'big': 300}
    budget = {'pull_request': 30, 'every': 330}
    assert sums(seconds, gates, when) == (30, 330)
    assert problems(seconds, budget, budget, gates, when) == []
    assert problems(seconds, budget, None, gates, when) == []
    # A new gate with no time, and a time left behind.
    assert any('c has no time' in p for p in problems(seconds, budget, budget, dict(gates, c='verify(compiler)'), when))
    assert any('for b, which is no gate' in p for p in problems(seconds, budget, budget, {g: gates[g] for g in gates if g != 'b'}, when))
    # Time added to a gate every pull request runs, and to one of the others.
    assert any('every pull request runs take 35 s, 5 s over' in p for p in problems(dict(seconds, a=15), budget, budget, gates, when))
    slower = problems(dict(seconds, big=301), budget, budget, gates, when)
    assert len(slower) == 1 and 'all the gates take 331 s, 1 s over' in slower[0]
    # A gate moved from every pull request to where its files change fits.
    assert problems(seconds, {'pull_request': 10, 'every': 330}, budget, gates, dict(when, b=['y'])) == []
    # The budget raised to make room.
    raised = problems(dict(seconds, a=15), {'pull_request': 35, 'every': 335}, budget, gates, when)
    assert sorted(p.split(':')[0] for p in raised) == ['the budget every is raised from 330 s to 335 s', 'the budget pull_request is raised from 30 s to 35 s'], raised
    # A run: within what a slow runner takes, a gate twice over, the sum a third over.
    assert over({'a': 19, 'b': 40, 'big': 359}, seconds) == []
    assert over({'a': 12, 'b': 24, 'big': 380}, seconds) == []
    assert [p.split(',')[0] for p in over({'a': 10, 'b': 20, 'big': 601}, seconds)] == ['big took 601 s', 'the gates took 631 s together']
    assert over({'a': 71, 'b': 20}, seconds) == ['a took 71 s, its time is 10 s (scripts/gate-seconds.json)']
    assert [p.split(',')[0] for p in over({'a': 60, 'b': 80}, seconds)] == ['the gates took 140 s together']
    # A gate of a minute or more is held closer: half again and half a
    # minute, the run's sum a seventh and a minute (the CI runs of 2026-12
    # spread to 1.29 times a gate's median, and to 1.05 times the sum's).
    assert [p.split(',')[0] for p in over({'a': 10, 'b': 20, 'big': 481}, seconds)] == ['big took 481 s', 'the gates took 511 s together']
    assert [p.split(',')[0] for p in over({'a': 30, 'b': 60, 'big': 470}, seconds)] == ['the gates took 560 s together']
    assert over({'a': 10, 'b': 20, 'big': 409}, seconds) == []
    assert [p.split(',')[0] for p in over({'a': 10, 'b': 20, 'big': 413}, seconds)] == ['the gates took 443 s together']
    assert over({'a': 10, 'b': 20, 'big': 340}, seconds) == []
    # A rise kept over several runs: the medians of five or more runs, a
    # gate of a minute or more a tenth and five seconds over its time, or the
    # sum a fourteenth over theirs.
    runs = [f' 1.00s pass a, 10s of the processors\n 1.00s pass b, 20s of the processors\n 9.00s pass big, {t}s of the processors\n' for t in (300, 310, 320, 305, 315)]
    assert audit(runs, seconds) == []
    risen = [f' 1.00s pass a, 10s of the processors\n 1.00s pass b, 20s of the processors\n 9.00s pass big, {t}s of the processors\n' for t in (330, 345, 350, 340, 360)]
    assert [p.split(',')[0] for p in audit(risen, seconds)] == ['big takes 345 s over the last 5 runs', 'the gates take 375 s together over the last 5 runs'], audit(risen, seconds)
    try:
        audit(runs[:4], seconds)
        raise AssertionError('four runs were taken')
    except ValueError:
        pass
    # Time is taken off only by measuring: a gate gone, or one whose time
    # is lowered, needs the times measured again in the same change (the
    # budget's measured, which --refresh writes), so that the work a gate
    # gave to another is counted where it went.
    measured = dict(budget, measured='x')
    assert problems(seconds, measured, measured, gates, when, seconds) == []
    gone = {g: seconds[g] for g in seconds if g != 'b'}
    assert any('b is gone' in p for p in problems(gone, measured, measured, {g: gates[g] for g in gates if g != 'b'}, when, seconds))
    assert problems(gone, dict(measured, measured='y'), measured, {g: gates[g] for g in gates if g != 'b'}, when, seconds) == []
    assert any('a is lowered' in p for p in problems(dict(seconds, a=5), measured, measured, gates, when, seconds))
    assert problems(dict(seconds, a=5), dict(measured, measured='y'), measured, gates, when, seconds) == []
    # The times measured again: medians of three runs or more.
    logs = [' 3.40s pass a, 10s of the processors\n90.00s pass big, 300s of the processors\n', '2026 4.00s pass a, 12s of the processors\n80.20s pass big, 280s of the processors\n', ' 3.60s pass a, 13s of the processors\n99.00s pass big, 340s of the processors\n 1.00s pass old\n']
    assert medians(logs) == {'a': 12, 'big': 300}
    try:
        medians(logs[:2])
        raise AssertionError('two runs were taken')
    except ValueError:
        pass


def base_budget(since='origin/main', name='gate-budget.json'):
    """The budget (or the times, name) where the change left since, or None
    where that is not known (no git, no such commit, or none there yet)."""
    def git(*arguments):
        done = subprocess.run(['git', *arguments], capture_output=True, text=True, cwd=ROOT.parent)
        return done.stdout if done.returncode == 0 else None
    left = git('merge-base', since, 'HEAD')
    held = left and git('show', f'{left.strip()}:native/scripts/{name}')
    return json.loads(held) if held else None


def check(gates, when, since='origin/main'):
    said = problems(json.loads(SECONDS.read_text()), json.loads(BUDGET.read_text()), base_budget(since), gates, when, base_budget(since, 'gate-seconds.json'))
    if said:
        sys.exit('the time budget of the gates (scripts/gate-budget.py):\n' + '\n'.join(said))


def refresh(paths, least=3):
    module = quick()
    texts = [Path(p).read_text(errors='replace') for p in paths]
    measured = medians(texts, least)
    names = timed(module.GATES)
    seconds = json.loads(SECONDS.read_text())
    # A gate the logs do not hold (one run only where its files changed)
    # keeps its time.
    seconds = {g: measured.get(g, seconds.get(g)) for g in names}
    missing = [g for g in names if seconds[g] is None]
    if missing:
        sys.exit(f'no time for {", ".join(missing)}: neither in the logs nor in scripts/gate-seconds.json')
    SECONDS.write_text(json.dumps(seconds, indent=1) + '\n')
    budget = json.loads(BUDGET.read_text()) if BUDGET.exists() else {}
    always, every = sums(seconds, module.GATES, module.WHEN)
    lowered = {'pull_request': min(always, budget.get('pull_request', always)), 'every': min(every, budget.get('every', every)),
               # What they were measured from: a time lowered or a gate gone
               # needs this to change (problems).
               'measured': hashlib.sha256(json.dumps(sorted(json.dumps(sorted(re.findall(r'\d+\.\d+s pass (\w+), (\d+)s of the processors', t))) for t in texts)).encode()).hexdigest()[:16]}
    BUDGET.write_text(json.dumps(lowered, indent=1) + '\n')
    print(f'the gates every pull request runs take {always} s (budget {lowered["pull_request"]} s), all the gates {every} s (budget {lowered["every"]} s)')
    check(module.GATES, module.WHEN)


def main():
    examples()
    if sys.argv[1:2] == ['--audit']:
        said = audit([Path(p).read_text(errors='replace') for p in sys.argv[2:]])
        if said:
            sys.exit('the gates take more time than scripts/gate-seconds.json says, over the last runs (scripts/gate-budget.py):\n' + '\n'.join(said))
        return print(f'the gates keep to their times over the last {len(sys.argv) - 2} runs')
    if sys.argv[1:2] == ['--refresh']:
        least = int(sys.argv[3]) if sys.argv[2:3] == ['--least'] else 3
        return refresh(sys.argv[4:] if sys.argv[2:3] == ['--least'] else sys.argv[2:], least)
    module = quick()
    check(module.GATES, module.WHEN)
    always, every = sums(json.loads(SECONDS.read_text()), module.GATES, module.WHEN)
    budget = json.loads(BUDGET.read_text())
    print(f'within the time budget: the gates every pull request runs take {always} s of {budget["pull_request"]} s, all the gates {every} s of {budget["every"]} s')


if __name__ == '__main__':
    main()
