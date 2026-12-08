# A dirty call's thread on Linux x86-64 (spec/alchem-native.md, "Dirty
# calls"); generate-nif-code.py writes it into Kernel._nif_dirty_code.
        .intel_syntax noprefix
        # The thread's start: RDI the call's job, laid out as the block is
        # for a native call (integers 0 to 40, floats 48 to 104, how many
        # words on the stack at 696 and they from 704), the function at
        # 1024. The thread takes no signal of the program's, calls the
        # function, keeps what it gave (RAX at 120, XMM0 at 112), writes a
        # byte down the job's pipe (the descriptor at 1008) and, last of
        # all it does with the job, marks it done (1000).
        push rbx
        push rbp
        push r12
        mov rbx, rdi
        mov rbp, rsp
        and rsp, -16
        sub rsp, 16
        mov qword ptr [rsp], -1
        xor edi, edi
        mov rsi, rsp
        xor edx, edx
        mov r10d, 8
        mov eax, 14
        syscall
        mov rcx, [rbx+696]
        test cl, 1
        jz 1f
        sub rsp, 8
1:
        test rcx, rcx
        jz 2f
        push qword ptr [rbx+rcx*8+696]
        dec rcx
        jmp 1b
2:
        mov rdi, [rbx]
        mov rsi, [rbx+8]
        mov rdx, [rbx+16]
        mov rcx, [rbx+24]
        mov r8, [rbx+32]
        mov r9, [rbx+40]
        movsd xmm0, [rbx+48]
        movsd xmm1, [rbx+56]
        movsd xmm2, [rbx+64]
        movsd xmm3, [rbx+72]
        movsd xmm4, [rbx+80]
        movsd xmm5, [rbx+88]
        movsd xmm6, [rbx+96]
        movsd xmm7, [rbx+104]
        mov eax, 8
        call qword ptr [rbx+1024]
        mov [rbx+120], rax
        movsd [rbx+112], xmm0
        mov rsp, rbp
        push 1
        mov edi, [rbx+1008]
        mov rsi, rsp
        mov edx, 1
        mov eax, 1
        syscall
        pop rax
        mov qword ptr [rbx+1000], 1
        xor eax, eax
        pop r12
        pop rbp
        pop rbx
        ret
