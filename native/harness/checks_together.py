"""Many checks in one program, for the gates whose cases were a program each.

In a file of its own: the gates that only build programs
(self_hosted_components.py) do not read it, so a change here selects none of
the long gates that import that one (scripts/verify-quick.py, WHEN).
"""


def together(cases):
    """(helpers, main's body) of one program for many checks, each the body
    of a function of its own that gives a boolean: it ends with 0, or with
    the number, from 1, of the first check that fails. A check of its own
    scope loses nothing by it, and a gate compiles one program and not one
    for each."""
    assert 0<len(cases)<71,len(cases)  # 71 and 72 are the runtime's
    helpers=''.join(f'def check{i}(): boolean do {case} end\n' for i,case in enumerate(cases,1))
    return helpers,''.join(f'if not check{i}() do System.halt({i}) end\n' for i in range(1,len(cases)+1))+'System.halt(0)'
