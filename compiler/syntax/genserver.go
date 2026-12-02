package syntax

import (
	"fmt"
	"strings"
	"unicode"

	"github.com/SmithOperatingSolutions/alchem/compiler/ast"
)

// A module that says use GenServer is a callback module, as in Elixir: its
// init, handle_call, handle_cast, handle_info, handle_continue and terminate
// run inside a server process that GenServer.start_link starts. The module
// gets, from the types its callbacks declare, the functions that run them on
// the typed Server runtime; GenServer.call and its kin are checked against
// those types and call those functions.
//
// The types come from the callbacks' parameters: init's argument; the state,
// the last parameter of every handle_* and terminate; handle_call's request
// and the reply its GenServer.from[reply] parameter answers with;
// handle_cast's request; handle_info's message; handle_continue's value.
// A callback with no result type written gets GenServer's: init returns a
// GenServer.init_result, handle_call a GenServer.call_result, and
// handle_cast, handle_info and handle_continue a GenServer.noreply_result.

// GenServerMessage and GenServerReply name, in a module that uses
// GenServer, the requests its server takes and what it answers with.
const (
	genServerMessage = "GenServerMessage"
	genServerReply   = "GenServerReply"
)

// genServerCallbacks are the callbacks a server runs, with their arities.
var genServerCallbacks = []struct {
	name  string
	arity int
}{{"init", 1}, {"handle_call", 3}, {"handle_cast", 2}, {"handle_info", 2}, {"handle_continue", 2}, {"terminate", 2}}

// GenServerTypes are the library's results of start_link and of the
// callbacks, unions of tagged tuples as Elixir writes them.
func GenServerTypes() []ast.TypeDecl {
	field := func(name, typ string) ast.Parameter { return ast.Parameter{Name: name, Type: typ} }
	variant := func(name, tag string, fields ...ast.Parameter) ast.Variant {
		return ast.Variant{Name: name, Tag: tag, Fields: fields}
	}
	decl := func(local string, params []string, variants ...ast.Variant) ast.TypeDecl {
		return ast.TypeDecl{Kind: "sum", Name: "GenServer." + local, Local: "GenServer." + local, Params: params, Variants: variants, Tagged: true, Attribute: "type"}
	}
	next := field("next", "GenServer.continue[k]")
	reason := field("reason", "atom")
	return []ast.TypeDecl{
		decl("on_start", []string{"p"}, variant("ok", "ok", field("server", "p")), variant("ignore", "ignore"), variant("error", "error", reason)),
		decl("continue", []string{"k"}, variant("continue", "continue", field("value", "k"))),
		decl("init_result", []string{"s", "k"},
			variant("ok", "ok", field("state", "s")), variant("ok_3", "ok", field("state", "s"), next),
			variant("ignore", "ignore"), variant("stop", "stop", reason)),
		decl("call_result", []string{"r", "s", "k"},
			variant("reply", "reply", field("reply", "r"), field("state", "s")),
			variant("reply_4", "reply", field("reply", "r"), field("state", "s"), next),
			variant("noreply", "noreply", field("state", "s")),
			variant("noreply_3", "noreply", field("state", "s"), next),
			variant("stop", "stop", reason, field("reply", "r"), field("state", "s")),
			variant("stop_3", "stop", reason, field("state", "s"))),
		decl("noreply_result", []string{"s", "k"},
			variant("noreply", "noreply", field("state", "s")),
			variant("noreply_3", "noreply", field("state", "s"), next),
			variant("stop", "stop", reason, field("state", "s"))),
	}
}

// genServerName is the atom a server is registered under by name: Module.
func genServerName(module string) string { return "Elixir." + module }

// expandFrom writes GenServer.from[r], whom a handle_call replies to, as
// what it is: a function that answers the caller with a reply,
// fn[r, atom]. GenServer.reply(from, value) calls it.
func expandFrom(p *ast.Program) {
	var typ func(string) string
	typ = func(t string) string {
		head, args := ast.Split(t)
		for i := range args {
			args[i] = typ(args[i])
		}
		if head == "GenServer.from" && len(args) == 1 {
			return "fn[" + args[0] + ",atom]"
		}
		if len(args) == 0 {
			return t
		}
		return ast.Join(head, args)
	}
	rewrite(p, typ, func(n string) string { return n })
	for i := range p.Types {
		p.Types[i].Alias = typ(p.Types[i].Alias)
	}
}

