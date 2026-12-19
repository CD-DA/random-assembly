default rel

extern ExitProcess
extern GetStdHandle
extern WriteFile

STDOUT equ -11

section .rdata
	hello db "Hello, world!", 10, 0
	hello_len equ $ - hello

section .bss
	bytes_written resd 1

section .text
	global main

main:
	sub rsp, 56

	; Get terminal process ID
	mov ecx, STDOUT
	call GetStdHandle

	; Print terminal
	mov rcx, rax
	lea rdx, [hello]
	mov r8d, hello_len
	lea r9, [bytes_written]
	mov qword [rsp + 32], 0
	call WriteFile

	; Exit
	xor ecx, ecx
	call ExitProcess