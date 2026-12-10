#!/usr/bin/env python3
"""Regenerate harness/commands-cases.json.xz: the scenes of the commands
gate (harness/commands.py, SCENES) with what the pinned command line gives
in each. Not used by normal builds.

    generate-command-cases.py PINNED [REFERENCE]

PINNED is the command line the scenes are recorded from: the Go command of
the frozen reference (build/dev/alchem-upstream.bin) for what the language
already did, or the native alchem (build/dev/alchem) once what it prints has
changed by design, its documentation (spec/guide.json) say, after the change
is reviewed. Each scene is run by it in a directory of its own: the status,
standard output and standard error of every command line are written, and
the files the directory holds at the end. A command finds a package with
the Go toolchain, so `go` is on the path here.

Given REFERENCE, the Go command of the frozen reference, while PINNED is
the native alchem, each scene is run by it too, and the command lines whose
answers differ from it by design are written as the scene's departs (and
departs_left when its files do): the Windows check, which compares with the
reference's Windows command, takes the recorded answer for those."""
from pathlib import Path
import json
import lzma
import sys

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'harness'))
import commands


def main(arguments):
    if len(arguments) not in (1,2):raise SystemExit(__doc__)
    pinned=Path(arguments[0]).resolve();scenes=[]
    reference=Path(arguments[1]).resolve() if len(arguments)==2 else None
    if not commands.TREE:raise SystemExit('the repository is not above this directory: name it with ALCHEM_REPOSITORY')
    for name,files,lines in commands.SCENES:
        runs,left=commands.scene(pinned,files,lines,True)
        scene={'name':name,'files':files,'lines':lines,'runs':runs,'left':left}
        if reference:
            theirs,their_left=commands.scene(reference,files,lines,True)
            departs=[i for i,(ours,its) in enumerate(zip(runs,theirs)) if ours!=its]
            # A program alchem took and could not compile is no answer meant.
            bare=[lines[i] for i in departs if any(commands.BARE in text for text in runs[i][1:])]
            assert not bare,(name,'alchem could not compile a program it took',bare)
            if departs:scene['departs']=departs
            if left!=their_left:scene['departs_left']=True
        scenes.append(scene)
    commands.CASES.write_bytes(lzma.compress(json.dumps(scenes,sort_keys=True).encode(),preset=9))
    print(f'wrote {commands.CASES.relative_to(ROOT)}: {sum(len(s["lines"]) for s in scenes)} command lines in {len(scenes)} scenes, {commands.CASES.stat().st_size} bytes')


if __name__=='__main__':main(sys.argv[1:])
