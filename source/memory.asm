default rel

extern GetProcessHeap
extern HeapAlloc
extern HeapFree

section .text

; malloc
;   rcx : byte count to allocate
;
;   rax : memory address of allocated
global malloc
malloc:
    sub rsp, 40

    mov rbx, rcx

    call GetProcessHeap

    DEFAULT_ALLOC equ 0
    mov rcx, rax
    mov edx, DEFAULT_ALLOC
    mov r8, rbx
    call HeapAlloc

    add rsp, 40
    ret

; calloc
;   rcx : byte count to allocate
;
;   rax : memory address of allocated
global calloc
calloc:
    sub rsp, 40

    mov rbx, rcx

    call GetProcessHeap

    SET_ZERO_ALLOC equ 0
    mov rcx, rax
    mov edx, SET_ZERO_ALLOC
    mov r8, rbx
    call HeapAlloc

    add rsp, 40
    ret

; memory_free
;   rcx : memory address of allocated memory
;
;   rax : 0 if failure, nonzero otherwise
global memory_free
memory_free:
    sub rsp, 40
    mov rbx, rcx

    call GetProcessHeap

    mov rcx, rax
    mov rdx, 0              ; Thread-safe free flag
    mov r8, rbx
    call HeapFree

    add rsp, 40
    ret
