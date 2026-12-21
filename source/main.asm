default rel

; Windows
extern ExitProcess

; IO
extern nprintf
extern input

; String
extern string_to_int64_t
extern int64_t_to_string

section .rdata
    INTRO db "Store dictionary key values.", 0, 10, 10
    INTRO_LEN equ $ - INTRO

    OUTPUT db "Enter an integer key: ", 0
    OUTPUT_LEN equ $ - OUTPUT

section .bss
    INPUT_BUFFER_SIZE equ 256
    INPUT_BUFFER resb INPUT_BUFFER_SIZE

    error_bytes resd 1

section .text
    global main

main:
    sub rsp, 40                 ; 

    lea rcx, [INTRO]
    mov rdx, INTRO_LEN
    call nprintf

.execution_loop:
    lea rcx, [OUTPUT]
    mov rdx, OUTPUT_LEN
    lea r8, [INPUT_BUFFER]
    mov r9, INPUT_BUFFER_SIZE
    call input

    lea rcx, [INPUT_BUFFER]
    mov rdx, rax
    lea r8, [error_bytes]
    call string_to_int64_t

    add rax, 2

    mov rcx, rax
    lea rdx, [INPUT_BUFFER]
    mov r8d, INPUT_BUFFER_SIZE
    call int64_t_to_string

    ; -------------------------------------

    lea rcx, [INPUT_BUFFER]
    mov rdx, rax
    call nprintf

    ; -------------------------------------

.exit:

    xor ecx, ecx
    call ExitProcess