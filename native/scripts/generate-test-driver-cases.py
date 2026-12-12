#!/usr/bin/env python3
"""Regenerate harness/test-driver-cases.json.xz: the projects of the
test_driver gate with what alchem prints in each. Not used by normal builds.

    generate-test-driver-cases.py [COMPILER]

harness/test-driver-projects.json.xz holds the projects (name -> path ->
text): made-up ones (tests that pass and fail, a file that does not
compile, one that ends before its tests are over, tags, fixtures with their
expected output, a program to run and build), the libraries whose coverage
was compared form by form, and the pinned tree's own examples/testing and
examples/kv. RUNS below are the command lines; each is run by alchem
(scripts/build-alchem.py) built by COMPILER (build/dev/A2 where none is
named) in a copy of its project, and for every test file of COVERS the
cover file its test program writes under --cover is kept. What alchem
prints is the command line's own text, so it is what is written: the
recording was first made of the pinned Go command, where the two agreed
on every run and every cover file, and alchem's answers are the same."""
from pathlib import Path
import json
import lzma
import shutil
import sys
import tempfile

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'harness'))
import test_driver

NATIVE=ROOT/'build/dev/A2'

# (project, command, arguments, standard input)
RUNS=[
    ('plain','test',['--seed','7','--cover','test'],''),
    ('plain','test',['--seed','3','--only','adds','--trace','test/calc_test.alc','test/sub'],''),
    ('plain','test',['--seed','3','-trace=false','--only','sum','test'],''),
    ('plain','test',['nothere'],''),
    ('plain','test',['lib'],''),
    ('plain','test',['--seed','5','--cover','--cover-min','90','test/calc_test.alc'],''),
    ('plain','test',['--seed','5','--cover','--cover-min','60.5','test/calc_test.alc'],''),
    ('plain','test',['--seed','5','-cover','-cover-min=100','test/calc_test.alc'],''),
    ('plain','test',['-zz','test'],''),
    ('plain','test',[],''),
    ('plain','test',['-seed'],''),
    ('plain','test',['-seed','x','test'],''),
    ('plain','test',['-cover=maybe','t'],''),
    ('plain','test',['-timeout','5','t'],''),
    ('plain','test',['-receive-timeout','1.5x','t'],''),
    ('plain','test',['-jobs','1.5','t'],''),
    ('plain','test',['-cover-min','x','t'],''),
    ('plain','test',['---seed','1','t'],''),
    ('plain','test',['-h'],''),
    ('plain','test',['--seed=11','--tag','slow','test/calc_test.alc'],''),
    ('plain','test',['--seed=11','--exclude','slow','--max-failures','1','test/sub','test/calc_test.alc'],''),
    ('plain','test',['--seed','12','test/crash_test.alc'],''),
    ('plain','test',['--seed','4','--timeout','1m30s','--receive-timeout','50ms','--jobs','2','test/calc_test.alc','test/calc_test.alc','test/./calc_test.alc'],''),
    ('plain','test',['--seed','18446744073709551615','test/calc_test.alc'],''),
    ('plain','test',['--seed','18446744073709551616','test/calc_test.alc'],''),
    ('plain','test',['--seed','9','--','test/calc_test.alc','lib/calc.alc'],''),
    ('plain','test',['--seed','9','lib/calc.alc'],''),
    ('plain','test',['--seed','21','--cover','.'],''),
    ('shapes','test',['--seed','7','--cover','.'],''),
    ('forms','test',['--seed','7','--cover','test'],''),
    ('more','test',['--seed','7','--cover','.'],''),
    ('lam','test',['--seed','7','--cover','.'],''),
    ('deep','test',['--seed','7','--cover','test'],''),
    ('deep','test',['--seed','8','--trace','test'],''),
    ('cart','test',['--seed','7','--cover','test'],''),
    ('cart','test',['--seed','9','.'],''),
    ('kv','test',['--seed','7','--cover','test/store_test.alc','test/protocol_test.alc'],''),
    ('fixtures','test',['.'],''),
    ('fixtures','test',['-timeout','0s','.'],''),
    ('mismatch','test',['.'],''),
    ('program','run',['main.alc','a','b'],'line1\n'),
    ('program','run',['main.alc'],''),
    ('program','run',['main.alc','--','x'],'one\ntwo\n'),
    ('program','run',[],''),
    ('program','run',['main.txt'],''),
    ('program','build',['-o','built','main.alc'],''),
    ('program','build',['-o','x','a.alc','b.alc'],''),
    ('program','build',['main.txt'],''),
    ('program','build',[],''),
    ('program','build',['-o'],''),
    ('program','build',['-zz','main.alc'],''),
    ('program','check',['main.alc'],''),
    ('program','check',['lib/util.alc'],''),
    ('kv','check',['main.alc'],''),
    ('kv','check',['lib/store.alc'],''),
    ('kv','check',['lib/web.alc'],''),
    ('kv','check',['lib/connection.alc'],''),
    ('kv','check',['test/store_test.alc'],''),
    ('kv','check',['test/server_test.alc'],''),
    ('kv','build',['-o','built','lib/store.alc'],''),
    ('program','check',[],''),
    ('program','check',['main.txt'],''),
    ('program','new',['my-app'],''),
    ('program','new',['sub/dir/Some_thing2'],''),
    ('program','new',['9bad'],''),
    ('program','new',['lib'],''),
    ('program','new',[],''),
    ('program','new',['a','b'],''),
    ('plain','test',['--max-failures','99999999999999999999','test'],''),
    ('plain','test',['--cover-min','1e999','test'],''),
    ('plain','test',['--jobs','-9223372036854775808','--seed','2','test/calc_test.alc'],''),
]
# (project, test file)
COVERS=[('plain','test/calc_test.alc'),('shapes','test/shapes_test.alc'),('forms','test/forms_test.alc'),('more','test/more_test.alc'),('lam','test/lam_test.alc'),('deep','test/deep_test.alc'),
        ('cart','test/cart_test.alc'),('kv','test/store_test.alc'),('kv','test/protocol_test.alc')]


def main(arguments):
    compiler=Path(arguments[0]).resolve() if arguments else NATIVE
    projects=json.loads(lzma.decompress((ROOT/'harness/test-driver-projects.json.xz').read_bytes()))
    runs=[];covers=[]
    with tempfile.TemporaryDirectory(prefix='alchem-test-driver-cases-') as top:
        base=Path(top);made=test_driver.tools(compiler,base);temporary=base/'tmp';temporary.mkdir()
        def fresh(name):
            root=base/'work'/name
            if root.exists():shutil.rmtree(root)
            root.mkdir(parents=True);test_driver.lay(projects[name],root)
            return root
        for project,command,arguments,given in RUNS:
            runs.append([project,command,arguments,given]+test_driver.driven(compiler,made,fresh(project),temporary,command,arguments,given))
        for project,test in COVERS:
            text=test_driver.covered(compiler,made,fresh(project),temporary,test)
            assert text,('no cover file',project,test)
            covers.append([project,test,text])
    (ROOT/'harness/test-driver-cases.json.xz').write_bytes(lzma.compress(json.dumps({'projects':projects,'runs':runs,'covers':covers}).encode(),preset=9))
    print(len(runs),'runs and',len(covers),'cover files written')


if __name__=='__main__':main(sys.argv[1:])
