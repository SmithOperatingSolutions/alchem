// A pooled thread for dirty calls on Linux ARM64 (spec/alchem-native.md,
// "Dirty calls"); generate-nif-code.py writes it into
// Kernel._nif_worker_code, at 65280 of the callbacks' code. macOS runs
// dirty calls on libdispatch's threads instead.
        // The thread's start: X0 the pool (3232 of the block): at 0 the read
        // end (not blocking) of the pipe the program writes a job's address
        // down, at 8 how many of the pool's threads wait for one, at 16 the
        // dirty code (768 of the callbacks' code) that runs a job as a
        // thread of its own would. It waits up to 100 ms for a job (ppoll),
        // runs it, and waits again; when none comes it stops counting itself
        // as waiting, looks once more, and returns, ending the thread.
        stp x29, x30, [sp, #-64]!
        stp x19, x20, [sp, #16]
        mov x29, sp
        mov x19, x0
1:
        add x9, x19, #8
2:
        ldaxr x10, [x9]
        add x10, x10, #1
        stlxr w11, x10, [x9]
        cbnz w11, 2b
        movz x20, #0xE100
        movk x20, #0x05F5, lsl #16
3:
        ldr x9, [x19]
        mov x10, #1
        lsl x10, x10, #32
        orr x9, x9, x10
        str x9, [x29, #32]
        str xzr, [x29, #48]
        str x20, [x29, #56]
        add x0, x29, #32
        mov x1, #1
        add x2, x29, #48
        mov x3, #0
        mov x4, #8
        mov x8, #73
        svc #0
        cbz x20, 5f
        mov x12, x0
        add x9, x19, #8
4:
        ldaxr x10, [x9]
        sub x10, x10, #1
        stlxr w11, x10, [x9]
        cbnz w11, 4b
        cmp x12, #0
        b.gt 6f
        mov x20, #0
        b 3b
5:
        cmp x0, #0
        b.le 7f
6:
        ldr x0, [x19]
        add x1, x29, #40
        mov x2, #8
        mov x8, #63
        svc #0
        cmp x0, #8
        b.ne 1b
        ldr x0, [x29, #40]
        ldr x16, [x19, #16]
        blr x16
        b 1b
7:
        mov x0, #0
        ldp x19, x20, [sp, #16]
        ldp x29, x30, [sp], #64
        ret
