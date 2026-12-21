default rel

; Windows
extern GetStdHandle
extern WriteFile
extern ReadFile
;

STDIN equ -10
STDOUT equ -11


section .text

; nprintf
;   rcx : memory address of character buffer
;   rdx : length of character buffer to print
;   
;   rax : length of printed characters
global nprintf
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

; Input
;   rcx : memory address of output buffer
;   rdx : length of output buffer
;   r8  : memory address of input buffer
;   r9  : length of input buffer
;
;   rax : length of input read
global input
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