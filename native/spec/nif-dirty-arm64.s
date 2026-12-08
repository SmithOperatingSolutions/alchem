// A dirty call's thread on ARM64, Linux and (with DARWIN) macOS
// (spec/alchem-native.md, "Dirty calls"); generate-nif-code.py writes it
// into Kernel._nif_dirty_code.
        // The thread's start: X0 the call's job, laid out as the block is for
        // a native call (integers 0 to 40 and X6, X7 at 680, floats 48 to
        // 104, how many words on the stack at 696 and they from 704), the
        // function at 1024. On Linux the thread takes no signal of the
        // program's. It calls the function, keeps what it gave (X0 at 120,
        // D0 at 112), writes a byte down the job's pipe (the descriptor at
        // 1008; on macOS with libSystem's write, at 1016) and, last of all it
        // does with the job, marks it done (1000).
        stp x29, x30, [sp, #-48]!
        stp x19, x20, [sp, #16]
        mov x29, sp
        mov x19, x0
.ifndef DARWIN
        mov x9, #-1
        str x9, [x29, #32]
        mov x0, #0
        add x1, x29, #32
        mov x2, #0
        mov x3, #8
        mov x8, #135
        svc #0
.endif
        ldr x9, [x19, #696]
        add x10, x9, #1
        and x10, x10, #-2
        lsl x10, x10, #3
        sub sp, sp, x10
        mov x11, #0
1:
        cmp x11, x9
        b.ge 2f
        add x12, x19, x11, lsl #3
        ldr x13, [x12, #704]
        str x13, [sp, x11, lsl #3]
        add x11, x11, #1
        b 1b
2:
        ldp x0, x1, [x19]
        ldp x2, x3, [x19, #16]
        ldp x4, x5, [x19, #32]
        add x9, x19, #680
        ldp x6, x7, [x9]
        ldp d0, d1, [x19, #48]
        ldp d2, d3, [x19, #64]
        ldp d4, d5, [x19, #80]
        ldp d6, d7, [x19, #96]
        ldr x16, [x19, #1024]
        blr x16
        str x0, [x19, #120]
        str d0, [x19, #112]
        mov sp, x29
        mov x9, #1
        strb w9, [x29, #40]
        ldr x0, [x19, #1008]
        add x1, x29, #40
        mov x2, #1
.ifdef DARWIN
        ldr x16, [x19, #1016]
        blr x16
.else
        mov x8, #64
        svc #0
.endif
        mov x9, #1
        add x10, x19, #1000
        stlr x9, [x10]
        mov x0, #0
        ldp x19, x20, [sp, #16]
        ldp x29, x30, [sp], #48
        ret
