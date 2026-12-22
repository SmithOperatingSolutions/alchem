# Reference used only to generate checked Alchem byte literals, never at build/runtime.
# Integer.parse(string[,base]) subroutine, emitted once per program as an extra
# function-table entry. RSI base, RDI string record, RDX 1 when the base was
# given (the error then names it) or 2 for String.to_integer (failure exits73);
# 4 inspect (ins_entry), 5 the message of a match that failed and 6 a text
# of inspect laid out in lines (ins_message);
# RAX returns ok(i64) or error(string).
# Semantics follow Go strconv.ParseInt; the error quotes like strconv.Quote.
.intel_syntax noprefix
.text
# The hooks of the collector (alchem-memory.md, spec/memory-x86_64.s).
# gm_fit: a value from R12 to \reg is about to be made.
.macro gm_fit reg
 cmp \reg,r13
 jbe 771f
 .ifnc \reg,r11
 xchg \reg,r11
 .endif
 call qword ptr [0x400478]
 .ifnc \reg,r11
 xchg \reg,r11
 .endif
771:
.endm
# gm_reserve: room from R12 up to \end for a value whose size is not known
# yet; R13 is its end until gm_release.
.macro gm_reserve end
 lea r11,[\end]
 call qword ptr [0x400470]
.endm
# gm_grow: the room from R12 to R13 is full and has to reach \end: it may
# move, and R11 is by how much.
.macro gm_grow end
 lea r11,[\end]
 call qword ptr [0x400458]
.endm
.macro gm_release
 mov r13,[r14-1536+216]
.endm
.macro put byte
 test rdi,rdi
 jz 1f
 mov byte ptr [r11],\byte
1:
 inc r11
.endm
 cmp rdx,4
 je ins_entry
 ja ins_message
 sub rsp,32
 mov [rsp],rsi
 mov [rsp+8],rdi
 mov [rsp+24],rdx
 cmp rsi,2
 jl ip_base_error
 cmp rsi,36
 jg ip_base_error
 mov r8,rsi
 mov rcx,[rdi]
 lea r9,[rdi+8]
 xor r10d,r10d
 xor r11d,r11d
 test rcx,rcx
 jz ip_fail
 movzx eax,byte ptr [r9]
 cmp eax,43
 je ip_sign
 cmp eax,45
 jne ip_digits
 mov r11d,1
ip_sign:
 inc r10
 cmp r10,rcx
 je ip_fail
ip_digits:
 xor eax,eax
ip_digit:
 cmp r10,rcx
 jae ip_range
 movzx esi,byte ptr [r9+r10]
 lea edx,[rsi-48]
 cmp edx,9
 jbe ip_value
 or esi,32
 lea edx,[rsi-97]
 cmp edx,25
 ja ip_fail
 add edx,10
ip_value:
 cmp rdx,r8
 jae ip_fail
 mov rsi,rdx
 mul r8
 jc ip_fail
 add rax,rsi
 jc ip_fail
 inc r10
 jmp ip_digit
ip_range:
 test r11,r11
 jz ip_positive
 neg rax
 test rax,rax
 jg ip_fail
 jmp ip_ok
ip_positive:
 test rax,rax
 js ip_fail
ip_ok:
 lea r11,[r12+16]
 gm_fit r11
 mov rsi,rax
 mov rax,r12
 mov r12,r11
 mov qword ptr [rax],1
 mov [rax+8],rsi
 add rsp,32
 ret
# Error text is counted (RDI=0) and then written (RDI=1) into one exact allocation.
ip_fail:
 cmp qword ptr [rsp+24],2
 je ip_base_error
 xor edi,edi
 xor r11d,r11d
ip_pass:
 mov rsi,[rsp+8]
 mov rcx,[rsi]
 add rsi,8
 call ip_quote
 lea rsi,[rip+ip_suffix]
 mov ecx,18
 call ip_copy
 cmp qword ptr [rsp+24],0
 je ip_suffix_done
 lea rsi,[rip+ip_base_text]
 mov ecx,9
 call ip_copy
 mov rax,[rsp]
 cmp eax,10
 jb ip_base_one
 xor edx,edx
 mov ecx,10
 div ecx
 add eax,48
 put al
 mov eax,edx
ip_base_one:
 add eax,48
 put al
ip_suffix_done:
 test rdi,rdi
 jnz ip_written
 lea rdx,[r11+15]
 and rdx,-8
 add rdx,r12
 gm_fit rdx
 mov rax,r12
 mov r12,rdx
 mov [rax],r11
 mov [rsp+16],rax
 lea r11,[rax+8]
 mov edi,1
 jmp ip_pass
ip_written:
 lea r11,[r12+16]
 gm_fit r11
 mov rax,r12
 mov r12,r11
 mov qword ptr [rax],0
 mov rsi,[rsp+16]
 mov [rax+8],rsi
 add rsp,32
 ret
ip_base_error:
 mov edi,73
 mov eax,231
 syscall
ip_arena_error:
 mov edi,71
 mov eax,231
 syscall
# inspect (RDX 4): the value in RDI as text in source form, by the description
# of its type at RSI. A description is a node: its length (16 bits), a tag
# and what the tag needs. The length counts the whole node; a node of more
# than 65535 bytes has zero there and its length in 32 bits behind the tag,
# before what the tag needs (ins_next):
#   0 integer, 2 string, 3 boolean, 10 function, 22 atom, 23 range: nothing;
#   24 float: the address of the float runtime's table entry (32 bits);
#   4 option, 7 list, 25 set: the node of the element;
#   6 result: the nodes of the ok and the error value; 8 map: of key and value;
#   5 tuple: the count, then a node per position;
#   (a count, and the length of a name, is one byte, or the byte 255 and 32
#   bits: ins_count)
#   13 struct: the length of its name and the name, the field count, then per
#      field the length of its name, the name and its node;
#   14 sum type: the length of its name and the name, the variant count, then
#      per variant its length (16 bits, or zero and 32 bits), the length of
#      its name, the name, the field count and a node per field;
#   20 a node met before, by its offset from the first node (a type that
#      refers to itself): 16 bits, or 32 bits in a node of 7 bytes.
#   34 an option, as 4 (JSON.decode_as tells the two apart);
#   35 five bytes of zero and the address (64 bits) of the first node of
#      another description, which a 20 inside it counts from: the type a
#      type variable stands for;
#   29 a regular expression: nothing;
#   30 Date, 31 Time, 32 NaiveDateTime, 33 DateTime of the library: nothing.
#   37 Duration of the library: nothing.
# The text is written at the arena's cursor, R12, behind a length filled in
# at the end; RBX holds the first node. R8 is 0, or the options, a keyword
# list whose values R9 says: 0 integers, 1 atoms, 2 strings (ins_options).
# Elixir's limit, the elements of collections written before ... stands
# for the rest, is kept at R14-488 while the walk spends it (ins_spend);
# its printable_limit, the characters of a string written, at R14-456.
# The text grows in room reserved for it (alchem-memory.md): the word at
# R14-1536+224 is where it starts, since the room may move when it is made
# larger (ins_more). 8 bytes always stay free behind the text.
ins_entry:
 push rbx
 gm_reserve r12+4096
 lea rax,[r12+16]
 cmp rax,r13
 ja ip_arena_error
 mov [r14-1536+224],r12
 add r12,8
 mov rbx,rsi
 mov qword ptr [r14-488],200
 mov qword ptr [r14-456],4096
 test r8,r8
 jz 1f
 push rdi
 call ins_options
 pop rdi
 mov rsi,rbx
1:
 call ins
ins_finish:
 mov rax,[r14-1536+224]
 mov rdx,r12
 sub rdx,rax
 sub rdx,8
 mov [rax],rdx
 add r12,7
 and r12,-8
 gm_release
 pop rbx
 ret
# RDX 5: the message of a match that failed, as Elixir writes it: one of
# ins_leads by its number in R8, a line of nothing, the value in RDI by the
# node at RSI as inspect writes it, laid out at 80 columns and set in by
# four, and a line break. RDX 6: the text in RDI, one inspect wrote, laid out
# at RSI columns (none where it is negative) and set in by R8.
ins_message:
 cmp rdx,5
 jne 1f
 push r8
 xor r8d,r8d
 call ins_entry
 pop rdx
 mov rdi,rax
 mov esi,80
 mov r8d,4
 jmp 2f
1:
 mov rdx,-1
2:
 push rbx
 push rbp
 push rdi
 push rsi
 push r8
 push rdx
 gm_reserve r12+4096
 lea rax,[r12+16]
 cmp rax,r13
 ja ip_arena_error
 mov [r14-1536+224],r12
 add r12,8
 mov rdx,[rsp]
 test rdx,rdx
 js 4f
 lea rsi,[rip+ins_leads]
3:
 movzx ecx,byte ptr [rsi]
 inc rsi
 test rdx,rdx
 jz 3f
 add rsi,rcx
 dec rdx
 jmp 3b
3:
 call ins_text
 lea rsi,[rip+ins_lead_end]
 mov ecx,6
 call ins_text
4:
# The width stands at R14-456 from here (inspect is done), a text without
# lines to break at 2**62, and RBX is where the text ends.
 mov rsi,[rsp+24]
 mov rdx,[rsi]
 add rsi,8
 add rdx,rsi
 mov rbx,rdx
 mov r8,[rsp+8]
 mov r9,r8
 mov rax,[rsp+16]
 test rax,rax
 jns 5f
 mov eax,1
 shl rax,62
5:
 add rax,r8
 mov [r14-456],rax
 call lay
 mov rdx,[rsp]
 test rdx,rdx
 js 6f
 mov al,10
 call ins_char
6:
 add rsp,32
 pop rbp
 jmp ins_finish
# One value of the text, from RSI to RDX, from column R8 on, its own lines
# set in by R9: as Elixir's inspect lays it out (IO.laid_out was this in
# Alchem). A container that fits stays on its line; one of simple values,
# and a tuple, fills its lines, the next going on one column in; any other
# puts each value on a line of its own, two columns in, and its closing
# bracket on a line after them. RAX is the column it ends at. Below RBP: the
# value, its end, the column, the indent, the length of its opening, that of
# its closing, its values' indent, whether they fill lines, and the value
# after the one being written.
lay:
 cmp rsp,[r14-8]
 jb ins_deep
 push rbp
 mov rbp,rsp
 sub rsp,80
 mov [rbp-8],rsi
 mov [rbp-16],rdx
 mov [rbp-24],r8
 mov [rbp-32],r9
 call lay_opening
 mov [rbp-40],rax
 test rax,rax
 jz lay_whole
 mov rcx,[rbp-16]
 sub rcx,[rbp-8]
 add rcx,[rbp-24]
 cmp rcx,[r14-456]
 jle lay_whole
 test edx,edx
 jz lay_container
# A call, MapSet.new([...]): its argument laid out behind it.
 mov rsi,[rbp-8]
 mov rcx,rax
 call ins_text
 mov rdx,[rbp-16]
 dec rdx
 mov r8,[rbp-24]
 add r8,[rbp-40]
 mov r9,[rbp-32]
 call lay
 push rax
 mov al,41
 call ins_char
 pop rax
 inc rax
 jmp lay_done
lay_whole:
 mov rsi,[rbp-8]
 mov rcx,[rbp-16]
 sub rcx,rsi
 mov rax,[rbp-24]
 add rax,rcx
 push rax
 call ins_text
 pop rax
lay_done:
 mov rsp,rbp
 pop rbp
 ret
lay_container:
 mov rsi,[rbp-8]
 mov ecx,1
 cmp byte ptr [rsi],60
 jne 1f
 mov ecx,2
1:
 mov [rbp-48],rcx
 xor r8d,r8d
 cmp qword ptr [rbp-40],1
 jne 1f
 cmp byte ptr [rsi],123
 jne 1f
 mov r8d,1
1:
 mov [rbp-64],r8
 add rsi,rax
 call lay_blank
 mov rax,[rbp-16]
 sub rax,[rbp-48]
 cmp rsi,rax
 jae lay_whole
 mov [rbp-72],rsi
# Whether every value is simple: a word, or a container with nothing in it,
# no other container, call or pair.
 test r8d,r8d
 jnz 4f
2:
 push rsi
 call lay_opening
 test rax,rax
 jz 1f
 mov rsi,[rsp]
 add rsi,rax
 movzx eax,byte ptr [rsi]
 test edx,edx
 jz 5f
 cmp eax,91
 jne 3f
 movzx eax,byte ptr [rsi+1]
5:
 cmp eax,93
 je 1f
 cmp eax,125
 je 1f
 cmp eax,62
 jne 3f
1:
 mov rsi,[rsp]
 call lay_keyed
 test rax,rax
 jnz 3f
 mov rsi,[rsp]
 xor ecx,ecx
 call lay_end
 mov [rsp],rsi
 cmp byte ptr [rsi],32
 je 3f
 pop rsi
 inc rsi
 call lay_blank
 mov rax,[rbp-16]
 sub rax,[rbp-48]
 cmp rsi,rax
 jb 2b
 mov qword ptr [rbp-64],1
 jmp 4f
3:
 pop rsi
4:
 mov rax,[rbp-32]
 mov rcx,2
 cmp qword ptr [rbp-64],0
 je 5f
 mov rcx,[rbp-48]
5:
 add rax,rcx
 mov [rbp-56],rax
 mov rsi,[rbp-8]
 mov rcx,[rbp-40]
 add [rbp-24],rcx
 call ins_text
 mov r8d,1
lay_next:
# The value from RBP-72 up to R10, the next one from there on; R8 is 1 for
# the first.
 mov rsi,[rbp-72]
 xor ecx,ecx
 call lay_end
 cmp byte ptr [rsi],32
 jne 1f
 cmp byte ptr [rsi+1],61
 jne 1f
 add rsi,4
 xor ecx,ecx
 call lay_end
1:
 mov r10,rsi
 inc rsi
 call lay_blank
 mov r9,[rbp-72]
 mov [rbp-72],rsi
 mov rax,[rbp-16]
 sub rax,[rbp-48]
 xor r11d,r11d
 cmp rsi,rax
 jb 2f
 mov r11d,1
2:
 mov [rbp-80],r11
 cmp qword ptr [rbp-64],0
 je 5f
 test r8d,r8d
 jnz 6f
# What follows it to the next place a line may break: its comma, or the
# closing bracket.
 mov eax,1
 test r11d,r11d
 jz 3f
 mov rax,[rbp-16]
 sub rax,r10
3:
 add rax,r10
 sub rax,r9
 add rax,[rbp-24]
 inc rax
 cmp rax,[r14-456]
 jg 5f
 mov al,32
 call ins_char
 inc qword ptr [rbp-24]
 jmp 6f
5:
 mov rcx,[rbp-56]
 mov [rbp-24],rcx
 call lay_line
6:
# A keyword's name: value, or a key => value pair, or a value.
 push r10
 push r9
 mov rsi,r9
 call lay_keyed
 pop rsi
 mov r8,[rbp-24]
 test rax,rax
 jz 7f
 add r8,rax
 push r8
 mov rcx,rax
 call ins_text
 pop r8
 jmp 8f
