"""How many threads a gate's own pool takes: ALCHEM_GATE_THREADS when
scripts/verify-quick.py sets it (it runs several gates at once and shares
the machine among them), and every processor when a gate runs alone; and
no more than the memory free gives a gigabyte each (count)."""
import os


# A job of a gate (building a program, running it, a file of alchem test)
# takes well under a gigabyte; source_capacity's compiles, two to three,
# keep a small pool of their own. The memory a run may take is the smaller
# of what is free and the ceiling it runs under: scripts/verify-quick.py
# runs itself under scripts/limited, a systemd scope of 24 GiB, and kills
# the whole run past it. A gate's share of that is the ceiling over the
# gates running at once (ALCHEM_GATE_JOBS, set by verify-quick), and its
# pool takes no more threads than its share gives a gigabyte each.
PER_THREAD = 1 << 30


def ceiling():
    """The memory this process and what it starts may take: the smallest
    memory.max of its cgroup and those above it, else what is free
    (MemAvailable); None where the system says neither."""
    limits = []
    try:
        with open('/proc/self/cgroup') as groups:
            path = next((line.strip().split(':', 2)[2] for line in groups if line.startswith('0::')), None)
        while path is not None:
            try:
                with open(f'/sys/fs/cgroup{path}/memory.max') as limit:
                    text = limit.read().strip()
                if text != 'max':
                    limits.append(int(text))
            except (OSError, ValueError):
                pass
            if path in ('', '/'):
                break
            path = path.rsplit('/', 1)[0] or '/'
    except (OSError, StopIteration, IndexError):
        pass
    try:
        with open('/proc/meminfo') as info:
            for line in info:
                if line.startswith('MemAvailable:'):
                    limits.append(int(line.split()[1]) * 1024)
                    break
    except (OSError, ValueError, IndexError):
        pass
    return min(limits) if limits else None


def count():
    try:
        n = max(1, int(os.environ['ALCHEM_GATE_THREADS']))
    except (KeyError, ValueError):
        n = os.cpu_count() or 4
    room = ceiling()
    if room is None:
        return n
    try:
        gates = max(1, int(os.environ['ALCHEM_GATE_JOBS']))
    except (KeyError, ValueError):
        gates = 1
    return max(1, min(n, room // gates // PER_THREAD))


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


# A gate whose threads write programs and run them meets a race of fork
# and exec: while one thread writes a program, another thread's child,
# forked but not yet replaced by what it runs, holds the file open for
# writing, and running the program then fails with ETXTBSY ("Text file
# busy"). The file is written under a name of its own and renamed into
# place, so the moment it is open for writing is short and the name is
# never half written; and a run that meets ETXTBSY is started again, as
# the child that held the file has by then gone on to run its own program.
ETXTBSY = 26


def executable(path, data):
    """Write data to path as a program this process will run."""
    import threading
    path = os.fspath(path)
    temporary = f'{path}.{os.getpid()}.{threading.get_ident()}.part'
    with open(temporary, 'wb') as out:
        out.write(data)
    os.chmod(temporary, 0o700)
    os.replace(temporary, path)


def run(*args, **kwargs):
    """subprocess.run, started again where the program it runs was still
    held open for writing by another thread's child (ETXTBSY): met by this
    process's own exec, or by a program between that starts it in turn
    (scripts/limited's timeout or systemd-run, which ends with status 126
    and says so on its standard error, where that is captured)."""
    import subprocess
    import time
    for attempt in range(200):
        try:
            done = subprocess.run(*args, **kwargs)
        except OSError as error:
            if error.errno != ETXTBSY or attempt == 199:
                raise
            time.sleep(0.01)
            continue
        said = done.stderr if isinstance(done.stderr, (bytes, str)) else b''
        busy = 'Text file busy' if isinstance(said, str) else b'Text file busy'
        if done.returncode == 126 and busy in said and attempt < 199:
            time.sleep(0.01)
            continue
        return done
