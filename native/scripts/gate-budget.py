#!/usr/bin/env python3
"""The time the gates take is a budget, and it only goes down, but by the
owner's decision to raise it.

The time is what a gate and everything it runs take of the processors, in
seconds (verify-quick.py prints it beside each gate's time by the clock:
'N.NNs pass name, Ns of the processors'). A job's time by the clock is that
sum over its processors; a gate's own time by the clock moves with the
gates that happen to run beside it, and the processors' time much less.

scripts/gate-seconds.json holds it for each gate of scripts/verify-quick.py:
the median over several runs of the pull request jobs
(.github/workflows/native.yml, the jobs without Go or Rust, four gates at a
time on a runner of four processors), each brought to one pace (below). scripts/gate-budget.json holds two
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
  branch: the budget is not raised, but by a change that measures the times
  again and writes what each sum was and is (raised in
  scripts/gate-budget.json, which --refresh --room writes). That is the
  decision of the repository's owner and no other's: room is not made to
  let a change through;
- time to come off only by measuring again: a gate gone, or a time lowered,
  needs the times measured in the same change (--refresh writes the
  budget's measured), for a gate's work may have gone to another gate,
  whose time only a run shows.

The runners are not one machine: those of 2026-12 came at three speeds,
the slowest taking 1.7 times the fastest over the same gates. What tells
them apart is the self-build every run starts with: A1, the current source
compiled by the pinned compiler, which no change makes faster or slower but
by the source's size. Its seconds for each megabyte of source, beside those
scripts/gate-budget.json holds (self_build: the pace the times are of, and
the pinned compiler they were measured with), is the run's pace: 1 on a
runner as fast as the times', more on a slower one. The times are kept at
that one pace, and a run's are held to them at its own.

A1 is one program on one processor, and the gates run four at a time: a
job's gates took from 0.84 to 1.14 times what its A1 said, by the runner.
So a run is held to its own gates' pace (own_pace: the median of what each
took over its time) and to what one machine can tell of itself. Where the
gates were run on those runners (ALCHEM_GATE_BUDGET=1), verify-quick.py
fails a run in which

- a gate took far more than its time at the run's pace (over), or
- the compiler built from the source took more than 1.1 times the pinned
  compiler's seconds over the same source, one after the other (slowed).

What the gates took together is said and fails no run (together): one
run's sum is its runner's as much as its gates'. One run still spreads (a
gate to 1.3 times its median, as the gates beside it go), so a smaller
rise, and every gate risen a little at once, is found over several: the
nightly run audits the last five runs of pull requests (--audit), whose
medians spread far less.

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
    gate-budget.py --refresh --room N LOG...
                                        the same, and the two sums set a
                                        hundredth part N over the times:
                                        the raise the owner decided, with
                                        what each sum was written beside it
    gate-budget.py --audit LOG...       the medians of five runs or more
                                        against the times (audit)

--refresh and --audit bring each job's gates to the times' pace by the A1
its log holds. When the pin moves (pinned-compiler.json), the new pinned
compiler's A1 is timed beside the old one's on one machine, and
self_build's seconds_per_megabyte is multiplied by new over old, with the
new release's name.
"""
import hashlib
import importlib.util
import json
import math
import re
import statistics
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SECONDS = ROOT / 'scripts/gate-seconds.json'
BUDGET = ROOT / 'scripts/gate-budget.json'
PIN = ROOT / 'pinned-compiler.json'
# What a run's log says: its A1, the source's size, and each gate.
SAID = re.compile(r'(?P<built>\d+\.\d+)s A1 \(self-build|A1==A2: (?P<source>[\d,]+) source bytes|\d+\.\d+s pass (?P<gate>\w+), (?P<spent>\d+)s of the processors')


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