7:
 push rsi
 xor ecx,ecx
 call lay_end
 mov rdx,rsi
 pop rsi
 cmp rdx,[rsp]
 jae 8f
 push rdx
 mov r9,[rbp-56]
 call lay
 lea r8,[rax+4]
 push r8
 lea rsi,[rip+ins_arrow]
 mov ecx,4
 call ins_text
 pop r8
 pop rsi
 add rsi,4
8:
 pop rdx
 mov r9,[rbp-56]
 call lay
 mov [rbp-24],rax
 cmp qword ptr [rbp-80],0
 jne 9f
 mov al,44
 call ins_char
 inc qword ptr [rbp-24]
 xor r8d,r8d
 jmp lay_next
9:
 cmp qword ptr [rbp-64],0
 jne 1f
 mov rcx,[rbp-32]
 mov [rbp-24],rcx
 call lay_line
1:
 mov rcx,[rbp-48]
 mov rsi,[rbp-16]
 sub rsi,rcx
 add rcx,[rbp-24]
 push rcx
 mov rcx,[rbp-48]
 call ins_text
 pop rax
 jmp lay_done
# A line break and RCX spaces. RAX, RCX and R11 are used.
lay_line:
 mov al,10
1:
 call ins_char
 mov al,32
 dec rcx
 jns 1b
 ret
# RSI past a space it is at.
lay_blank:
 cmp byte ptr [rsi],32
 jne 1f
 inc rsi
1:
 ret
# RSI past the string whose first character it is at, or past what the byte
# in EDI closes. RAX is used.
lay_string:
 mov edi,34
lay_until:
 cmp rsi,rbx
 jae 2f
 movzx eax,byte ptr [rsi]
 inc rsi
 cmp eax,edi
 je 2f
 cmp eax,92
 jne lay_until
 inc rsi
 jmp lay_until
2:
 ret
# RSI where the value it is at ends, at depth ECX 0: a comma, a closing
# bracket or " => " (a map's key) ends it, none of them inside a string or a
# regular expression. RAX, RCX, RDX and RDI are used.
lay_end:
 cmp rsi,rbx
 jae 9f
 movzx eax,byte ptr [rsi]
 cmp eax,34
 jne 1f
 inc rsi
 call lay_string
 jmp lay_end
1:
 movzx edx,byte ptr [rsi+1]
 cmp eax,126
 jne 1f
 cmp edx,114
 jne 7f
 cmp byte ptr [rsi+2],47
 jne 7f
 add rsi,3
 mov edi,47
 call lay_until
 jmp lay_end
1:
 cmp eax,60
 jne 2f
 cmp edx,60
 jne 7f
 inc rsi
 jmp 6f
2:
 cmp eax,62
 jne 3f
 cmp edx,62
 jne 7f
 test ecx,ecx
 jz 9f
 inc rsi
 jmp 5f
3:
 cmp eax,91
 je 6f
 cmp eax,123
 je 6f
 cmp eax,40
 je 6f
 cmp eax,93
 je 4f
 cmp eax,125
 je 4f
 cmp eax,41
 je 4f
 test ecx,ecx
 jnz 7f
 cmp eax,44
 je 9f
 cmp eax,32
 jne 7f
 cmp edx,61
 jne 7f
 cmp byte ptr [rsi+2],62
 je 9f
 jmp 7f
4:
 test ecx,ecx
 jz 9f
5:
 dec ecx
 jmp 7f
6:
 inc ecx
7:
 inc rsi
 jmp lay_end
9:
 ret
# RAX the length of what opens the value at RSI: <<, an open bracket, %{ or
# %Name{, or the head of a call, name( (EDX 1); 0 for none. A range of dates,
# Date.range(first, last), is one word to Elixir, which breaks no line
# within it. RSI and RCX are used.
lay_opening:
 xor edx,edx
 movzx eax,byte ptr [rsi]
 cmp eax,60
 jne 1f
 cmp byte ptr [rsi+1],60
 jne 8f
 mov eax,2
 ret
1:
 cmp eax,91
 je 7f
 cmp eax,123
 je 7f
 mov rcx,rsi
 cmp eax,37
 jne 2f
 inc rsi
 call lay_name
 cmp byte ptr [rsi],123
 jne 8f
 jmp 6f
2:
 or eax,32
 sub eax,97
 cmp eax,25
 ja 8f
 call lay_name
 cmp byte ptr [rsi],40
 jne 8f
 mov rax,rsi
 sub rax,rcx
 cmp rax,10
 jne 3f
 cmp dword ptr [rcx],0x65746144
 jne 3f
 cmp dword ptr [rcx+4],0x6e61722e
 je 8f
3:
 mov edx,1
6:
 mov rax,rsi
 sub rax,rcx
 inc rax
 ret
7:
 mov eax,1
 ret
8:
 xor eax,eax
 ret
# RSI past the letters, digits, _ and . it is at. RAX is used.
lay_name:
 cmp rsi,rbx
 jae 1f
 movzx eax,byte ptr [rsi]
 inc rsi
 cmp eax,95
 je lay_name
 cmp eax,46
 je lay_name
 sub eax,48
 cmp eax,9
 jbe lay_name
 add eax,48
 or eax,32
 sub eax,97
 cmp eax,25
 jbe lay_name
 dec rsi
1:
 ret
# RAX the length of a keyword's key at RSI with its ": ", 0 for none: a name
# (which may hold characters beyond ASCII, as no value written bare begins
# with one), a string, or an operator. RSI, RDI, RCX, RDX, R8 and R9 are used.
lay_keyed:
 mov rcx,rsi
 cmp byte ptr [rsi],34
 jne 1f
 inc rsi
 call lay_string
 jmp 4f
1:
 cmp rsi,rbx
 jae 5f
 movzx eax,byte ptr [rsi]
 cmp eax,128
 jae 2f
 cmp eax,95
 je 2f
 mov edx,eax
 or edx,32
 sub edx,97
 cmp edx,25
 jbe 2f
 cmp rsi,rcx
 je 3f
 cmp eax,33
 je 2f
 cmp eax,63
 je 2f
 cmp eax,64
 je 2f
 sub eax,48
 cmp eax,9
 ja 4f
2:
 inc rsi
 jmp 1b
# The first byte is no letter: an operator, of four bytes at most.
3:
 xor ecx,ecx
6:
 inc ecx
 cmp ecx,5
 je 5f
 lea rax,[rsi+rcx]
 cmp rax,rbx
 jae 5f
 cmp byte ptr [rax],58
 jne 6b
 cmp byte ptr [rax+1],32
 jne 5f
 lea rdi,[rip+ins_atom_operators]
 call ins_atom_in
 test eax,eax
 jz 5f
 lea eax,[rcx+2]
 ret
4:
 cmp byte ptr [rsi],58
 jne 5f
 cmp byte ptr [rsi+1],32
 jne 5f
 mov rax,rsi
 sub rax,rcx
 add rax,2
 ret
5:
 xor eax,eax
 ret
# RAX is where the text has to reach, with its 8 bytes: more room. Keeps
# every register but RAX and R11.
ins_more:
 mov r11,rax
 push r12
 mov r12,[r14-1536+224]
 call qword ptr [0x400458]
 mov [r14-1536+224],r12
 pop r12
 add r12,r11
 ret
ins:
 cmp rsp,[r14-8]
 jb ins_deep
 movzx eax,byte ptr [rsi+2]
 cmp eax,20
 jne 1f
 movzx eax,word ptr [rsi+3]
 cmp byte ptr [rsi],7
 jne 2f
 mov eax,[rsi+3]
2:
 lea rsi,[rbx+rax]
 jmp ins
1:
 cmp eax,35
 jne 1f
 push rbx
 mov rsi,[rsi+8]
 mov rbx,rsi
 call ins
 pop rbx
 ret
1:
 cmp eax,34
 jne 1f
 mov eax,4
1:
 lea rdx,[rsi+3]
 movzx ecx,word ptr [rsi]
 test ecx,ecx
 jnz 1f
 lea rdx,[rsi+7]
1:
 cmp eax,30
 jb ins_plain
 cmp eax,33
 jbe ins_calendar
ins_plain:
 test eax,eax
 jz ins_int
 cmp eax,2
 je ins_string
 cmp eax,3
 je ins_bool
 cmp eax,4
 je ins_option
 cmp eax,5
 je ins_tuple
 cmp eax,6
 je ins_result
 cmp eax,7
 je ins_list
 cmp eax,8
 je ins_map
 cmp eax,13
 je ins_struct
 cmp eax,36
 je ins_process
 cmp eax,37
 je ins_duration
 cmp eax,14
 je ins_sum
 cmp eax,22
 je ins_atom
 cmp eax,23
 je ins_range
 cmp eax,24
 je ins_float
 cmp eax,25
 je ins_set
 cmp eax,29
 je ins_regex
 lea rsi,[rip+ins_function]
 mov ecx,11
# Append ECX bytes from RSI, which is left after them.
ins_text:
 test ecx,ecx
 jz 2f
 mov eax,ecx
 lea rax,[rax+r12+8]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 mov al,[rsi]
 mov [r12],al
 inc rsi
 inc r12
 dec ecx
 jnz 1b
2:
 ret
# A value of the library's BigInt (ins_sum) is written as the integer it
# is. small(value) is that value. Of big(negative, limbs), limbs of 30 bits
# with the lowest first, the digits are made nine at a time: the limbs are
# copied above the text, past the room their digits can take (ten bytes a
# limb), and divided by 10**9 there until none is left, each remainder
# written from the end of that room down; the digits are then moved to
# where the text ends, without the zeros they start with.
ins_bigint:
 cmp qword ptr [rdi+8],0
 jne 1f
 mov rdi,[rdi+16]
 jmp ins_int
1:
 # Bound quadratic conversion during inspection, even in a collection.
 # More than 512 limbs means more than 15,360 bits.
 mov r8,[rdi+24]
 cmp qword ptr [r8],512
 jbe 1f
 lea rsi,[rip+2f]
 mov ecx,12
 jmp ins_text
2:
 .ascii "#BigInt<...>"
1:
 cmp qword ptr [rdi+16],0
 je 1f
 push rdi
 mov al,45
 call ins_char
 pop rdi
1:
 mov r8,[rdi+24]
 mov r9,[r8]
 mov rax,r9
 shl rax,4
 add rax,r9
 add rax,r9
 lea rax,[rax+r12+40]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 mov r10,r9
 shl r10,3
 add r10,r9
 add r10,r9
 lea r10,[r10+r12+16]
 mov rcx,r9
 lea rdx,[r8+8]
 mov rsi,r10
2:
 mov rax,[rdx]
 mov [rsi],rax
 add rdx,16
 add rsi,8
 dec rcx
 jnz 2b
 mov r8,rsi
 mov rsi,r10
4:
 cmp r8,r10
 je 7f
 cmp qword ptr [r8-8],0
 jne 5f
 sub r8,8
 jmp 4b
5:
 xor edx,edx
 mov r9,r8
 mov ecx,1000000000
6:
 sub r9,8
 mov rax,rdx
 shl rax,30
 mov r11,[r9]
 add rax,r11
 xor edx,edx
 div rcx
 mov [r9],rax
 cmp r9,r10
 jne 6b
 mov rax,rdx
 mov r9d,9
 mov ecx,10
8:
 xor edx,edx
 div rcx
 add dl,48
 dec rsi
 mov [rsi],dl
 dec r9d
 jnz 8b
 jmp 4b
7:
 cmp byte ptr [rsi],48
 jne 9f
 inc rsi
 jmp 7b
9:
 mov rcx,r10
 sub rcx,rsi
1:
 mov al,[rsi]
 mov [r12],al
 inc rsi
 inc r12
 dec rcx
 jnz 1b
 ret
ins_char:
 push rax
 lea rax,[r12+9]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 pop rax
 mov [r12],al
 inc r12
 ret
ins_deep:
 mov edi,70
 mov eax,231
 syscall
# The integer RDI, which is kept: a tenth of it for each digit, the last
# first, by the product with 2**67/10 rounded up.
ins_int:
 sub rsp,40
 mov [rsp+32],rdi
 mov rax,rdi
 lea rsi,[rsp+32]
 test rax,rax
 jns 1f
 neg rax
1:
 movabs rdi,0xCCCCCCCCCCCCCCCD
2:
 mov rcx,rax
 mul rdi
 shr rdx,3
 lea rax,[rdx+rdx*4]
 add rax,rax
 sub rcx,rax
 add cl,48
 dec rsi
 mov [rsi],cl
 mov rax,rdx
 test rax,rax
 jnz 2b
 mov rdi,[rsp+32]
 test rdi,rdi
 jns 3f
 dec rsi
 mov byte ptr [rsi],45
3:
 lea rcx,[rsp+32]
 sub rcx,rsi
 call ins_text
 add rsp,40
 ret
# inspect of a regex as Elixir writes it (Inspect for Regex): ~r/, the
# source as written with / and #{ escaped (a \/ and a \#{ of the source
# as they stand, \\ kept), the control characters that have a letter, NUL
# as \0, the others and bytes that are not UTF-8 as \xHH, the invisible
# characters as \uXXXX, then / and the options: the letters of Elixir's
# opts list, last first. The source, the options, the source's length in
# three bytes and the options' count are the regex's last bytes
# (library/Regex.alc, rx_with; native-sigils.alc, sg_regex).
ins_regex:
 push rdi
 xor edi,edi
 xor r11d,r11d
 mov rsi,[rsp]
 call ins_regex_body
 lea rax,[r12+r11+8]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 mov rsi,[rsp]
 mov edi,1
 mov r11,r12
 call ins_regex_body
 mov r12,r11
 pop rsi
 xor eax,eax
 ret
# RSI the regex, RDI write flag, R11 output cursor.
ins_regex_body:
 mov rcx,[rsi]
 lea rdx,[rsi+8]
 add rdx,rcx
 movzx r8d,byte ptr [rdx-1]
 movzx eax,byte ptr [rdx-2]
 shl eax,8
 movzx r9d,byte ptr [rdx-3]
 or eax,r9d
 shl eax,8
 movzx r9d,byte ptr [rdx-4]
 or eax,r9d
 lea r10,[rdx-4]
 sub r10,r8
 push r10
 push r8
 mov rsi,r10
 sub rsi,rax
 mov ecx,eax
 put 126
 put 114
 put 47
ins_regex_loop:
 test rcx,rcx
 jz ins_regex_opts
 mov r8d,1
 movzx eax,byte ptr [rsi]
 cmp eax,92
 je ins_regex_backslash
 cmp eax,47
 je ins_regex_slash
 cmp eax,35
 je ins_regex_hash
 cmp eax,32
 jb ins_regex_control
 cmp eax,127
 jb ins_regex_plain
 je ins_regex_xhh
 call ip_decode
 cmp eax,65533
 jne 2f
 cmp r8d,1
 je ins_regex_xhh
2:
 call ins_invisible
 test edx,edx
 jnz ins_regex_unicode
 xor r9d,r9d
3:
 movzx edx,byte ptr [rsi+r9]
 put dl
 inc r9d
 cmp r9d,r8d
 jb 3b
 jmp ins_regex_next
ins_regex_plain:
 put al
 jmp ins_regex_next
ins_regex_slash:
 put 92
 put 47
 jmp ins_regex_next
