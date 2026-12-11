#!/usr/bin/env python3
"""Fast incremental check: one fixpoint compiler, stage gates run in parallel.

A0 is the released compiler pinned-compiler.json names (downloaded once and
checked against its sum; scripts/pinned-compiler.py), which builds A1 from
the current source, and A1 builds A2: A1==A2 is required. Neither Go nor
Rust is needed for that. With --seed, A0 is instead the seed the Go frontend
and the Rust backend make of the source, and the gates that take those two
run as well. Every self-hosted stage gate then runs once against A2 instead of once
per A1/A2/A3. This is an iteration aid, not a substitute for the full suite:
it skips the second seed backend, Go/Rust backend comparison, legacy component
gates, publication preservation and core tools. Run `mise run verify` before
committing.

A few gates take minutes and are reached by few changes (WHEN): each runs
where a file it reads has changed since the change left origin/main
(--since), and --every runs them all, as the nightly and requested runs do;
elsewhere such a gate is not needed, which is said and is neither a pass
nor a skip. scripts/gates-covered.py requires the jobs to run every gate,
and scripts/gate-budget.py the gates' time to stay within its budget.
"""
import argparse
import fnmatch
import hashlib
from concurrent.futures import ThreadPoolExecutor,as_completed
import importlib.util
import json
import os
import re
import signal
from pathlib import Path
import subprocess
import sys
import time

ROOT=Path(__file__).resolve().parents[1]
WORK=ROOT/'build/dev'
# Module name -> call. Stage gates take one compiler; the two older gates
# take frontend/backends plus saved compilers.
GATES={
    'tools_lint':'verify(compiler)',
    'alchem_compiler':'verify(frontend,[backend]*2,[compiler]*2)',
    'alchem_byte_compiler':'verify(frontend,[backend]*2,[compiler]*2)',
    'enum_library':'verify(compiler)',
    'string_library':'verify(compiler)',
    'boolean_library':'verify(compiler)',
    'options':'verify(compiler)',
    'structural_types':'verify(compiler)',
    'general_collections':'verify(compiler)',
    'maps':'verify(compiler)',
    'library_expansion':'verify(compiler)',
    'integer_parse':'verify(compiler)',
    'io_input':'verify(compiler)',
    'system_env':'verify(compiler)',
    'effect_helpers':'verify(compiler)',
    'file_read':'verify(compiler)',
    'string_ops':'verify(compiler)',
    'string_case':'verify(compiler)',
    'string_graphemes':'verify(compiler)',
    'modules':'verify(compiler)',
    'closures':'verify(compiler)',
    'pipes':'verify(compiler)',
    'records':'verify(compiler)',
    'equality':'verify(compiler)',
    'patterns':'verify(compiler)',
    'generics':'verify(compiler)',
    'inference':'verify(compiler)',
    'long_bodies':'verify(compiler)',
    'fuzz':'verify(compiler)',
    'past_limit':'verify(compiler)',
    'reached':'verify(compiler)',
    'check_scaling':'verify(compiler)',
    'check_growth':'verify(compiler)',
    'statements':'verify(compiler)',
    'traces':'verify(compiler)',
    'packages':'verify(compiler)',
    'fetch':'verify(compiler)',
    'literals':'verify(compiler)',
    'wide':'verify(compiler)',
    'operators':'verify(compiler)',
    'inspection':'verify(compiler)',
    'library':'verify(compiler)',
    'forms':'verify(compiler)',
    'atoms':'verify(compiler)',
    'speed':'verify(compiler)',
    'failures':'verify(compiler)',
    'tail_calls':'verify(compiler)',
    'memory_reclaim':'verify(compiler)',
    'lists':'verify(compiler)',
    'ordering':'verify(compiler)',
    'processes':'verify(compiler)',
    'network':'verify(compiler)',
    'diskstore':'verify(compiler)',
    'sets':'verify(compiler)',
    'streams':'verify(compiler)',
    'exceptions':'verify(compiler)',
    'system':'verify(compiler)',
    'ranges':'verify(compiler)',
    'sigils':'verify(compiler)',
    'regex':'verify(compiler)',
    'macros':'verify(compiler)',
    'protocols':'verify(compiler)',
    'templates':'verify(compiler)',
    'parsing':'verify(compiler)',
    'crypto':'verify(compiler)',
    'json_library':'verify(compiler)',
    'time_zones':'verify(compiler)',
    'logger':'verify(compiler)',
    'gen':'verify(compiler)',
    'gaps':'verify(compiler)',
    'described':'verify(compiler)',
    'nil_forms':'verify(compiler)',
    'test_driver':'verify(compiler)',
    'commands':'verify(compiler)',
    'lsp':'verify(compiler)',
    'replaced':'verify(compiler)',
    'programs':'verify(compiler)',
    'written':'verify(compiler)',
    'changed':'verify(compiler)',
    'module_tests':'verify(compiler)',
    'fixtures':'verify(compiler,"checks")',
    # And, with the compiler and alchem that count, the programs of nodes,
    # tls and native_functions (harness/library_coverage.py, gates).
    'suites':'verify(compiler)',
    'refusals':'verify(compiler)',
    'binary':'verify(compiler)',
    'facts':'verify(compiler)',
    'elixir_parity':'verify(compiler)',
    'arm64_native_functions':'verify(compiler)',
    'elixir_coverage':'verify(compiler)',
    'corpus':'verify(compiler)',
    'front_end':'verify(compiler,"texts")',
    'front_end_check':'verify(compiler)',
    'testing':'verify(compiler)',
    'clauses':'verify(compiler)',
    'comprehensions':'verify(compiler)',
    'ahead_pool':'verify(compiler)',
    'floats':'verify(compiler)',
    'collection_memory':'verify(compiler)',
    'type_words':'verify(compiler)',
    'source_capacity':'verify(compiler)',
    'grown_compiler':'verify(frontend,backend,compiler)',
    'graphemes':'verify(compiler)',
    'arm64':'verify(compiler)',
    'x86_to_arm64':'verify(150, compiler=compiler)',
    'arm64_floats':'verify(compiler)',
}

