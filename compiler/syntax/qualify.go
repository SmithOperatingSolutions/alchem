package syntax

import (
	"strings"
	"unicode"

	"github.com/SmithOperatingSolutions/alchem/compiler/ast"
)

// Qualify rewrites the type and constructor names a module declares itself
// to their qualified form, Module.Name, wherever the module mentions them.
// Names from other modules are already written qualified.
func Qualify(m *ast.Program) {
	local := map[string]bool{}
	for _, decl := range m.Types {
		local[decl.Local] = true
	}
	// A package that takes over a library module names the type the module
	// is known by as the library did: Version, not Version.Version.
	qualified := func(n string) string {
		if first, rest, _ := strings.Cut(n, "."); first == m.Module && RetiringModule(m.Module) {
			if rest == "" {
				return first
			}
			return first + "." + rest
		}
		return m.Module + "." + n
	}
	var typ func(string) string
	typ = func(t string) string {
		if t == "" {
			return t
		}
		head, args := ast.Split(t)
		if local[head] {
			head = qualified(head)
		}
		for i := range args {
			args[i] = typ(args[i])
		}
		return ast.Join(head, args)
	}
	// name qualifies "Type" and "Type.variant".
	name := func(n string) string {
		first, _, _ := strings.Cut(n, ".")
		if local[first] {
			return qualified(n)
		}
		return n
	}
	rewrite(m, typ, name)
	for i := range m.Types {
		m.Types[i].Name = qualified(m.Types[i].Local)
	}
	if len(m.Aliases) > 0 {
		aliases := map[string]string{}
		for local, target := range m.Aliases {
			aliases[qualified(local)] = typ(target)
		}
		m.Aliases = aliases
	}
}

// rewrite replaces every type a module writes by typ of it, and every
// struct or constructor name by name of it.
func rewrite(m *ast.Program, typ, name func(string) string) {
	params := func(list []ast.Parameter) {
		for i := range list {
			list[i].Type = typ(list[i].Type)
		}
	}
	var pattern func(*ast.Pattern)
	pattern = func(p *ast.Pattern) {
		if p == nil {
			return
		}
		if p.Kind == "struct" || p.Kind == "variant" {
			p.Name = name(p.Name)
		}
		if p.Kind == "in" {
			p.Type = name(p.Type)
		}
		if p.Kind == "typed" {
			p.Type = typ(p.Type)
		}
		for _, child := range p.Children {
			pattern(child)
		}
		pattern(p.Tail)
	}
	var block func([]ast.Statement)
	var expr func(*ast.Expr)
	expr = func(e *ast.Expr) {
		if e == nil {
			return
		}
		switch e.Kind {
		case "struct":
			e.Name = name(e.Name)
		case "call", "name", "funcref":
			if e.Name != "" && unicode.IsUpper([]rune(e.Name)[0]) {
				e.Name = name(e.Name)
			}
		case "closure":
			params(e.Params)
			e.ReturnType = typ(e.ReturnType)
		}
		expr(e.Left)
		expr(e.Right)
		for _, arg := range e.Args {
			expr(arg)
		}
		for _, key := range e.Keys {
			expr(key)
		}
		block(e.Body)
	}
	block = func(body []ast.Statement) {
		for i := range body {
			s := &body[i]
			s.Declared = typ(s.Declared)
			pattern(s.Pattern)
			expr(s.Expr)
			block(s.Then)
			block(s.Else)
			for _, arm := range s.Arms {
				pattern(arm.Pattern)
				expr(arm.Guard)
				block(arm.Body)
			}
		}
	}
	for i := range m.Types {
		decl := &m.Types[i]
		params(decl.Fields)
		for _, variant := range decl.Variants {
			params(variant.Fields)
		}
	}
	for i := range m.Functions {
		f := &m.Functions[i]
		params(f.Params)
		for _, param := range f.Params {
			pattern(param.Pattern)
		}
		f.Type = typ(f.Type)
		expr(f.Guard)
		block(f.Body)
	}
}

// expandAliases replaces each name a module declares with @type name :: type
// by the type it stands for, and drops the declarations.
func expandAliases(m *ast.Program) error {
	aliases := map[string]*ast.TypeDecl{}
	kept := m.Types[:0:0]
	for i := range m.Types {
		if m.Types[i].Kind == "alias" {
			aliases[m.Types[i].Local] = &m.Types[i]
			continue
		}
		kept = append(kept, m.Types[i])
	}
	if len(aliases) == 0 {
		return nil
	}
	var problem error
	var typ func(string, int) string
	typ = func(t string, depth int) string {
		if t == "" {
			return t
		}
		head, args := ast.Split(t)
		if alias := aliases[head]; alias != nil && len(args) == 0 {
			if depth > len(aliases) {
				if problem == nil {
					problem = diagnostic(alias.Line, alias.Column, "@%s %s stands for itself", alias.Attribute, alias.Local)
				}
				return t
			}
			return typ(alias.Alias, depth+1)
		}
		for i := range args {
			args[i] = typ(args[i], depth)
		}
		return ast.Join(head, args)
	}
	m.Types = kept
	rewrite(m, func(t string) string { return typ(t, 0) }, func(n string) string { return n })
	// What other modules may write as Module.name, once qualified.
	for local, alias := range aliases {
		if alias.Attribute == "typep" {
			continue
		}
		if m.Aliases == nil {
			m.Aliases = map[string]string{}
		}
		m.Aliases[local] = typ(alias.Alias, 1)
	}
	return problem
}

// ExpandModuleAliases replaces Module.name, where another module declares
// name with @type name :: type, by the type it stands for.
func ExpandModuleAliases(modules []*ast.Program) {
	aliases := map[string]string{}
	for _, m := range modules {
		for name, target := range m.Aliases {
			aliases[name] = target
		}
	}
	if len(aliases) == 0 {
		return
	}
	var typ func(string, int) string
	typ = func(t string, depth int) string {
		head, args := ast.Split(t)
		if target, ok := aliases[head]; ok && len(args) == 0 && depth <= len(aliases) {
			return typ(target, depth+1)
		}
		if len(args) == 0 {
			return t
		}
		for i := range args {
			args[i] = typ(args[i], depth)
		}
		return ast.Join(head, args)
	}
	for _, m := range modules {
		rewrite(m, func(t string) string { return typ(t, 0) }, func(n string) string { return n })
	}
}