ins_regex_hash:
 cmp rcx,2
 jb ins_regex_hash_plain
 movzx edx,byte ptr [rsi+1]
 cmp edx,123
 jne ins_regex_hash_plain
 put 92
 put 35
 put 123
 mov r8d,2
 jmp ins_regex_next
ins_regex_hash_plain:
 put 35
 jmp ins_regex_next
ins_regex_backslash:
 put 92
 cmp rcx,2
 jb ins_regex_next
 movzx edx,byte ptr [rsi+1]
 cmp edx,92
 je 4f
 cmp edx,47
 je 4f
 cmp edx,35
 jne ins_regex_next
 cmp rcx,3
 jb ins_regex_next
 movzx edx,byte ptr [rsi+2]
 cmp edx,123
 jne ins_regex_next
 put 35
 put 123
 mov r8d,3
 jmp ins_regex_next
4:
 put dl
 mov r8d,2
 jmp ins_regex_next
ins_regex_control:
 test eax,eax
 jz ins_regex_zero
 cmp eax,7
 jb ins_regex_xhh
 cmp eax,13
 ja ins_regex_xhh
 cmp eax,8
 je ins_regex_xhh
 lea r9,[rip+ip_escapes]
 movzx edx,byte ptr [r9+rax-7]
 put 92
 put dl
 jmp ins_regex_next
ins_regex_zero:
 put 92
 put 48
 jmp ins_regex_next
ins_regex_xhh:
 movzx r10d,byte ptr [rsi]
 shl r10d,24
 put 92
 put 120
 mov r9d,2
 call ins_hex
 mov r8d,1
 jmp ins_regex_next
ins_regex_unicode:
 mov r10d,eax
 put 92
 put 117
 shl r10d,16
 mov r9d,4
 call ins_hex
ins_regex_next:
 add rsi,r8
 sub rcx,r8
 jmp ins_regex_loop
ins_regex_opts:
 put 47
 pop rcx
 pop rsi
5:
 test rcx,rcx
 jz 6f
 movzx edx,byte ptr [rsi+rcx-1]
 put dl
 dec rcx
 jmp 5b
6:
 ret
ins_string:
 push rdi
 mov rsi,rdi
 mov rcx,[rsi]
 add rsi,8
 xor edi,edi
 xor r11d,r11d
 call ins_quote
 lea rax,[r12+r11+8]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 mov rsi,[rsp]
 mov rcx,[rsi]
 add rsi,8
 mov edi,1
 mov r11,r12
 call ins_quote
 mov r12,r11
 pop rsi
# Written as bytes, it spends the limit by its length, as Elixir's
# bitstrings do: what is left, or none.
 test eax,eax
 jz 2f
 mov rax,[r14-488]
 mov rcx,[rsi]
 sub rax,rcx
 jge 3f
 xor eax,eax
3:
 mov [r14-488],rax
2:
 ret
# The atom's text RSI, RCX bytes of it, between quote marks, as
# Macro.inspect_atom escapes it (Code.Identifier.escape): as ins_string, but
# every character is looked at and none makes it be written as bytes.
ins_atom_string:
 push rsi
 push rcx
 xor edi,edi
 xor r11d,r11d
 call ins_quote_atom
 lea rax,[r12+r11+8]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 mov rcx,[rsp]
 mov rsi,[rsp+8]
 mov edi,1
 mov r11,r12
 call ins_quote_atom
 mov r12,r11
 add rsp,16
 ret
ins_bool:
 lea rsi,[rip+ins_true]
 mov ecx,4
 test rdi,rdi
 jnz ins_text
 lea rsi,[rip+ins_false]
 mov ecx,5
 jmp ins_text
# The options at R8, whose values R9 says, as Elixir's Inspect.Opts takes
# them: the last of each name counts, and others are passed over. limit:
# and printable_limit: of an integer (one below zero is zero) or of
# :infinity, which stands for no limit; label: of a string, which is written
# with ": " before the value (IO.inspect). A list holds its count, then its
# elements 16 bytes apart; a pair, its two values from +8.
ins_options:
 mov rcx,[r8]
 lea rdi,[r8+8]
 xor r10d,r10d
1:
 test rcx,rcx
 jz 7f
 mov rax,[rdi]
 mov rsi,[rax+8]
 mov rdx,[rax+16]
 cmp r9,2
 je 5f
 test r9,r9
 jz 2f
# An atom: :infinity is no limit, any other leaves the default.
 cmp qword ptr [rdx],8
 jne 6f
 lea r11,[rip+ins_infinity]
 mov rax,rdx
 call ins_same_text
 test eax,eax
 jz 6f
 mov edx,1
 shl rdx,62
2:
 test rdx,rdx
 jns 3f
 xor edx,edx
3:
 cmp qword ptr [rsi],5
 jne 4f
 lea r11,[rip+ins_limit_name]
 mov rax,rsi
 call ins_same_text
 test eax,eax
 jz 6f
 mov [r14-488],rdx
 jmp 6f
4:
 cmp qword ptr [rsi],15
 jne 6f
 lea r11,[rip+ins_printable_name]
 mov rax,rsi
 call ins_same_text
 test eax,eax
 jz 6f
 mov [r14-456],rdx
 jmp 6f
5:
 cmp qword ptr [rsi],5
 jne 6f
 lea r11,[rip+ins_label_name]
 mov rax,rsi
 call ins_same_text
 test eax,eax
 jz 6f
 mov r10,rdx
6:
 add rdi,16
 dec rcx
 jmp 1b
7:
 test r10,r10
 jz 8f
 mov rsi,r10
 mov rcx,[rsi]
 add rsi,8
 call ins_text
 call ins_colon_text
8:
 ret
# EAX 1 when the string at RAX holds the bytes at R11, as many as it has.
# RAX, R8 and R11 are used.
ins_same_text:
 push rcx
 push rdx
 mov rcx,[rax]
 add rax,8
1:
 test rcx,rcx
 jz 2f
 movzx r8d,byte ptr [rax]
 movzx edx,byte ptr [r11]
 cmp r8d,edx
 jne 3f
 inc rax
 inc r11
 dec rcx
 jmp 1b
2:
 pop rdx
 pop rcx
 mov eax,1
 ret
3:
 pop rdx
 pop rcx
 xor eax,eax
 ret
# One more element of a collection, as Elixir's limit allows it: EAX 1 and
# the budget at R14-488 one less, or with none left ... written and EAX 0.
# RAX, RCX and RSI are used.
ins_spend:
 mov rax,[r14-488]
 test rax,rax
 jle 1f
 dec rax
 mov [r14-488],rax
 mov eax,1
 ret
1:
 lea rsi,[rip+ins_ellipsis]
 mov ecx,3
 call ins_text
 xor eax,eax
 ret
ins_option:
# 0x400000 is the nil of an option and discriminant -1 that of a result
# (zf_zero). An option is written as Elixir writes a value that may be
# nil: the value alone, or nil.
 cmp rdi,0x400000
 je ins_absent
 test rdi,rdi
 jz ins_absent
# (It does not count toward the limit: the value does, as Elixir's.)
 mov rsi,rdx
 mov rdi,[rdi+8]
 jmp ins
ins_close:
 mov al,41
 jmp ins_char
# A result as Elixir's {:ok, value} and {:error, reason}, tuples of two: the
# tag counts toward the limit as the value does.
ins_result:
 cmp qword ptr [rdi],-1
 je ins_absent
 push rdi
 push rdx
 mov al,123
 call ins_char
 call ins_spend
 test eax,eax
 jz 3f
 mov rdi,[rsp+8]
 lea rsi,[rip+ins_ok]
 mov ecx,5
 cmp qword ptr [rdi],0
 jne 1f
 lea rsi,[rip+ins_error]
 mov ecx,8
1:
 call ins_text
 call ins_spend
 test eax,eax
 jz 3f
 pop rsi
 pop rdi
 cmp qword ptr [rdi],0
 jne 2f
 call ins_next
2:
 mov rdi,[rdi+8]
 call ins
 jmp ins_brace
3:
 add rsp,16
ins_brace:
 mov al,125
 jmp ins_char
# RCX values from RDI on, separated by ", ": each by the node at RSI, or
# when R8 is set by the next node in turn. ins_pairs reads the elements of
# a list, which lie 16 bytes apart (alchem-lists.md).
ins_pairs:
 mov r9d,16
 jmp ins_step
ins_seq:
 mov r9d,8
ins_step:
 test rcx,rcx
 jz 9f
 push r9
 push rdi
 push rcx
 push rsi
 push r8
1:
 call ins_spend
 test eax,eax
 jz 8f
 mov rdi,[rsp+24]
 mov rdi,[rdi]
 mov rsi,[rsp+8]
 call ins
 mov rax,[rsp+32]
 add [rsp+24],rax
 dec qword ptr [rsp+16]
 jz 8f
 cmp qword ptr [rsp],0
 je 2f
 mov rsi,[rsp+8]
 call ins_next
 mov [rsp+8],rsi
2:
 call ins_comma_text
 jmp 1b
8:
 add rsp,40
9:
 ret
# A range: its list, then first, last and step.
ins_range:
 mov rcx,[rdi]
 shl rcx,4
 lea rdx,[rdi+rcx+8]
 push rdx
 mov rdi,[rdx]
 call ins_int
 lea rsi,[rip+ins_dots]
 mov ecx,2
 call ins_text
 mov rdx,[rsp]
 mov rdi,[rdx+8]
 call ins_int
 pop rdx
# The step is written unless it is 1 on a range that is not empty, as
# Elixir writes it: 1..0//1 and 10..1//-1, but 1..3.
 mov rax,[rdx+16]
 cmp rax,1
 jne 1f
 mov rcx,[rdx]
 cmp rcx,[rdx+8]
 jle 9f
1:
 push rdx
 lea rsi,[rip+ins_slashes]
 mov ecx,2
 call ins_text
 pop rdx
 mov rdi,[rdx+16]
 jmp ins_int
9:
 ret
# A float: the float runtime, whose table entry the node names, appends it.
ins_float:
 mov ecx,[rsi+3]
 mov eax,1
.ifdef PIC
# The entry's address in the table's copy (spec/darwin-arm64.md).
 sub ecx,0x400420
 jmp [rcx*1+0x400420]
.else
 jmp [rcx]
.endif
# A date or time of the library is written as its sigil, the fields after
# the struct's count: 30 Date (year, month, day), 31 Time (hour, minute,
# second, microsecond: the address of the pair {value, precision}), 32
# NaiveDateTime (both), 33 DateTime (both, then the time zone and the offset
# in seconds). A DateTime outside Etc/UTC is
# written #DateTime<day clock+hh:mm zone>.
ins_calendar:
 push rdi
 push rax
 cmp eax,33
 jne 1f
 mov rsi,[rdi+64]
 cmp qword ptr [rsi],7
 jne ins_zoned
 add rsi,8
 lea rdi,[rip+ins_utc]
 mov ecx,7
 repe cmpsb
 jne ins_zoned
1:
# A year of more than four digits has no sigil: Elixir writes the call
# that makes the date, Date.new!(10000, 1, 1), and a NaiveDateTime with
# its microseconds as the pair, and a DateTime as #DateTime<day clockZ>.
 cmp qword ptr [rsp],31
 je 5f
 mov rdi,[rsp+8]
 mov rax,[rdi+8]
 add rax,9999
 cmp rax,19998
 ja ins_far
5:
 mov al,126
 call ins_char
 mov rax,[rsp]
 lea rsi,[rip+ins_letters]
 mov al,[rsi+rax-30]
 call ins_char
 mov al,91
 call ins_char
 mov rdi,[rsp+8]
 cmp qword ptr [rsp],31
 je 2f
 call ins_day
 cmp qword ptr [rsp],30
 je 3f
 mov al,32
 call ins_char
 mov rdi,[rsp+8]
 add rdi,24
2:
 call ins_clock
 cmp qword ptr [rsp],33
 jne 3f
 mov al,90
 call ins_char
3:
 add rsp,16
 mov al,93
 jmp ins_char
ins_far:
 cmp qword ptr [rsp],33
 je ins_far_utc
 lea rsi,[rip+ins_date_new]
 mov ecx,10
 cmp qword ptr [rsp],30
 je 1f
 lea rsi,[rip+ins_naive_new]
 mov ecx,19
1:
 call ins_text
 mov ecx,3
 cmp qword ptr [rsp],30
 je 2f
 mov ecx,6
2:
 push rcx
3:
 add qword ptr [rsp+16],8
 mov rdi,[rsp+16]
 mov rdi,[rdi]
 call ins_int
 dec qword ptr [rsp]
 jz 4f
 call ins_comma_text
 jmp 3b
4:
 pop rcx
 cmp qword ptr [rsp],30
 je 6f
 call ins_comma_text
 mov al,123
 call ins_char
 mov rdi,[rsp+8]
 mov rdi,[rdi+8]
 mov rdi,[rdi+8]
 call ins_int
 call ins_comma_text
 mov rdi,[rsp+8]
 mov rdi,[rdi+8]
 mov rdi,[rdi+16]
 call ins_int
 mov al,125
 call ins_char
6:
 add rsp,16
 mov al,41
 jmp ins_char
ins_far_utc:
 lea rsi,[rip+ins_datetime]
 mov ecx,10
 call ins_text
 mov rdi,[rsp+8]
 call ins_day
 mov al,32
 call ins_char
 mov rdi,[rsp+8]
 add rdi,24
 call ins_clock
 mov al,90
 call ins_char
 add rsp,16
 mov al,62
 jmp ins_char
ins_zoned:
 lea rsi,[rip+ins_datetime]
 mov ecx,10
 call ins_text
 mov rdi,[rsp+8]
 call ins_day
 mov al,32
 call ins_char
 mov rdi,[rsp+8]
 add rdi,24
 call ins_clock
 mov rdi,[rsp+8]
 mov rax,[rdi+72]
 mov cl,43
 test rax,rax
 jns 1f
 neg rax
 mov cl,45
1:
 push rax
 mov al,cl
 call ins_char
 mov rax,[rsp]
 xor edx,edx
 mov ecx,3600
 div rcx
 mov [rsp],rdx
 mov rdi,rax
 mov edx,2
 call ins_padded
 mov al,58
 call ins_char
 pop rax
 xor edx,edx
 mov ecx,60
 div rcx
 mov rdi,rax
 mov edx,2
 call ins_padded
 mov al,32
 call ins_char
 mov rsi,[rsp+8]
 mov rsi,[rsi+64]
 mov rcx,[rsi]
 add rsi,8
 call ins_text
 add rsp,16
 mov al,62
 jmp ins_char
# year-month-day and hour:minute:second with the microseconds unless they
# are 0, from the three or four fields after RDI+8.
ins_day:
 push rdi
 mov rdi,[rdi+8]
# A year below zero has four digits after its sign, as Elixir writes it.
 mov edx,4
 test rdi,rdi
 jns 1f
 mov edx,5
1:
 call ins_padded
 mov al,45
 call ins_char
 mov rdi,[rsp]
 mov rdi,[rdi+16]
 mov edx,2
 call ins_padded
 mov al,45
 call ins_char
 pop rdi
 mov rdi,[rdi+24]
 mov edx,2
 jmp ins_padded
