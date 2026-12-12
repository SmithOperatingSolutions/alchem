#!/usr/bin/env python3
"""Regenerate harness/commands-cases.json.xz: the scenes of the commands
gate (harness/commands.py, SCENES) with what alchem gives in each. Not
used by normal builds.

    generate-command-cases.py ALCHEM
    generate-command-cases.py --examples

ALCHEM is the alchem the scenes are recorded from: the one the current tree
builds (scripts/build-alchem.py, build/dev/alchem). What a command line of
help, syntax, doc, docs, agent-guide, agent-install, alx, fmt, check's
refusals and the flags gives is the command line's own text, of which
alchem is the source. Each scene is run in a directory of its own: the
status, standard output and standard error of every command line are
written, and the files the directory holds at the end.

The file was first recorded of the pinned Go command, and the command
lines on which alchem gave another answer by design were written as the
scene's departs (departs_left where its files did): the Windows check,
which runs the scenes with the pinned Windows command beside alchem.exe,
takes the recorded answer for those. A command line departs still where
it did, and where its answer is no longer the one recorded (departed):
the Go command is not run here. An answer that is alchem failing to
compile a program it took (commands.BARE) is never written."""
from pathlib import Path
import json
import lzma
import sys

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'harness'))
import commands


def departed(recorded,runs,left):
    """The departs of a scene recorded anew, and whether its files depart:
    those it held, and every command line whose answer is no longer the one
    recorded (recorded is the scene as it was, or None for a new one, whose
    every line is taken to depart)."""
    if recorded is None:return list(range(len(runs))),True
    held=set(recorded.get('departs',[]))
    departs=sorted(i for i in range(len(runs)) if i in held or i>=len(recorded['runs']) or runs[i]!=recorded['runs'][i])
    return departs,bool(recorded.get('departs_left')) or left!=recorded['left']


def examples():
    old={'runs':[[0,'a',''],[0,'b',''],[1,'','c']],'left':{'f':'x'},'departs':[1]}
    assert departed(old,[[0,'a',''],[0,'b',''],[1,'','c']],{'f':'x'})==([1],False)
    assert departed(old,[[0,'a',''],[0,'B',''],[1,'','C']],{'f':'x'})==([1,2],False)
    assert departed(old,[[0,'A',''],[0,'b',''],[1,'','c'],[0,'d','']],{'f':'y'})==([0,1,3],True)
    assert departed(dict(old,departs_left=True),old['runs'],old['left'])==([1],True)
    assert departed(None,[[0,'a',''],[0,'b','']],{})==([0,1],True)


def main(arguments):
    if arguments==['--examples']:examples();print('generate-command-cases.py: examples hold');return
    if len(arguments)!=1:raise SystemExit(__doc__)
    alchem=Path(arguments[0]).resolve();scenes=[]
    if not commands.TREE:raise SystemExit('the repository is not above this directory: name it with ALCHEM_REPOSITORY')
    known={s['name']:s for s in commands.cases()} if commands.CASES.exists() else {}
    for name,files,lines in commands.SCENES:
        runs,left=commands.scene(alchem,files,lines)
        bare=[lines[i] for i,run in enumerate(runs) if any(commands.BARE in text for text in run[1:])]
        assert not bare,(name,'alchem could not compile a program it took',bare)
        recorded=known.get(name)
        # A scene whose command lines are the same is held to what it was,
        # though the repository's files it lays out changed: a line departs
        # where its answer did, and the files where they did (departed).
        if recorded is not None and recorded['lines']!=lines:recorded=None
        departs,departs_left=departed(recorded,runs,left)
        scene={'name':name,'files':files,'lines':lines,'runs':runs,'left':left}
        if departs:scene['departs']=departs
        if departs_left:scene['departs_left']=True
        scenes.append(scene)
    commands.CASES.write_bytes(lzma.compress(json.dumps(scenes,sort_keys=True).encode(),preset=9))
    print(f'wrote {commands.CASES.relative_to(ROOT)}: {sum(len(s["lines"]) for s in scenes)} command lines in {len(scenes)} scenes, {commands.CASES.stat().st_size} bytes')


if __name__=='__main__':main(sys.argv[1:])
