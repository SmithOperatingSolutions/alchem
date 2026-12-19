#!/usr/bin/env python3
"""Record what Elixir does with nil given as each argument of its library's
functions, for the checker (spec/nil-uses.tsv, packed into
tools/alchem-check-data.alc by generate-check-data.py). Not used by normal
builds; needs Elixir (mise install elixir, or erlef/setup-beam).

    generate-nil-uses.py [--check] [ELIXIR]

A program may give a function a value that may be nil: Enum.at(list, 3)
where a string is taken. Elixir's function then does what it does with nil,
and the compiled program must do the same. This asks Elixir: each function
of the modules below is called with arguments made from its typespec, once
for each argument with nil in its place, and with further sets of arguments
(empty collections, zero, the empty string, the text of a number, a date, a
version and the like). A line of the table is

    Module.function/arity <tab> use | use | ...

one use for each argument:

    Kind message   Elixir raises this exception, whatever the others are
    ~Kind message  Elixir raises this exception, and gives a value only where
                   another argument is an empty collection, zero or the
                   empty string (Enum.take(nil, 0) is [])
    =              Elixir gives a value (nil is taken as a value there)
    ""             Elixir writes nil as it writes the empty string (IO.write)
    ?              what Elixir does depends on the other arguments, or the
                   call could not be made from the typespec

A newline in a message is written \\n. With --check nothing is written: it
ends 1 when the table is not what this Elixir says.
"""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
TABLE = ROOT / 'spec/nil-uses.tsv'

HEADER = '''# What Elixir does with nil given as each argument of its library's functions.
# Recorded from Elixir by scripts/generate-nil-uses.py; do not edit by hand.
#
#   Module.function/arity <tab> use | use | ...
#
# one use for each argument: "Kind message" where Elixir raises that
# exception whatever the other arguments are, "~Kind message" where it raises
# that and gives a value only where another argument is an empty collection,
# zero or the empty string, "=" where it gives a value, \"\"
# where it writes nil as the empty string, "?" where what it does depends on
# the other arguments.
'''