// genServer adds to a module that uses GenServer the types and functions
// that run its callbacks, and gives the callbacks written without a result
// type the one GenServer expects.
func genServer(p *ast.Program) error {
	index := -1
	for i, use := range p.Uses {
		if use.Module == "GenServer" {
			index = i
		}
	}
	if index < 0 {
		return nil
	}
	use := p.Uses[index]
	p.Uses = append(p.Uses[:index:index], p.Uses[index+1:]...)
	fail := func(format string, args ...any) error { return diagnostic(use.Line, use.Column, format, args...) }
	if len(use.Names) > 0 {
		return fail("use GenServer takes no options")
	}
	for _, decl := range p.Types {
		if decl.Local == genServerMessage || decl.Local == genServerReply || decl.Local == "server" {
			return diagnostic(decl.Line, decl.Column, "use GenServer declares %s in this module; give this type another name", decl.Local)
		}
	}
	clauses := map[string][]*ast.Function{}
	for i := range p.Functions {
		f := &p.Functions[i]
		for _, callback := range genServerCallbacks {
			if f.Name == callback.name && len(f.Params) == callback.arity && f.Test == "" {
				clauses[f.Name] = append(clauses[f.Name], f)
			}
		}
	}
	// param is the type a parameter of a callback is declared with, in
	// whichever clause declares it.
	param := func(name string, index int) string {
		for _, f := range clauses[name] {
			if t := f.Params[index].Type; t != "" {
				return t
			}
		}
		return ""
	}
	aliases := map[string]string{}
	for _, decl := range p.Types {
		if decl.Kind == "alias" {
			aliases[decl.Local] = decl.Alias
		}
	}
	resolve := func(t string) string {
		for depth := 0; depth <= len(aliases); depth++ {
			alias, ok := aliases[t]
			if !ok {
				break
			}
			t = alias
		}
		return t
	}
	if clauses["init"] == nil {
		return fail("a module that uses GenServer defines init/1, which gives the server its first state")
	}
	arg := param("init", 0)
	if arg == "" {
		return diagnostic(clauses["init"][0].Line, clauses["init"][0].Column, "the parameter of init needs a type")
	}
	state, stateFrom := "", ""
	for _, callback := range genServerCallbacks[1:] {
		if clauses[callback.name] == nil {
			continue
		}
		t := param(callback.name, callback.arity-1)
		if t == "" {
			f := clauses[callback.name][0]
			return diagnostic(f.Line, f.Column, "the state, the last parameter of %s, needs a type", callback.name)
		}
		if state == "" {
			state, stateFrom = t, callback.name
		} else if resolve(t) != resolve(state) {
			f := clauses[callback.name][0]
			return diagnostic(f.Line, f.Column, "%s takes the state as %s, and %s as %s; a server has one state", stateFrom, state, callback.name, t)
		}
	}
	if state == "" {
		return fail("a module that uses GenServer defines handle_call/3, handle_cast/2 or handle_info/2, whose last parameter gives the state's type")
	}
	reply := ""
	if clauses["handle_call"] != nil {
		if param("handle_call", 0) == "" {
			f := clauses["handle_call"][0]
			return diagnostic(f.Line, f.Column, "the request, the first parameter of handle_call, needs a type")
		}
		from := param("handle_call", 1)
		params, result, ok := ast.FunctionParts(from)
		if !ok || len(params) != 1 || result != "atom" {
			f := clauses["handle_call"][0]
			return diagnostic(f.Line, f.Column, "the second parameter of handle_call is the caller, written _from: GenServer.from[reply] with the type of the reply")
		}
		reply = params[0]
	}
	for _, name := range []string{"handle_cast", "handle_info", "handle_continue"} {
		if clauses[name] != nil && param(name, 0) == "" {
			f := clauses[name][0]
			return diagnostic(f.Line, f.Column, "the first parameter of %s needs a type", name)
		}
	}
	next := "atom"
	if clauses["handle_continue"] != nil {
		next = param("handle_continue", 0)
	}
	results := map[string]string{
		"init":            "GenServer.init_result[" + state + "," + next + "]",
		"handle_call":     "GenServer.call_result[" + reply + "," + state + "," + next + "]",
		"handle_cast":     "GenServer.noreply_result[" + state + "," + next + "]",
		"handle_info":     "GenServer.noreply_result[" + state + "," + next + "]",
		"handle_continue": "GenServer.noreply_result[" + state + "," + next + "]",
	}
	for name, result := range results {
		written := false
		for _, f := range clauses[name] {
			written = written || f.Type != "void"
		}
		if len(clauses[name]) > 0 && !written {
			clauses[name][0].Type = result
		}
	}
	source := genServerSource(p.Module, genServerShape{
		arg: arg, state: state, request: param("handle_call", 0), reply: reply,
		cast: param("handle_cast", 0), info: param("handle_info", 0), next: param("handle_continue", 0),
		terminate: clauses["terminate"] != nil,
	})
	generated, err := parse(source, false, true)
	if err != nil {
		return fmt.Errorf("use GenServer generated code that does not parse: %w", err)
	}
	name := genServerName(p.Module)
	for i := range generated.Functions {
		f := &generated.Functions[i]
		placeFunction(f, use.Line, use.Column)
		walkFunction(f, func(e *ast.Expr) {
			if e.Kind == "literal" && e.Value.Kind == "atom" && e.Value.Text == "gen_server_name" {
				e.Value.Text = name
			}
		})
		f.Source = ""
	}
	for i := range generated.Types {
		generated.Types[i].Line, generated.Types[i].Column = use.Line, use.Column
	}
	p.Types = append(p.Types, generated.Types...)
	p.Types = append(p.Types, ast.TypeDecl{Kind: "alias", Name: "server", Local: "server", Attribute: "type",
		Alias: "server[" + genServerMessage + "," + genServerReply + "]", Line: use.Line, Column: use.Column})
	p.Functions = append(p.Functions, generated.Functions...)
	return nil
}