ins_clock:
 push rdi
 mov rdi,[rdi+8]
 mov edx,2
 call ins_padded
 mov al,58
 call ins_char
 mov rdi,[rsp]
 mov rdi,[rdi+16]
 mov edx,2
 call ins_padded
 mov al,58
 call ins_char
 mov rdi,[rsp]
 mov rdi,[rdi+24]
 mov edx,2
 call ins_padded
 pop rdi
# The microsecond is a pair, {value, precision} as Elixir's: after a
# point, the first precision characters (six at most) of the value written
# in six digits or more, a minus sign counted among them, as the pinned
# runtime's fmt.Sprintf("%06d") writes it; nothing for a precision of 0.
 mov rdi,[rdi+32]
 mov rdx,[rdi+16]
 test rdx,rdx
 jle 9f
 cmp rdx,6
 jle 1f
 mov edx,6
1:
 push rdx
 mov rax,[rdi+8]
 sub rsp,32
 lea rsi,[rsp+32]
 mov ecx,10
 mov r8d,6
 xor r9d,r9d
 test rax,rax
 jns 2f
 neg rax
 mov r9d,1
 dec r8d
2:
 xor edx,edx
 div rcx
 add dl,48
 dec rsi
 mov [rsi],dl
 dec r8d
 test rax,rax
 jnz 2b
3:
 test r8d,r8d
 jle 4f
 dec rsi
 mov byte ptr [rsi],48
 dec r8d
 jmp 3b
4:
 test r9d,r9d
 jz 5f
 dec rsi
 mov byte ptr [rsi],45
5:
 push rsi
 mov al,46
 call ins_char
6:
 mov rsi,[rsp]
 mov al,[rsi]
 call ins_char
 inc qword ptr [rsp]
 dec qword ptr [rsp+40]
 jnz 6b
 add rsp,48
9:
 ret
# The integer in RDI in at least EDX characters: zeros after its sign, as
# Go's %0Nd writes it.
ins_padded:
 mov rax,rdi
 sub rsp,40
 lea rsi,[rsp+40]
 mov ecx,10
 mov r8d,edx
 test rax,rax
 jns 1f
 neg rax
 dec r8d
1:
 xor edx,edx
 div rcx
 add dl,48
 dec rsi
 mov [rsi],dl
 dec r8d
 test rax,rax
 jnz 1b
2:
 test r8d,r8d
 jle 3f
 dec rsi
 mov byte ptr [rsi],48
 dec r8d
 jmp 2b
3:
 test rdi,rdi
 jns 4f
 dec rsi
 mov byte ptr [rsi],45
4:
 lea rcx,[rsp+40]
 sub rcx,rsi
 call ins_text
 add rsp,40
 ret
# An atom as Elixir writes it (Macro.inspect_atom): nil, true and false
# alone; Elixir.Foo.Bar, a module, as Foo.Bar; an identifier or an operator
# after a colon; anything else quoted after a colon, :"a b".
ins_atom:
 mov rcx,[rdi]
 lea rsi,[rdi+8]
# The same of the atom whose text is the RCX bytes at RSI.
ins_atom_text:
 call ins_atom_kind
 cmp eax,2
 jne 1f
 add rsi,7
 sub rcx,7
 jmp ins_text
1:
 cmp eax,3
 jae ins_text
 push rax
 mov al,58
 call ins_char
 pop rax
 test eax,eax
 jnz ins_atom_string
 jmp ins_text
# The atom whose text is the RCX bytes at RSI as the key of a keyword list or
# of a map of atoms, followed by ": ": a: and nil:, or "a b": quoted. Most
# keys are a small letter or _, then small letters, digits and _: such a one
# is written while it is looked at, and nothing else is asked of it. Another
# is left where the text ends before it, for what is written over it. With
# EAX 2 (ins_key_of) the ": " stands behind the key's text already.
ins_key:
 cmp eax,2
 jne 1f
 add ecx,2
 jmp ins_text
1:
 test rcx,rcx
 jz 3f
 movzx eax,byte ptr [rsi]
 cmp eax,95
 jb 3f
 lea rax,[r12+rcx+10]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 xor edx,edx
2:
 movzx eax,byte ptr [rsi+rdx]
 mov [r12+rdx],al
 inc rdx
 cmp eax,122
 ja 3f
 cmp eax,97
 jae 1f
 cmp eax,95
 je 1f
 cmp eax,57
 ja 3f
 cmp eax,48
 jb 3f
1:
 cmp rdx,rcx
 jb 2b
 add r12,rcx
 mov word ptr [r12],0x203a
 add r12,2
 ret
3:
 call ins_atom_kind
 cmp eax,1
 je 4f
 cmp eax,4
 je 4f
 call ins_text
 jmp ins_colon_text
4:
 call ins_atom_string
# ": ", and ", ", written behind the text. Only RAX and R11 change.
ins_colon_text:
 mov eax,0x203a
 jmp ins_two
ins_comma_text:
 mov eax,0x202c
ins_two:
 push rax
 lea rax,[r12+10]
 cmp rax,r13
 jbe 1f
 call ins_more
1:
 pop rax
 mov [r12],ax
 add r12,2
 ret
# What Elixir makes of an atom whose text is the RCX bytes at RSI: EAX 0
# written as it is after a colon (an identifier, or an operator), 1 quoted
# after a colon, 2 a module (Elixir.Foo.Bar written Foo.Bar), 3 nil, true
# and false, written alone, 4 written alone but quoted as a key: Elixir,
# and the modules Elixir.Elixir and Elixir.Elixir.Foo, which keep their
# prefix. Only EAX changes.
ins_atom_kind:
 push rdi
 push rdx
 push r8
 push r9
# (nil, true, false and Elixir are of six letters at most.)
 cmp rcx,6
 ja 2f
 lea rdi,[rip+ins_atom_bare]
 call ins_atom_in
 test eax,eax
 jz 1f
 mov eax,3
 jmp 9f
1:
 lea rdi,[rip+ins_atom_elixir]
 call ins_atom_in
 test eax,eax
 jz 2f
 mov eax,4
 jmp 9f
2:
 call ins_prefixed
 test eax,eax
 jz 3f
 call ins_atom_alias
 add eax,1
 cmp eax,2
 jne 9f
 cmp rcx,13
 jb 9f
 lea rdi,[rip+ins_atom_elixir+1]
 xor r8d,r8d
ins_atom_twice:
 movzx r9d,byte ptr [rsi+r8+7]
 movzx edx,byte ptr [rdi+r8]
 cmp r9d,edx
 jne 9f
 inc r8
 cmp r8,6
 jb ins_atom_twice
 cmp rcx,13
 je ins_atom_whole
 movzx r9d,byte ptr [rsi+13]
 cmp r9d,46
 jne 9f
ins_atom_whole:
 mov eax,4
 jmp 9f
3:
 call ins_atom_identifier
 test eax,eax
 jz 4f
 xor eax,eax
 jmp 9f
4:
 lea rdi,[rip+ins_atom_operators]
 call ins_atom_in
 xor eax,1
9:
 pop r9
 pop r8
 pop rdx
 pop rdi
 ret
# EAX 1 when the RCX bytes at RSI are one of the table at RDI: each entry
# its length and its bytes, a length of 0 after the last. RDI, R8 and R9
# are used.
ins_atom_in:
 movzx r8d,byte ptr [rdi]
 test r8d,r8d
 jz 3f
 cmp r8,rcx
 jne 2f
 xor r9d,r9d
1:
 cmp r9,rcx
 je 4f
 movzx eax,byte ptr [rdi+r9+1]
 cmp al,[rsi+r9]
 jne 2f
 inc r9
 jmp 1b
2:
 lea rdi,[rdi+r8+1]
 jmp ins_atom_in
3:
 xor eax,eax
 ret
4:
 mov eax,1
 ret
# EAX 1 when the RCX bytes at RSI begin with Elixir. (a module's atom, which
# is never a keyword's key). Only EAX changes.
ins_prefixed:
 xor eax,eax
 cmp rcx,7
 jb 1f
 cmp dword ptr [rsi],0x78696c45
 jne 1f
 cmp dword ptr [rsi+3],0x2e726978
 jne 1f
 mov eax,1
1:
 ret
# EAX 1 when what follows Elixir. in the RCX bytes at RSI is an alias:
# names that begin with a capital letter and hold letters, digits and _,
# with a dot between two. R8 and R9 are used.
ins_atom_alias:
 mov r8d,7
1:
 cmp r8,rcx
 jae 8f
 movzx eax,byte ptr [rsi+r8]
 sub eax,65
 cmp eax,25
 ja 8f
 inc r8
2:
 cmp r8,rcx
 jae 7f
 movzx eax,byte ptr [rsi+r8]
 cmp eax,46
 jne 3f
 inc r8
 jmp 1b
3:
 mov r9d,eax
 or r9d,32
 sub r9d,97
 cmp r9d,25
 jbe 4f
 mov r9d,eax
 sub r9d,48
 cmp r9d,9
 jbe 4f
 cmp eax,95
 jne 8f
4:
 inc r8
 jmp 2b
7:
 mov eax,1
 ret
8:
 xor eax,eax
 ret
# EAX 1 when the RCX bytes at RSI are written after a colon as they are,
# as Elixir's tokenizer of identifiers (String.Tokenizer) and
# Macro.classify_atom after it decide: a letter or _, then letters, digits,
# _ and @, and a ? or ! only as the last. One that begins with a capital,
# or holds an @, is an atom Elixir does not call by its name, and is written
# as it is too. Outside ASCII the characters are those of Elixir's tables
# (ins_id_ranges, spec/atom-ranges.json), and µ, taken for μ; their scripts
# (ins_id_sets) must have one in common, or else each run of them between
# two _ must, in the text in normalization form C. An identifier outside
# ASCII that is not in that form, or holds a µ, is quoted, unless it begins
# with a capital or holds an @. Only EAX changes.
#
# Flags in R11D: 1 ASCII so far, 2 an @, 4 not in normalization form C, 8
# an identifier (not a capital first); RBX the scripts in common.
ins_atom_identifier:
 push rbx
 push rcx
 push rdx
 push rsi
 push rdi
 push r8
 push r9
 push r10
 push r11
 push rbp
 test rcx,rcx
 jz ins_aid_quoted
 call ip_decode
 mov r11d,9
 mov rbx,1
 mov edx,eax
 sub edx,97
 cmp edx,25
 jbe ins_aid_next
 mov r11d,1
 mov edx,eax
 sub edx,65
 cmp edx,25
 jbe ins_aid_next
 mov r11d,9
 mov rbx,-1
 cmp eax,95
 je ins_aid_next
 cmp eax,128
 jb ins_aid_quoted
 cmp r8d,1
 je ins_aid_quoted
 mov r11d,12
 cmp eax,181
 je ins_aid_next
 call ins_id_class
 mov rbx,r9
 mov r11d,8
 cmp edx,1
 je ins_aid_next
 xor r11d,r11d
 cmp edx,2
 jne ins_aid_quoted
ins_aid_next:
 add rsi,r8
 sub rcx,r8
ins_aid_loop:
 test rcx,rcx
 jz ins_aid_whole
 call ip_decode
 cmp eax,33
 je ins_aid_last
 cmp eax,63
 je ins_aid_last
 cmp eax,64
 jne ins_aid_letter
 or r11d,2
 jmp ins_aid_next
ins_aid_letter:
 mov edx,eax
 or edx,32
 sub edx,97
 cmp edx,25
 ja ins_aid_digit
 and rbx,1
 jmp ins_aid_next
ins_aid_digit:
 cmp eax,95
 je ins_aid_next
 mov edx,eax
 sub edx,48
 cmp edx,9
 jbe ins_aid_next
 cmp eax,128
 jb ins_aid_quoted
 cmp r8d,1
 je ins_aid_quoted
 and r11d,14
 cmp eax,181
 jne ins_aid_class
 or r11d,4
 jmp ins_aid_next
ins_aid_class:
 call ins_id_class
 test edx,edx
 jz ins_aid_quoted
 and rbx,r9
 jmp ins_aid_next
# A ? or ! ends it: it is the last byte, or the atom is quoted.
ins_aid_last:
 cmp rcx,1
 jne ins_aid_quoted
ins_aid_whole:
 test r11d,1
 jnz ins_aid_plain
# Outside ASCII: the text in normalization form C, below the stack, its
# end at RBP-8 (an atom of Elixir has 255 characters at most; one of more
# than 1024 bytes is quoted). Each byte gives 1.5 code points at most
# (scripts/generate-atom-ranges.py), held in 4 bytes each.
 mov rcx,[rsp+64]
 cmp rcx,1024
 ja ins_aid_quoted
 mov rsi,[rsp+48]
 mov rax,rcx
 shl rax,3
 add rax,16
 and rax,-16
 mov rbp,rsp
 sub rsp,rax
 mov rdi,rsp
ins_nfc_decompose:
 test rcx,rcx
 jz ins_nfc_decomposed
 call ip_decode
 add rsi,r8
 sub rcx,r8
 cmp eax,181
 jne ins_nfc_decompose_one
 mov eax,956
ins_nfc_decompose_one:
 call ins_decompose
 jmp ins_nfc_decompose
# The canonical order: a combining mark goes before those of a greater
# class that precede it, back to the character of class 0 before them.
ins_nfc_decomposed:
 mov [rbp-8],rdi
 mov rsi,rsp
 lea rdi,[rsi+4]
ins_nfc_order:
 cmp rdi,[rbp-8]
 jae ins_nfc_ordered
 mov eax,[rdi]
 call ins_ccc
 test edx,edx
 jz ins_nfc_order_next
 mov ecx,edx
 mov eax,[rdi-4]
 call ins_ccc
 cmp edx,ecx
 jbe ins_nfc_order_next
 mov eax,[rdi]
 mov edx,[rdi-4]
 mov [rdi-4],eax
 mov [rdi],edx
 sub rdi,4
 cmp rdi,rsi
 ja ins_nfc_order
ins_nfc_order_next:
 add rdi,4
 jmp ins_nfc_order
# Composed again, in place, as Unicode's algorithm does: each character
# that is not blocked from the last starter (by one of class 0, or of a
# class not below its own, between them) and makes a primary composite
# with it takes the starter's place. R9 the starter, or 0 before there is
# one; R10D the class of the last character kept, 256 when the first is
# not a starter; RCX what is read, RDI where it is written.
ins_nfc_ordered:
 mov eax,[rsi]
 call ins_ccc
 mov r9,rsi
 xor r10d,r10d
 test edx,edx
 jz ins_nfc_first
 xor r9d,r9d
 mov r10d,256
ins_nfc_first:
 lea rdi,[rsi+4]
 lea rcx,[rsi+4]
ins_nfc_compose:
 cmp rcx,[rbp-8]
 jae ins_nfc_composed
 mov eax,[rcx]
 call ins_ccc
 test r9,r9
 jz ins_nfc_keep
 cmp r10d,edx
 jb ins_nfc_try
 test r10d,r10d
 jnz ins_nfc_keep
ins_nfc_try:
 push rdx
 mov edx,eax
 mov eax,[r9]
 call ins_compose
 pop rdx
 test eax,eax
 jz ins_nfc_reread
 mov [r9],eax
 add rcx,4
 jmp ins_nfc_compose
ins_nfc_reread:
 mov eax,[rcx]
ins_nfc_keep:
 test edx,edx
 jnz ins_nfc_kept
 mov r9,rdi