def problems(seconds, budget, before, gates, when, before_seconds=None, pinned=None):
    """What is wrong with the times and the sums; before is the budget
    where the change left the main branch and before_seconds the times
    there, or None where that is not known; pinned is the pinned
    compiler's release, whose A1 the pace is measured by."""
    said = []
    built = budget.get('self_build')
    if pinned is not None and built is not None and built.get('pinned') != pinned:
        said.append(f'the pace of the times (scripts/gate-budget.json, self_build) is that of {built.get("pinned")}\'s A1 and the pinned compiler is {pinned}: time both on one machine and multiply seconds_per_megabyte by the new one\'s over the old one\'s')
    if before is not None and (before.get('self_build') or {}).get('pinned') == (built or {}).get('pinned') and (before.get('self_build') or {}).get('seconds_per_megabyte', 0) < (built or {}).get('seconds_per_megabyte', 0):
        said.append(f'the pace of the times is slowed from {before["self_build"]["seconds_per_megabyte"]} to {built["seconds_per_megabyte"]} seconds a megabyte with the same pinned compiler: every time would be allowed more')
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
            # A raise is the owner's decision, and is written: the times
            # measured again, and what the sum was and is.
            named = (budget.get('raised') or {}).get(key) == [before[key], budget[key]] and budget.get('measured') != before.get('measured')
            if not named:
                said.append(f'the budget {key} is raised from {before[key]} s to {budget[key]} s: it only goes down, but in a change that measures the times again and says what the sum was (raised in scripts/gate-budget.json, which gate-budget.py --refresh --room writes)')
    return said


def pace(built, source, budget=None):
    """How slow a run is beside the times: its A1's seconds for each
    megabyte of source (built, source: seconds and bytes) over the budget's
    self_build. 1 where either is not known (a compiler already built, a
    budget without one). Held between a half and two and a half: the
    runners of 2026-12 ran from 0.6 to 1.2, and a pace past those is no
    runner's but a fault of the measure."""
    budget = budget if budget is not None else json.loads(BUDGET.read_text())
    held = (budget.get('self_build') or {}).get('seconds_per_megabyte')
    if not held or not built or not source:
        return 1.0
    return min(2.5, max(0.5, built / (source / 1e6) / held))


def stopped(seconds, built, source, budget=None):
    """The seconds after which a gate that has not ended is stopped as one
    that hangs: five times its time (seconds), ten minutes at least, at
    this machine's pace where that is slower than the times' (pace: never
    more than two and a half times). No measure of the gate: one that ends
    is held to its time by over()."""
    return max(600, 5 * seconds) * max(1.0, pace(built, source, budget))


def jobs(text, budget=None):
    """The jobs a log holds, one or several one after another (the audit's
    logs hold a run's two parts): for each, (its pace, {gate: seconds}). A
    job starts at its A1; gates before any are of a job whose pace is 1."""
    found = []
    for said in SAID.finditer(text):
        if said['built']:
            found.append([float(said['built']), None, {}])
        elif said['source']:
            if found and found[-1][1] is None:
                found[-1][1] = int(said['source'].replace(',', ''))
        else:
            if not found:
                found.append([None, None, {}])
            found[-1][2][said['gate']] = float(said['spent'])
    return [(pace(built, source, budget), gates) for built, source, gates in found if gates]


def paced(text, budget=None):
    """A log's gates at the times' pace: {gate: seconds}, each job's by its
    own pace."""
    return {g: t / speed for speed, gates in jobs(text, budget) for g, t in gates.items()}


def own_pace(took, seconds=None, least=8):
    """How slow a run is beside the times, by its own gates: the median of
    what each took over its time, of the gates of five seconds or more (a
    smaller one is its start more than its work). None where fewer than
    least of them ran: a run of a few gates has no pace of its own. Held
    between a half and two and a half, as pace is.

    The pace by A1 is one program on one processor, and the gates run four
    at a time: over the 70 jobs of 2026-12-22 to 24 a job's gates took from
    0.84 to 1.14 times what its A1 said, by the runner. The median of some
    fifty gates is of the run itself, and a gate grown beside the others
    stands out from it on any runner. What it cannot tell is every gate
    slower at once, which is the runner's doing or the compiler's: slowed
    holds the compiler, and audit the times over five runs."""
    seconds = seconds if seconds is not None else json.loads(SECONDS.read_text())
    ratios = [t / seconds[g] for g, t in took.items() if seconds.get(g, 0) >= 5]
    if len(ratios) < least:
        return None
    return min(2.5, max(0.5, statistics.median(ratios)))


def at_pace(seconds, speed):
    """(' at this run's pace of N' or '', a gate's time as it is said)."""
    at = f' at this run\'s pace of {speed:.2f}' if speed != 1.0 else ''

    def time(g):
        return f'{seconds.get(g, 60) * speed:.0f} s{at} ({seconds.get(g, 60)} s in scripts/gate-seconds.json)' if at else f'{seconds.get(g, 60)} s (scripts/gate-seconds.json)'
    return at, time


