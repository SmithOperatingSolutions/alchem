# A callback's common entry on Windows x64 (spec/alchem-native.md,
# "Callbacks"); generate-nif-code.py writes it into Kernel._nif_entry_code.
# R10 the block, EAX the callback's number. The arguments are kept by their
# place: RCX, RDX, R8, R9, then XMM0 to XMM3, then six from C's stack.
        .intel_syntax noprefix
        push rbx
        push rbp
        push rdi
        push rsi
        push r12
        push r13
        push r14
        push r15
        sub rsp, 168
        movdqu [rsp], xmm6
        movdqu [rsp+16], xmm7
        movdqu [rsp+32], xmm8
        movdqu [rsp+48], xmm9
        movdqu [rsp+64], xmm10
        movdqu [rsp+80], xmm11
        movdqu [rsp+96], xmm12
        movdqu [rsp+112], xmm13
        movdqu [rsp+128], xmm14
        movdqu [rsp+144], xmm15
        sub rsp, 112
        mov [rsp], rcx
        mov [rsp+8], rdx
        mov [rsp+16], r8
        mov [rsp+24], r9
        movq [rsp+32], xmm0
        movq [rsp+40], xmm1
        movq [rsp+48], xmm2
        movq [rsp+56], xmm3
        xor ecx, ecx
1:
        mov rdx, [rsp+rcx*8+384]
        mov [rsp+rcx*8+64], rdx
        inc rcx
        cmp rcx, 6
        jb 1b
        mov rbx, r10
        mov rcx, gs:[0x30]
        cmp rcx, [rbx+1032]
        jne .Lasync
        mov rcx, [rbx+1024]
        test rcx, rcx
        jz .Lasync
        # On the program's thread, inside a native call: the program runs it
        # now, from where that call would have gone on.
        xor edx, edx
2:
        mov r8, [rsp+rdx*8]
        mov [rbx+rdx*8+2696], r8
        inc rdx
        cmp rdx, 14
        jb 2b
        inc eax
        mov [rbx+2688], rax
        dec rcx
        mov rdx, rcx
        shl rdx, 9
        mov [rbx+rdx+4232], rsp
        mov rdx, [rbx+rdx+4504]
        xor eax, eax
        jmp rdx
.Lasync:
        # On another thread: kept for the program, which a byte down its
        # pipe wakes (the layer's nif_notify, 3208), and 0 given back.
        mov edx, 1
3:
        xchg [rbx+3000], rdx
        test rdx, rdx
        jz 4f
        pause
        mov edx, 1
        jmp 3b
4:
        mov rdx, [rbx+3024]
        cmp rdx, 4096
        jae 6f
        mov rcx, [rbx+3032]
        shl rcx, 7
        add rcx, [rbx+3016]
        mov [rcx], rax
        xor edx, edx
5:
        mov r8, [rsp+rdx*8]
        mov [rcx+rdx*8+8], r8
        inc rdx
        cmp rdx, 14
        jb 5b
        inc qword ptr [rbx+3024]
        mov rcx, [rbx+3032]
        inc rcx
        and rcx, 4095
        mov [rbx+3032], rcx
6:
        mov qword ptr [rbx+3000], 0
        mov rcx, [rbx+3008]
        sub rsp, 32
        call [rbx+3208]
        add rsp, 32
        xor eax, eax
        add rsp, 112
        movdqu xmm6, [rsp]
        movdqu xmm7, [rsp+16]
        movdqu xmm8, [rsp+32]
        movdqu xmm9, [rsp+48]
        movdqu xmm10, [rsp+64]
        movdqu xmm11, [rsp+80]
        movdqu xmm12, [rsp+96]
        movdqu xmm13, [rsp+112]
        movdqu xmm14, [rsp+128]
        movdqu xmm15, [rsp+144]
        add rsp, 168
        pop r15
        pop r14
        pop r13
        pop r12
        pop rsi
        pop rdi
        pop rbp
        pop rbx
        ret