ins_nfc_kept:
 mov r10d,edx
 mov [rdi],eax
 add rdi,4
 add rcx,4
 jmp ins_nfc_compose
# The same as the text (µ taken for μ), or not in normalization form C.
ins_nfc_composed:
 mov [rbp-8],rdi
 mov rsi,[rbp+48]
 mov rcx,[rbp+64]
 mov rdi,rsp
ins_nfc_compare:
 test rcx,rcx
 jz ins_nfc_compared
 call ip_decode
 add rsi,r8
 sub rcx,r8
 cmp eax,181
 jne ins_nfc_compare_one
 mov eax,956
ins_nfc_compare_one:
 cmp rdi,[rbp-8]
 jae ins_nfc_differs
 cmp eax,[rdi]
 jne ins_nfc_differs
 add rdi,4
 jmp ins_nfc_compare
ins_nfc_compared:
 cmp rdi,[rbp-8]
 je ins_nfc_scripts
ins_nfc_differs:
 or r11d,4
# No script in common: each run between two _ of the composed text must
# have one (ASCII letters are Latin, other characters out of the tables in
# every script).
ins_nfc_scripts:
 test rbx,rbx
 jnz ins_nfc_done
 mov rdi,rsp
 mov rbx,-1
ins_chunk:
 cmp rdi,[rbp-8]
 jae ins_chunk_end
 mov eax,[rdi]
 add rdi,4
 cmp eax,95
 jne ins_chunk_scripts
 test rbx,rbx
 jz ins_nfc_quoted
 mov rbx,-1
 jmp ins_chunk
ins_chunk_scripts:
 mov r9d,1
 mov edx,eax
 or edx,32
 sub edx,97
 cmp edx,25
 jbe ins_chunk_and
 mov r9,-1
 cmp eax,128
 jb ins_chunk_and
 call ins_id_class
 test edx,edx
 jnz ins_chunk_and
 mov r9,-1
ins_chunk_and:
 and rbx,r9
 jmp ins_chunk
ins_chunk_end:
 test rbx,rbx
 jz ins_nfc_quoted
ins_nfc_done:
 mov rsp,rbp
 test r11d,8
 jz ins_aid_plain
 test r11d,2
 jnz ins_aid_plain
 test r11d,4
 jnz ins_aid_quoted
ins_aid_plain:
 mov eax,1
 jmp ins_aid_done
ins_nfc_quoted:
 mov rsp,rbp
ins_aid_quoted:
 xor eax,eax
ins_aid_done:
 pop rbp
 pop r11
 pop r10
 pop r9
 pop r8
 pop rdi
 pop rsi
 pop rdx
 pop rcx
 pop rbx
 ret
# The canonical decomposition of the character EAX written at RDI, 4 bytes
# a code point, and RDI after it: a Hangul syllable's as Unicode computes
# it, any other's by the composites of ins_composites, the first of each pair
# taken apart again. EAX, EDX and R9 change.
ins_decompose:
 push rcx
 push r10
 mov ecx,eax
 sub ecx,44032
 cmp ecx,11172
 jae ins_decompose_pairs
 mov eax,ecx
 xor edx,edx
 mov r9d,588
 div r9d
 add eax,4352
 mov [rdi],eax
 mov eax,edx
 xor edx,edx
 mov r9d,28
 div r9d
 add eax,4449
 mov [rdi+4],eax
 add rdi,8
 test edx,edx
 jz ins_decompose_done
 add edx,4519
 mov [rdi],edx
 add rdi,4
 jmp ins_decompose_done
ins_decompose_pairs:
 xor r10d,r10d
ins_decompose_more:
 call ins_pair_of
 test edx,edx
 jz ins_decompose_first
 push r9
 inc r10d
 mov eax,edx
 jmp ins_decompose_more
ins_decompose_first:
 mov [rdi],eax
 add rdi,4
ins_decompose_seconds:
 test r10d,r10d
 jz ins_decompose_done
 pop r9
 mov [rdi],r9d
 add rdi,4
 dec r10d
 jmp ins_decompose_seconds
ins_decompose_done:
 pop r10
 pop rcx
 ret
# EAX the primary composite of the characters EAX and EDX, or 0: a Hangul
# syllable as Unicode computes it, any other from ins_composites. Only EAX
# changes.
ins_compose:
 push rcx
 push rdi
 push r9
 push r10
 mov ecx,eax
 sub ecx,4352
 cmp ecx,19
 jae ins_compose_lv
 mov r9d,edx
 sub r9d,4449
 cmp r9d,21
 jae ins_compose_none
 imul ecx,ecx,21
 add ecx,r9d
 imul ecx,ecx,28
 lea eax,[rcx+44032]
 jmp ins_compose_done
ins_compose_lv:
 mov ecx,eax
 sub ecx,44032
 cmp ecx,11172
 jae ins_compose_pairs
 push rax
 push rdx
 mov eax,ecx
 xor edx,edx
 mov r9d,28
 div r9d
 mov r10d,edx
 pop rdx
 pop rax
 test r10d,r10d
 jnz ins_compose_none
 mov r9d,edx
 sub r9d,4520
 cmp r9d,27
 jae ins_compose_none
 lea eax,[rax+r9+1]
 jmp ins_compose_done
ins_compose_pairs:
 mov ecx,edx
 shl rcx,21
 or rcx,rax
 lea r9,[rip+ins_composites]
 mov r10d,[rip+ins_pair_count]
 test r10d,r10d
 jz ins_compose_none
ins_compose_scan:
 mov rdi,[r9]
 shr rdi,21
 cmp rdi,rcx
 je ins_compose_found
 add r9,8
 dec r10d
 jnz ins_compose_scan
ins_compose_none:
 xor eax,eax
 jmp ins_compose_done
ins_compose_found:
 mov eax,[r9]
 and eax,2097151
ins_compose_done:
 pop r10
 pop r9
 pop rdi
 pop rcx
 ret
# EDX and R9D the two characters the primary composite EAX is made of, or
# EDX 0: a binary search of ins_composites, eight bytes each, composite21 |
# first21 << 21 | second21 << 42, in the order of the composites.
ins_pair_of:
 push rcx
 push rdi
 push r8
 push r10
 lea rdi,[rip+ins_composites]
 xor r8d,r8d
 mov r10d,[rip+ins_pair_count]
ins_pair_search:
 cmp r8d,r10d
 jae ins_pair_none
 lea ecx,[r8+r10]
 shr ecx,1
 mov rdx,rcx
 shl rdx,3
 mov rdx,[rdi+rdx]
 mov r9d,edx
 and r9d,2097151
 cmp eax,r9d
 jb ins_pair_smaller
 ja ins_pair_bigger
 mov r9,rdx
 shr r9,42
 shr rdx,21
 and edx,2097151
 jmp ins_pair_done
ins_pair_smaller:
 mov r10d,ecx
 jmp ins_pair_search
ins_pair_bigger:
 lea r8d,[rcx+1]
 jmp ins_pair_search
ins_pair_none:
 xor edx,edx
ins_pair_done:
 pop r10
 pop r8
 pop rdi
 pop rcx
 ret
# EDX the canonical combining class of the character EAX: ins_ccc_ranges,
# eight bytes each, the first code point and last << 8 | class, in order.
# Only EDX changes.
ins_ccc:
 push rcx
 push r9
 push r10
 lea r9,[rip+ins_ccc_ranges]
 mov r10d,[rip+ins_ccc_count]
 test r10d,r10d
 jz ins_ccc_none
ins_ccc_loop:
 mov edx,[r9]
 cmp eax,edx
 jb ins_ccc_none
 mov edx,[r9+4]
 mov ecx,edx
 shr ecx,8
 cmp eax,ecx
 jbe ins_ccc_found
 add r9,8
 dec r10d
 jnz ins_ccc_loop
ins_ccc_none:
 xor edx,edx
 jmp ins_ccc_done
ins_ccc_found:
 and edx,255
ins_ccc_done:
 pop r10
 pop r9
 pop rcx
 ret
# EDX what the character EAX is in Elixir's tables of identifiers (1 it may
# begin one, 2 a capital that may, 3 it may only follow one, 0 none of
# these) and R9 its scripts, a set of ins_id_sets: a binary search of
# ins_id_ranges, six bytes each, first21 | (last-first)15 << 21 | class2 <<
# 36 | set6 << 38, in order. Only EDX and R9 change.
ins_id_class:
 push rcx
 push rdi
 push r8
 push r10
 push rbp
 lea rbp,[rip+ins_id_ranges]
 xor r8d,r8d
 mov r10d,[rip+ins_id_count]
ins_id_search:
 cmp r8d,r10d
 jae ins_id_none
 lea edi,[r8+r10]
 shr edi,1
 lea rcx,[rdi+rdi*2]
 add rcx,rcx
 mov rdx,[rbp+rcx]
 mov ecx,edx
 and ecx,2097151
 cmp eax,ecx
 jb ins_id_smaller
 mov r9,rdx
 shr r9,21
 and r9d,32767
 add ecx,r9d
 cmp eax,ecx
 ja ins_id_bigger
 shr rdx,36
 mov r9d,edx
 shr r9d,2
 and r9d,63
 shl r9d,3
 lea rcx,[rip+ins_id_sets]
 mov r9,[rcx+r9]
 and edx,3
 jmp ins_id_done
ins_id_smaller:
 mov r10d,edi
 jmp ins_id_search
ins_id_bigger:
 lea r8d,[rdi+1]
 jmp ins_id_search
ins_id_none:
 xor edx,edx
 xor r9d,r9d
ins_id_done:
 pop rbp
 pop r10
 pop r8
 pop rdi
 pop rcx
 ret
# What the value RDI is to Elixir, by the node at RSI, whose references are
# counted from RBX: past references, the types that type variables stand
# for, values that may be nil and the variants of a union that hold a value
# alone. EAX is the tag of the node it is written by, 255 for nil; RDI is
# then the value, RSI the node, RDX what its tag needs and RBX what its
# references are counted from. Of a union whose variants are tags (its name
# is ":") EAX is 14 and R8 the variant's body (ins_sum_record); any other sum
# type is 14 with R8 0. R9 and R10 are used.
ins_see:
 movzx eax,byte ptr [rsi+2]
 lea rdx,[rsi+3]
 cmp word ptr [rsi],0
 jne 1f
 lea rdx,[rsi+7]
1:
 cmp eax,4
 je 3f
 cmp eax,6
 je 8f
 cmp eax,14
 jb 2f
 je 4f
 cmp eax,20
 je 6f
 cmp eax,34
 je 3f
 cmp eax,35
 je 7f
2:
 ret
3:
 cmp rdi,0x400000
 je 9f
 test rdi,rdi
 jz 9f
 mov rdi,[rdi+8]
 mov rsi,rdx
 jmp ins_see
4:
 mov r9,[rdi+8]
 test r9,r9
 js 9f
 cmp word ptr [rdx],14849
 jne 5f
 lea r8,[rdx+2]
 call ins_sum_record
 mov r8,rax
 mov eax,14
 cmp byte ptr [r8],0
 jne 2b
 lea rsi,[r8+2]
 mov rdi,[rdi+16]
 jmp ins_see
5:
# The library's JSON, whose first variant is null and any other the value it
# holds (ins_json), and its BigInt, whose first is an integer (ins_bigint).
 cmp dword ptr [rdx],0x4f534a04
 jne 5f
 cmp byte ptr [rdx+4],78
 jne 5f
 test r9,r9
 jz 9f
 lea r8,[rdx+5]
 call ins_sum_record
 movzx r9d,byte ptr [rax]
 lea rsi,[rax+r9+2]
 mov rdi,[rdi+16]
 jmp ins_see
5:
 xor r8d,r8d
 test r9,r9
 jnz 2b
 cmp dword ptr [rdx],0x67694206
 jne 2b
 cmp dword ptr [rdx+3],0x746e4967
 jne 2b
 mov rdi,[rdi+16]
 xor eax,eax
 ret
6:
 movzx eax,word ptr [rdx]
 cmp byte ptr [rsi],7
 jne 1f
 mov eax,[rdx]
1:
 lea rsi,[rbx+rax]
 jmp ins_see
7:
 mov rsi,[rsi+8]
 mov rbx,rsi
 jmp ins_see
8:
 cmp qword ptr [rdi],-1
 jne 2b
9:
 mov eax,255
 ret
# EAX 1 when the value RDI, by the node at RSI (ins_see), is an atom that is
# no module's, which Elixir takes for the key of a keyword list, and 2 when it
# is nil, true or false, which are atoms too, or the tag of a result
# (ins_pair), whose text here has ": " behind it; 0 for any other. Its text
# is then the RCX bytes at RSI. RAX, RDX, RDI, RBX and R8 to R10 are used.
ins_key_of:
 call ins_see
 cmp eax,22
 je 1f
 cmp eax,3
 je ins_truth
 cmp eax,14
 je 3f
 cmp eax,255
 jne 9f
 lea rsi,[rip+ins_nil]
 mov ecx,3
 mov eax,2
 ret
1:
 mov rcx,[rdi]
 lea rsi,[rdi+8]
 jmp 5f
ins_truth:
 lea rsi,[rip+ins_true]
 mov ecx,4
 mov eax,2
 test rdi,rdi
 jnz 6f
 lea rsi,[rip+ins_false]
 mov ecx,5
 ret
3:
 test r8,r8
 jz 9f
 mov rsi,r8
 call ins_count
 cmp byte ptr [rsi+rcx],0
 jne 9f
5:
 call ins_prefixed
 xor eax,1
6:
 ret
9:
 xor eax,eax
 ret
# EAX 1 or 2 when the value RDI, by the node at RSI (ins_see), is a pair that
# a keyword list may hold, two values of which the first is such an atom
# (ins_key_of), and 0 for any other: a tuple, a result's {:ok, value} or
# {:error, reason}, or a union's tag with one value. The key's text is then
# the RCX bytes at RSI, the value RDI and its node R9, whose references are
# counted from RBX. RAX, RDX, R8 and R10 are used.
ins_pair:
 lea rdx,[rsi+3]
 cmp byte ptr [rsi+2],5
 jne 2f
 cmp word ptr [rsi],0
 jne 1f
2:
 call ins_see
 cmp eax,5
 je 1f
 cmp eax,14
 je 3f
 cmp eax,6
 jne 9f
 mov r9,rdx
 mov rax,[rdi]
 mov rdi,[rdi+8]
 lea rsi,[rip+ins_ok_key]
 mov ecx,2
 test rax,rax
 jnz 2f
 mov rsi,r9
 call ins_next
 mov r9,rsi
 lea rsi,[rip+ins_error_key]
 mov ecx,5
2:
 mov eax,2
 ret
1:
 cmp byte ptr [rdx],2
 jne 9f
# (An atom's node, and a boolean's, is its length and its tag.)
 cmp byte ptr [rdx+3],3
 je 7f
 cmp byte ptr [rdx+3],22
 jne 1f
 lea r9,[rdx+4]
 mov rsi,[rdi+8]
 mov rdi,[rdi+16]
 mov rcx,[rsi]
 add rsi,8
 jmp 5f
