# Sys.native on Linux x86-64: the call, and the return to C of a callback
# (spec/alchem-native.md, "Callbacks"); generate-nif-code.py writes it into
# nh_native (implementations/alchem/native-system.alc).
        .intel_syntax noprefix
        # Sys.native(function, block); Sys.native(0, block) resumes the C
        # that called a callback (spec/alchem-native.md, "Callbacks").
        pop r10
        pop rax
        mov rcx, fs:[0]
        mov [r10+1032], rcx
        mov rcx, [r10+1024]
        test rax, rax
        jnz 1f
        dec rcx
1:
        imul rcx, rcx, 96
        lea r11, [r10+rcx+1088]
        mov [r11], rsp
        mov [r11+8], rbx
        mov [r11+16], rbp
        mov [r11+24], r12
        mov [r11+32], r13
        mov [r11+40], r14
        mov [r11+48], r15
        lea rcx, [rip+.Lafter]
        mov [r11+56], rcx
        lea rcx, [rip+.Ldone]
        mov [r11+72], rcx
        mov rbx, r10
        test rax, rax
        jz .Lresume
        mov rcx, [rbx+1024]
        test rcx, rcx
        jnz 2f
        mov rsp, [rbx+120]
        jmp 3f
2:
        dec rcx
        imul rcx, rcx, 96
        mov rsp, [rbx+rcx+1152]
        sub rsp, 256
        and rsp, -16
3:
        inc qword ptr [rbx+1024]
        mov r11, rax
        mov rcx, [rbx+696]
        test cl, 1
        jz 4f
        sub rsp, 8
4:
        test rcx, rcx
        jz 5f
        push qword ptr [rbx+rcx*8+696]
        dec rcx
        jmp 4b
5:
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
        call r11
        dec qword ptr [rbx+1024]
        mov qword ptr [rbx+2688], 0
        mov rcx, [rbx+1024]
.Lafter:
        movsd [rbx+112], xmm0
        imul rcx, rcx, 96
        lea r11, [rbx+rcx+1088]
        mov rsp, [r11]
        mov rbp, [r11+16]
        mov r12, [r11+24]
        mov r13, [r11+32]
        mov r14, [r11+40]
        mov r15, [r11+48]
        mov rbx, [r11+8]
        # (Where the program goes on is the record's: the call that ends may
        # be another than the one a callback came back to last.)
        jmp qword ptr [r11+72]
.Lresume:
        mov rcx, [rbx+1024]
        dec rcx
        imul rcx, rcx, 96
        mov rsp, [rbx+rcx+1152]
        mov rax, [rbx+2808]
        movq xmm0, rax
        add rsp, 120
        pop r15
        pop r14
        pop r13
        pop r12
        pop rbp
        pop rbx
        ret
.Ldone:
