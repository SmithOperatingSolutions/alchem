# A dirty call's thread on Windows x64 (spec/alchem-native.md, "Dirty
# calls"); generate-nif-code.py writes it into Kernel._nif_dirty_code.
        .intel_syntax noprefix
        # The thread's start (CreateThread, Windows' convention): RCX the
        # call's job, its arguments in their order from 704, how many at 696,
        # the function at 1024. Each of the first four goes in its integer
        # register and its float register both, as nw_native places them; the
        # rest go on the stack past the 32 bytes the callee may use. It keeps
        # what the function gave (RAX at 120, XMM0 at 112), wakes the program
        # with the layer's nif_notify (at 1016) on the job's pipe (1008) and,
        # last of all it does with the job, marks it done (1000).
        push rbx
        push rbp
        push rsi
        push rdi
        mov rbx, rcx
        mov rbp, rsp
        mov rcx, [rbx+696]
        mov rdx, rcx
        sub rdx, 4
        jae 1f
        xor edx, edx
1:
        lea rax, [rdx*8+47]
        and rax, -16
        sub rsp, rax
        and rsp, -16
        mov eax, 4
2:
        cmp rax, rcx
        jae 3f
        mov r8, [rbx+rax*8+704]
        mov [rsp+rax*8], r8
        inc rax
        jmp 2b
3:
        mov rcx, [rbx+704]
        mov rdx, [rbx+712]
        mov r8, [rbx+720]
        mov r9, [rbx+728]
        movq xmm0, rcx
        movq xmm1, rdx
        movq xmm2, r8
        movq xmm3, r9
        call qword ptr [rbx+1024]
        mov [rbx+120], rax
        movsd [rbx+112], xmm0
        mov rsp, rbp
        sub rsp, 40
        mov rcx, [rbx+1008]
        call qword ptr [rbx+1016]
        add rsp, 40
        mov qword ptr [rbx+1000], 1
        xor eax, eax
        pop rdi
        pop rsi
        pop rbp
        pop rbx
        ret