1:
 push rbx
 push rdi
 lea rsi,[rdx+1]
 push rsi
 mov rdi,[rdi+8]
 call ins_key_of
 pop r9
 pop rdi
 pop rbx
 test eax,eax
 jz 9f
 mov rdi,[rdi+16]
 movzx edx,word ptr [r9]
 test edx,edx
 jnz 1f
 mov edx,[r9+3]
1:
 add r9,rdx
 ret
3:
 test r8,r8
 jz 9f
 mov rsi,r8
 call ins_count
 cmp byte ptr [rsi+rcx],1
 jne 9f
 lea r9,[rsi+rcx+1]
 mov rdi,[rdi+16]
5:
 call ins_prefixed
 xor eax,1
 ret
7:
 lea r9,[rdx+4]
 push rdi
 mov rdi,[rdi+8]
 call ins_truth
 pop rdi
 mov rdi,[rdi+16]
 ret
9:
 xor eax,eax
 ret
# The body of variant R9 of a union whose variant count is at R8: its name,
# field count and field nodes, into RAX. R9 and R10 are used.
ins_sum_record:
 mov rax,r8
 movzx r10d,byte ptr [rax]
 inc rax
 cmp r10d,255
 jne 1f
 add rax,4
1:
 test r9,r9
 jz 3f
2:
 movzx r10d,word ptr [rax]
 test r10d,r10d
 jnz 4f
 mov r10d,[rax+2]
4:
 add rax,r10
 dec r9
 jnz 2b
3:
 movzx r10d,word ptr [rax]
 add rax,2
 test r10d,r10d
 jnz 5f
 add rax,4
5:
 ret
# EAX 1 when every one of the keys of the map at RDI (as ins_tree walks it),
# by the node at RSI, is an atom that is no module's (R11 0) or a pair of a
# keyword list (R11 1: a set's elements). All but R11 to R14 and RBX are used.
ins_tree_keys:
 mov rax,[rdi]
 bt rax,62
 jc 5f
 add rdi,8
 push rsi
 push rdi
 push rax
1:
 cmp qword ptr [rsp],0
 je 8f
 mov rdi,[rsp+8]
 mov rdi,[rdi]
 mov rsi,[rsp+16]
 push rbx
 test r11,r11
 jnz 2f
 call ins_key_of
 jmp 3f
2:
 call ins_pair
3:
 pop rbx
 test eax,eax
 jz 9f
 add qword ptr [rsp+8],16
 dec qword ptr [rsp]
 jmp 1b
5:
 mov rcx,[rdi+8]
 add rdi,16
 push rsi
 push rdi
 push rcx
6:
 cmp qword ptr [rsp],0
 je 8f
 mov rdi,[rsp+8]
 mov rdi,[rdi+8]
 mov rsi,[rsp+16]
 call ins_tree_keys
 test eax,eax
 jz 9f
 add qword ptr [rsp+8],16
 dec qword ptr [rsp]
 jmp 6b
8:
 mov eax,1
9:
 add rsp,24
 ret
# A list, by its element's node at RDX. Elixir tells what it is from its
# values, whatever their type here: one of integers that are all printable
# (32 to 126, 7 to 13 and 27) is a charlist, ~c"..."; as its
# printable_limit (R14-456), only the first so many are looked at. One of
# pairs that each begin with an atom that is no module's is a keyword list,
# [a: 1]; anything else is written as items. A list holds its count, then 16
# bytes an item, the value first. R9 is the element's node where each
# integer is to be found by it (ins_see), 0 where the item is the integer.
# R11 is the node either way.
ins_list:
 push rbx
1:
 cmp byte ptr [rdx+2],35
 jne 1f
 mov rdx,[rdx+8]
 mov rbx,rdx
 jmp 1b
1:
 mov rcx,[rdi]
 test rcx,rcx
 jz ins_list_plain
 mov r11,rdx
 xor r9d,r9d
 cmp byte ptr [rdx+2],0
 je 1f
 mov r9,rdx
1:
 cmp rcx,[r14-456]
 jle 1f
 mov rcx,[r14-456]
# (With none to look at, one that begins with an integer is.)
 test rcx,rcx
 jg 1f
 mov rax,[rdi+8]
 call ins_code
 test edx,edx
 jnz ins_list_items
 jmp ins_list_chars
1:
 lea r8,[rdi+8]
2:
 mov rax,[r8]
 call ins_code
 test edx,edx
 jnz ins_list_items
 cmp rax,32
 jb 3f
 cmp rax,126
 ja ins_list_items
 jmp 4f
3:
 cmp rax,27
 je 4f
 cmp rax,7
 jb ins_list_items
 cmp rax,13
 ja ins_list_items
4:
 add r8,16
 dec rcx
 jnz 2b
# A charlist is one element of what holds it, which spent it from
# inspect's limit: its characters are not spent from it.
ins_list_chars:
 call ins_charlist
 pop rbx
 ret
ins_list_items:
 mov rdx,r11
ins_list_plain:
 push rdi
 push rdx
 mov al,91
 call ins_char
 pop rsi
 pop rdi
 mov rcx,[rdi]
 add rdi,8
 call ins_items
 pop rbx
 mov al,93
 jmp ins_char
# The integer the item RAX is, by the node at R9 (ins_see) or, where that is
# 0, RAX itself: RAX, and EDX 0; EDX 1 for an item that is no integer. Only
# RAX, RDX and R10 change.
ins_code:
 xor edx,edx
 test r9,r9
 jz 9f
 push rdi
 push rsi
 push rbx
 push r8
 push r9
 mov rdi,rax
 mov rsi,r9
 call ins_see
 xor edx,edx
 test eax,eax
 jz 1f
 mov edx,1
1:
 mov rax,rdi
 pop r9
 pop r8
 pop rbx
 pop rsi
 pop rdi
9:
 ret
# ~c"..." with Elixir's escapes: \a to \r, \e, \", \\ and \# before {.
# As Elixir's printable_limit (R14-456), only the first so many characters
# are written: a longer one ends in " ++ ... . Each integer is told by the
# node at R9 (ins_code). On the stack: the count left to write, where the
# next is, the list, and R9.
ins_charlist:
 push r9
 push rdi
 lea rax,[rdi+8]
 push rax
 mov rax,[rdi]
 cmp rax,[r14-456]
 jle 1f
 mov rax,[r14-456]
1:
 push rax
 mov al,126
 call ins_char
 mov al,99
 call ins_char
 mov al,34
 call ins_char
 cmp qword ptr [rsp],0
 jle 5f
1:
 mov rdx,[rsp+8]
 mov rax,[rdx]
 mov r9,[rsp+24]
 call ins_code
 add qword ptr [rsp+8],16
 cmp eax,7
 jb 2f
 cmp eax,13
 ja 2f
 push rax
 mov al,92
 call ins_char
 pop rax
 lea rdx,[rip+ins_escapes]
 mov al,[rdx+rax-7]
 jmp 4f
2:
 cmp eax,27
 jne 2f
 mov al,92
 call ins_char
 mov al,101
 jmp 4f
2:
 cmp eax,34
 je 3f
 cmp eax,92
 je 3f
 cmp eax,35
 jne 4f
 cmp qword ptr [rsp],1
 je 4f
 mov rdx,[rsp+8]
 mov rax,[rdx]
 call ins_code
 mov rdx,rax
 mov eax,35
 cmp rdx,123
 jne 4f
3:
 push rax
 mov al,92
 call ins_char
 pop rax
4:
 call ins_char
 dec qword ptr [rsp]
 jnz 1b
5:
 add rsp,16
 mov al,34
 call ins_char
 pop rdi
 add rsp,8
 mov rax,[rdi]
 cmp rax,[r14-456]
 jle 9f
 lea rsi,[rip+ins_more_list]
 mov ecx,7
 jmp ins_text
9:
 ret
# The RCX items of a list at RDI, 16 bytes apart, by the node at RSI: as a
# keyword list where there is one and each is a pair that may be of one
# (ins_pair), otherwise each as itself.
ins_items:
 test rcx,rcx
 jz 9f
 push rdi
 push rcx
 push rsi
 mov r11,rdi
# Of tuples of two whose first is a boolean each is one, and of those whose
# first is an atom each that is no module's; so is each result, but one that
# holds none (a value never given).
 cmp byte ptr [rsi+2],6
 je 4f
 cmp word ptr [rsi],0
 je 1f
 cmp byte ptr [rsi+2],5
 jne 1f
 cmp byte ptr [rsi+3],2
 jne 1f
 cmp byte ptr [rsi+6],3
 je 2f
 cmp byte ptr [rsi+6],22
 jne 1f
 mov rdx,rcx
3:
 mov rsi,[r11]
 mov rsi,[rsi+8]
 mov rcx,[rsi]
 add rsi,8
 call ins_prefixed
 test eax,eax
 jnz 8f
 add r11,16
 dec rdx
 jnz 3b
 jmp 2f
4:
 mov rax,[r11]
 cmp qword ptr [rax],-1
 je 8f
 add r11,16
 dec rcx
 jnz 4b
 jmp 2f
1:
 mov rdi,[r11]
 mov rsi,[rsp]
 push rcx
 push rbx
 call ins_pair
 pop rbx
 pop rcx
 test eax,eax
 jz 8f
 add r11,16
 dec rcx
 jnz 1b
2:
 call ins_spend
 test eax,eax
 jz 7f
 mov rdi,[rsp+16]
 mov rdi,[rdi]
 mov rsi,[rsp]
 push rbx
 call ins_pair
 push rdi
 push r9
 call ins_key
 pop rsi
 pop rdi
 call ins
 pop rbx
 add qword ptr [rsp+16],16
 dec qword ptr [rsp+8]
 jz 7f
 call ins_comma_text
 jmp 2b
7:
 add rsp,24
9:
 ret
8:
 pop rsi
 pop rcx
 pop rdi
 xor r8d,r8d
 jmp ins_pairs
ins_tuple:
 push rdi
 push rdx
 mov al,123
 call ins_char
 pop rsi
 pop rdi
 call ins_count
 mov rcx,[rdi]
 add rdi,8
 mov r8d,1
 call ins_seq
 mov al,125
 jmp ins_char
ins_map:
 push rdi
 push rdx
 mov al,37
 call ins_char
 mov al,123
 call ins_char
 pop rsi
 pop rdi
 push qword ptr [r14-496]
 mov qword ptr [r14-496],0
# A map whose keys are all atoms, none a module's, is written as Elixir writes
# it, %{a: 1} (EDX 2), whatever their type here: nil, true and false are
# atoms too.
 push rdi
 push rsi
 xor r11d,r11d
 call ins_tree_keys
 pop rsi
 pop rdi
 lea edx,[rax+1]
 call ins_tree
 pop qword ptr [r14-496]
 mov al,125
 jmp ins_char
# A set: MapSet.new([...]) around the keys of its map, by the node at RDX,
# which are written as a list's items are: a keyword list's pairs (EDX 3)
# where each is one.
ins_set:
 push rdi
 push rdx
 lea rsi,[rip+ins_mapset]
 mov ecx,12
 call ins_text
 pop rsi
 pop rdi
 push qword ptr [r14-496]
 mov qword ptr [r14-496],0
 push rdi
 push rsi
 mov r11d,1
 call ins_tree_keys
 pop rsi
 pop rdi
 lea edx,[rax+rax*2]
 call ins_tree
 pop qword ptr [r14-496]
 mov al,93
 call ins_char
 jmp ins_close
# The entries of the map at RDI in the order of their keys, by the node at
# RSI (the value's follows it): key => value with EDX 1, key: value with 2,
# the key alone with 0, and with 3 the key alone as a keyword list's pair. A
# map is a leaf, its count and its keys and values, or with bit 62 of its
# first word a branch: the count of its children at +8 and, 16 bytes each
# from +16, a key and a child (spec/memory-x86_64.s). The word at R14-496
# counts the entries written, for the commas between them.
ins_tree:
 mov rax,[rdi]
 bt rax,62
 jc 5f
 test rax,rax
 jz 9f
 add rdi,8
 push rdi
 push rax
 push rsi
 push rdx
1:
 cmp qword ptr [r14-496],0
 jl ins_tree_cut
 je 2f
 call ins_comma_text
2:
 call ins_spend
 test eax,eax
 jnz ins_tree_entry
# With none of the limit left, ... was written: the count says so to every
# leaf after this one.
 mov qword ptr [r14-496],-1
ins_tree_cut:
 add rsp,32
 ret
ins_tree_entry:
 inc qword ptr [r14-496]
 mov rdi,[rsp+24]
 mov rdi,[rdi]
 mov rsi,[rsp+8]
 cmp qword ptr [rsp],2
 jb ins_tree_arrow
 ja ins_tree_pair
 push rbx
 call ins_key_of
 call ins_key
 pop rbx
 jmp ins_tree_value
ins_tree_pair:
 push rbx
 call ins_pair
 push rdi
 push r9
 call ins_key
 pop rsi
 pop rdi
 call ins
 pop rbx
 jmp 3f
ins_tree_arrow:
 call ins
 cmp qword ptr [rsp],0
 je 3f
 lea rsi,[rip+ins_arrow]
 mov ecx,4
 call ins_text
ins_tree_value:
 mov rdi,[rsp+24]
 mov rdi,[rdi+8]
 mov rsi,[rsp+8]
 call ins_next
 call ins
3:
 add qword ptr [rsp+24],16
 dec qword ptr [rsp+16]
 jnz 1b
 add rsp,32
9:
 ret
5:
 mov rcx,[rdi+8]
 add rdi,16
 push rdi
 push rcx
 push rsi
 push rdx
6:
 mov rdi,[rsp+24]
 mov rdi,[rdi+8]
 mov rsi,[rsp+8]
 mov rdx,[rsp]
 call ins_tree
 add qword ptr [rsp+24],16
 dec qword ptr [rsp+16]
 jnz 6b
 add rsp,32
 ret
ins_struct:
# A name that starts with # is the whole text: #fileHandle<>. (Behind a
# length of 255 stand 32 bits and no name yet.)
 cmp byte ptr [rdx],255
 je 0f
 cmp byte ptr [rdx+1],35
 jne 0f
 mov rsi,rdx
 call ins_count
 jmp ins_text
0:
# A requirement of the library is written as the call that makes it,
# Version.parse_requirement!("~> 1.2"), its source as it stands.
 cmp byte ptr [rdx],19
 jne 7f
 push rdi
 push rdx
 lea rsi,[rdx+1]
 lea rdi,[rip+ins_requirement_name]
 mov ecx,19
 repe cmpsb
 pop rdx
 pop rdi
 je ins_requirement
7:
# A range of dates is written as the call that makes it, as Elixir writes
# it: Date.range(~D[2024-01-01], ~D[2024-01-03]), with a step that is not 1
# after them.
 cmp byte ptr [rdx],10
 jne 7f
 cmp dword ptr [rdx+1],0x65746144
 jne 7f
 cmp dword ptr [rdx+5],0x6e61522e
 jne 7f
 cmp word ptr [rdx+9],0x6567
 je ins_date_range
7:
# The fields Elixir leaves out of a library struct, a bit each by the
# field's index: a URI's authority that is nil (URI.parse keeps the raw
# authority; URI.new and a relative path have none), a Version's pre that
# is empty and its build that is nil. A field left out spends neither the
# limit nor a comma.
 xor eax,eax
 cmp dword ptr [rdx],0x49525503
 jne 2f
 cmp byte ptr [rdx+4],8
 jne 4f
 mov rcx,[rdi+16]
 test rcx,rcx
 jz 3f
 cmp rcx,0x400000
 jne 4f
