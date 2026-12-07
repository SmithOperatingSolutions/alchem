// The queue's take on ARM64 (spec/alchem-native.md, "Callbacks");
// generate-nif-code.py writes it into Kernel._nif_take_code.
// take(block, to, most): the callbacks other threads kept, at most most,
// copied to `to` 128 bytes each, under the queue's lock; how many.
 add x9,x0,#3000
1:
 ldaxr x10,[x9]
 cbnz x10,1b
 mov x10,#1
 stxr w11,x10,[x9]
 cbnz w11,1b
 mov x3,#0
2:
 cmp x3,x2
 b.hs 4f
 ldr x4,[x0,#3024]
 cbz x4,4f
 ldr x5,[x0,#3040]
 ldr x6,[x0,#3016]
 add x5,x6,x5,lsl #7
 add x6,x1,x3,lsl #7
 mov x7,#0
3:
 ldr x8,[x5,x7,lsl #3]
 str x8,[x6,x7,lsl #3]
 add x7,x7,#1
 cmp x7,#16
 b.lo 3b
 sub x4,x4,#1
 str x4,[x0,#3024]
 ldr x5,[x0,#3040]
 add x5,x5,#1
 and x5,x5,#4095
 str x5,[x0,#3040]
 add x3,x3,#1
 b 2b
4:
 stlr xzr,[x9]
 mov x0,x3
 ret
