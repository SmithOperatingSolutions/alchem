"""How many threads a gate's own pool takes: ALCHEM_GATE_THREADS when
scripts/verify-quick.py sets it (it runs several gates at once and shares
the machine among them), and every processor when a gate runs alone."""
import os


def count():
    try:
        return max(1, int(os.environ['ALCHEM_GATE_THREADS']))
    except (KeyError, ValueError):
        return os.cpu_count() or 4


def ordered(pool, jobs, order=None, first=()):
    """Each job's result, in the order of the jobs. The jobs given in first
    start before the others (the longest, where a gate knows them); all are
    checked in order (the order of the gate's text, by default theirs): the
    first to fail raises what it raised, as when they ran one after another."""
    futures = [None] * len(jobs)
    for i in list(first) + [i for i in range(len(jobs)) if i not in set(first)]:
        futures[i] = pool.submit(jobs[i])
    for i in (order if order is not None else range(len(jobs))):
        futures[i].result()
    return [future.result() for future in futures]