def over(took, seconds=None, speed=1.0):
    """What a run's gates took (name: seconds) that is far over their times
    at the run's pace (speed: own_pace, or pace where it has none): a gate
    of a minute or more half again and half a minute, a smaller one twice
    and a minute. At its pace one run of the pull request jobs spreads that
    far on its own (a gate to 1.43 times its median and 1.3 for 99 in 100,
    over the 62 jobs of 2026-12-10 and 11); a smaller rise kept over several
    runs is audit's."""
    seconds = seconds if seconds is not None else json.loads(SECONDS.read_text())
    said = []
    _, time = at_pace(seconds, speed)
    for g, t in sorted(took.items()):
        allowed = seconds.get(g, 60) * speed
        if t > (1.5 * allowed + 30 if allowed >= 60 else max(2 * allowed, allowed + 60)):
            said.append(f'{g} took {t:.0f} s, its time is {time(g)}')
    return said


def together(took, seconds=None, speed=1.0):
    """What a run's gates took together beside their times at the run's
    pace, and the five furthest over theirs: said in every run and failing
    none. One run's sum is its runner's as much as its gates' (it failed 13
    of the 70 jobs of 2026-12-22 to 24 at a tenth and half a minute over, a
    gate of them slower in none); audit reads it over five."""
    seconds = seconds if seconds is not None else json.loads(SECONDS.read_text())
    at, _ = at_pace(seconds, speed)
    allowed = sum(seconds.get(g, 60) for g in took) * speed
    furthest = [g for g in sorted(took, key=lambda g: seconds.get(g, 60) * speed - took[g])[:5] if took[g] > seconds.get(g, 60) * speed]
    named = ', '.join(f'{g} {took[g]:.0f} s for {seconds.get(g, 60) * speed:.0f} s' for g in furthest)
    return f'the gates took {sum(took.values()):.0f} s together, their times add up to {allowed:.0f} s{at}' + (f'; furthest over: {named}' if named else '')


# The most of the pinned compiler's time over the source that the compiler
# built from it may take over the same.
SLOWER = 1.1


def slowed(pinned, built):
    """What says the compiler built from the source is slower than the
    pinned one: A2's seconds (A1, the source as the pinned compiler made
    it, compiling the source) over A1's (the pinned compiler compiling the
    same), one after the other on one machine, more than SLOWER. None where
    it is not, or either is not known. Over the 70 jobs of 2026-12-22 to
    24, on runners of three speeds, it ran from 0.90 to 0.98 (0.93 in the
    middle): the machine is in both and leaves the ratio."""
    if not pinned or not built or built <= pinned * SLOWER:
        return None
    return f'the compiler built from this source took {built:.2f} s over its own source and the pinned compiler {pinned:.2f} s: {built / pinned:.2f} times, more than {SLOWER}'


def audit(logs, seconds=None, least=5, budget=None):
    """A rise kept over the last runs (the logs of five or more runs of the
    pull request jobs, each job's gates brought to the times' pace): a gate
    of a minute or more whose median is a tenth and five seconds over its
    time, or the medians of the gates every run holds a fourteenth over the
    sum of their times. The nightly run audits the last runs of pull
    requests (native.yml)."""
    seconds = seconds if seconds is not None else json.loads(SECONDS.read_text())
    if len(logs) < least:
        raise ValueError(f'{len(logs)} runs: an audit takes {least} or more')
    seen = [paced(text, budget) for text in logs]
    held = sorted(set.intersection(*(set(s) for s in seen)) & set(seconds))
    medians = {g: statistics.median(s[g] for s in seen) for g in held}
    said = []
    for g in held:
        if seconds[g] >= 60 and medians[g] > seconds[g] * 1.1 + 5:
            said.append(f'{g} takes {medians[g]:.0f} s over the last {len(logs)} runs, its time is {seconds[g]} s (scripts/gate-seconds.json)')
    total, allowed = sum(medians.values()), sum(seconds[g] for g in held)
    if total > allowed * 1.07:
        said.append(f'the gates take {total:.0f} s together over the last {len(logs)} runs, their times add up to {allowed} s')
    return said