// genServerShape is what a callback module's server takes and gives:
// empty strings for the callbacks it does not define.
type genServerShape struct {
	arg, state, request, reply, cast, info, next string
	terminate                                    bool
}

// genServerSource is the code that runs a callback module's server, as
// Alchem source. The server's state is none until init has given one.
func genServerSource(module string, s genServerShape) string {
	var b strings.Builder
	line := func(format string, args ...any) { fmt.Fprintf(&b, format+"\n", args...) }
	result := "tuple[option[" + s.state + "], " + genServerReply + "]"
	line("defmodule %s do", module)
	line("  type %s do", genServerMessage)
	line("    __init(arg: %s)", s.arg)
	if s.request != "" {
		line("    __call(request: %s)", s.request)
	}
	if s.cast != "" {
		line("    __cast(request: %s)", s.cast)
	}
	if s.info != "" {
		line("    __info(message: %s)", s.info)
	}
	if s.next != "" {
		line("    __continue(value: %s)", s.next)
	}
	line("    __stop(reason: atom)")
	line("  end")
	line("  type %s do", genServerReply)
	line("    __none")
	if s.reply != "" {
		line("    __value(value: %s)", s.reply)
	}
	line("    __started")
	line("    __ignored")
	line("    __failed(reason: atom)")
	line("  end")
	next := s.next
	if next == "" {
		next = "atom"
	}

	// The server's handler.
	line("  def __handle(state: option[%s], message: %s): %s do", s.state, genServerMessage, result)
	line("    case state do")
	line("      some(running) -> __running(running, message)")
	line("      none ->")
	line("        case message do")
	line("          %s.__init(arg) -> __initialized(init(arg))", genServerMessage)
	line("          _ -> {state, %s.__none}", genServerReply)
	line("        end")
	line("    end")
	line("  end")
	line("  defp __running(state: %s, message: %s): %s do", s.state, genServerMessage, result)
	line("    case message do")
	line("      %s.__init(_) -> {some(state), %s.__none}", genServerMessage, genServerReply)
	if s.request != "" {
		line("      %s.__call(request) -> __called(handle_call(request, __from(), state))", genServerMessage)
	}
	if s.cast != "" {
		line("      %s.__cast(request) -> __noreply(handle_cast(request, state))", genServerMessage)
	}
	if s.info != "" {
		line("      %s.__info(info) -> __noreply(handle_info(info, state))", genServerMessage)
	}
	if s.next != "" {
		line("      %s.__continue(value) -> __noreply(handle_continue(value, state))", genServerMessage)
	}
	line("      %s.__stop(reason) -> __stopping(reason, state, %s.__none)", genServerMessage, genServerReply)
	line("    end")
	line("  end")
	line("  defp __initialized(result: GenServer.init_result[%s, %s]): %s do", s.state, next, result)
	line("    case result do")
	line("      {:ok, state} -> {some(state), %s.__started}", genServerReply)
	line("      {:ok, state, {:continue, value}} ->")
	line("        __continue(value)")
	line("        {some(state), %s.__started}", genServerReply)
	line("      :ignore -> __halt(:normal, none, %s.__ignored)", genServerReply)
	line("      {:stop, reason} -> __halt(reason, none, %s.__failed(reason))", genServerReply)
	line("    end")
	line("  end")
	if s.request != "" {
		line("  defp __from(): fn[%s, atom] do", s.reply)
		line("    Server.__from(fn(reply: %s): %s do %s.__value(reply) end)", s.reply, genServerReply, genServerReply)
		line("  end")
		line("  defp __called(result: GenServer.call_result[%s, %s, %s]): %s do", s.reply, s.state, next, result)
		line("    case result do")
		line("      {:reply, reply, state} -> {some(state), %s.__value(reply)}", genServerReply)
		line("      {:reply, reply, state, {:continue, value}} ->")
		line("        __continue(value)")
		line("        {some(state), %s.__value(reply)}", genServerReply)
		line("      {:noreply, state} ->")
		line("        Server.__defer()")
		line("        {some(state), %s.__none}", genServerReply)
		line("      {:noreply, state, {:continue, value}} ->")
		line("        Server.__defer()")
		line("        __continue(value)")
		line("        {some(state), %s.__none}", genServerReply)
		line("      {:stop, reason, reply, state} -> __stopping(reason, state, %s.__value(reply))", genServerReply)
		line("      {:stop, reason, state} ->")
		line("        Server.__defer()")
		line("        __stopping(reason, state, %s.__none)", genServerReply)
		line("    end")
		line("  end")
	}
	line("  defp __noreply(result: GenServer.noreply_result[%s, %s]): %s do", s.state, next, result)
	line("    case result do")
	line("      {:noreply, state} -> {some(state), %s.__none}", genServerReply)
	line("      {:noreply, state, {:continue, value}} ->")
	line("        __continue(value)")
	line("        {some(state), %s.__none}", genServerReply)
	line("      {:stop, reason, state} -> __stopping(reason, state, %s.__none)", genServerReply)
	line("    end")
	line("  end")
	line("  defp __continue(value: %s): boolean do", next)
	if s.next != "" {
		line("    Server.continue(%s.__continue(value))", genServerMessage)
	} else {
		line("    raise(\"%s returned {:continue, _} and has no handle_continue/2\")", module)
	}
	line("  end")
	line("  defp __stopping(reason: atom, state: %s, reply: %s): %s do", s.state, genServerReply, result)
	if s.terminate {
		line("    terminate(reason, state)")
	}
	line("    __halt(reason, some(state), reply)")
	line("  end")
	line("  defp __halt(reason: atom, state: option[%s], reply: %s): %s do", s.state, genServerReply, result)
	line("    Server.__exit(reason)")
	line("    {state, reply}")
	line("  end")
	line("  defp self(): server do")
	line("    Server.self()")
	line("  end")

	// What GenServer's functions call.
	line("  def __start(arg: %s, name: option[atom], link: boolean): GenServer.on_start[server] do", s.arg)
	line("    started: server = Server.start(none, &__handle/2)")
	line("    taken = case name do")
	line("      some(registered) -> not Server.register(started, registered)")
	line("      none -> false")
	line("    end")
	line("    if taken do")
	line("      Server.stop(started)")
	line("      {:error, :already_started}")
	line("    else")
	line("      case Server.call(started, %s.__init(arg), -1) do", genServerMessage)
	line("        ok(%s.__started) ->", genServerReply)
	line("          if link do")
	line("            Server.__link(started)")
	line("          end")
	line("          {:ok, started}")
	line("        ok(%s.__ignored) -> :ignore", genServerReply)
	line("        ok(%s.__failed(reason)) -> {:error, reason}", genServerReply)
	line("        ok(_) -> {:error, :badarg}")
	line("        error(reason) ->")
	line("          if link do")
	line("            raise(\"%s failed to start: \" <> reason)", module)
	line("          else")
	line("            {:error, :crashed}")
	line("          end")
	line("      end")
	line("    end")
	line("  end")
	if s.request != "" {
		line("  def __call(server: server, request: %s, timeout: integer): %s do", s.request, s.reply)
		line("    case Server.call(server, %s.__call(request), timeout) do", genServerMessage)
		line("      ok(%s.__value(reply)) -> reply", genServerReply)
		line("      ok(_) -> raise(\"GenServer.call to %s: the server stopped without replying\")", module)
		line("      error(reason) -> raise(\"GenServer.call to %s: \" <> reason)", module)
		line("    end")
		line("  end")
	}
	if s.cast != "" {
		line("  def __cast(server: server, request: %s): atom do", s.cast)
		line("    Server.cast(server, %s.__cast(request))", genServerMessage)
		line("    :ok")
		line("  end")
	}
	if s.info != "" {
		line("  def __send(server: server, message: %s): %s do", s.info, s.info)
		line("    Server.cast(server, %s.__info(message))", genServerMessage)
		line("    message")
		line("  end")
		line("  def __send_after(server: server, message: %s, time: integer): integer do", s.info)
		line("    Server.send_after(server, %s.__info(message), time)", genServerMessage)
		line("  end")
	}
	line("  def __stop(server: server, reason: atom, timeout: integer): atom do")
	line("    Server.call(server, %s.__stop(reason), timeout)", genServerMessage)
	line("    Server.await(server, timeout)")
	line("    :ok")
	line("  end")
	line("  def __whereis(): option[server] do")
	line("    Server.whereis(:gen_server_name)")
	line("  end")
	line("  def __named(): server do")
	line("    case __whereis() do")
	line("      some(found) -> found")
	line("      none -> raise(\"no process: %s is not started under its name\")", module)
	line("    end")
	line("  end")
	line("end")
	return b.String()
}