# The gates whose subject few changes reach. Each runs where a file it reads
# has changed since the change left the main branch, and in the nightly and
# requested runs, which run every gate (--every); elsewhere it is not
# needed, and said so. What a gate reads: the files named here (a pattern,
# from the repository's root; one after ! is left out), its module of
# harness/ and those that imports, and the files of harness/ and scripts/
# those name.
COMPILER=['native/implementations/alchem/*','!native/implementations/alchem/native-prelude-data.alc','native/pinned-compiler.json',
          'native/scripts/bootstrap-alchem-compiler.py','native/scripts/pinned-compiler.py','native/scripts/verify-quick.py']
COMMAND=COMPILER+['native/tools/*','native/scripts/build-alchem.py','native/scripts/bundle-alchem.py']
LIBRARY=['native/library/*','native/implementations/alchem/native-prelude-data.alc','native/scripts/generate-prelude.py']
WHEN={
    # Sources of 16 MiB and the input limit: the compiler's reading of a
    # source and its tables, which the library's text is no part of.
    'source_capacity':COMPILER,
    # The ARM64 code checked from x86-64, under QEMU. The ARM64 job runs
    # this gate on an ARM64 machine on every pull request.
    'arm64':COMPILER+['native/scripts/fetch-arm64-tools.sh'],
    # alchem for ARM64 under QEMU, building two programs: what of
    # native_functions needs no C compiler of ARM64. The ARM64 job runs the
    # whole of it, libraries built and loaded, on every pull request.
    'arm64_native_functions':COMMAND+['native/scripts/fetch-arm64-tools.sh'],
    # alchem check and fmt of 32,000 functions: the front end and the compiler.
    'check_growth':COMMAND,
    # The lexer, parser, formatter and lowering over 3,004 texts: programs
    # (scripts/*-dump.alc) made of those tools, the library and the compiler.
    'front_end':COMMAND+LIBRARY+['native/scripts/*-dump.alc'],
}


def changed_since(base):
    """The files that differ from where HEAD left base (those of the working
    tree and those not yet tracked among them), from the repository's root;
    None where git cannot say."""
    def git(*arguments):
        done=subprocess.run(['git',*arguments],capture_output=True,text=True,cwd=ROOT.parent)
        return done.stdout.splitlines() if done.returncode==0 else None
    left=git('merge-base',base,'HEAD')
    if not left:return None
    differing=git('diff','--name-only',left[0])
    untracked=git('ls-files','--others','--exclude-standard','--full-name')
    if differing is None or untracked is None:return None
    return sorted(set(differing)|set(untracked))