3:
 mov eax,2
 jmp 4f
2:
 cmp dword ptr [rdx],0x72655607
 jne 4f
 cmp dword ptr [rdx+4],0x6e6f6973
 jne 4f
 cmp byte ptr [rdx+8],5
 jne 4f
 mov rcx,[rdi+32]
 mov rcx,[rcx]
 test rcx,rcx
 jnz 5f
 mov eax,8
5:
 mov rcx,[rdi+40]
 test rcx,rcx
 jz 6f
 cmp rcx,0x400000
 jne 4f
6:
 add eax,16
4:
# On the stack from here: the fields' names and nodes, the count left,
# where the next field is, whether one was written, and the mask.
 push rax
 xor eax,eax
 push rax
 push rdi
 push rdx
 mov al,37
 call ins_char
 mov rsi,[rsp]
 call ins_count
 call ins_text
 mov [rsp],rsi
 mov al,123
 call ins_char
 pop rsi
 pop rdi
 call ins_count
 add rdi,8
 test ecx,ecx
 jz 9f
 push rdi
 push rcx
 push rsi
1:
 mov rax,[rsp+32]
 mov rcx,rax
 shr rcx,1
 mov [rsp+32],rcx
 and eax,1
 test eax,eax
 jz 4f
 mov rsi,[rsp]
 call ins_count
 add rsi,rcx
 call ins_next
 mov [rsp],rsi
 jmp 7f
4:
 cmp qword ptr [rsp+24],0
 je 5f
 call ins_comma_text
5:
 mov eax,1
 mov [rsp+24],rax
 call ins_spend
 test eax,eax
 jz 8f
 mov rsi,[rsp]
 call ins_count
 call ins_text
 mov [rsp],rsi
 call ins_colon_text
 mov rdi,[rsp+16]
 mov rdi,[rdi]
 mov rsi,[rsp]
 call ins
 mov rsi,[rsp]
 call ins_next
 mov [rsp],rsi
7:
 add qword ptr [rsp+16],8
 dec qword ptr [rsp+8]
 jnz 1b
8:
 add rsp,24
9:
 add rsp,16
 mov al,125
 jmp ins_char
ins_requirement:
 push rdi
 lea rsi,[rip+ins_requirement_call]
 mov ecx,28
 call ins_text
 pop rdi
 mov rsi,[rdi+8]
 mov rcx,[rsi]
 add rsi,8
 call ins_text
 lea rsi,[rip+ins_requirement_end]
 mov ecx,2
 jmp ins_text
# Its first and last dates are its first two fields, of one node, and its
# step the third.
ins_date_range:
 push rdi
 lea rsi,[rdx+11]
 call ins_count
 call ins_count
 add rsi,rcx
 push rsi
 lea rsi,[rip+ins_date_range_call]
 mov ecx,11
 call ins_text
 mov rdi,[rsp+8]
 mov rdi,[rdi+8]
 mov rsi,[rsp]
 call ins
 call ins_comma_text
 mov rdi,[rsp+8]
 mov rdi,[rdi+16]
 mov rsi,[rsp]
 call ins
 pop rsi
 pop rdi
 mov rdi,[rdi+24]
 cmp rdi,1
 je 1f
 push rdi
 call ins_comma_text
 pop rdi
 call ins_int
1:
 mov al,41
 jmp ins_char
# The library's Duration (37) as Elixir writes it: %Duration{hour: 2}, of
# its seven whole amounts after the struct's count only those that are not
# zero, then the microseconds, the address of the pair {value, precision},
# unless both are 0: %Duration{microsecond: {5, 3}}.
# Each amount written spends the limit as a
# field does, and the pair's two numbers as a tuple's.
ins_duration:
 add rdi,8
 push rdi
 lea rsi,[rip+ins_duration_name]
 mov ecx,10
 call ins_text
 lea rax,[rip+ins_duration_names]
 push rax
 xor eax,eax
 push rax
 mov eax,7
 push rax
1:
 mov rsi,[rsp+16]
 movzx ecx,byte ptr [rsi]
 inc rsi
 mov rdi,[rsp+24]
 mov rdi,[rdi]
 test rdi,rdi
 jnz 2f
 add rsi,rcx
 mov [rsp+16],rsi
 jmp 4f
2:
 push rsi
 push rcx
 cmp qword ptr [rsp+24],0
 je 3f
 call ins_comma_text
3:
 mov eax,1
 mov [rsp+24],rax
 call ins_spend
 pop rcx
 pop rsi
 test eax,eax
 jz 8f
 call ins_text
 mov [rsp+16],rsi
 call ins_colon_text
 mov rdi,[rsp+24]
 mov rdi,[rdi]
 call ins_int
4:
 add qword ptr [rsp+24],8
 dec qword ptr [rsp]
 jnz 1b
 mov rdi,[rsp+24]
 mov rdi,[rdi]
 mov rax,[rdi+8]
 or rax,[rdi+16]
 jz 8f
 cmp qword ptr [rsp+8],0
 je 5f
 call ins_comma_text
5:
 call ins_spend
 test eax,eax
 jz 8f
 mov rsi,[rsp+16]
 movzx ecx,byte ptr [rsi]
 inc rsi
 call ins_text
 call ins_colon_text
 mov al,123
 call ins_char
 call ins_spend
 test eax,eax
 jz 6f
 mov rdi,[rsp+24]
 mov rdi,[rdi]
 mov rdi,[rdi+8]
 call ins_int
 call ins_comma_text
 call ins_spend
 test eax,eax
 jz 6f
 mov rdi,[rsp+24]
 mov rdi,[rdi]
 mov rdi,[rdi+16]
 call ins_int
6:
 mov al,125
 call ins_char
8:
 add rsp,32
 mov al,125
 jmp ins_char
ins_sum:
# A sum value whose variant is -1 is the one a receive that ran out of time
# leaves (the pinned runtime's nil; zf_zero).
 cmp qword ptr [rdi+8],-1
 jne 1f
ins_absent:
 lea rsi,[rip+ins_nil]
 mov ecx,3
 jmp ins_text
1:
 push rdi
 push rdx
 mov rsi,rdx
 call ins_count
# The library's BigInt, by its name (no type of a program has a library
# module's name), is written as the integer it is.
 cmp ecx,6
 jne 7f
 cmp dword ptr [rsi],0x49676942
 jne 7f
 movzx eax,word ptr [rsi+4]
 cmp eax,0x746e
 jne 7f
 pop rdx
 pop rdi
 jmp ins_bigint
7:
# A union declared with @type, whose name here is ":", has its variants
# written without a type's name, and so have step, named so too, and JSON
# (ins_json).
 cmp ecx,4
 jne 6f
 cmp dword ptr [rsi],0x4e4f534a
 je 3f
6:
 cmp ecx,1
 jne 5f
 cmp byte ptr [rsi],58
 je 3f
5:
 call ins_text
 mov al,46
 call ins_char
3:
 mov rsi,[rsp]
 call ins_count
 add rsi,rcx
 call ins_count
 mov rdi,[rsp+8]
 mov rcx,[rdi+8]
1:
 movzx eax,word ptr [rsi]
 test rcx,rcx
 jz 2f
 test eax,eax
 jnz 4f
 mov eax,[rsi+2]
4:
 add rsi,rax
 dec rcx
 jmp 1b
2:
 add rsi,2
 test eax,eax
 jnz 4f
 add rsi,4
4:
# A variant of a union declared with @type is :tag, or {:tag, values}.
# A value of the library's JSON type is the term Elixir's JSON.decode gives.
 mov rax,[rsp]
 cmp byte ptr [rax],4
 jne 6f
 cmp dword ptr [rax+1],0x4e4f534a
 je ins_json
6:
 movzx eax,word ptr [rax]
 cmp eax,14849
 je ins_tagged
 call ins_count
 call ins_text
 pop rdx
 pop rdi
 call ins_count
 test ecx,ecx
 jz 9f
 push rdi
 push rsi
 push rcx
 mov al,40
 call ins_char
 pop rcx
 pop rsi
 pop rdi
 add rdi,16
 mov r8d,1
 call ins_seq
 jmp ins_close
9:
 ret
ins_tagged:
 cmp byte ptr [rsi],0
 je ins_alone
 push rsi
 call ins_count
 cmp byte ptr [rsi+rcx],0
 je 1f
 mov al,123
 call ins_char
 call ins_spend
 test eax,eax
 jnz 1f
 add rsp,24
 jmp ins_brace
# The tag is an atom, which counts toward the limit as an element.
1:
 pop rsi
 call ins_count
 push rsi
 push rcx
 call ins_atom_text
 pop rcx
 pop rsi
 add rsi,rcx
 pop rdx
 pop rdi
 call ins_count
 test ecx,ecx
 jz 9f
 push rdi
 push rsi
 push rcx
 call ins_comma_text
 pop rcx
 pop rsi
 pop rdi
 add rdi,16
 mov r8d,1
 call ins_seq
 mov al,125
 jmp ins_char
9:
 ret
# RSI past the node it is at. RAX is used.
ins_next:
 movzx eax,word ptr [rsi]
 test eax,eax
 jnz 1f
 mov eax,[rsi+3]
1:
 add rsi,rax
 ret
# A count or the length of a name at RSI, into ECX: one byte, or the byte
# 255 and 32 bits. RSI moves past it.
# A variant that holds a value of a type of its union, whose name is empty,
# is that value alone.
ins_alone:
 inc rsi
 pop rdx
 pop rdi
 call ins_count
 mov rdi,[rdi+16]
 jmp ins
# JSON's first variant, null, is nil; any other is the value it holds,
# behind the variant's name, written as that value is, so that it counts
# toward a limit only as the value does. RDI is the value, RSI the
# variant's name.
ins_json:
 pop rdx
 cmp qword ptr [rdi+8],0
 jne 1f
 pop rdi
 jmp ins_absent
1:
 call ins_count
 add rsi,rcx
 pop rdi
 call ins_count
 mov rdi,[rdi+16]
 jmp ins
ins_count:
 movzx ecx,byte ptr [rsi]
 inc rsi
 cmp ecx,255
 jne 1f
 mov ecx,[rsi]
 add rsi,4
1:
 ret
# A process of the library (node 36) is written as Elixir writes a pid,
# #PID<0.N.0>, N its number (the word at 40 of its record). The node's byte
# says where the record is from the handle's first field: 0 that field, 1 a
# server's block (its process, or its supervisor's while it has one), 2 the
# first word of a supervisor's block.
ins_process:
# A handle that is nil (what a receive that ran out of time leaves) has no
# process: #PID<>.
 cmp rdi,4194304
 je 5f
 movzx eax,byte ptr [rdx]
 mov rdi,[rdi+8]
 cmp eax,1
 jne 1f
 mov rax,[rdi+8]
 test rax,rax
 jz 2f
 mov rdi,[rax]
 jmp 3f
2:
 mov rdi,[rdi]
 jmp 3f
1:
 cmp eax,2
 jne 3f
 mov rdi,[rdi]
3:
 test rdi,rdi
 jz 5f
 push rdi
 lea rsi,[rip+ins_pid]
 mov ecx,7
 call ins_text
 pop rdi
 mov rdi,[rdi+40]
 call ins_int
 lea rsi,[rip+ins_pid_end]
 mov ecx,3
 jmp ins_text
5:
 lea rsi,[rip+ins_pid]
 mov ecx,5
 call ins_text
 mov al,62
 jmp ins_char
ins_pid: .ascii "#PID<0."
ins_pid_end: .ascii ".0>"
ins_function: .ascii "#Function<>"
ins_mapset: .ascii "MapSet.new(["
ins_true: .ascii "true: "
ins_false: .ascii "false: "
ins_nil: .ascii "nil: "
ins_ok: .ascii ":ok, "
ins_error: .ascii ":error, "
ins_ok_key: .ascii "ok: "
ins_error_key: .ascii "error: "
ins_more_list: .ascii " ++ ..."
ins_escapes: .ascii "abtnvfr"
ins_arrow: .ascii " => "
ins_elixir_dot: .ascii "Elixir."
ins_atom_bare:
 .byte 3, 110, 105, 108
 .byte 4, 116, 114, 117, 101
 .byte 5, 102, 97, 108, 115, 101
 .byte 0
ins_atom_elixir:
 .byte 6, 69, 108, 105, 120, 105, 114
 .byte 0
ins_atom_operators:
 .byte 1, 64
 .byte 1, 38
 .byte 1, 33
 .byte 1, 94
 .byte 1, 43
 .byte 1, 45
 .byte 2, 124, 124
 .byte 3, 124, 124, 124
 .byte 2, 38, 38
 .byte 3, 38, 38, 38
 .byte 2, 61, 61
 .byte 2, 33, 61
 .byte 2, 61, 126
 .byte 3, 61, 61, 61
 .byte 3, 33, 61, 61
 .byte 1, 60
 .byte 1, 62
 .byte 2, 60, 61
 .byte 2, 62, 61
 .byte 2, 124, 62
 .byte 3, 60, 60, 60
 .byte 3, 62, 62, 62
 .byte 3, 60, 60, 126
 .byte 3, 126, 62, 62
 .byte 2, 60, 126
 .byte 2, 126, 62
 .byte 3, 60, 126, 62
 .byte 2, 43, 43
 .byte 2, 45, 45
 .byte 3, 43, 43, 43
 .byte 3, 45, 45, 45
 .byte 2, 46, 46
 .byte 2, 60, 62
 .byte 2, 42, 42
 .byte 1, 42
 .byte 1, 47
 .byte 1, 124
 .byte 1, 61
 .byte 2, 60, 45
 .byte 2, 92, 92
 .byte 2, 45, 62
 .byte 3, 46, 46, 46
 .byte 4, 46, 46, 47, 47
 .byte 2, 123, 125
 .byte 3, 37, 123, 125
 .byte 1, 37
 .byte 4, 60, 60, 62, 62
 .byte 1, 46
 .byte 0
ins_leads:
 .byte 34
 .ascii "no match of right hand side value:"
 .byte 24
 .ascii "no case clause matching:"
 .byte 24
 .ascii "no with clause matching:"
 .byte 23
 .ascii "no try clause matching:"
 .byte 20
 .ascii "expected a map, got:"
ins_lead_end: .byte 10, 10, 32, 32, 32, 32
ins_utc: .ascii "Etc/UTC"
ins_letters: .ascii "DTNU"
ins_datetime: .ascii "#DateTime<"
ins_date_new: .ascii "Date.new!("
ins_naive_new: .ascii "NaiveDateTime.new!("
ins_date_range_call: .ascii "Date.range("
ins_requirement_name: .ascii "Version.Requirement"
ins_requirement_call: .ascii "Version.parse_requirement!(\""
ins_requirement_end: .ascii "\")"
ins_dots: .ascii ".."
ins_ellipsis: .ascii "..."
ins_infinity: .ascii "infinity"
ins_limit_name: .ascii "limit"
ins_printable_name: .ascii "printable_limit"
ins_label_name: .ascii "label"
ins_slashes: .ascii "//"
ins_duration_name: .ascii "%Duration{"
ins_duration_names: .byte 4
 .ascii "year"
 .byte 5
 .ascii "month"
 .byte 4
 .ascii "week"
 .byte 3
 .ascii "day"
 .byte 4
 .ascii "hour"
 .byte 6
 .ascii "minute"
 .byte 6
 .ascii "second"
 .byte 11
 .ascii "microsecond"
