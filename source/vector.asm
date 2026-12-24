default rel

; Memory
extern malloc
extern realloc
extern memory_free


; vector<type>
;   array    : qword : memory address of underlying array
;   size     : qword : current size, power of two
;   capacity : qword : current capacity

section .text

; vector_init_x
;   void
;
;   rax : memory address of vector
%macro VECTOR_INIT 1
global vector_init_ %+ %1
vector_init_ %+ %1:
    sub rsp, 40

    mov [rsp + 48], rbx     ; move in future
    
    mov rcx, 8 + 8 + 8
    call malloc

    test rax, rax
    jz .exit

    mov rbx, rax

    %ifidn %1, byte
        mov rcx, 2 * 1
    %ifidn %1, word
        mov rcx, 2 * 2
    %ifidn %1, dword
        mov rcx, 2 * 4
    %ifidn %1, qword
        mov rcx, 2 * 8
    %else
        mov rcx, 2 * %1
    %endif
    call malloc

    test rax, rax
    jz .exit_element_memory_fail

    mov [rbx], rax
    mov [rbx + 8], qword 0
    mov [rbx + 16], qword 2

    mov rax, rbx

    jmp .exit

.exit_element_memory_fail:
    mov rcx, rbx
    call memory_free

.exit:
    mov rbx, [rsp + 48] 

    add rsp, 40

    ret
%endmacro

; vector_add_x
;   rcx : memory address of vector
;   rdx : qword : value to add
;
;   rax : dword : success code, -1 failure, 0 otherwise
%macro VECTOR_ADD 1
global vector_add_ %+ %1
vector_add_ %+ %1:
    sub rsp, 40

    test rcx, rcx
    jz .exit_failure

    mov r9, [rcx]

    mov r8, [rcx + 8]
    cmp r8, [rcx + 16]
    lea r8, [rcx + 8]
    jb .add_element

    mov [rsp + 48], rdx

    lea rdx, [rsp + 56]
    call _vector_increase_capacity_ %+ %1   ; rax = memory address of vector

    cmp [rsp + 56], dword 0
    jnz .exit_failure

    mov rdx, [rsp + 48]
    lea r8, [rax + 8]
    mov r9, [rax]

.add_element:       ; rcx = undefined, rdx = value to add, r8 = address of size of vector, r9 = address of array
    mov rcx, [r8]

    %ifidn %1, byte
        mov [r9 + rcx], dl
    %ifidn %1, word
        mov [r9 + rcx], dx
    %ifidn %1, dword
        mov [r9 + rcx], edx
    %ifidn %1, qword
        mov [r9 + rcx], rdx
    %endif

    inc rcx
    mov [r8], rcx

    jmp .exit_success

.exit_failure:
    mov rax, -1

    jmp .exit

.exit_success:
    mov rax, 1

.exit:
    add rsp, 40

    ret
%endmacro

; _vector_increase_capacity_x
;   rcx : memory address of vector
;   rdx : memory address of dword error return, -1 if reallocation error, 0 otherwise
;
;   rax : memory address of vector
%macro VECTOR_INCREASE_CAPACITY 1
global _vector_increase_capacity_ %+ %1
_vector_increase_capacity_ %+ %1:
    sub rsp, 40

    mov [rdx], dword 0
    mov [rsp + 48], rcx
    mov [rsp + 56], rdx

    shl [rcx + 16], 1
    mov rdx, [rcx + 16]

    %ifidn %1, word
        shl rdx, 1
    %ifidn %1, dword
        shl rdx, 2
    %ifidn %1, qword
        shl rdx, 3
    %endif

    mov rcx, [rcx]
    call realloc

    mov rcx, [rsp + 48]

    test rax, rax
    jz .error_exit
    
    mov [rcx], rax

    mov rax, rcx
    
    jmp .exit
    
.error_exit:
    mov rdx, [rsp + 56]
    mov [rdx], dword -1

    shr [rcx + 16], 1

.exit:
    add rsp, 40

    ret
%endmacro

; vector_free
;   rcx : memory address of vector
;
;   void
global vector_free
vector_free:
    test rcx, rcx
    jz .abrupt_exit

    sub rsp, 40

    mov [rsp + 48], rcx

    mov rcx, [rcx]
    call memory_free

    mov rcx, [rsp + 48]
    call memory_free

.abrupt_exit:
    ret