// placeFunction puts a generated function and all it holds at one place in
// the source: the use that made it.
func placeFunction(f *ast.Function, line, column int) {
	f.Line, f.Column = line, column
	for i := range f.Params {
		f.Params[i].Line, f.Params[i].Column = line, column
		placePattern(f.Params[i].Pattern, line, column)
	}
	placeBlock(f.Body, line, column)
}

func placePattern(p *ast.Pattern, line, column int) {
	if p == nil {
		return
	}
	p.Line, p.Column = line, column
	for _, child := range p.Children {
		placePattern(child, line, column)
	}
}

// genServerModule is the module whose server a GenServer function is
// given: the module named, as Counter or __MODULE__, or the module whose
// server the value is. A module that is not a callback module is an error.
func (c checker) genServerModule(e *ast.Expr, scope map[string]string, what string) (string, bool, error) {
	if e.Kind == "name" && (e.Name == "__MODULE__" || moduleName(e.Name)) && scope[e.Name] == "" {
		module := e.Name
		if module == "__MODULE__" {
			module = c.module
			if f := c.functions[c.current]; f != nil && f.Module != "" {
				module = f.Module
			}
		}
		if c.types[module+"."+genServerMessage] == nil {
			return "", true, diagnostic(e.Line, e.Column, "%s takes a module that uses GenServer; %s does not", what, module)
		}
		return module, true, nil
	}
	t, err := c.expr(e, scope)
	if err != nil {
		return "", false, err
	}
	head, args := ast.Split(t)
	if head == "server" && len(args) == 2 {
		if module, ok := strings.CutSuffix(args[0], "."+genServerMessage); ok {
			return module, false, nil
		}
	}
	return "", false, diagnostic(e.Line, e.Column, "%s takes a server started with GenServer.start_link, or the name of its module; found %s", what, t)
}

