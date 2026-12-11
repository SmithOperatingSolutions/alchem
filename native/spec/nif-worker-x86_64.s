# A pooled thread for dirty calls on Linux x86-64 (spec/alchem-native.md,
# "Dirty calls"); generate-nif-code.py writes it into Kernel._nif_worker_code,
# at 65280 of the callbacks' code.
        .intel_syntax noprefix
        # The thread's start: RDI the pool (3232 of the block): at 0 the read
        # end (not blocking) of the pipe the program writes a job's address
        # down, at 8 how many of the pool's threads wait for one, at 16 the
        # dirty code (768 of the callbacks' code) that runs a job as a thread
        # of its own would. It waits up to 100 ms for a job, runs it, and
        # waits again; when none comes it stops counting itself as waiting,
        # looks once more, and returns, ending the thread, so that a program
        # that makes no more dirty calls holds none.
        push rbx
        push r12
        sub rsp, 24
        mov rbx, rdi
1:
        lock inc qword ptr [rbx+8]
        mov r12d, 100
2:
        mov eax, [rbx]
        mov [rsp+8], eax
        mov dword ptr [rsp+12], 1
        lea rdi, [rsp+8]
        mov esi, 1
        mov edx, r12d
        mov eax, 7
        syscall
        test r12d, r12d
        jz 3f
        lock dec qword ptr [rbx+8]
        test rax, rax
        jg 4f
        xor r12d, r12d
        jmp 2b
3:
        test rax, rax
        jle 5f
4:
        xor eax, eax
        mov edi, [rbx]
        mov rsi, rsp
        mov edx, 8
        syscall
        cmp rax, 8
        jne 1b
        mov rdi, [rsp]
        call qword ptr [rbx+16]
        jmp 1b
5:
        add rsp, 24
        xor eax, eax
        pop r12
        pop rbx
        ret