# RSI bytes, RCX count; RDI write flag, R11 output cursor.
ip_copy:
 movzx edx,byte ptr [rsi]
 put dl
 inc rsi
 dec ecx
 jnz ip_copy
 ret
# inspect of the string RSI/RCX as Elixir writes it (Inspect for
# BitString, Code.Identifier.escape): between quote marks when
# String.printable? holds, with \ before " and \ and the # of #{, a letter
# for the control characters that have one, \uXXXX for the invisible
# characters and every other character as it is; otherwise its bytes as
# <<b, b>>, as many as the limit at R14-488 allows. As Elixir's
# printable_limit (R14-456), only the first so many characters are looked
# at and written: a longer string ends in " <> ... (#{ counts as one). The
# count left is at [RSP]. RDI write flag, R11 output cursor.
ins_quote:
 call ins_printable
 test edx,edx
 jz ins_quote_bytes
 mov rdx,[r14-456]
 push rdx
 put 34
 jmp ins_quote_loop
# An atom's text: no count, and what String.printable? refuses escaped,
# \0 and \x01 for the control characters without a letter, \x80 to \x9F,
# \x{FFFE} and \x{FFFF}, and \xFF for a byte that is not UTF-8.
ins_quote_atom:
 mov rdx,-1
 push rdx
 put 34
ins_quote_loop:
 test rcx,rcx
 jz ins_quote_done
 mov rdx,[rsp]
 test rdx,rdx
 jz ins_quote_more
 call ip_decode
 cmp eax,34
 je ins_quote_backslash
 cmp eax,92
 je ins_quote_backslash
 cmp eax,35
 je ins_quote_hash
 cmp eax,32
 jb ins_quote_control
 cmp eax,127
 jb ins_quote_plain
 je ins_quote_delete
 cmp r8d,1
 je ins_quote_invalid
 cmp eax,160
 jb ins_quote_hex
 mov edx,eax
 sub edx,65534
 cmp edx,1
 jbe ins_quote_wide
 call ins_invisible
 test edx,edx
 jnz ins_quote_unicode
 xor r9d,r9d
ins_quote_raw:
 movzx edx,byte ptr [rsi+r9]
 put dl
 inc r9d
 cmp r9d,r8d
 jb ins_quote_raw
 jmp ins_quote_next
ins_quote_hash:
 cmp rcx,2
 jb ins_quote_plain
 movzx edx,byte ptr [rsi+1]
 cmp edx,123
 jne ins_quote_plain
 put 92
 put 35
 put 123
 mov r8d,2
 jmp ins_quote_next
ins_quote_plain:
 put al
 jmp ins_quote_next
ins_quote_backslash:
 put 92
 put al
 jmp ins_quote_next
ins_quote_delete:
 put 92
 put 100
 jmp ins_quote_next
ins_quote_control:
 mov edx,101
 cmp eax,27
 je ins_quote_letter
 mov edx,48
 test eax,eax
 jz ins_quote_letter
 cmp eax,7
 jb ins_quote_hex
 cmp eax,13
 ja ins_quote_hex
 lea edx,[rax-7]
 lea r9,[rip+ip_escapes]
 movzx edx,byte ptr [r9+rdx]
ins_quote_letter:
 put 92
 put dl
 jmp ins_quote_next
ins_quote_invalid:
 movzx eax,byte ptr [rsi]
ins_quote_hex:
 mov r10d,eax
 put 92
 put 120
 shl r10d,24
 mov r9d,2
 call ins_hex
 jmp ins_quote_next
ins_quote_wide:
 mov r10d,eax
 put 92
 put 120
 put 123
 shl r10d,16
 mov r9d,4
 call ins_hex
 put 125
 jmp ins_quote_next
ins_quote_unicode:
 mov r10d,eax
 put 92
 put 117
 shl r10d,16
 mov r9d,4
 call ins_hex
ins_quote_next:
 mov rdx,[rsp]
 dec rdx
 mov [rsp],rdx
 add rsi,r8
 sub rcx,r8
 jmp ins_quote_loop
ins_quote_done:
 put 34
 add rsp,8
 xor eax,eax
 ret
ins_quote_more:
 put 34
 put 32
 put 60
 put 62
 put 32
 put 46
 put 46
 put 46
 add rsp,8
 xor eax,eax
 ret
# Bytes, as many as the limit at R14-488 allows, then ...: the count left
# is at [RSP], and ins_string spends the limit (this runs twice). EAX 1.
ins_quote_bytes:
 put 60
 put 60
 mov rdx,[r14-488]
 push rdx
 jmp ins_quote_byte
ins_quote_comma:
 put 44
 put 32
ins_quote_byte:
 mov rdx,[rsp]
 test rdx,rdx
 jle ins_quote_cut
 dec rdx
 mov [rsp],rdx
 movzx eax,byte ptr [rsi]
 call ins_decimal
 inc rsi
 dec rcx
 jnz ins_quote_comma
ins_quote_shut:
 put 62
 put 62
 add rsp,8
 mov eax,1
 ret
ins_quote_cut:
 put 46
 put 46
 put 46
 jmp ins_quote_shut
# The decimal digits of EAX, below 256.
ins_decimal:
 cmp eax,10
 jb ins_decimal_one
 cmp eax,100
 jb ins_decimal_ten
 xor edx,edx
 mov r9d,100
 div r9d
 add eax,48
 put al
 mov eax,edx
ins_decimal_ten:
 xor edx,edx
 mov r9d,10
 div r9d
 add eax,48
 put al
 mov eax,edx
ins_decimal_one:
 add eax,48
 put al
 ret
# Uppercase hexadecimal: R9D digits from the top of R10D.
ins_hex:
 rol r10d,4
 mov edx,r10d
 and edx,15
 add edx,48
 cmp edx,58
 jb ins_hex_digit
 add edx,7
ins_hex_digit:
 put dl
 dec r9d
 jnz ins_hex
 ret
# EDX 1 when String.printable? holds for the first R14-456 characters of
# RSI/RCX, which are kept: every character from space to ~, one of \a \b \t
# \n \v \f \r \e \d, or a valid one from U+00A0 that is not a surrogate,
# U+FFFE or U+FFFF. The count left is at [RSP].
ins_printable:
 push rsi
 push rcx
 mov rdx,[r14-456]
 push rdx
ins_printable_loop:
 test rcx,rcx
 jz ins_printable_yes
 mov rdx,[rsp]
 test rdx,rdx
 jz ins_printable_yes
 call ip_decode
 cmp eax,32
 jb ins_printable_control
 cmp eax,128
 jb ins_printable_next
 cmp eax,160
 jb ins_printable_no
 cmp r8d,1
 je ins_printable_no
 cmp eax,65534
 jb ins_printable_next
 cmp eax,65536
 jb ins_printable_no
 jmp ins_printable_next
ins_printable_control:
 cmp eax,27
 je ins_printable_next
 cmp eax,7
 jb ins_printable_no
 cmp eax,13
 ja ins_printable_no
ins_printable_next:
 mov rdx,[rsp]
 dec rdx
 mov [rsp],rdx
 add rsi,r8
 sub rcx,r8
 jmp ins_printable_loop
ins_printable_yes:
 mov edx,1
 add rsp,8
 pop rcx
 pop rsi
 ret
ins_printable_no:
 xor edx,edx
 add rsp,8
 pop rcx
 pop rsi
 ret
# EDX 1 for a character in EAX that Code.Identifier.escape writes as
# \uXXXX: the invisible and the confusing ones, in the ranges of
# ins_invisibles (first and last, 32 bits each).
ins_invisible:
 lea r9,[rip+ins_invisibles]
 mov r10d,9
ins_invisible_loop:
 mov edx,[r9]
 cmp eax,edx
 jb ins_invisible_no
 mov edx,[r9+4]
 cmp eax,edx
 jbe ins_invisible_yes
 add r9,8
 dec r10d
 jnz ins_invisible_loop
ins_invisible_no:
 xor edx,edx
 ret
ins_invisible_yes:
 mov edx,1
 ret
ins_invisibles:
 .long 0xA0,0xA0,0x34F,0x34F,0x61C,0x61C,0x2000,0x200F,0x2028,0x202E,0x205F,0x2064,0x2066,0x2069,0xFEFF,0xFEFF,0xFFF9,0xFFFC
# strconv.Quote of RSI/RCX bytes, including both quote marks.
ip_quote:
 put 34
ip_quote_loop:
 test rcx,rcx
 jz ip_quote_done
 call ip_decode
 cmp r8d,1
 jne ip_quote_valid
 cmp eax,65533
 jne ip_quote_valid
 movzx r10d,byte ptr [rsi]
 put 92
 put 120
 shl r10d,24
 mov r9d,2
 call ip_hex
 jmp ip_quote_next
ip_quote_valid:
 cmp eax,34
 je ip_quote_backslash
 cmp eax,92
 je ip_quote_backslash
 cmp eax,128
 jae ip_quote_unicode
 cmp eax,32
 jb ip_quote_control
 cmp eax,127
 je ip_quote_control
 put al
 jmp ip_quote_next
ip_quote_backslash:
 put 92
 put al
 jmp ip_quote_next
ip_quote_control:
 lea edx,[rax-7]
 cmp edx,6
 ja ip_quote_hex
 lea r9,[rip+ip_escapes]
 movzx edx,byte ptr [r9+rdx]
 put 92
 put dl
 jmp ip_quote_next
ip_quote_hex:
 mov r10d,eax
 put 92
 put 120
 shl r10d,24
 mov r9d,2
 call ip_hex
 jmp ip_quote_next
ip_quote_unicode:
 call ip_print
 test edx,edx
 jz ip_quote_escape
 xor r9d,r9d
ip_quote_raw:
 movzx edx,byte ptr [rsi+r9]
 put dl
 inc r9d
 cmp r9d,r8d
 jb ip_quote_raw
 jmp ip_quote_next
ip_quote_escape:
 mov r10d,eax
 put 92
 cmp eax,65536
 jae ip_quote_long
 put 117
 shl r10d,16
 mov r9d,4
 call ip_hex
 jmp ip_quote_next
ip_quote_long:
 put 85
 mov r9d,8
 call ip_hex
ip_quote_next:
 add rsi,r8
 sub rcx,r8
 jmp ip_quote_loop
ip_quote_done:
 put 34
 ret
# Lowercase hexadecimal: R9D digits from the top of R10D.
ip_hex:
 rol r10d,4
 mov edx,r10d
 and edx,15
 add edx,48
 cmp edx,58
 jb ip_hex_digit
 add edx,39
ip_hex_digit:
 put dl
 dec r9d
 jnz ip_hex
 ret
# Exact Go UTF-8 decoding of RSI/RCX: EAX rune, R8D width; invalid consumes one byte.
ip_decode:
 movzx edx,byte ptr [rsi]
 mov eax,edx
 mov r8d,1
 cmp edx,128
 jb ip_decode_done
 cmp edx,194
 jb ip_invalid
 cmp edx,244
 ja ip_invalid
 mov r8d,2
 cmp edx,224
 jb ip_decode_width
 inc r8d
 cmp edx,240
 jb ip_decode_width
 inc r8d
ip_decode_width:
 cmp rcx,r8
 jb ip_invalid
 movzx r9d,byte ptr [rsi+1]
 cmp r9d,128
 jb ip_invalid
 cmp r9d,191
 ja ip_invalid
 cmp edx,224
 jne ip_decode_ed
 cmp r9d,160
 jb ip_invalid
ip_decode_ed:
 cmp edx,237
 jne ip_decode_f0
 cmp r9d,160
 jae ip_invalid
ip_decode_f0:
 cmp edx,240
 jne ip_decode_f4
 cmp r9d,144
 jb ip_invalid
ip_decode_f4:
 cmp edx,244
 jne ip_decode_rest
 cmp r9d,144
 jae ip_invalid
ip_decode_rest:
 and r9d,63
 cmp r8d,2
 jne ip_decode_three
 and eax,31
 shl eax,6
 or eax,r9d
 ret
ip_decode_three:
 movzx r10d,byte ptr [rsi+2]
 cmp r10d,128
 jb ip_invalid
 cmp r10d,191
 ja ip_invalid
 and r10d,63
 cmp r8d,3
 jne ip_decode_four
 and eax,15
 shl eax,12
 shl r9d,6
 or eax,r9d
 or eax,r10d
 ret
ip_decode_four:
 movzx edx,byte ptr [rsi+3]
 cmp edx,128
 jb ip_invalid
 cmp edx,191
 ja ip_invalid
 and edx,63
 and eax,7
 shl eax,18
 shl r9d,12
 shl r10d,6
 or eax,r9d
 or eax,r10d
 or eax,edx
ip_decode_done:
 ret
ip_invalid:
 mov eax,65533
 mov r8d,1
 ret
# strconv.IsPrint for EAX>=128: EDX=1 inside a packed printable range.
# Each five-byte entry is start21 | (end-start)17 << 21, sorted by start.
ip_print:
 push rcx
 lea r9,[rip+ip_ranges]
 mov r10d,[rip+ip_range_count]
 test r10d,r10d
 jz ip_print_no
ip_print_loop:
 mov rdx,[r9]
 mov ecx,edx
 and ecx,2097151
 cmp eax,ecx
 jb ip_print_no
 shr rdx,21
 and edx,131071
 add ecx,edx
 cmp eax,ecx
 jbe ip_print_yes
 add r9,5
 dec r10d
 jnz ip_print_loop
ip_print_no:
 xor edx,edx
 pop rcx
 ret
ip_print_yes:
 mov edx,1
 pop rcx
 ret
ip_escapes:
 .byte 97,98,116,110,118,102,114
ip_suffix:
 .ascii " is not an integer"
ip_base_text:
 .ascii " in base "
# The tables stand last, so that a program that cannot need them goes
# without (native-library.alc, na_printing): the ranges of printable
# characters, which only the error of Integer.parse reads, and Elixir's
# identifiers, which only an atom that is not ASCII needs. The head says how
# many entries each has: none in a program whose copy ends behind the head,
# where every such atom would be quoted.
 .balign 8
ip_tables:
ip_range_count: .long PRINT_RANGE_COUNT
ins_id_count: .long ATOM_ID_COUNT
ins_ccc_count: .long ATOM_CCC_COUNT
ins_pair_count: .long ATOM_PAIR_COUNT
ip_ranges:
# PRINT_DATA
 .balign 8
ip_identifiers:
# Elixir's identifiers (spec/atom-ranges.json): their sets of scripts, the
# ranges of the characters they may hold, the canonical combining classes
# and the primary composites (ins_id_class, ins_ccc, ins_pair_of).
 .balign 8
ins_id_sets:
# ATOM_SET_DATA
ins_composites:
# ATOM_PAIR_DATA
ins_ccc_ranges:
# ATOM_CCC_DATA
ins_id_ranges:
# ATOM_ID_DATA