RECORDER = r'''
defmodule Recorder do
  @modules [Kernel, String, Enum, List, Map, Keyword, Integer, Float, MapSet, Stream, Tuple, Atom, Base,
            Path, File, IO, Regex, Range, Date, Time, DateTime, NaiveDateTime, Calendar, Duration, URI,
            Version, System, Function, JSON, Bitwise, Access, Exception, OptionParser, StringIO, Process]
  # Functions that end the run, wait, or reach outside the directory.
  @never MapSet.new(~w(System.halt System.stop System.cmd System.shell System.at_exit System.no_halt
    System.pid System.restart System.trap_signal System.untrap_signal System.find_executable
    Kernel.exit Kernel.spawn Kernel.spawn_link Kernel.spawn_monitor Kernel.send Kernel.self Kernel.node
    Kernel.make_ref Kernel.apply Kernel.struct Kernel.struct! Kernel.binding Kernel.throw
    Kernel.raise Kernel.reraise Kernel.dbg Kernel.tap Kernel.then Kernel.get_in Kernel.put_in
    Kernel.update_in Kernel.pop_in Kernel.get_and_update_in Kernel.function_exported?
    Kernel.macro_exported? Kernel.is_exception Kernel.is_struct Kernel.is_non_struct_map
    Kernel.destructure Kernel.exit Kernel.inspect Kernel.to_charlist
    IO.gets IO.read IO.getn IO.binread IO.stream IO.binstream IO.warn IO.warn_once
    File.cd File.cd! File.rm_rf File.rm_rf! File.stream! File.open File.open! File.close
    File.cp_r File.cp_r! File.chgrp File.chgrp! File.chown File.chown! File.chmod File.chmod!
    File.ln File.ln! File.ln_s File.ln_s! File.touch File.touch! File.rename File.rename!
    Process.exit Process.hibernate Process.flag Process.spawn Process.send
    Process.send_after Process.exit Process.group_leader Process.link Process.unlink
    Process.register Process.unregister Process.monitor Process.demonitor Process.set_label
    Process.put Process.delete Process.get Process.get_keys Process.info Process.list
    Stream.repeatedly Stream.iterate Stream.cycle Stream.resource Stream.unfold Stream.interval
    Stream.timer Enum.random Enum.shuffle Enum.take_random
    DateTime.utc_now DateTime.now DateTime.now! NaiveDateTime.utc_now NaiveDateTime.local_now
    Date.utc_today Time.utc_now))
  # Kernel macros that are a function to the program that calls them.
  @macros ~w(to_string to_charlist is_nil max min abs div rem round trunc floor ceil hd tl length
    elem tuple_size map_size byte_size bit_size binary_part is_atom is_binary is_bitstring is_boolean
    is_float is_function is_integer is_list is_map is_map_key is_number is_pid is_tuple put_elem
    not in)a

  def sample(t, set) do
    case t do
      {:type, _, :union, parts} -> sample(Enum.find(parts, hd(parts), fn p -> not match?({:atom, _, nil}, p) and not match?({:type, _, nil, _}, p) end), set)
      {:ann_type, _, [_, inner]} -> sample(inner, set)
      {:remote_type, _, [{:atom, _, mod}, {:atom, _, name}, args]} -> remote(mod, name, args, set)
      {:user_type, _, name, args} -> remote(Process.get(:module), name, args, set)
      {:atom, _, a} -> inspect(a)
      {:integer, _, n} -> Integer.to_string(n)
      {:op, _, :-, {:integer, _, n}} -> Integer.to_string(-n)
      {:type, _, :list, []} -> pick(set, "[1, 2]", "[]")
      {:type, _, :list, [inner]} -> pick(set, "[" <> sample(inner, set) <> "]", "[]")
      {:type, _, :nonempty_list, [inner]} -> "[" <> sample(inner, set) <> "]"
      {:type, _, :nonempty_list, []} -> "[1]"
      {:type, _, :nonempty_maybe_improper_list, _} -> "[1, 2]"
      {:type, _, :nonempty_improper_list, _} -> "[1, 2]"
      {:type, _, :mfa, _} -> "{Kernel, :abs, 1}"
      {:type, _, :function, _} -> "fn x -> x end"
      {:type, _, :nonempty_binary, _} -> "\"ab\""
      {:type, _, :nonempty_charlist, _} -> "~c\"ab\""
      {:type, _, :iodata, _} -> "\"ab\""
      {:type, _, :no_return, _} -> "1"
      {:type, _, :none, _} -> "1"
      {:type, _, :struct, _} -> "%{a: 1}"
      {:type, _, :port, _} -> throw(:unknown)
      {:type, _, :maybe_improper_list, _} -> pick(set, "[1, 2]", "[]")
      {:type, _, nil, []} -> "[]"
      {:type, _, :tuple, :any} -> "{1, 2}"
      {:type, _, :tuple, parts} -> "{" <> Enum.map_join(parts, ", ", fn p -> sample(p, set) end) <> "}"
      {:type, _, :map, :any} -> pick(set, "%{a: 1}", "%{}")
      {:type, _, :map, _} -> pick(set, "%{a: 1}", "%{}")
      {:type, _, :fun, [{:type, _, :product, params}, result]} ->
        "fn " <> Enum.map_join(Enum.with_index(params), ", ", fn {_, i} -> "_a#{i}" end) <> " -> " <> sample(result, set) <> " end"
      {:type, _, :fun, _} -> "fn x -> x end"
      {:type, _, :bounded_fun, [inner, _]} -> sample(inner, set)
      {:type, _, name, _} when name in [:binary, :bitstring, :iodata, :iolist] -> text(set)
      {:type, _, name, _} when name in [:integer, :number, :non_neg_integer, :arity, :byte, :char, :timeout] -> Enum.at(["2", "0", "10", "1"], rem(set, 4))
      {:type, _, name, _} when name in [:pos_integer] -> pick(set, "2", "1")
      {:type, _, :neg_integer, _} -> "-1"
      {:type, _, :float, _} -> pick(set, "1.5", "0.0")
      {:type, _, :boolean, _} -> pick(set, "true", "false")
      {:type, _, name, _} when name in [:atom, :module, :node] -> ":a"
      {:type, _, name, _} when name in [:any, :term] -> pick(set, "1", "0")
      {:type, _, :range, [{:integer, _, lo}, _]} -> Integer.to_string(lo)
      {:type, _, :pid, _} -> "self()"
      {:type, _, :reference, _} -> "make_ref()"
      {:type, _, :charlist, _} -> "~c\"ab\""
      {:type, _, :string, _} -> "~c\"ab\""
      {:type, _, :keyword, _} -> "[]"
      {:var, _, _} -> pick(set, "1", "0")
      _ -> throw(:unknown)
    end
  end
  def pick(set, a, b), do: if(rem(set, 2) == 0, do: a, else: b)
  # (A string is tried as a word, as nothing, and as a number's text, which
  # String.to_integer and the like take.)
  def text(set), do: Enum.at(["\"ab\"", "\"\"", "\"12\"", "\"1.5\"", "\"2024-01-02\"", "\"10:20:30\"", "\"2024-01-02T10:20:30Z\"", "\"1.2.3\"", "\"~> 1.0\"", "\"http://a.b/c\"", "\"YWI=\"", "\"6162\"", "\"MFRGE===\"", "\"{}\""], set)
  def remote(mod, name, args, set) do
    case {mod, name} do
      {String, :t} -> text(set)
      {String, n} when n in [:grapheme, :codepoint, :pattern] -> "\"a\""
      {Enumerable, :t} -> pick(set, "[1, 2]", "[]")
      {Collectable, :t} -> "[]"
      {Enum, n} when n in [:t, :acc, :element] -> if n == :t, do: pick(set, "[1, 2]", "[]"), else: "1"
      {Enum, :index} -> pick(set, "1", "0")
      {Enum, :default} -> "0"
      {Keyword, :t} -> pick(set, "[a: 1]", "[]")
      {Keyword, :key} -> ":a"
      {Keyword, n} when n in [:value, :default] -> "1"
      {Map, :key} -> ":a"
      {Map, :value} -> "1"
      {MapSet, :t} -> pick(set, "MapSet.new([1, 2])", "MapSet.new()")
      {MapSet, :value} -> "1"
      {Range, :t} -> pick(set, "1..3", "1..0//1")
      {Range, n} when n in [:limit, :step] -> "1"
      {Regex, :t} -> "~r/a/"
      {Date, :t} -> "~D[2024-01-02]"
      {Time, :t} -> "~T[10:20:30]"
      {NaiveDateTime, :t} -> "~N[2024-01-02 10:20:30]"
      {DateTime, :t} -> "~U[2024-01-02 10:20:30Z]"
      {Duration, :t} -> "Duration.new!(hour: 1)"
      {Duration, :duration} -> "Duration.new!(hour: 1)"
      {Calendar, n} when n in [:date, :naive_datetime] -> if n == :date, do: "~D[2024-01-02]", else: "~N[2024-01-02 10:20:30]"
      {Calendar, :time} -> "~T[10:20:30]"
      {Calendar, :datetime} -> "~U[2024-01-02 10:20:30Z]"
      {Calendar, :calendar} -> "Calendar.ISO"
      {Calendar, n} when n in [:year, :month, :day, :hour, :minute, :second] -> "1"
      {Calendar, :time_zone} -> "\"Etc/UTC\""
      {Calendar, :time_zone_database} -> "Calendar.UTCOnlyTimeZoneDatabase"
      {URI, :t} -> "URI.parse(\"http://a.b/c\")"
      {Version, :t} -> "Version.parse!(\"1.2.3\")"
      {Version, :version} -> "\"1.2.3\""
      {Version, :requirement} -> "\"~> 1.0\""
      {Path, :t} -> pick(set, "\"ab\"", "\"\"")
      {IO, :device} -> ":stdio"
      {IO, :chardata} -> pick(set, "\"ab\"", "\"\"")
      {Inspect.Opts, :t} -> "%Inspect.Opts{}"
      {Access, n} when n in [:t, :container] -> "%{a: 1}"
      {Access, :key} -> ":a"
      {Stream, n} when n in [:acc, :element, :index, :default] -> "1"
      {System, :time_unit} -> ":second"
      {List, :t} -> pick(set, "[1, 2]", "[]")
      {Map, :t} -> pick(set, "%{a: 1}", "%{}")
      {File, n} when n in [:t] -> pick(set, "\"ab\"", "\"\"")
      {Float, :precision_range} -> "1"
      _ -> defined(mod, name, set)
    end
  end
  # A type by its definition in its module, where the module is one read.
  def defined(mod, name, set) do
    seen = Process.get(:seen, [])
    if {mod, name} in seen or length(seen) > 6 do throw(:unknown) end
    case Code.Typespec.fetch_types(mod) do
      {:ok, types} ->
        case Enum.find(types, fn {kind, {n, _, _}} -> kind in [:type, :typep, :opaque] and n == name end) do
          {_, {_, body, _}} ->
            Process.put(:seen, [{mod, name} | seen])
            was = Process.get(:module)
            Process.put(:module, mod)
            got = try do
              sample(body, set)
            after
              Process.put(:seen, seen)
              Process.put(:module, was)
            end
            got
          nil -> throw(:unknown)
        end
      _ -> throw(:unknown)
    end
  end

  # What a call does: {:raised, kind, message}, :value, or :other.
  def outcome(code) do
    task = Task.async(fn ->
      # (What it writes is kept from the terminal.)
      {:ok, quiet} = StringIO.open("")
      Process.group_leader(self(), quiet)
      try do
        File.write("ab", "x")
        Code.eval_string(code, [], __ENV__)
        :value
      rescue
        e in [CompileError, SyntaxError, TokenMissingError, UndefinedFunctionError] ->
          if match?(%UndefinedFunctionError{}, e) and not String.contains?(Exception.message(e), "nil.") do :other else
            if match?(%UndefinedFunctionError{}, e) do {:raised, inspect(e.__struct__), Exception.message(e)} else :other end
          end
        e -> {:raised, inspect(e.__struct__), Exception.message(e)}
      catch
        _, _ -> :other
      end
    end)
    case Task.yield(task, 3000) || Task.shutdown(task, :brutal_kill) do
      {:ok, got} -> got
      _ -> :other
    end
  end

  # What a call gives and writes, for one that gives a value.
  def written_by(code) do
    task = Task.async(fn ->
      {:ok, quiet} = StringIO.open("")
      Process.group_leader(self(), quiet)
      got = try do
        elem(Code.eval_string(code, [], __ENV__), 0)
      rescue
        _ -> :failed
      catch
        _, _ -> :failed
      end
      {got, StringIO.contents(quiet)}
    end)
    case Task.yield(task, 3000) || Task.shutdown(task, :brutal_kill) do
      {:ok, got} -> got
      _ -> :other
    end
  end

  def call(mod, name, args) do
    head = if mod == Kernel, do: "Kernel.", else: inspect(mod) <> "."
    case {mod, name, args} do
      {Kernel, :not, [a]} -> "not " <> a
      {Kernel, :in, [a, b]} -> a <> " in " <> b
      _ -> head <> Atom.to_string(name) <> "(" <> Enum.join(args, ", ") <> ")"
    end
  end

  def own(mod, t, set) do
    Process.put(:module, mod)
    Process.put(:seen, [])
    sample(t, set)
  end

  # Arguments the typespec does not say enough to make.
  def written(mod, name, arity) do
    case {mod, name, arity} do
      {Enum, :into, 2} -> [["[1, 2]", "[]"], ["[]", "[]"]]
      {Enum, :into, 3} -> [["[1, 2]", "[]", "fn x -> x end"], ["[]", "[]", "fn x -> x end"]]
      {Enum, :zip, 1} -> [["[[1], [2]]"], ["[]"]]
      {List, :flatten, 1} -> [["[[1], [2]]"], ["[]"]]
      {List, :flatten, 2} -> [["[[1], [2]]", "[3]"], ["[]", "[]"]]
      {String, :to_integer, 2} -> [["\"12\"", "10"], ["\"7\"", "8"]]
      {List, :to_integer, 1} -> [["~c\"12\""]]
      {List, :to_integer, 2} -> [["~c\"12\"", "10"]]
      {List, :to_float, 1} -> [["~c\"1.5\""]]
      {System, :fetch_env!, 1} -> [["\"PATH\""]]
      {Exception, :message, 1} -> [["%RuntimeError{message: \"m\"}"]]
      {Access, :fetch!, 2} -> [["%{a: 1}", ":a"]]
      {Access, :pop, 2} -> [["%{a: 1}", ":a"], ["%{}", ":a"]]
      {Stream, :transform, 3} -> [["[1, 2]", "0", "fn x, acc -> {[x], acc} end"], ["[]", "0", "fn x, acc -> {[x], acc} end"]]
      _ -> []
    end
  end

  def uses(mod, name, params) do
    sets = written(mod, name, length(params)) ++ Enum.flat_map(Enum.to_list(0..13), fn set ->
      try do
        [Enum.map(params, fn p -> own(mod, p, set) end)]
      catch
        :unknown -> []
      end
    end)
    # (Arguments Elixir itself refuses say nothing of nil among them.)
    # (Each set with whether it is one of the usual values: the sets
    # written and those of an even number; the others have the empty
    # collections, zero and the empty string.)
    usual = Enum.map(written(mod, name, length(params)), fn args -> {args, true} end) ++ Enum.flat_map(Enum.to_list(0..13), fn set ->
      try do
        [{Enum.map(params, fn p -> own(mod, p, set) end), rem(set, 2) == 0}]
      catch
        :unknown -> []
      end
    end)
    fine = Enum.filter(Enum.uniq(sets), fn args -> outcome(call(mod, name, args)) == :value end)
    if fine == [] and System.get_env("NIL_USES_DEBUG") do IO.puts(:stderr, inspect({mod, name, Enum.map(sets, fn args -> {call(mod, name, args), outcome(call(mod, name, args))} end)}, limit: :infinity, printable_limit: 200)) end
    Enum.map(Enum.with_index(params), fn {_, i} ->
      each = Enum.map(fine, fn args -> {outcome(call(mod, name, List.replace_at(args, i, "nil"))), Enum.any?(usual, fn {a, u} -> u and a == args end)} end)
      got = Enum.uniq(Enum.map(each, fn {o, _} -> o end))
      # (Raised for the usual values, and a value given only where another
      # argument is empty or zero: Enum.take(nil, 0) is [].)
      mostly = case Enum.uniq(Enum.flat_map(each, fn {o, u} -> if u do [o] else [] end end)) do
        [{:raised, kind, message}] -> if length(got) > 1 and Enum.all?(each, fn {o, _} -> o == :value or o == {:raised, kind, message} end) do [{:raised, kind, message}] else [] end
        _ -> []
      end
      # (What IO writes of nil: where it is what it writes of the empty
      # string, and it gives the same, nil is written as nothing.)
      nothing = mod == IO and got == [:value] and Enum.all?(fine, fn args -> written_by(call(mod, name, List.replace_at(args, i, "nil"))) == written_by(call(mod, name, List.replace_at(args, i, "\"\""))) end)
      # (A message that names another argument is not one for every call:
      # key nil not found in: %{a: 1}.)
      named = fn message -> String.contains?(message, "ranges (first..last//step)") or Enum.any?(fine, fn args -> Enum.any?(List.delete_at(args, i), fn a -> byte_size(a) >= 2 and String.contains?(message, a) end) end) end
      got = case got do
        [{:raised, _, message}] -> if named.(message) do [] else got end
        _ -> got
      end
      mostly = case mostly do
        [{:raised, _, message}] -> if named.(message) do [] else mostly end
        _ -> mostly
      end
      case got do
        [{:raised, kind, message}] -> kind <> " " <> String.replace(String.replace(message, "\\", "\\\\"), "\n", "\\n")
        [:value] -> if nothing do "\"\"" else "=" end
        _ ->
          case mostly do
            [{:raised, kind, message}] -> "~" <> kind <> " " <> String.replace(String.replace(message, "\\", "\\\\"), "\n", "\\n")
            _ -> "?"
          end
      end
    end)
  end

  def main() do
    never = @never
    lines = Enum.flat_map(@modules, fn mod ->
      Code.ensure_loaded!(mod)
      {:ok, specs} = Code.Typespec.fetch_specs(mod)
      macros = if mod == Kernel, do: @macros, else: []
      Enum.flat_map(Enum.sort(specs), fn {{name, arity}, clauses} ->
        text = Atom.to_string(name)
        macro = String.starts_with?(text, "MACRO-")
        plain = if macro, do: String.to_atom(String.replace_prefix(text, "MACRO-", "")), else: name
        arity = if macro, do: arity - 1, else: arity
        known = if macro, do: plain in macros or (mod != Kernel and macro_exported?(mod, plain, arity)), else: function_exported?(mod, name, arity)
        named = inspect(mod) <> "." <> Atom.to_string(plain)
        if arity == 0 or not known or MapSet.member?(never, named) or String.starts_with?(Atom.to_string(plain), "_") or not Regex.match?(~r/^[a-z][a-zA-Z0-9_]*[?!]?$/, Atom.to_string(plain)) do [] else
          params = case hd(clauses) do
            {:type, _, :fun, [{:type, _, :product, ps}, _]} -> ps
            {:type, _, :bounded_fun, [{:type, _, :fun, [{:type, _, :product, ps}, _]}, _]} -> ps
          end
          params = if macro, do: tl(params), else: params
          # (A function with default arguments is exported with fewer too,
          # under the one typespec: its first arguments.)
          fewer = if macro do [] else Enum.filter(1..arity//1, fn n -> n < arity and function_exported?(mod, name, n) and not Enum.any?(specs, fn {{m, a}, _} -> m == name and a == n end) end) end
          Enum.map(fewer ++ [arity], fn n ->
            named <> "/" <> Integer.to_string(n) <> "\t" <> Enum.join(uses(mod, plain, Enum.take(params, n)), " | ")
          end)
        end
      end)
    end)
    # (Erlang's functions a program may call by Erlang's names, which the
    # library has under Elixir's: AlchemParse.erlang_alias.)
    erlang = Enum.map([{":timer.sleep", ["2"]}, {":lists.reverse", ["[1, 2]"]}, {":lists.sum", ["[1, 2]"]}, {":lists.max", ["[1, 2]"]},
        {":lists.min", ["[1, 2]"]}, {":lists.sort", ["[1, 2]"]}, {":lists.flatten", ["[[1], [2]]"]}, {":erlang.integer_to_binary", ["2"]},
        {":erlang.binary_to_integer", ["\"12\""]}, {":erlang.atom_to_binary", [":a"]}, {":erlang.length", ["[1, 2]"]}, {":erlang.abs", ["2"]},
        {":rand.uniform", ["2"]}, {":erlang.system_time", [":second"]}, {":os.system_time", [":second"]}, {":erlang.monotonic_time", [":second"]}], fn {name, args} ->
      name <> "/" <> Integer.to_string(length(args)) <> "\t" <> Enum.map_join(0..(length(args) - 1), " | ", fn i ->
        case outcome(name <> "(" <> Enum.join(List.replace_at(args, i, "nil"), ", ") <> ")") do
          {:raised, kind, message} -> kind <> " " <> String.replace(message, "\n", "\\n")
          :value -> "="
          _ -> "?"
        end
      end)
    end)
    math = Enum.flat_map(Enum.sort(:math.module_info(:exports)), fn {name, arity} ->
      if arity == 0 or name == :module_info do [] else
        args = List.duplicate("2.0", arity)
        [":math." <> Atom.to_string(name) <> "/" <> Integer.to_string(arity) <> "\t" <> Enum.map_join(0..(arity - 1), " | ", fn i ->
          case outcome(":math." <> Atom.to_string(name) <> "(" <> Enum.join(List.replace_at(args, i, "nil"), ", ") <> ")") do
            {:raised, kind, message} -> kind <> " " <> String.replace(message, "\n", "\\n")
            :value -> "="
            _ -> "?"
          end
        end)]
      end
    end)
    # (text =~ pattern, an operator the checker reads as a call.)
    match = ["Kernel.=~/2\t" <> Enum.map_join([["nil", "\"a\""], ["\"ab\"", "nil"]], " | ", fn [a, b] ->
      case outcome(a <> " =~ " <> b) do
        {:raised, kind, message} -> kind <> " " <> String.replace(message, "\n", "\\n")
        :value -> "="
        _ -> "?"
      end
    end)]
    # (A function named once: of two typespecs that give one arity, the first.)
    all = Enum.uniq_by(lines ++ erlang ++ math ++ match, fn line -> hd(String.split(line, "\t")) end)
    File.write!(System.get_env("NIL_USES_OUT"), Enum.join(all, "\n") <> "\n")
  end
end

Recorder.main()
'''