// genServerFunction is the name of a function use GenServer gave a module.
func (c checker) genServerFunction(module, name string) string {
	if c.functions[module+"."+name] != nil {
		return module + "." + name
	}
	return name
}

// genServerCall rewrites a call of GenServer's functions, and send and
// Process.send_after given a server, into a call of what use GenServer gave
// the server's module. It reports whether it rewrote the call.
func (c checker) genServerCall(e *ast.Expr, scope map[string]string) (bool, error) {
	name := e.Name
	if _, shadowed := scope[name]; shadowed || c.functions[name] != nil {
		return false, nil
	}
	fail := func(format string, args ...any) (bool, error) {
		return false, diagnostic(e.Line, e.Column, format, args...)
	}
	call := func(module, function string, args ...*ast.Expr) (bool, error) {
		name := c.genServerFunction(module, function)
		if c.functions[name] == nil {
			return fail("%s: %s has no %s", e.Name, module, map[string]string{"__call": "handle_call/3", "__cast": "handle_cast/2", "__send": "handle_info/2", "__send_after": "handle_info/2"}[function])
		}
		*e = ast.Expr{Kind: "call", Name: name, Args: args, Line: e.Line, Column: e.Column}
		return true, nil
	}
	literal := func(kind string, value any) *ast.Expr {
		l := ast.Literal{Kind: kind}
		switch v := value.(type) {
		case int64:
			l.Integer = v
		case string:
			l.Text = v
		}
		return &ast.Expr{Kind: "literal", Value: l, Line: e.Line, Column: e.Column}
	}
	// target is the server a function is given: the value itself, or the
	// one registered under the module's name.
	target := func(arg *ast.Expr) (string, *ast.Expr, error) {
		module, named, err := c.genServerModule(arg, scope, e.Name)
		if err != nil || !named {
			return module, arg, err
		}
		return module, &ast.Expr{Kind: "call", Name: c.genServerFunction(module, "__named"), Line: arg.Line, Column: arg.Column}, nil
	}
	switch name {
	case "send", "Process.send_after":
		if len(e.Args) != map[string]int{"send": 2, "Process.send_after": 3}[name] {
			return false, nil
		}
		// Only a server goes this way; any other target is left to the
		// functions that take it.
		if first := e.Args[0]; !(first.Kind == "name" && (first.Name == "__MODULE__" || moduleName(first.Name)) && scope[first.Name] == "") {
			probe := *first
			t, err := c.expr(&probe, cloneScope(scope))
			if head, args := ast.Split(t); err != nil || head != "server" || len(args) != 2 || !strings.HasSuffix(args[0], "."+genServerMessage) {
				return false, nil
			}
		}
		module, server, err := target(e.Args[0])
		if err != nil {
			return false, err
		}
		if name == "send" {
			return call(module, "__send", server, e.Args[1])
		}
		return call(module, "__send_after", server, e.Args[1], e.Args[2])
	case "GenServer.start_link", "GenServer.start":
		if len(e.Args) < 2 || len(e.Args) > 3 {
			return fail("%s takes the module, its init argument and options: %s(Counter, 0, name: Counter)", name, name)
		}
		module, named, err := c.genServerModule(e.Args[0], scope, name)
		if err != nil {
			return false, err
		}
		if !named {
			return fail("%s takes the module that uses GenServer, written Counter or __MODULE__", name)
		}
		registered := &ast.Expr{Kind: "name", Name: "none", Line: e.Line, Column: e.Column}
		if len(e.Args) == 3 {
			options := e.Args[2]
			if options.Kind != "list" {
				return fail("the options of %s are written name: value", name)
			}
			for _, option := range options.Args {
				if option.Kind != "tuple" || len(option.Args) != 2 || option.Args[0].Kind != "literal" || option.Args[0].Value.Kind != "atom" {
					return fail("the options of %s are written name: value", name)
				}
				value := option.Args[1]
				switch option.Args[0].Value.Text {
				case "name":
					text := ""
					if value.Kind == "literal" && value.Value.Kind == "atom" {
						text = value.Value.Text
					} else if value.Kind == "name" && (value.Name == "__MODULE__" || moduleName(value.Name)) && scope[value.Name] == "" {
						other, _, err := c.genServerModule(value, scope, "name:")
						if err != nil {
							return false, err
						}
						if other != module {
							return fail("name: %s registers a %s server under another module's name", other, module)
						}
						text = genServerName(module)
					} else {
						return fail("name: takes an atom or the module's name, written name: __MODULE__")
					}
					registered = &ast.Expr{Kind: "call", Name: "some", Args: []*ast.Expr{literal("atom", text)}, Line: e.Line, Column: e.Column}
				case "timeout", "debug", "hibernate_after", "spawn_opt":
					// Options of the Erlang process that make no difference here.
				default:
					return fail("%s takes the options name:, timeout:, debug:, hibernate_after: and spawn_opt:, not %s:", name, option.Args[0].Value.Text)
				}
			}
		}
		link := &ast.Expr{Kind: "literal", Value: ast.Literal{Kind: "boolean", Boolean: name == "GenServer.start_link"}, Line: e.Line, Column: e.Column}
		return call(module, "__start", e.Args[1], registered, link)
	case "GenServer.call":
		if len(e.Args) != 2 && len(e.Args) != 3 {
			return fail("GenServer.call takes the server, the request and, if not 5000, a timeout in milliseconds")
		}
		module, server, err := target(e.Args[0])
		if err != nil {
			return false, err
		}
		timeout := literal("integer", int64(5000))
		if len(e.Args) == 3 {
			timeout = e.Args[2]
			if timeout.Kind == "literal" && timeout.Value.Kind == "atom" && timeout.Value.Text == "infinity" {
				timeout = literal("integer", int64(-1))
			}
		}
		return call(module, "__call", server, e.Args[1], timeout)
	case "GenServer.cast":
		if len(e.Args) != 2 {
			return fail("GenServer.cast takes the server and the request")
		}
		module, server, err := target(e.Args[0])
		if err != nil {
			return false, err
		}
		return call(module, "__cast", server, e.Args[1])
	case "GenServer.stop":
		if len(e.Args) != 1 && len(e.Args) != 3 {
			return fail("GenServer.stop takes the server, or the server, a reason and a timeout")
		}
		module, server, err := target(e.Args[0])
		if err != nil {
			return false, err
		}
		reason, timeout := literal("atom", "normal"), literal("integer", int64(-1))
		if len(e.Args) == 3 {
			reason, timeout = e.Args[1], e.Args[2]
			if timeout.Kind == "literal" && timeout.Value.Kind == "atom" && timeout.Value.Text == "infinity" {
				timeout = literal("integer", int64(-1))
			}
		}
		return call(module, "__stop", server, reason, timeout)
	case "GenServer.whereis":
		if len(e.Args) != 1 {
			return fail("GenServer.whereis takes the module a server is registered under")
		}
		module, named, err := c.genServerModule(e.Args[0], scope, name)
		if err != nil {
			return false, err
		}
		if !named {
			return fail("GenServer.whereis takes the name of a module that uses GenServer")
		}
		return call(module, "__whereis")
	case "GenServer.reply":
		if len(e.Args) != 2 {
			return fail("GenServer.reply takes the from handle_call was given and the reply")
		}
		from := e.Args[0]
		if from.Kind != "name" || scope[from.Name] == "" {
			return fail("GenServer.reply takes the from handle_call was given, by its name")
		}
		*e = ast.Expr{Kind: "call", Name: from.Name, Args: []*ast.Expr{e.Args[1]}, Line: e.Line, Column: e.Column}
		return true, nil
	}
	if strings.HasPrefix(name, "GenServer.") {
		return fail("%s is not one of GenServer's functions: start_link, start, call, cast, reply, stop and whereis", name)
	}
	return false, nil
}