def medians(logs, least=3, budget=None):
    """Each gate's median over the logs' lines 'N.NNs pass name, Ns of the
    processors', each job's brought to the times' pace, a whole number of
    seconds; a gate must be in three logs or more (least)."""
    seen = {}
    for text in logs:
        for name, spent in paced(text, budget).items():
            seen.setdefault(name, []).append(spent)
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
    # A run at the times' own pace: within its spread, and a gate twice
    # over. What the gates take together fails no run: it is said.
    assert over({'a': 19, 'b': 40, 'big': 330}, seconds) == []
    assert over({'a': 12, 'b': 24, 'big': 350}, seconds) == []
    assert [p.split(',')[0] for p in over({'a': 10, 'b': 20, 'big': 601}, seconds)] == ['big took 601 s']
    assert over({'a': 71, 'b': 20, 'big': 290}, seconds) == ['a took 71 s, its time is 10 s (scripts/gate-seconds.json)']
    assert over({'a': 60, 'b': 80, 'big': 300}, seconds) == []
    assert together({'a': 60, 'b': 80, 'big': 300}, seconds) == 'the gates took 440 s together, their times add up to 330 s; furthest over: b 80 s for 20 s, a 60 s for 10 s'
    # A gate of a minute or more is held closer: half again and half a
    # minute.
    assert [p.split(',')[0] for p in over({'a': 10, 'b': 20, 'big': 481}, seconds)] == ['big took 481 s']
    assert over({'a': 10, 'b': 20, 'big': 480}, seconds) == []
    assert together({'a': 30, 'b': 60, 'big': 470}, seconds) == 'the gates took 560 s together, their times add up to 330 s; furthest over: big 470 s for 300 s, b 60 s for 20 s, a 30 s for 10 s'
    assert together({'a': 10, 'b': 20, 'big': 300}, seconds) == 'the gates took 330 s together, their times add up to 330 s'
    # The runner's pace: its A1 for each megabyte of source beside the
    # budget's. The runners of 2026-12 built 3,450,592 bytes in 4.43 s, 5.42 s
    # and 7.42 s.
    held = {'self_build': {'pinned': 'native-compiler-3', 'seconds_per_megabyte': 1.93}}
    slow, fast = pace(7.42, 3_450_592, held), pace(4.43, 3_450_592, held)
    assert (round(slow, 3), round(fast, 3)) == (1.114, 0.665), (slow, fast)
    # When a gate that hangs is stopped: after five times its time, ten
    # minutes at least, at this machine's pace where that is slower than
    # the times'. The ARM64 runners of 2026-12-27, where the pinned
    # compiler runs under emulation, built 4,032,718 bytes in 58.16 s, and
    # arm64_native_functions (114 s) took 438 s to 580 s there.
    assert stopped(114, None, None, held) == 600 and stopped(300, None, None, held) == 1500
    assert stopped(114, 4.43, 3_450_592, held) == 600 and stopped(300, 4.43, 3_450_592, held) == 1500
    assert round(stopped(114, 7.42, 3_450_592, held)) == 669 and round(stopped(300, 7.42, 3_450_592, held)) == 1671
    assert stopped(114, 58.16, 4_032_718, held) == 1500 and stopped(236, 58.16, 4_032_718, held) == 2950
    assert pace(None, 3_450_592, held) == pace(7.42, None, held) == pace(7.42, 3_450_592, {}) == 1.0
    assert pace(0.5, 3_450_592, held) == 0.5 and pace(60, 3_450_592, held) == 2.5
    # A part of the gates whose times add up to 2,736 s, as the one that
    # failed twice on a slow runner with nothing slower (3,311 s and 3,272 s
    # against the times as they were then kept).
    part = {'front': 1368, 'rest': 1368}

    def ran(speed, grown=1.0, spread=1.05):
        return {g: t * speed * grown * spread for g, t in part.items()}
    # A slow runner and nothing grown: within the times at its pace.
    assert over(ran(slow), part, slow) == []
    assert over(ran(fast), part, fast) == []
    # A fifth more work in every gate is said and fails no run: one run
    # cannot tell it from its runner (the audit of five does).
    assert over(ran(fast, 1.2, 1.0), part, fast) == []
    assert together(ran(fast, 1.2, 1.0), part, fast) == "the gates took 2184 s together, their times add up to 1820 s at this run's pace of 0.67; furthest over: front 1092 s for 910 s, rest 1092 s for 910 s"
    # One gate grown by two thirds on a slow runner is named with its time there.
    assert over({'front': 1368 * slow * 1.7, 'rest': 1368 * slow}, part, slow) == ["front took 2591 s, its time is 1524 s at this run's pace of 1.11 (1368 s in scripts/gate-seconds.json)"]
    # A run's pace by its own gates: the median of what each took over its
    # time, of the gates of five seconds or more, where eight or more ran.
    many = {f'g{i}': 10 * (i + 1) for i in range(9)}
    assert own_pace({g: t * 1.2 for g, t in many.items()}, many) == 1.2
    assert own_pace(dict({g: t * 0.8 for g, t in many.items()}, g8=500), many) == 0.8
    assert own_pace({g: t for g, t in many.items() if g < 'g7'}, many) is None
    assert own_pace(dict({g: t * 1.2 for g, t in many.items()}, tiny=40), dict(many, tiny=4)) == 1.2
    assert own_pace({g: t * 9 for g, t in many.items()}, many) == 2.5 and own_pace({g: t / 9 for g, t in many.items()}, many) == 0.5
    # The part of the gates that failed twice on 2026-12-24 with nothing
    # slower (2,454 s and 2,471 s for 2,189 s at a pace of 0.80 by its A1):
    # every gate took a seventh more than that pace says, as the runner's
    # other three processors made it. By its own gates the pace is 0.91 and
    # nothing is over; a gate that doubled beside them still is.
    seven = {'suites': 1006, 'gaps': 304, 'arm64': 204, 'arm64_native_functions': 94, 'front_end': 150, 'regex': 60, 'fuzz': 80, 'test_driver': 40}
    busy = {g: t * 0.8 * 1.14 for g, t in seven.items()}
    assert round(own_pace(busy, seven), 2) == 0.91
    assert over(busy, seven, own_pace(busy, seven)) == []
    assert [p.split(',')[0] for p in over(dict(busy, gaps=304 * 0.91 * 2), seven, own_pace(dict(busy, gaps=304 * 0.91 * 2), seven))] == ['gaps took 553 s']
    # The compiler just built beside the pinned one, over the same source on
    # the same machine: a tenth slower is said.
    assert slowed(7.42, 6.34) is None and slowed(5.0, 5.5) is None
    assert slowed(5.0, 5.51) == 'the compiler built from this source took 5.51 s over its own source and the pinned compiler 5.00 s: 1.10 times, more than 1.1'
    assert slowed(None, 5.0) is None and slowed(5.0, None) is None
    # A log's jobs, each with its own A1: the gates of each at the times' pace.
    log = ('  7.42s A1 (self-build, empty PATH)\n  6.34s A2 (self-build, empty PATH)\nA1==A2: 3,450,592 source bytes -> 4,093,863 compiler bytes\n'
           ' 9.00s pass big, 334s of the processors\n 1.00s pass a, 11s of the processors\n'
           '  4.43s A1 (self-build, empty PATH)\nA1==A2: 3,450,592 source bytes -> 4,093,863 compiler bytes\n 1.00s pass b, 13s of the processors\n')
    assert [(round(speed, 3), gates) for speed, gates in jobs(log, held)] == [(1.114, {'big': 334.0, 'a': 11.0}), (0.665, {'b': 13.0})]
    assert {g: round(t) for g, t in paced(log, held).items()} == {'big': 300, 'a': 10, 'b': 20}
    assert jobs(' 1.00s pass a, 10s of the processors\n', held) == [(1.0, {'a': 10.0})]
    # A rise kept over several runs: the medians of five or more runs, a
    # gate of a minute or more a tenth and five seconds over its time, or the
    # sum a fourteenth over theirs.
    runs = [f' 1.00s pass a, 10s of the processors\n 1.00s pass b, 20s of the processors\n 9.00s pass big, {t}s of the processors\n' for t in (300, 310, 320, 305, 315)]
    assert audit(runs, seconds) == []
    risen = [f' 1.00s pass a, 10s of the processors\n 1.00s pass b, 20s of the processors\n 9.00s pass big, {t}s of the processors\n' for t in (330, 345, 350, 340, 360)]
    assert [p.split(',')[0] for p in audit(risen, seconds)] == ['big takes 345 s over the last 5 runs', 'the gates take 375 s together over the last 5 runs'], audit(risen, seconds)
    # Five runs on slow runners, each gate a ninth longer than its time
    # and no more: nothing has risen at their pace.
    slower = ['  7.42s A1 (self-build, empty PATH)\nA1==A2: 3,450,592 source bytes -> 1 compiler bytes\n' + f' 1.00s pass a, 11s of the processors\n 1.00s pass b, 22s of the processors\n 9.00s pass big, {round(t * 1.114)}s of the processors\n' for t in (300, 310, 320, 305, 315)]
    assert audit(slower, seconds, budget=held) == []
    assert [p.split(',')[0] for p in audit(slower, seconds, budget={})] == ['big takes 345 s over the last 5 runs', 'the gates take 378 s together over the last 5 runs']
    # And on fast ones a rise shows that the times as written would hide.
    faster = ['  4.43s A1 (self-build, empty PATH)\nA1==A2: 3,450,592 source bytes -> 1 compiler bytes\n' + f' 1.00s pass a, 7s of the processors\n 1.00s pass b, 13s of the processors\n 9.00s pass big, {round(t * 0.665)}s of the processors\n' for t in (330, 345, 350, 340, 360)]
    assert audit(faster, seconds, budget={}) == []
    assert [p.split(',')[0] for p in audit(faster, seconds, budget=held)] == ['big takes 344 s over the last 5 runs', 'the gates take 374 s together over the last 5 runs'], audit(faster, seconds, budget=held)
    try:
        audit(runs[:4], seconds)
        raise AssertionError('four runs were taken')
    except ValueError:
        pass
    # The pace is that of one pinned compiler's A1: the pin moved without
    # it, or the pace slowed to make room, is said.
    assert problems(seconds, dict(budget, **held), dict(budget, **held), gates, when, pinned='native-compiler-3') == []
    assert [p.split(':')[0] for p in problems(seconds, dict(budget, **held), None, gates, when, pinned='native-compiler-4')] == ["the pace of the times (scripts/gate-budget.json, self_build) is that of native-compiler-3's A1 and the pinned compiler is native-compiler-4"]
    assert [p.split(':')[0] for p in problems(seconds, dict(budget, self_build={'pinned': 'native-compiler-3', 'seconds_per_megabyte': 2.2}), dict(budget, **held), gates, when, pinned='native-compiler-3')] == ['the pace of the times is slowed from 1.93 to 2.2 seconds a megabyte with the same pinned compiler']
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
    # The budget raised: only by a change that measures the times again and
    # says what each sum was and is (raised, which --refresh --room writes).
    # Raised with nothing said, with the times as they were, or with the
    # sums of another raise, it is refused.
    more = dict(seconds, a=15)
    named = {'pull_request': 35, 'every': 335, 'measured': 'y', 'raised': {'pull_request': [30, 35], 'every': [330, 335]}}
    assert problems(more, named, measured, gates, when, seconds) == []
    assert sorted(p.split(':')[0] for p in problems(more, dict(named, measured='x'), measured, gates, when, seconds)) == ['the budget every is raised from 330 s to 335 s', 'the budget pull_request is raised from 30 s to 35 s']
    assert [p.split(':')[0] for p in problems(more, dict(named, raised={'pull_request': [30, 35], 'every': [300, 335]}), measured, gates, when, seconds)] == ['the budget every is raised from 330 s to 335 s']
    assert [p.split(':')[0] for p in problems(more, {k: v for k, v in named.items() if k != 'raised'}, measured, gates, when, seconds)] == ['the budget pull_request is raised from 30 s to 35 s', 'the budget every is raised from 330 s to 335 s']
    # Once it is where the change left the main branch it is the budget, and
    # goes down again from there.
    assert problems(more, named, named, gates, when, more) == []
    assert [p.split(':')[0] for p in problems(more, dict(named, every=336), named, gates, when, more)] == ['the budget every is raised from 335 s to 336 s']
    # The sums with room over the times measured (--refresh --room 5): a
    # twentieth over each, and what is raised by it written with what it was.
    assert roomed((30, 330), {'pull_request': 30, 'every': 330}, 5) == ({'pull_request': 32, 'every': 347}, {'pull_request': [30, 32], 'every': [330, 347]})
    assert roomed((30, 330), {'pull_request': 40, 'every': 330}, 5) == ({'pull_request': 32, 'every': 347}, {'every': [330, 347]})
    assert roomed((30, 330), {'pull_request': 40, 'every': 400}, None) == ({'pull_request': 30, 'every': 330}, {})
    assert roomed((30, 330), {'pull_request': 20, 'every': 400}, None) == ({'pull_request': 20, 'every': 330}, {})
    assert roomed((30, 330), {}, None) == ({'pull_request': 30, 'every': 330}, {})
    # What --refresh is asked: the logs, the fewest runs of a gate, the room.
    assert asked(['a.log', 'b.log']) == (['a.log', 'b.log'], 3, None)
    assert asked(['--least', '2', 'a.log']) == (['a.log'], 2, None)
    assert asked(['--room', '5', '--least', '2', 'a.log']) == (['a.log'], 2, 5.0)
    assert asked(['--least', '4', '--room', '2.5', 'a.log', 'b.log']) == (['a.log', 'b.log'], 4, 2.5)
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
    said = problems(json.loads(SECONDS.read_text()), json.loads(BUDGET.read_text()), base_budget(since), gates, when, base_budget(since, 'gate-seconds.json'), json.loads(PIN.read_text())['release'])
    if said:
        sys.exit('the time budget of the gates (scripts/gate-budget.py):\n' + '\n'.join(said))


