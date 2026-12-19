default rel

extern GetStdHandle
extern WriteFile
extern ReadFile
extern ExitProcess

STDIN equ -10
STDOUT equ -11

section .rdata
    FIRST_INPUT db "Input your first number: ", 0
    FIRST_INPUT_LEN equ $ - FIRST_INPUT

    OPERATOR_INPUT db "Input your operator (+, -, *, /): ", 0
    OPERATOR_INPUT_LEN equ $ - OPERATOR_INPUT

    SECOND_INPUT db "Input your second number: ", 0
    SECOND_INPUT_LEN equ $ - SECOND_INPUT

    OUTPUT db "Your output is: ", 0
    OUTPUT_LEN equ $ - OUTPUT

    ERROR_MESSAGE db "There was an error.", 0
    ERROR_MESSAGE_LEN equ $ - ERROR_MESSAGE

section .bss
    BUFFER_SIZE equ 256
    input_buffer resb BUFFER_SIZE

    error_bytes resd 1
    read_bytes resd 1

section .text
    global main

; string_to_number
;   rcx : buffer
;   edx : length
;   
;   rax : return parsed integer
string_to_number:
    xor r8d, r8d ; index = 0
    xor r9d, r9d ; is_negative = 0

    xor rax, rax

.skip_whitespace:
    cmp r8d, edx
    jae .done

    movzx r10d, byte [rcx + r8]

    cmp r10b, ' '
    je .retry_skip_whitespace

    tab_character equ 9
    cmp r10b, tab_character
    jne .check_sign

    jmp .retry_skip_whitespace

.retry_skip_whitespace:
    inc r8d
    jmp .skip_whitespace

.check_sign:
    cmp r8d, edx
    jae .done

    cmp r10b, '-'
    je .sign_is_negative

    cmp r10b, '+'
    jne .read_number

    inc r8d
    jmp .read_number

.sign_is_negative:
    mov r9d, 1
    inc r8d

.read_number:
    cmp r8d, edx
    jae .done

    movzx r10d, byte [rcx + r8]
    sub r10d, '0'

    cmp r10d, 9
    ja .apply_sign

    imul rax, rax, 10
    add rax, r10

    inc r8d
    jmp .read_number

.apply_sign:
    test r9d, r9d
    jz .done
    neg rax

.done:
    ret

; number_to_string
;   rcx : signed number
;   rdx : buffer to write to
;   r8d : buffer size
;   
;   rax : pointer to number character start
;   rdx : character count
number_to_string:

    lea r8, [rdx + r8 - 1]
    mov byte [r8], 0
    mov r11, r8

    mov rax, rcx
    xor r10d, r10d

    test rcx, rcx
    jns .prepare_loop

    neg rax

    mov r10d, 1

.prepare_loop:

    mov r9d, 10

.loop:
    xor rdx, rdx
    div r9 ; rax = rax / 10, rdx = remainder

    add dl, '0'

    dec r8
    mov byte [r8], dl

    test rax, rax
    jnz .loop

    test r10d, r10d
    jz .done

    dec r8
    mov byte [r8], '-'

.done:
    mov rax, r8
    mov rdx, r11
    sub rdx, r8

    ret

main:
    sub rsp, 56

    mov ecx, STDOUT
    call GetStdHandle
    mov rsi, rax

    mov ecx, STDIN
    call GetStdHandle
    mov rdi, rax

    ; Ask For First Number
    mov rcx, rsi
    lea rdx, [FIRST_INPUT]
    mov r8d, FIRST_INPUT_LEN
    lea r9, [error_bytes]
    mov qword [rsp + 32], 0
    call WriteFile

    ; Read First Number
    mov rcx, rdi
    lea rdx, [input_buffer]
    mov r8d, BUFFER_SIZE
    lea r9, [read_bytes]
    mov qword [rsp + 32], 0
    call ReadFile
    lea rcx, [input_buffer]
    mov edx, dword [read_bytes]
    call string_to_number
    mov r14, rax

    ; Ask For Operator
    mov rcx, rsi
    lea rdx, [OPERATOR_INPUT]
    mov r8d, OPERATOR_INPUT_LEN
    lea r9, [error_bytes]
    mov qword [rsp + 32], 0
    call WriteFile

    ; Read Operator
    mov rcx, rdi
    lea rdx, [input_buffer]
    mov r8d, BUFFER_SIZE
    lea r9, [read_bytes]
    mov qword [rsp + 32], 0
    call ReadFile
    movzx rbx, byte [input_buffer]

    ; Ask For Second Number
    mov rcx, rsi
    lea rdx, [SECOND_INPUT]
    mov r8d, SECOND_INPUT_LEN
    lea r9, [error_bytes]
    mov qword [rsp + 32], 0
    call WriteFile

    ; Read Second Number
    mov rcx, rdi
    lea rdx, [input_buffer]
    mov r8d, BUFFER_SIZE
    lea r9, [read_bytes]
    mov qword [rsp + 32], 0
    call ReadFile
    lea rcx, [input_buffer]
    mov edx, dword [read_bytes]
    call string_to_number
    mov r15, rax

    ; Find Operation

    cmp rbx, "+"
    je .add
    cmp rbx, "-"
    je .subtract
    cmp rbx, "*"
    je .multiply
    cmp rbx, "/"
    je .divide

    call print_error

    ; Compute Number

.add:
    add r14, r15
    mov rax, r14

.subtract:
    sub r14, r15
    mov rax, r14

.multiply:
    mov rax, r14
    imul rax, r15

    jmp .print_final

.divide:
    cmp r15, 0
    jne .divide_no_zero
    call print_error
.divide_no_zero:
    mov rax, r14
    cqo
    idiv r15

.print_final:
    ; Print Outcome

    mov rcx, rax
    lea rdx, [input_buffer]
    mov r8d, BUFFER_SIZE
    call number_to_string
    mov r11d, edx

    mov rcx, rsi
    lea rdx, [rax]
    mov r8d, r11d
    lea r9, [error_bytes]
    mov qword [rsp + 32], 0
    call WriteFile

    jmp .exit
    
.exit:
    xor ecx, ecx
    call ExitProcess

print_error:
    mov ecx, STDOUT
    call GetStdHandle
    mov rsi, rax

    mov rcx, rsi
    lea rdx, [ERROR_MESSAGE]
    mov r8d, ERROR_MESSAGE_LEN
    lea r9, [error_bytes]
    mov qword [rsp + 32], 0
    call WriteFile

    xor ecx, ecx
    call ExitProcess