def recorded(elixir):
    with tempfile.TemporaryDirectory(prefix='alchem-nil-uses-') as d:
        (Path(d) / 'record.exs').write_text(RECORDER)
        out = Path(d) / 'out.tsv'
        done = subprocess.run([elixir, 'record.exs'], cwd=d, capture_output=True, timeout=1800, stdin=subprocess.DEVNULL,
                              env={**__import__('os').environ, 'NIL_USES_OUT': str(out)})
        if __import__('os').environ.get('NIL_USES_DEBUG'):
            sys.stderr.write(done.stderr.decode(errors='replace'))
        if done.returncode != 0 or not out.exists():
            raise SystemExit('recording failed:\n' + done.stderr.decode(errors='replace')[-4000:])
        return HEADER + out.read_text()


def main():
    args = [a for a in sys.argv[1:] if a != '--check']
    elixir = args[0] if args else shutil.which('elixir')
    if not elixir:
        raise SystemExit('elixir is not on the path')
    text = recorded(elixir)
    if '--check' in sys.argv[1:]:
        if not TABLE.exists() or TABLE.read_text() != text:
            raise SystemExit('spec/nil-uses.tsv is not what this Elixir says: run scripts/generate-nil-uses.py')
        print('spec/nil-uses.tsv is what Elixir says')
        return
    TABLE.write_text(text)
    print(f'wrote spec/nil-uses.tsv: {len(text.splitlines()) - HEADER.count(chr(10))} functions')


if __name__ == '__main__':
    main()