def roomed(totals, budget, room):
    """The two sums for the times' totals (pull_request, every), and which
    of them that raises, each with what it was: with no room, the totals
    where they are under the budget's and the budget's where they are not
    (it is not raised); with room, a hundredth part room over each total."""
    sums, raised = {}, {}
    for key, total in zip(('pull_request', 'every'), totals):
        held = budget.get(key)
        if room is None:
            sums[key] = total if held is None else min(total, held)
        else:
            sums[key] = math.ceil(total * (100 + room) / 100)
            if held is not None and sums[key] > held:
                raised[key] = [held, sums[key]]
    return sums, raised


def asked(arguments):
    """What --refresh is asked: (the logs, the fewest runs of a gate, the
    room or None)."""
    least, room, rest = 3, None, list(arguments)
    while rest[:1] in (['--least'], ['--room']):
        if rest[0] == '--least':
            least = int(rest[1])
        else:
            room = float(rest[1])
        rest = rest[2:]
    return rest, least, room


def refresh(paths, least=3, room=None):
    module = quick()
    texts = [Path(p).read_text(errors='replace') for p in paths]
    budget = json.loads(BUDGET.read_text()) if BUDGET.exists() else {}
    measured = medians(texts, least, budget)
    names = timed(module.GATES)
    seconds = json.loads(SECONDS.read_text())
    # A gate the logs do not hold (one run only where its files changed)
    # keeps its time.
    seconds = {g: measured.get(g, seconds.get(g)) for g in names}
    missing = [g for g in names if seconds[g] is None]
    if missing:
        sys.exit(f'no time for {", ".join(missing)}: neither in the logs nor in scripts/gate-seconds.json')
    SECONDS.write_text(json.dumps(seconds, indent=1) + '\n')
    always, every = sums(seconds, module.GATES, module.WHEN)
    sums_now, raised = roomed((always, every), budget, room)
    lowered = {**sums_now,
               # What they were measured from: a time lowered or a gate gone
               # needs this to change (problems).
               'measured': hashlib.sha256(json.dumps(sorted(json.dumps(sorted(re.findall(r'\d+\.\d+s pass (\w+), (\d+)s of the processors', t))) for t in texts)).encode()).hexdigest()[:16]}
    if raised:
        lowered['raised'] = raised
    if budget.get('self_build'):
        lowered['self_build'] = budget['self_build']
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
        return refresh(*asked(sys.argv[2:]))
    module = quick()
    check(module.GATES, module.WHEN)
    always, every = sums(json.loads(SECONDS.read_text()), module.GATES, module.WHEN)
    budget = json.loads(BUDGET.read_text())
    print(f'within the time budget: the gates every pull request runs take {always} s of {budget["pull_request"]} s, all the gates {every} s of {budget["every"]} s')


if __name__ == '__main__':
    main()
