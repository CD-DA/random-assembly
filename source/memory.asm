default rel

extern GetProcessHeap
extern HeapAlloc
extern HeapFree
extern HeapReAlloc

section .text

; malloc
;   rcx : byte count to allocate
;
;   rax : memory address of allocated
global malloc
malloc:
    sub rsp, 40

    mov [rsp + 48], rbx
    mov rbx, rcx

    call GetProcessHeap

    DEFAULT_ALLOC equ 0
    mov rcx, rax
    mov edx, DEFAULT_ALLOC
    mov r8, rbx
    call HeapAlloc

    mov rbx, [rsp + 48]
    add rsp, 40
    ret

; calloc
;   rcx : byte count to allocate
;
;   rax : memory address of allocated
global calloc
calloc:
    sub rsp, 40

    mov [rsp + 48], rbx
    mov rbx, rcx

    call GetProcessHeap

    SET_ZERO_ALLOC equ 8
    mov rcx, rax
    mov edx, SET_ZERO_ALLOC
    mov r8, rbx
    call HeapAlloc

    mov rbx, [rsp + 48]
    add rsp, 40
    ret

; realloc
;   rcx : memory address of memory to reallocate
;   rdx : new reallocation byte count
;
;   rax : memory address of new memory
global realloc
realloc:
    sub rsp, 40

    mov [rsp + 48], rbx
    mov rbx, rcx

    mov [rsp + 56], rsi
    mov rsi, rdx

    call GetProcessHeap

    SET_ALLOW_NEW_ADDRESS equ 0
    mov rcx, rax
    mov edx, SET_ALLOW_NEW_ADDRESS
    mov r8, rbx
    mov r9, rsi
    call HeapReAlloc

    mov rbx, [rsp + 48]
    mov rsi, [rsp + 56] 

    add rsp, 40
    ret

; memory_free
;   rcx : memory address of allocated memory
;
;   rax : 0 if failure, nonzero otherwise
global memory_free
memory_free:
    sub rsp, 40

    mov [rsp + 48], rbx
    mov rbx, rcx

    call GetProcessHeap

    mov rcx, rax
    mov rdx, 0              ; Thread-safe free flag
    mov r8, rbx
    call HeapFree

    mov rbx, [rsp + 48]
    add rsp, 40
    ret
