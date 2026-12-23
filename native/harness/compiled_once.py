"""What the compiler makes of a text, made once in a gate.

The compiler gives the same program for the same text (verify-quick.py holds
it to that: the compiler it makes of its own source makes the same one
again), so a gate whose programs share a text compiles it for the first and
gives the others what that gave. Texts are the same where every byte is: a
program bundled from two directories, whose places name them, is two texts.
"""
from concurrent.futures import Future
import hashlib
import subprocess
import threading

MADE = {}
LOCK = threading.Lock()


def compiled(compiler, source, timeout=180):
    """The compiler's status, output and errors for source (bytes), from the
    first run of it on that text; one that asks while it runs waits for it."""
    asked = (str(compiler), hashlib.sha256(source).digest())
    with LOCK:
        first = asked not in MADE
        made = MADE.setdefault(asked, Future())
    if first:
        try:
            made.set_result(subprocess.run([str(compiler)], input=source, capture_output=True, env={'PATH': ''}, timeout=timeout))
        except BaseException as failed:
            made.set_exception(failed)
            raise
    return made.result()
