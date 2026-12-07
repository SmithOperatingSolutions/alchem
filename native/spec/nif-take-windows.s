# The queue's take on Windows x64 (spec/alchem-native.md, "Callbacks");
# generate-nif-code.py writes it into Kernel._nif_take_code.
        .intel_syntax noprefix
        # take(block, to, most): the callbacks other threads kept, at most
        # most, copied to `to` 128 bytes each, under the queue's lock; how many.
        # Windows: block in RCX, where to in RDX, at most R8; RDI and RSI
        # are the caller's to keep.
        push rdi
        push rsi
        mov rdi, rcx
        mov rsi, rdx
        mov rdx, r8
        mov r8, rdi
1:
        mov eax, 1
        xchg [r8+3000], rax
        test rax, rax
        jz 2f
        pause
        jmp 1b
2:
        xor ecx, ecx
3:
        cmp rcx, rdx
        jae 4f
        cmp qword ptr [r8+3024], 0
        je 4f
        mov r9, [r8+3040]
        shl r9, 7
        add r9, [r8+3016]
        mov r10, rcx
        shl r10, 7
        add r10, rsi
        xor r11d, r11d
5:
        mov rax, [r9+r11*8]
        mov [r10+r11*8], rax
        inc r11
        cmp r11, 16
        jb 5b
        dec qword ptr [r8+3024]
        mov r9, [r8+3040]
        inc r9
        and r9, 4095
        mov [r8+3040], r9
        inc rcx
        jmp 3b
4:
        mov qword ptr [r8+3000], 0
        mov rax, rcx
        pop rsi
        pop rdi
        ret
