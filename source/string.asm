default rel


section .text

; integer_to_string
;   rcx : int64_t to convert
;   rdx : string buffer
;   r8d  : max length of string buffer
;   
;   rax : length of converted integer
global int64_t_to_string
int64_t_to_string:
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
;   rax : converted int64_t
global string_to_int64_t
string_to_int64_t:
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

; strncpy
;   rcx : memory address of buffer to copy to
;   rdx : memory address of buffer to copy from
;   r8  : amount of bytes to copy from
;
;   rax : memory address of buffer copied to
global strncpy
strncpy:
    mov rax, rcx

    test r8, r8
    jz .exit

.loop:
    mov r9b, [rdx]
    mov [rcx], r9b

    inc rdx
    inc rcx

    dec r8
    jz .exit

    test r9b, r9b
    jnz .loop

.null_pad:
    mov byte [rcx], 0

    inc rcx
    dec r8

    jnz .null_pad

.exit:
    ret
