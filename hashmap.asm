
default rel

extern GetStdHandle
extern WriteFile
extern ReadFile
extern ExitProcess

STDIN equ -10
STDOUT equ -11

section .rdata
    OUTPUT db "Enter an integer key: ", 0
    OUTPUT_LEN equ $ - OUTPUT

    INTRO db "Store dictionary key values.", 0, 10, 10
    INTRO_LEN equ $ - INTRO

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
    ; -------------------------------------

    lea rcx, [OUTPUT]
    mov rdx, OUTPUT_LEN
    lea r8, [INPUT_BUFFER]
    mov r9, INPUT_BUFFER_SIZE
    call input
    ; -------------------------------------

    lea rcx, [INPUT_BUFFER]
    mov rdx, rax
    lea r8, [error_bytes]
    call string_to_integer

    add rax, 2

    mov rcx, rax
    lea rdx, [INPUT_BUFFER]
    mov r8d, INPUT_BUFFER_SIZE
    call integer_to_string

    ; -------------------------------------

    lea rcx, [INPUT_BUFFER]
    mov rdx, rax
    call nprintf

    ; -------------------------------------

    xor ecx, ecx
    call ExitProcess


; nprintf
;   rcx : memory address of character buffer
;   rdx : length of character buffer to print
;   
;   rax : length of printed characters
nprintf:
    sub rsp, 56

    mov rbx, rcx 
    mov rdi, rdx

    mov ecx, STDOUT
    call GetStdHandle

    mov rcx, rax
    mov rdx, rbx
    mov r8d, edi
    lea r9, [rsp + 8]
    mov qword [rsp + 32], 0
    call WriteFile

    mov eax, [rsp + 8]

    add rsp, 56
    ret


; integer_to_string
;   rcx : integer to convert
;   rdx : string buffer
;   r8d  : max length of string buffer
;   
;   rax : length of converted integer
integer_to_string:
    xor r10d, r10d
    mov r9, rdx

    sub r8d, 1                  ; Ensure room for null terminator
    jl .quick_exit
    je .exit

    test rcx, rcx
    jns .extract_char_setup

.set_negative:
    mov byte [r9], '-'

    neg rcx
    inc r10

    cmp r10, r8
    jge .exit

.extract_char_setup:
    mov rax, rcx
    mov rcx, r10
    mov r11d, 10

.extract_char:
    xor rdx, rdx
    div r11

    push rdx
    inc r10

    test rax, rax
    jnz .extract_char

.set_char_setup:
    mov r11, r10

    cmp r10, r8
    cmovge r10, r8

    sub r11, r10

.set_char:
    pop rdx
    or dl, '0'

    mov byte [r9 + rcx], dl

    inc rcx
    cmp rcx, r10
    jl .set_char

    lea rsp, [rsp + r11 * 8]

.exit:
    mov byte [r9 + r10], 0

.quick_exit:
    mov rax, r10

    ret

; string_to_integer
;   rcx : memory address of string buffer
;   rdx : max length of string buffer
;   r8  : memory address of dword return type : [ 2 : Whitespace encounter, 1 : Buffer limit, 0 : Non-digit encounter, -1 : Invalid start character, -2 : Overflow ]
;   
;   rax : converted signed integer
string_to_integer:
    xor eax, eax

    mov dword [r8], 0
    mov [rsp + 8], r8

    test rdx, rdx
    jle .exit_error

    xor r8d, r8d
    mov r10, -1

.skip_whitespace:
    movzx r9d, byte [rcx + r8]

    cmp r9d, ' '
    je .next

    sub r9d, 9                  ; Check other whitespace: \n, \r, \t, etc.
    cmp r9d, 4
    ja .check_sign

.next:
    inc r8

    cmp r8, rdx
    jge .exit_error

    jmp .skip_whitespace

.check_sign:
    cmp byte [rcx + r8], '+'
    je .skip_sign

    cmp byte [rcx + r8], '-'
    jne .enter_loop

    xor r10d, r10d

.skip_sign:
    inc r8

    cmp r8, rdx
    jge .exit_error

.enter_loop:
    mov r11, r8

.loop:
    movzx r9d, byte [rcx + r8]
    sub r9d, '0'
    cmp r9d, 9
    ja .exit_loop

    imul rax, rax, 10
    jo .exit_overflow

    sub rax, r9
    jo .exit_overflow

    inc r8

    cmp r8, rdx
    jl .loop

.exit_buffer_max:
    mov r8, [rsp + 8]
    mov dword [r8], 1

.apply_sign:
    xor rax, r10
    sub rax, r10
    jo .exit_overflow

    ret

.exit_loop:
    cmp r8, r11                ; Index shows no characters read
    je .exit_error

    cmp r9d, ' ' - '0'
    je .exit_whitespace

    sub r9d, 9 - '0'
    cmp r9d, 4
    ja .apply_sign

.exit_whitespace:
    mov r8, [rsp + 8]
    mov dword [r8], 2

    jmp .apply_sign

.exit_error:
    mov r8, [rsp + 8]
    mov dword [r8], -1

    ret

.exit_overflow:
    xor eax, eax

    mov r8, [rsp + 8]
    mov dword [r8], -2

    ret

; Input
;   rcx : memory address of output buffer
;   rdx : length of output buffer
;   r8  : memory address of input buffer
;   r9  : length of input buffer
;
;   rax : length of input read
input:
    sub rsp, 32 + 8 + 4 + 12

    mov [rsp + 56 + 8], rcx
    mov [rsp + 56 + 16], rdx
    mov [rsp + 56 + 24], r8
    mov [rsp + 56 + 32], r9 

    mov ecx, STDOUT
    call GetStdHandle
    
    mov rcx, rax
    mov rdx, [rsp + 56 + 8]
    mov r8d, [rsp + 56 + 16]
    lea r9, [rsp + 40]
    mov qword [rsp + 32], 0
    call WriteFile

    mov ecx, [rsp + 56 + 16]
    cmp dword [rsp + 40], ecx
    jb .exit_write_fail

    mov ecx, STDIN
    call GetStdHandle

    mov rcx, rax
    mov rdx, [rsp + 56 + 24]
    mov r8d, [rsp + 56 + 32]
    lea r9, [rsp + 40]
    mov qword [rsp + 32], 0
    call ReadFile

    mov rax, [rsp + 40]
    sub rax, 2                  ; remove \r\n
    jmp .exit

.exit_write_fail:
    mov rax, -1

    jmp .exit

.exit:
    add rsp, 56

    ret
