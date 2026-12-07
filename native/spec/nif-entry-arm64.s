// A callback's common entry on ARM64, of Linux and, with DARWIN, of macOS
// (spec/alchem-native.md, "Callbacks"); generate-nif-code.py writes it
// into Kernel._nif_entry_code.
// A callback's entry, common to all: X16 the block, W17 the callback's
// number (spec/alchem-native.md, "Callbacks").
 sub sp,sp,#288
 stp x29,x30,[sp]
 stp x19,x20,[sp,#16]
 stp x21,x22,[sp,#32]
 stp x23,x24,[sp,#48]
 stp x25,x26,[sp,#64]
 stp x27,x28,[sp,#80]
 stp d8,d9,[sp,#96]
 stp d10,d11,[sp,#112]
 stp d12,d13,[sp,#128]
 stp d14,d15,[sp,#144]
 stp x0,x1,[sp,#160]
 stp x2,x3,[sp,#176]
 stp x4,x5,[sp,#192]
 stp x6,x7,[sp,#208]
 stp d0,d1,[sp,#224]
 stp d2,d3,[sp,#240]
 stp d4,d5,[sp,#256]
 stp d6,d7,[sp,#272]
 mov x19,x16
 mov w20,w17
.ifdef DARWIN
 mrs x9,tpidrro_el0
.else
 mrs x9,tpidr_el0
.endif
 ldr x10,[x19,#1032]
 cmp x9,x10
 b.ne 5f
 ldr x10,[x19,#1024]
 cbz x10,5f
 // On the program's thread, in a native call: the program runs it now.
 mov x11,#0
1:
 add x12,sp,#160
 ldr x13,[x12,x11,lsl #3]
 add x12,x19,#2696
 str x13,[x12,x11,lsl #3]
 add x11,x11,#1
 cmp x11,#6
 b.lo 1b
 mov x11,#0
2:
 add x12,sp,#224
 ldr x13,[x12,x11,lsl #3]
 add x12,x19,#2744
 str x13,[x12,x11,lsl #3]
 add x11,x11,#1
 cmp x11,#8
 b.lo 2b
 add x13,x20,#1
 str x13,[x19,#2688]
 sub x17,x10,#1
 mov x6,#192
 madd x7,x17,x6,x19
 add x7,x7,#1088
 mov x6,sp
 str x6,[x7,#72]
 ldr x6,[x7,#144]
 mov x0,#0
 br x6
5:
 // On another thread: kept for the program, which a byte down its pipe
 // wakes, and 0 given back.
 add x9,x19,#3000
6:
 ldaxr x10,[x9]
 cbnz x10,6b
 mov x10,#1
 stxr w11,x10,[x9]
 cbnz w11,6b
 ldr x10,[x19,#3024]
 cmp x10,#4096
 b.hs 8f
 ldr x12,[x19,#3032]
 ldr x13,[x19,#3016]
 add x12,x13,x12,lsl #7
 str x20,[x12]
 mov x11,#0
7:
 add x13,sp,#160
 ldr x14,[x13,x11,lsl #3]
 add x15,x12,#8
 str x14,[x15,x11,lsl #3]
 add x11,x11,#1
 cmp x11,#6
 b.lo 7b
 mov x11,#0
9:
 add x13,sp,#224
 ldr x14,[x13,x11,lsl #3]
 add x15,x12,#56
 str x14,[x15,x11,lsl #3]
 add x11,x11,#1
 cmp x11,#8
 b.lo 9b
 add x10,x10,#1
 str x10,[x19,#3024]
 ldr x12,[x19,#3032]
 add x12,x12,#1
 and x12,x12,#4095
 str x12,[x19,#3032]
8:
 stlr xzr,[x9]
.ifdef DARWIN
 // (macOS has no system calls of its own to make: libSystem's write, 3208.)
 ldr x0,[x19,#3008]
 add x1,x19,#3048
 mov x2,#1
 ldr x16,[x19,#3208]
 blr x16
.else
 ldr x0,[x19,#3008]
 add x1,x19,#3048
 mov x2,#1
 mov x8,#64
 svc #0
.endif
 mov x0,#0
 ldp x19,x20,[sp,#16]
 ldp x21,x22,[sp,#32]
 ldp x23,x24,[sp,#48]
 ldp x25,x26,[sp,#64]
 ldp x27,x28,[sp,#80]
 ldp d8,d9,[sp,#96]
 ldp d10,d11,[sp,#112]
 ldp d12,d13,[sp,#128]
 ldp d14,d15,[sp,#144]
 ldp x29,x30,[sp]
 add sp,sp,#288
 ret