def reads(name,texts=None):
    """The patterns of the files the gate name reads (see WHEN)."""
    texts=texts if texts is not None else {path.stem:path.read_text(errors='replace') for path in (ROOT/'harness').glob('*.py')}
    modules,todo=set(),[name]
    while todo:
        module=todo.pop()
        if module in modules or module not in texts:continue
        modules.add(module)
        todo+=re.findall(r'^\s*(?:from|import)\s+(\w+)',texts[module],re.M)
    named=set()
    for module in modules:
        named|={f'native/{folder}/{file}' for folder,file in re.findall(r"\b(harness|scripts)/([\w-]+(?:\.[a-z]+)+)",texts[module])}
    return list(WHEN[name])+sorted({f'native/harness/{module}.py' for module in modules}|named)


def touched(patterns,paths):
    """The paths the patterns take: one that some pattern matches and no
    pattern after ! does."""
    kept=[p for p in patterns if not p.startswith('!')];left=[p[1:] for p in patterns if p.startswith('!')]
    return [path for path in paths if any(fnmatch.fnmatchcase(path,p) for p in kept) and not any(fnmatch.fnmatchcase(path,p) for p in left)]


def not_needed(names,paths):
    """Of the gates names, those of WHEN none of whose files is among the
    changed paths; none where the paths are not known (None)."""
    if paths is None:return []
    return [name for name in names if name in WHEN and not touched(reads(name),paths)]


def step(label,command,**options):
    started=time.monotonic()
    result=subprocess.run(command,capture_output=True,**options)
    if result.returncode!=0:
        sys.stderr.write(result.stdout.decode(errors='replace')+result.stderr.decode(errors='replace'))
        sys.exit(f'FAIL {label}')
    print(f'{time.monotonic()-started:6.2f}s {label}',flush=True)
    return result


def load(name):
    spec=importlib.util.spec_from_file_location(name.replace('-','_'),ROOT/'scripts'/(name+'.py'))
    module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
    return module


def build(from_source=False,converge=False):
    """A0, then A1 and A2 from the current source. A0 is the pinned release
    of the compiler (pinned-compiler.json); with from_source it is the seed
    the Go frontend and the Rust backend make of the source, as it was
    before there was a release to start from."""
    WORK.mkdir(parents=True,exist_ok=True)
    source=load('bootstrap-alchem-compiler').source_text('functions').encode()
    (WORK/'compiler-source.alc').write_bytes(source)
    seed=WORK/'A0'
    frontend=backend=None
    if from_source:
        env=dict(os.environ,GOTOOLCHAIN='local',GOPROXY='off',GOSUMDB='off',GOWORK='off')
        frontend=WORK/'alchem-source-probe'
        target=Path(env.setdefault('CARGO_TARGET_DIR',str(ROOT/'implementations/rust/target')))
        backend=target/'debug/alchem-native-rust'
        step('frontend (go build)',['go','build','-mod=readonly','-trimpath','-o',str(frontend),'.'],cwd=ROOT/'adapters/alchem',env=env)
        step('backend (cargo build)',['cargo','build','--locked','--offline','--quiet','--manifest-path',str(ROOT/'implementations/rust/Cargo.toml'),'--bin','alchem-native-rust'],env=env)
        step('A0 (seed)',[sys.executable,str(ROOT/'scripts/bootstrap-alchem-compiler.py'),'--language','functions','--frontend',str(frontend),'--backend',str(backend),'--output',str(seed)])
    else:
        started=time.monotonic()
        try:pinned=load('pinned-compiler').fetch('linux-x86_64')
        except (OSError,ValueError,RuntimeError,KeyError) as error:sys.exit(f'FAIL A0 (pinned release): {error}')
        seed.unlink(missing_ok=True);seed.write_bytes(pinned.read_bytes());seed.chmod(0o700)
        print(f'{time.monotonic()-started:6.2f}s A0 (pinned release, {pinned.parent.name})',flush=True)
    previous=seed
    # A1 and A2 depend only on A0 and the source: when both are what they
    # were when A1==A2 last held here (build/dev/A2.key, untracked), the
    # compiler is the one already built. --fresh builds it all the same, as a
    # checkout without the key does (CI).
    key=hashlib.sha256(hashlib.sha256(seed.read_bytes()).digest()+source).hexdigest()
    held=WORK/'A2.key'
    if not from_source and not converge and not FRESH and held.exists() and held.read_text()==key and (WORK/'A1').exists() and (WORK/'A2').exists() and (WORK/'A1').read_bytes()==(WORK/'A2').read_bytes():
        print(f'A1==A2: {len(source):,} source bytes -> {(WORK/"A2").stat().st_size:,} compiler bytes (unchanged since it was built)',flush=True)
        return frontend,backend,WORK/'A2'
    held.unlink(missing_ok=True)
    # A change of what the compiler makes of its own code (its runtimes, the
    # code it emits) makes A1, made by the pinned compiler, differ from A2:
    # with converge, A2 must make itself again, and A3 is the compiler, which
    # becomes the next pinned release (README.md, "Moving the pin").
    for stage in (1,2,3) if converge else (1,2):
        image=WORK/f'A{stage}'
        began=time.monotonic()
        result=step(f'A{stage} (self-build, empty PATH)',[str(previous)],input=source,env={'PATH':''},timeout=120)
        # The pinned compiler's time over the source is the machine's pace
        # (scripts/gate-budget.py): no change moves it but by the source's size.
        if stage==1 and not from_source:BUILT.update(seconds=time.monotonic()-began,source=len(source))
        if result.stderr:sys.exit(f'FAIL A{stage}: unexpected stderr {result.stderr!r}')
        image.write_bytes(result.stdout);image.chmod(0o700);previous=image
    if converge:
        if (WORK/'A2').read_bytes()!=(WORK/'A3').read_bytes():sys.exit('FAIL A2/A3 fixpoint mismatch')
        print(f'A2==A3: {len(source):,} source bytes -> {(WORK/"A3").stat().st_size:,} compiler bytes (A1 {"==" if (WORK/"A1").read_bytes()==(WORK/"A2").read_bytes() else "!="} A2)',flush=True)
        # A2 is A3, byte for byte: nothing is written over the program that just ran.
        return frontend,backend,WORK/'A2'
    if (WORK/'A1').read_bytes()!=(WORK/'A2').read_bytes():sys.exit('FAIL A1/A2 fixpoint mismatch')
    print(f'A1==A2: {len(source):,} source bytes -> {(WORK/"A2").stat().st_size:,} compiler bytes',flush=True)
    if not from_source:held.write_text(key)
    return frontend,backend,WORK/'A2'


