# A callback's common entry on Linux x86-64 (spec/alchem-native.md,
# "Callbacks"); generate-nif-code.py writes it into Kernel._nif_entry_code.
        .intel_syntax noprefix
        # A callback's entry, common to all: R10 the block, EAX the callback's
        # number (spec/alchem-native.md, "Callbacks"). Linux x86-64.
        push rbx
        push rbp
        push r12
        push r13
        push r14
        push r15
        sub rsp, 120
        mov [rsp], rdi
        mov [rsp+8], rsi
        mov [rsp+16], rdx
        mov [rsp+24], rcx
        mov [rsp+32], r8
        mov [rsp+40], r9
        movsd [rsp+48], xmm0
        movsd [rsp+56], xmm1
        movsd [rsp+64], xmm2
        movsd [rsp+72], xmm3
        movsd [rsp+80], xmm4
        movsd [rsp+88], xmm5
        movsd [rsp+96], xmm6
        movsd [rsp+104], xmm7
        mov rbx, r10
        mov rcx, fs:[0]
        cmp rcx, [rbx+1032]
        jne .Lasync
        mov rcx, [rbx+1024]
        test rcx, rcx
        jz .Lasync
        # On the program's thread, inside a native call: the program runs it
        # now, from where that call would have gone on.
        xor edx, edx
1:
        mov r8, [rsp+rdx*8]
        mov [rbx+rdx*8+2696], r8
        inc rdx
        cmp rdx, 14
        jb 1b
        inc eax
        mov [rbx+2688], rax
        dec rcx
        imul rdx, rcx, 96
        mov [rbx+rdx+1152], rsp
        mov rdx, [rbx+rdx+1144]
        xor eax, eax
        jmp rdx
.Lasync:
        # On another thread: kept for the program, which a byte down its
        # pipe wakes, and 0 given back.
        mov edx, 1
2:
        xchg [rbx+3000], rdx
        test rdx, rdx
        jz 3f
        pause
        mov edx, 1
        jmp 2b
3:
        mov rdx, [rbx+3024]
        cmp rdx, 4096
        jae 5f
        mov rcx, [rbx+3032]
        shl rcx, 7
        add rcx, [rbx+3016]
        mov [rcx], rax
        xor edx, edx
4:
        mov r8, [rsp+rdx*8]
        mov [rcx+rdx*8+8], r8
        inc rdx
        cmp rdx, 14
        jb 4b
        inc qword ptr [rbx+3024]
        mov rcx, [rbx+3032]
        inc rcx
        and rcx, 4095
        mov [rbx+3032], rcx
5:
        mov qword ptr [rbx+3000], 0
        mov rdi, [rbx+3008]
        lea rsi, [rbx+3048]
        mov edx, 1
        mov eax, 1
        syscall
        xor eax, eax
        add rsp, 120
        pop r15
        pop r14
        pop r13
        pop r12
        pop rbp
        pop rbx
        ret
