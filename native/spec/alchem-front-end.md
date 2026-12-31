# The front end

The native compiler compiles from the source bytes as it reads them and
has no syntax tree: a program it refuses gets one message (issue #100).
The front end is a second reading of a source file, in Alchem, that gives
what the pinned compiler's front end gives: its lexer's tokens and
comments, its parser's tree, and its messages, each with its line and
column, and its formatter. `alchem`'s messages for a refused program
(#100) and `alchem fmt` (#91) are built on it.

## The lexer: `tools/alchem-lexer.alc`

`AlchemLexer.scan(text)` gives the tokens (kind, text, line, column) and
the comments (text, line, column) the pinned lexer gives
(`compiler/lexer`), or its message, `line:column: message`.

## The parser: `tools/alchem-parse.alc`

`AlchemParse.parse(text)` gives the tree the pinned compiler's
`syntax.ParseSyntax` gives, the parse it makes for its formatter, or its
message. The tree is `AlchemJson` values (`tools/alchem-json.alc`) with the
fields of the pinned `ast` types in their order, so that the tree written
as JSON is the pinned one byte for byte, `null` where Go writes a nil
slice. Type names are checked as the pinned `ast.ValidType` checks them
(`tools/alchem-types.alc`, the module `AlchemTypeNames`).

The parser is the pinned one function for function. The pinned parser
changes its state in place and puts parts of it back when a function
returns; here the state (`P`: the tokens left, the comments left, the
settings of arms, captures and `try`) is given to each function and given
back with what it read, and a look ahead (`assignment_start?`,
`arm_start?`) is a state thrown away.

## Forms written where an expression stands: `tools/alchem-placed.alc`

Elixir takes an assignment, statements in brackets and `->` arms wherever an
expression may stand. The checker and the compiler know them as statements,
so `AlchemPlaced.placed(text)` writes them as those before a file is parsed
(`AlchemModules.read_kept`, after `dbg`):

    if user = find(id), do: user.name    user = find(id); if user, do: user.name
    total = 1 + (a = n; a * 2)           a = n; total = 1 + (a * 2)
    f(x, x = 2)                          was_x_at_1_3__ = x; x = 2; f(was_x_at_1_3__, x)
    list |> case do ... end              case list do ... end
    case(n, do: (1 -> :a; _ -> :b))      case n do 1 -> :a; _ -> :b end

- What is evaluated before an assignment is taken out before it, so that the
  order stays the one written; what is evaluated only sometimes (the right
  side of `&&`, a branch) keeps its statements to itself, in a `case 0 do _ ->
  ... end` where no other place takes them.
- What stands beside an assignment reads the name as it was, which is kept
  under a name of its own (`was_x_at_1_3__`); a name bound for a branch or a
  clause alone is given one too where the function has it elsewhere.
- Every line stays where it was. Columns move: `moved_back` gives the place a
  message is about in the text as it was written.
- A walk over the tokens (`units`) finds the functions, tests and statements
  of a script that hold such a form; only those are parsed
  (`AlchemParse.unit`, whose nodes carry their `Span`) and written anew. A
  file without one is given back as it is.

`alchem fmt` does not use it: the parser it uses (`parse_format`) reads each
form as written, and the formatter writes it as `mix format` does.

## The formatter: `tools/alchem-format.alc`

`AlchemFormat.format(text)` gives the text the pinned compiler's
`compiler.Format` gives, or the parser's message: the pinned formatter
function for function, on the tree `AlchemParse.parse` gives. A string is
quoted as Go's `strconv.Quote` quotes it (`AlchemLexer.go_quote`): a rune
`strconv.IsPrint` says is not printable is an escape, by the ranges of
`tools/alchem-print-data.alc`, which `scripts/pinned-print` writes from the
pinned Go toolchain's tables. A float is written as `ast.FormatFloat`
writes it, from the shortest digits the tree holds.

Before it writes, each node is marked by where it stands
(`AlchemFormat.stood`): `if c, do: a` and the other calls written without
brackets take the comma, the `else:` or the `do` after them, so one within
another is written with its own, and a block `do ... end` in brackets where a
call without brackets takes it.

What was written is then read again (`AlchemFormat.kept_program`).
`AlchemSame.parted` (`tools/alchem-same.alc`) gives the first place where the
two trees are not of one program, all that is only layout or spelling aside,
and `AlchemSame.loose` where the text holds a form whose end Elixir finds
elsewhere, though the parser here reads it as it was meant.
`AlchemSame.missing` then compares the comments and the names of the two
texts, the names in their order, whatever the trees say.
Each is said with its place, and nothing is written.

The parser makes one form of another for the checker, which this comparison
would not see where both texts are read alike. So what formats a program is
given each as it was written, and a change of the spelling is a change of
the program (`AlchemSame.told`):

| Written | The checker is given | The formatter is given |
| --- | --- | --- |
| `a =~ b` | the call `String.match?(a, b)`, marked `=~` | the operator |
| `x \|> IO.puts()`, `x \|> assert()` | the output of `x`, the assertion of it, marked `Piped` | the pipe |
| `match?(p, x)` | a `case` of two arms, named `match?` | that, written by its name |
| `~w(a b)`, `~s(a)` and the like as a pattern | the list, the string | that and its text (`PatternSigil`) |
| `f.(x)` | the call of `f`, marked `Dotted` | the same mark |
| `'abc'` as an expression | the list | its text (`WrittenLiteral`) |
| `a and b`, `a && b` | one operator | that and its spelling (`Spelled`) |
| `String.t()` in a type | the type `string` | that and its text (`TypeWritten` and its kin) |

`a ++ b ++ c` is held from the left and is Elixir's `a ++ (b ++ c)`:
`AlchemSame.chain` compares the operands as Elixir groups them.

`harness/check_format.py` formats every form within every other and each of
these alone (`harness/nested_forms.py`), and programs of forms several deep
made from their numbers (`harness/random_forms.py`), compares Elixir's trees
before and after, and holds that a second pass changes nothing and that each
that would lose its tree without brackets would have been refused.

The parser keeps a module by kind, its imports in one list and its functions
in another. For the formatter it also notes the order: as each declaration is
begun, `AlchemParse.ordered` notes what the one before it added, the list and
its place there, and the comments between the two. A program's `Order` is what
`AlchemFormat.entries_text` writes, a `describe` with one of its own. A blank
line stands between two where one is written, and beside a declaration of
several lines that is no attribute, as `Code.Formatter` has it.
`harness/module_shapes.py` holds whole modules that stay as they are, to the
byte, as `mix format` leaves them.

## What is said of a refused program: `tools/alchem-check.alc`

`AlchemCheck.load(entry, directory)` reads a program as the pinned
compiler's `loadProjectAs` does: the entry (`main.alc` of a directory), then
the files it imports in sorted order, depth first, each read once, an
import cycle, a missing file, a duplicate or reserved module name and an
import path that is not relative said as the pinned compiler says them,
each with the place of the import that led to it. Each file is parsed as
`ParseModule` parses it (`AlchemParse.parse_module`, without the comments
the formatter keeps) and checked as `ParseModule` then checks it
(`AlchemLower.problem`, `tools/alchem-lower.alc`: `resolveConstants`, and
the parts of `lower` that refuse, `separateArities` and `mergeClauses`). A
package's file (`host/owner/repo@v1.2.3/...`) is not followed.

Once every file is read, `AlchemCheck.merged` checks the program as one, as
`loadProjectAs` then does: a protocol declared twice, `main` in an imported
module, a call of a module the file does not import (after `Qualify`
names a module's own types under it) or of another module's private
function, and the arity of a call of another module's function
(`ResolveArities`). Before that, a program with macros or a `use` is
expanded as `ExpandMacros` expands it (below). A
`require` of anything but `"alchem"` is refused. The examples of a `doctest`
are files of the program (`tools/alchem-doctest.alc`). Paths are
kept with `/` and shown with the system's separators, as Go's `filepath`
shows them.

## Macros as the checker sees them: `tools/alchem-macros.alc`

`AlchemMacros.expand` is the pinned `ExpandMacros`
(`compiler/syntax/macros.go`) on the modules of a program, in the loader's
order, each with its constants resolved first (`resolve_constants`), as
the pinned lowering leaves a template: a module's `use`s add the functions
of the `__using__` template with the options put in; then every call of a
macro in a function's guard and body is replaced by a copy of the template,
its arguments expanded first, the names the template binds renamed for
the expansion (`$m1`, `$m2` ...), its calls of its own module's functions
and macros written `Module.name` where another module uses it, and every
copied statement and expression placed at the call; a macro named as a
function of its module is refused. What it finds is reported as the pinned
loader reports it, a syntax diagnostic of the module's file. The program is
then checked as any other. The compiler expands the text itself
(`alchem-macros.md`); this gives what is said of a program it refuses.

## The module as the checker reads it: `tools/alchem-lower.alc`

`AlchemLower.lower_module(text)` gives the tree the pinned compiler's
`syntax.ParseModule` gives, or its message: the module parse (no comments,
no heredoc text, no sigil delimiter, as the pinned parser keeps those only
for the formatter), each constant replaced by its value, and `lower`:
`separateArities` naming each arity of an overloaded name and its calls,
`mergeClauses` making the clauses of a function one function of a `case`
on `arg$1`, `arg$2` … form by form, the rewrites of `unless`, receives,
`fn` clauses, `cond`, `with`, `check all` and bitwise operators, and
`Qualify` naming a module's own types and variants under it. A lowered
receive shows its pattern as the formatter writes it. `Statements`, which
shares its array with `main`'s body in Go and so holds what Go's memory
layout leaves there, and the fields kept for the literal-only parser API
are left out; the checker reads `Functions`.

## The program as the loader gives it: `AlchemCheck.program`

`AlchemCheck.program(entry, directory, analyzing)` gives the program the
pinned compiler's loader gives its checker, as JSON: each module lowered
(`lower_module`), its functions named in the program (`Module.name`, or
`main`) with their module, local name and file, the calls of each body
named as the loader names them (`Kernel.name` the builtin, a function of the
module its name in the program), the calls of another module's function of
more than one arity named by the one they fit (`ResolveArities`), and the
types, protocols and modules the program takes over. Before that, the one
check `ExpandMacros` makes of a program without macros: only a macro takes
a `do ... end` block; a program with macros or a `use` once they are
expanded. `scripts/loaded-dump.alc` writes it,
and `scripts/pinned-loaded.py` builds the pinned loader to write the same:
the pinned module copied from the module cache with only an exported entry
to the loader added and a test before the checker, so that it stops where
the checker would begin.

## The checker: `tools/alchem-analyze.alc`

`AlchemAnalyze.problem` follows the pinned compiler's checker
(`syntax.Analyze`) on the program as the loader leaves it: each function as
`mergeClauses` makes it (one for each form, named `name`, `name/2` or
`name#2`, with the form's return type), named `Module.name` or `main`. It
is followed in pieces, each finding what the pinned one finds in its order;
where it reaches a check that is not here yet it finds nothing, so that
what it finds is always the pinned compiler's first problem. Now: the pass
over every function before any body (a function defined twice, a name no
function may have, `main`'s form, a return type that is not a type, such
as none at all) and a module with both tests and `main`. A program with an
`extern` function is refused before it (below).

The bodies of functions are walked by `tools/alchem-typing.alc`
(`AlchemTyping`), which follows `syntax.Analyze` after that pass: the
program's types declared and checked, a test that takes a context with no
setup block to give one, and then each function in order, its type
variables, return type and parameters, and its body statement by
statement and expression by expression as `checker.block` and
`checker.expr` type them, with the patterns, the exhaustiveness of a case,
calls of library functions (with their overloads and constraints), the
oldest builtins, the program's own functions, constructors, structs and
functions written in place. The tables library calls are typed with
(the library's functions with their overloads and constraints, the
builtins of one type and the builtin types; `syntax.Libraries`,
`Overloads`, `SimpleBuiltins` and `BuiltinTypes` in the pinned compiler,
from which they were taken) are written by hand in `spec/check-data.tsv`,
which `scripts/generate-check-data.py` packs into
`tools/alchem-check-data.alc`: what the library gains is a line there. The calls of `Process`, `Server` and
`Supervisor`, `for` (with `uniq:`, `into:` and `reduce:`), a `with` clause
that does not match, `put_elem`, a function of several forms called, the
constraints of library functions that read JSON or send between nodes,
`try` with its `rescue`, `catch`, `else` and `after`, a builtin struct's
defaults, a `with` and its `else`, and the sigils are followed too: `~s`,
`~w`, `~c`, `~h`, those the program defines, `~r` (whose pattern the
native `Regex` must compile) and the calendar's `~D`, `~T`, `~N` and `~U`,
whose text is read as Go's `time.Parse` reads the layouts of `ParseClock`.

A union of atoms and tagged tuples declared with `@type` is checked as the
sum type it is, and where the walk makes an atom or a tuple that starts
with one a variant of a sum type (`{:add, 5}` where a `request` is
expected, `{:ok, n}` against a `result`), it notes the place and the
constructor. The compiler is given the program rewritten by
`tools/alchem-tagged.alc` (`AlchemTagged`): each such declaration as the
`type ... do ... end` it stands for, named `Request__tagged`, with variants
named by their tag and the number of values after it (`add__1`); each
noted atom and tuple as its constructor (`Request__tagged.add__1(5)`,
`ok(n)`); each type that names a union by its new name, and each that an
`@type name :: type` stands for, or that Elixir spells (`integer()`,
`String.t()`, `list(t)`), as the compiler reads it. The parser notes where
every type is written for this (`AlchemParse.parse_expressions`). Every line
stays where it was. `inspect` writes a value of a type named `__tagged` as
Elixir does, `{:add, 5}` and `:read` (`ni_tagged`, and `ins_tagged` in
`spec/integer-parse-x86_64.s`).

A union may also list other types, `non_neg_integer | :infinity`: each is a
variant of its own, named `__` and the type (`__integer`), with no tag and
one field, and one that lists `atom` takes in the atoms listed beside it.
Where the union is expected, a value of such a type is accepted and noted
(fields -2), and the compiler is given it wrapped in the constructor, its
extent what the parser noted of each expression
(`AlchemParse.parse_expressions`). A literal of the type is a pattern of the
variant, and an arm `n when is_integer(n) ->` (or a clause so guarded) is
the variant's pattern with no guard (fields -3; `is_binary`, `is_atom`,
`is_float`, `is_boolean` likewise), given to the compiler as
`Union.__integer__1(n)` with the test as spaces. `inspect` writes such a
variant as its value alone (`ins_alone`).

A module that says `use GenServer` is lowered as the pinned lowering
lowers it (`tools/alchem-genserver.alc`, `AlchemGenServer.expanded`): the
callbacks' parameter types give the server its types, a callback written
without a result type gets GenServer's, and the types and functions that
run the callbacks on `Server` are made as Alchem source, the same text as
`genServerSource`, read by the parser and placed at the `use`. The walk
checks `GenServer.call` and its kin, `send` and `Process.send_after` given a
server, as the calls of those functions, and notes each with its callee and
arguments. `AlchemTagged` then gives the compiler, besides the unions:
each noted call as that call, its arguments kept where they are; the
result types written; the module's server code in classic form
(`AlchemGenServer.source` with `classic`), before its last `end`, GenServer's
results as the constructors of `library/GenServer.alc` and the library's
deferred reply, exit and link (`Server.__from` and the rest) as
`Server.gen_from` and its kin, since a name with `__` is the compiler's own;
the `use` and each `@impl` as spaces; a type another module's
`@type name :: type` names, `Counter.server`, as the type it stands for;
`GenServer.from[r]` as `fn[r, atom]`; and the options a call ends with,
`f(x, name: value)`, in brackets. Every line stays where it was.

Before the bodies come the program's protocols (`checker.protocols`: each
`defimpl` against what its protocol declares, and each implementation
whole), and a call through a protocol is the call of the function that
implements it for the type of its first argument (`dispatch`). In a test
file the setup blocks are typed first (`checker.contexts`): `setup_all`,
then the setup blocks from the outermost `describe` inwards, each given
the context in effect where it stands and giving the type of its last
expression to the setup blocks and tests beneath it.

The pinned checker comes back to a branch whose type another settles
(`checker.undetermined`): an `if`, a `case` arm or the body of a `try`
that fails to infer a type while the type of its context is still open,
and a function written in place whose every path raises. It asks the
context after the failure, and a constructor that shows only part of its
type (`none`, `ok(1)`) leaves that part as a hint for the other branches
of the value it ends a branch of (`recordHint`). Here a failure carries
out of each block whether the block's type was open then, its value type
and the hint (`mark`, `remark`), and the branch is walked again from
there once the others have settled it. A `catch` arm that names no type
takes the type of the values its `try` throws (`thrownTypes`), which the
walk keeps for each `throw` it types; a failure carries those typed
before it out too, since the pinned checker reads them from the tree
after a body that failed.

The walk stops, and says nothing, at what it does not follow: a program
that defines a retiring library module of its own, a `catch` arm that names no type in a `try` whose body is
come back to with a `throw` among the arguments of a call tried against
several forms, and a program where several implementations of a protocol
each lack a function (the pinned checker names one of them, in no
order). `scripts/typing-dump.alc` prints where the walk ends for each
file it is given.

## The check

`harness/front_end.py` (the gate `front_end`) holds 3,004 texts: the
repository's source files under 60 KB as they were when the file was
made; five broken copies of each (a line dropped, the text cut short, a
sign put in, two lines swapped, characters taken out); three copies
written otherwise than the formatter writes them (indentation taken out,
or added with spaces at the ends of lines and none after commas, or blank
lines moved and operators spaced); and up to four copies with a comment
put before one line, of those the formatter takes, where comments
are kept in lists and between clauses (#40, #42). For each it keeps the
SHA-256 of what `scripts/lexer-dump.alc`, `scripts/parser-dump.alc`,
`scripts/format-dump.alc` and `scripts/module-dump.alc` give as JSON, of
the program `scripts/loaded-dump.alc` gives the checker for it as a file
of its own, and what `alchem check` says of it, plain and with `--json`:
all built by the compiler under test must give the same bytes for every
text. These are alchem's own answers, of which it is the source:
`scripts/generate-front-end-cases.py COMPILER` records them again of the
current tree. The file was first recorded of the pinned Go compiler's
lexer, parser, formatter, module parse (`scripts/pinned-lexer` and the
others), loader and `check`; the tokens, trees, formatted texts, lowered
modules and loaded programs alchem gives are those where this document
does not say otherwise, and where its `check` came to part from the
pinned one, by Elixir's rules (what follows below and
`harness/front_end.py` say which), its own answer is the one recorded.
A text whose check alchem answers with the native compiler's or
bundler's own message (`E_COMPILE`, `E_BUNDLE`), a program it took and
could not compile, is never recorded so: it keeps the answer it had and
is listed in `DIFFERENT` with its cause, held to fail so until it is
mended and struck. `scripts/compare-lexer.py` compares the lexers on any
files.

`harness/front-end-probes.json` holds 428 programs written for what the
walk follows that the repository's files reach seldom: `try` and its
arms, the calendar sigils in the forms `time.Parse` takes and refuses,
the other sigils, branches that settle each other's types and the hints
between them, functions that only raise, a builtin struct's defaults,
`with` and its `else`, setup blocks and their contexts, and protocols;
most with a mistake after the construct, which only following the
construct reaches, and without it. `scripts/generate-front-end-probes.py
COMPILER` writes them with what `alchem check` says of each; `alchem
check` must say the same. The calendar sigils take what Elixir's take:
one space or a `T` between a date and a time, each number of its width,
nothing around the text, and a `~U` of UTC alone, where the pinned
compiler took what Go's `time.Parse` takes (any run of spaces for one, an
hour of one digit, any offset).

## Not as the pinned front end

- `extern` is out of the language (it bound a name to a Go function or
  type, and a program is not built with Go). The pinned compiler still
  takes it; of a program that has one `check`, `build`, `run` and `test`
  say so at the first of them, once the files are read and their syntax
  is right, with the library function to use where there is one
  (`AlchemCheck.extern_problem`; `docs/interop.md` has the list):
  `main.alc:2:10: extern is no longer in the language: sqrt was bound to
  the Go function "math.Sqrt", and a program is not built with Go; use
  :math.sqrt(value)`. The `front_end` gate takes that for a text
  with an `extern`, whatever the pinned compiler says of it.
- A letter, a digit, an upper case letter and a space beyond ASCII are told
  apart by ranges, not by Unicode's tables.
- A float literal of more than 15 significant digits is written with the
  fewest digits that read as the same float, found by reading candidates
  back; the pinned compiler finds them from the float's bits.