FRESH=False
# A1's seconds and the source's bytes, where this run built it from the pinned compiler.
BUILT={}

# Gates that measure time or memory, or wait for one another's programs.
TIMED={'tools_lint','ahead_pool','speed','long_bodies','fuzz','check_scaling','past_limit','memory_reclaim','collection_memory','compiler_memory','network','processes'}


def run_gate(name,frontend,backend,compiler):
    code=(f'import sys;from pathlib import Path;sys.path.insert(0,{str(ROOT/"harness")!r});import {name} as m;'
          f'frontend,backend,compiler=Path({str(frontend)!r}),Path({str(backend)!r}),Path({str(compiler)!r});'
          f'import ahead;passed=ahead.install(compiler,{name!r},m) if {name!r} not in {sorted(TIMED)!r} else None;m.{GATES[name]};passed and passed()')
    started=time.monotonic()
    # A gate that hangs fails alone, named, with what it was still running,
    # instead of holding the whole run until scripts/limited ends it: its
    # limit is five times its time in scripts/gate-seconds.json, at least
    # ten minutes (ALCHEM_GATE_SECONDS sets one for every gate).
    seconds=json.loads((ROOT/'scripts/gate-seconds.json').read_text())
    limit=float(os.environ.get('ALCHEM_GATE_SECONDS') or max(600,5*seconds.get(name,60)))
    # The gate is run by a process that says, when the gate is over, what
    # the gate and everything it ran took of the processors: the measure of
    # the gates' budget (scripts/gate-budget.py), which the other gates
    # running beside it do not move as they move its time by the clock.
    within=('import resource,subprocess,sys;status=subprocess.call([sys.executable,"-c",sys.argv[1]]);spent=resource.getrusage(resource.RUSAGE_CHILDREN);'
            'sys.stderr.write("\\nGATE-PROCESSOR-SECONDS %.1f\\n"%(spent.ru_utime+spent.ru_stime));sys.exit(status if status>=0 else 1)')
    gate=subprocess.Popen([sys.executable,'-c',within,code],stdout=subprocess.PIPE,stderr=subprocess.PIPE,cwd=ROOT/'harness',start_new_session=True)
    try:
        out,err=gate.communicate(timeout=limit)
        code_=gate.returncode
    except subprocess.TimeoutExpired:
        still=subprocess.run(['ps','-o','pid,etimes,args','--sid',str(gate.pid)],capture_output=True,text=True).stdout
        try:os.killpg(gate.pid,signal.SIGKILL)
        except OSError:pass
        out,err=gate.communicate()
        code_=-9
        err+=(f'\n{name} did not end within {limit:.0f}s and was stopped; still running:\n{still}').encode()
    output=out.decode(errors='replace')+err.decode(errors='replace')
    spent=re.search(r'\nGATE-PROCESSOR-SECONDS (\d+\.\d)\n',output)
    if spent:output=output.replace(spent.group(0),'')
    return name,code_,time.monotonic()-started,output,float(spent.group(1)) if spent else None


