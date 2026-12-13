#!/usr/bin/env python3
"""Which recordings of Elixir's answers a pull request needs checked again:
prints the names of those of ALL whose check (scripts/record-*-cases.py
--elixir, scripts/generate-grapheme-cases.py --elixir, in the job Elixir's
answers) reads a file the pull request changes, separated by spaces, or
nothing.

    elixir-recordings.py <owner/repo> <pull request number>   (needs gh and GH_TOKEN)
    elixir-recordings.py --examples                           the rule, tried

A check reads its recording, its list of differences, its gate's file in
harness/ and the scripts that record it (CHECKED). The Elixir and OTP it
asks are named in the workflow and in mise.toml, which with this file and
the modules every recording script loads are read by all three (EVERY).
Anything unexpected (a list of files that cannot be read, or none) names
all three. A push to main, the dispatched run and the nightly check every
recording: the workflow asks this of pull requests alone.
"""
import subprocess
import sys

ALL = ('gaps', 'programs', 'changed', 'ordering', 'lists', 'nil_forms', 'written', 'corpus', 'graphemes', 'strings')
# What every check reads: the versions of Elixir and OTP, this rule, and
# the script each recording script loads for the version it was made with.
EVERY = ('.github/workflows/native.yml', 'mise.toml', '.github/scripts/elixir-recordings.py', 'native/scripts/record-program-cases.py')
# What each check reads besides. changed's recording script loads gaps' for
# its twins and its ways of asking Elixir, and gaps' loads harness/threads.py.
CHECKED = {
    'gaps': ('native/harness/gaps-cases.json.xz', 'native/harness/gaps-differences.tsv', 'native/harness/gaps.py',
             'native/scripts/record-gaps-cases.py', 'native/harness/threads.py'),
    'programs': ('native/harness/programs.json.xz', 'native/harness/programs-differences.tsv', 'native/harness/programs.py'),
    'changed': ('native/harness/changed-cases.json.xz', 'native/harness/changed-differences.tsv', 'native/harness/changed.py',
                'native/scripts/record-changed-cases.py', 'native/scripts/record-gaps-cases.py', 'native/harness/threads.py'),
    'strings': ('native/harness/string-cases.json.xz', 'native/harness/string-differences.tsv', 'native/harness/string_graphemes.py',
                'native/scripts/record-string-cases.py', 'native/harness/threads.py'),
    'graphemes': ('native/harness/grapheme-cases.json.xz', 'native/harness/grapheme-differences.tsv', 'native/harness/graphemes.py',
                  'native/harness/string_graphemes.py', 'native/scripts/generate-grapheme-cases.py', 'native/spec/grapheme-ranges.json',
                  'native/harness/threads.py'),
}
# The gates scripts/record-held-cases.py records, by their recording and
# differences: its check loads gaps' recording script for its twins and its
# ways of asking Elixir, harness/elixir_forms.py and harness/threads.py.
HELD = {'ordering': ('ordering-cases', 'ordering-differences'), 'lists': ('list-cases', 'list-differences'),
        'nil_forms': ('nil-forms-cases', 'nil-forms-differences'), 'written': ('written-cases', 'written-differences'),
        'corpus': ('corpus-cases', 'corpus-differences')}
for gate, (cases, differences) in HELD.items():
    CHECKED[gate] = (f'native/harness/{cases}.json.xz', f'native/harness/{differences}.tsv', f'native/harness/{gate}.py',
                     'native/scripts/record-held-cases.py', 'native/scripts/record-gaps-cases.py', 'native/harness/elixir_forms.py',
                     'native/harness/threads.py')
# corpus runs its examples as scripts/generate-corpus-cases.py has it.
CHECKED['corpus'] += ('native/scripts/generate-corpus-cases.py',)


def needed(files):
    """The checks of ALL that read one of files, in ALL's order; all of
    them where files is None or empty."""
    if not files:
        return list(ALL)
    files = set(files)
    if files & set(EVERY):
        return list(ALL)
    return [name for name in ALL if files & set(CHECKED[name])]


def examples():
    assert needed(None) == list(ALL) and needed([]) == list(ALL)
    assert needed(['native/tools/alchem-typing.alc', 'docs/elixir-parity.md', 'native/tests/elixir/x.exs']) == []
    assert needed(['native/harness/gaps-differences.tsv']) == ['gaps']
    assert needed(['native/harness/programs.json.xz', 'native/tools/alchem.alc']) == ['programs']
    assert needed(['native/scripts/record-gaps-cases.py']) == ['gaps', 'changed', 'ordering', 'lists', 'nil_forms', 'written', 'corpus']
    assert needed(['native/harness/threads.py']) == [name for name in ALL if name != 'programs']
    assert needed(['native/scripts/record-held-cases.py']) == ['ordering', 'lists', 'nil_forms', 'written', 'corpus']
    assert needed(['native/harness/string-differences.tsv']) == ['strings'] and needed(['native/scripts/record-string-cases.py']) == ['strings']
    assert needed(['native/harness/corpus-differences.tsv']) == ['corpus'] and needed(['native/scripts/generate-corpus-cases.py']) == ['corpus']
    assert needed(['native/harness/nil-forms-differences.tsv', 'native/harness/written.py']) == ['nil_forms', 'written']
    assert needed(['native/harness/string_graphemes.py']) == ['graphemes', 'strings'] and needed(['native/harness/list-cases.json.xz']) == ['lists']
    assert needed(['native/harness/changed.py']) == ['changed']
    assert needed(['native/scripts/record-program-cases.py']) == list(ALL)
    assert needed(['mise.toml']) == list(ALL) and needed(['.github/workflows/native.yml']) == list(ALL)
    # A file of the same name elsewhere is not the recording's.
    assert needed(['native/tests/fixtures/gaps.py', 'harness/changed.py']) == []


def main():
    if sys.argv[1:] == ['--examples']:
        examples()
        print('elixir-recordings: which checks of the recordings a change reads')
        return 0
    repo, number = sys.argv[1:3]
    try:
        out = subprocess.run(['gh', 'api', '--paginate', f'repos/{repo}/pulls/{number}/files', '--jq', '.[].filename'],
                             capture_output=True, text=True, check=True).stdout
        files = [line for line in out.split('\n') if line]
    except (subprocess.CalledProcessError, OSError):
        files = None
    print(' '.join(needed(files)))
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