// moduleName reports a name written as a module's: Counter, MyApp.Counter.
func moduleName(name string) bool {
	return name != "" && unicode.IsUpper([]rune(name)[0])
}

// taggedShape writes a tag and a tuple size as a pattern: :read, {:add, _}.
func taggedShape(tag string, fields int) string {
	if fields == 0 {
		return ":" + tag
	}
	return "{:" + tag + strings.Repeat(", _", fields) + "}"
}

// taggedShapes lists the shapes of a union of tagged tuples, with the names
// of their fields: {:reply, reply, state} | {:noreply, state}.
func (c checker) taggedShapes(decl *ast.TypeDecl) string {
	shapes := []string{}
	for _, variant := range decl.Variants {
		if len(variant.Fields) == 0 {
			shapes = append(shapes, ":"+variant.Tag)
			continue
		}
		parts := []string{":" + variant.Tag}
		for _, field := range variant.Fields {
			if head, _ := ast.Split(field.Type); c.types[head] != nil && c.types[head].Tagged && len(c.types[head].Variants) == 1 {
				parts = append(parts, c.taggedShapes(c.types[head]))
			} else if generatedField(field.Name) {
				parts = append(parts, field.Type)
			} else {
				parts = append(parts, field.Name)
			}
		}
		shapes = append(shapes, "{"+strings.Join(parts, ", ")+"}")
	}
	return strings.Join(shapes, " | ")
}

// generatedField reports the name @type gives a field of a tuple: e1, e2.
func generatedField(name string) bool {
	if len(name) < 2 || name[0] != 'e' {
		return false
	}
	for _, r := range name[1:] {
		if r < '0' || r > '9' {
			return false
		}
	}
	return true
}