def shard(names,k,n):
    """The gates of the k-th of n parts (from 1): each gate, the longest
    first, goes to the part with the least time so far. A gate with no time
    in scripts/gate-seconds.json counts as a minute; the file is the gates'
    times in the pull request jobs, which scripts/gate-budget.py keeps and
    measures again."""
    seconds=json.loads((ROOT/'scripts/gate-seconds.json').read_text())
    load=[0]*n
    parts=[[] for _ in range(n)]
    for name in sorted(names,key=lambda g:(-seconds.get(g,60),g)):
        i=load.index(min(load))
        parts[i].append(name)
        load[i]+=seconds.get(name,60)
    return [g for g in names if g in parts[k-1]]


def limited():
    """Re-run under scripts/limited: the gates run side by side and a compile may reserve 16 GiB."""
    if os.environ.get('ALCHEM_VERIFY_LIMITED')=='1':return
    env=dict(os.environ,ALCHEM_VERIFY_LIMITED='1',ALCHEM_MEMORY=os.environ.get('ALCHEM_VERIFY_MEMORY','24G'),ALCHEM_SECONDS=os.environ.get('ALCHEM_VERIFY_SECONDS','1800'))
    os.execve(str(ROOT/'scripts/limited'),[str(ROOT/'scripts/limited'),sys.executable]+sys.argv,env)



def affected(names):
    """The gates a change since origin/main can reach, for a quicker local
    run; None when it can reach any of them. A gate is its harness module:
    a change to a module of harness/ reaches the gates that import it, at
    any depth; to a file of harness/ or a folder of tests that a gate names
    in its text, those gates. Any other change reaches every gate."""
    def git(*arguments):
        done=subprocess.run(['git',*arguments],capture_output=True,text=True,cwd=ROOT)
        return done.stdout.split() if done.returncode==0 else None
    changed=git('diff','--name-only','origin/main')
    untracked=git('ls-files','--others','--exclude-standard')
    if changed is None or untracked is None:return None
    changed=sorted(set(changed)|{('native/'+u if not u.startswith('native/') else u) for u in untracked})
    texts={path.stem:path.read_text(errors='replace') for path in (ROOT/'harness').glob('*.py')}
    imports={name:set(re.findall(r'^\s*(?:from|import)\s+(\w+)',text,re.M))&set(texts) for name,text in texts.items()}
    def reaches(gate,module,seen=None):
        seen=seen if seen is not None else set()
        if gate==module:return True
        seen.add(gate)
        return any(reaches(m,module,seen) for m in imports.get(gate,()) if m not in seen)
    chosen=set()
    for path in changed:
        if not path.startswith('native/'):return None
        inside=path[len('native/'):]
        if inside.startswith('harness/') and inside.endswith('.py'):
            module=Path(inside).stem
            chosen|={g for g in names if reaches(g,module)}
        elif inside.startswith('harness/') or inside.startswith('tests/'):
            key=inside[len('harness/'):] if inside.startswith('harness/') else '/'.join(inside.split('/')[:2])
            named={g for g in names if key in texts.get(g,'') or any(key in texts.get(m,'') for m in texts if reaches(g,m))}
            if not named:return None
            chosen|=named
        else:return None
    return [g for g in names if g in chosen]

def default_jobs():
    """Gates at once: every processor, but no more than the memory this run
    may take (harness/threads.py: its ceiling, the scope scripts/limited
    gives it) gives 2 GB each, a gate and its pool."""
    spec=importlib.util.spec_from_file_location('threads',ROOT/'harness/threads.py')
    threads=importlib.util.module_from_spec(spec);spec.loader.exec_module(threads)
    room=threads.ceiling();cpus=os.cpu_count() or 4
    return cpus if room is None else max(1,min(cpus,room//(2<<30)))


def main():
    limited()
    parser=argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('gates',nargs='*',help='substring filters on gate names (default: all)')
    parser.add_argument('--list',action='store_true',help='list gate names and exit')
    parser.add_argument('--affected',action='store_true',help='only the gates a change since origin/main can reach (a local shortcut: all of them when it is not clear)')
    parser.add_argument('--jobs',type=int,default=default_jobs(),help='parallel gates (default: the CPU count, but no more than the free memory gives 2 GB each)')
    parser.add_argument('--build-only',action='store_true',help='stop after the A1==A2 fixpoint')
    parser.add_argument('--fresh',action='store_true',help='build A1 and A2 even when A0 and the source are those of the last build')
    parser.add_argument('--converge',action='store_true',help='with --build-only: A2==A3 instead, for the release that moves the pin past a change of what the compiler makes of its own code')
    parser.add_argument('--shard',metavar='K/N',help='only the k-th of n parts of the selected gates, shared out by their time in scripts/gate-seconds.json, for CI jobs side by side')
    parser.add_argument('--seed',action='store_true',help='start from the seed the Go frontend and the Rust backend make, not from the pinned release; the gates that take the two run only so')
    parser.add_argument('--every',action='store_true',help='every gate, those too whose files have not changed (the nightly and requested runs; ALCHEM_EVERY_GATE=1)')
    parser.add_argument('--since',metavar='REF',default=os.environ.get('ALCHEM_CHANGED_SINCE') or 'origin/main',help='what the change is measured from, for the gates run only where their files changed (origin/main; ALCHEM_CHANGED_SINCE)')
    args=parser.parse_args()
    global FRESH
    FRESH=args.fresh
    if args.list:print('\n'.join(name+(' (where its files changed, and with --every)' if name in WHEN else '') for name in GATES));return
    # The seed and the compiler are x86-64 executables. An ARM64 host runs
    # them through binfmt_misc and QEMU (qemu-user-static), and the ARM64
    # gates' programs directly.
    x86=os.uname().machine=='x86_64' or Path('/proc/sys/fs/binfmt_misc/qemu-x86_64').exists()
    if sys.platform!='linux' or not x86:sys.exit('Requires Linux x86-64, or ARM64 with qemu-user-static; use mise run linux:quick')
    selected=[name for name in GATES if not args.gates or any(f in name for f in args.gates)]
    if args.affected:
        reached=affected(selected)
        if reached is not None:
            selected=reached
            print(f'affected by the change since origin/main: {", ".join(selected) or "none"}',flush=True)
        else:print('the change since origin/main can reach any gate: all are run',flush=True)
    # The gates that compare with the seed's frontend and backend need them.
    seeded=[name for name in selected if 'frontend' in GATES[name] or 'backend' in GATES[name]]
    if not args.seed:
        selected=[name for name in selected if name not in seeded]
        if seeded:print(f'not run without --seed (they take the Go frontend and the Rust backend): {", ".join(seeded)}',flush=True)
    # The gates run only where their files changed. A gate asked for by
    # name runs, and so does every gate where git cannot say what changed.
    spared=[]
    # A gate that does more in a run of every gate is told (fixtures).
    if args.every:os.environ['ALCHEM_EVERY_GATE']='1'
    if not (os.environ.get('ALCHEM_EVERY_GATE')=='1' or args.gates):
        paths=changed_since(args.since)
        if paths is None:print(f'what changed since {args.since} is not known: every gate is run',flush=True)
        spared=not_needed(selected,paths)
        selected=[name for name in selected if name not in spared]
    unneeded=f'not needed, their files unchanged since {args.since} (--every runs them): {", ".join(spared)}' if spared else ''
    if unneeded:print(unneeded,flush=True)
    if args.shard:
        k,n=(int(x) for x in args.shard.split('/'))
        if not 1<=k<=n:sys.exit(f'--shard {args.shard}: K is from 1 to N')
        selected=shard(selected,k,n)
        print(f'part {k} of {n}: {", ".join(selected)}',flush=True)
    if not selected and not args.build_only:sys.exit(f'No gate matches {args.gates}; see --list')
    started=time.monotonic()
    # The time the gates take is a budget (scripts/gate-budget.py).
    budget=load('gate-budget')
    budget.examples();budget.check(GATES,WHEN,args.since)
    # What the compiler would refuse in its own tools and library with no
    # place, said with its place before anything is built.
    spec=importlib.util.spec_from_file_location('tools_lint',ROOT/'harness/tools_lint.py')
    lint=importlib.util.module_from_spec(spec);spec.loader.exec_module(lint)
    lint.examples_checked();lint.lint()
    print(f'tools lint: nothing the compiler refuses without a place ({time.monotonic()-started:.1f}s)',flush=True)
    if args.converge and not args.build_only:sys.exit('--converge makes a compiler for a release: it goes with --build-only')
    frontend,backend,compiler=build(args.seed,args.converge)
    if args.build_only:return
    failed=[];skipped=[];took={}
    # A gate's own pool (harness/threads.py) shares the machine with the
    # other gates running beside it: twice its share of the processors, so
    # that the last long gates, alone at the end, still use most of them.
    os.environ.setdefault('ALCHEM_GATE_THREADS',str(max(2,2*(os.cpu_count() or 4)//max(1,args.jobs))))
    # And its share of the memory (harness/threads.py): the gates at once.
    os.environ.setdefault('ALCHEM_GATE_JOBS',str(max(1,args.jobs)))
    with ThreadPoolExecutor(max_workers=max(1,args.jobs)) as pool:
        # The longest first: a long gate started last would run on alone
        # after the others, and the run would wait for it.
        seconds=json.loads((ROOT/'scripts/gate-seconds.json').read_text())
        futures=[pool.submit(run_gate,name,frontend,backend,compiler) for name in sorted(selected,key=lambda g:-seconds.get(g,60))]
        for future in as_completed(futures):
            name,status,elapsed,output,spent=future.result()
            if status!=0:failed.append(name);print(f'{elapsed:6.2f}s FAIL {name}\n{output}',flush=True)
            elif 'SKIP' in output:
                # What a gate passed over is not a pass, but what it did
                # run is said: its last line and what it took.
                skipped.append(name);lines=output.splitlines();last=[l for l in lines[-1:] if 'SKIP' not in l]
                print(f'{elapsed:6.2f}s SKIP {name}'+(f', {spent:.0f}s of the processors' if spent is not None else '')+'\n'+'\n'.join([l for l in lines if 'SKIP' in l]+last),flush=True)
            elif spent is None:failed.append(name);print(f'{elapsed:6.2f}s FAIL {name}\nwhat it took of the processors was not said',flush=True)
            else:took[name]=spent;print(f'{elapsed:6.2f}s pass {name}, {spent:.0f}s of the processors',flush=True)
    total=time.monotonic()-started
    unneeded='; '+unneeded if unneeded else ''
    if failed or skipped:sys.exit(f'Quick check FAILED in {total:.1f}s: failed {failed} skipped {skipped} (skips are not passes){unneeded}')
    # Where the times are those of the runners the budget was measured on
    # (ALCHEM_GATE_BUDGET=1: the pull request jobs), a gate far over its
    # time at this runner's pace fails the run.
    speed=budget.pace(BUILT.get('seconds'),BUILT.get('source'))
    over=budget.over(took,speed=speed) if os.environ.get('ALCHEM_GATE_BUDGET')=='1' else []
    if os.environ.get('ALCHEM_GATE_BUDGET')=='1':print(f'this runner\'s pace is {speed:.2f} of the times\' (scripts/gate-budget.py): {sum(took.values()):.0f}s of the processors for {sum(json.loads((ROOT/"scripts/gate-seconds.json").read_text()).get(g,60) for g in took)*speed:.0f}s',flush=True)
    if over:sys.exit(f'Quick check FAILED in {total:.1f}s: every gate passed, but over the time budget (scripts/gate-budget.py):\n'+'\n'.join(over))
    print(f'Quick check passed: {len(selected)} gates on A2 in {total:.1f}s, {sum(took.values()):.0f}s of the processors (not a full verification; run mise run verify before committing){unneeded}')


if __name__=='__main__':main()
