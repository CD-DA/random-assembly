
default rel

; Memory
extern malloc
extern calloc
extern memory_free

; String
extern string_to_int64_t
extern int64_t_to_string

; HashMap Layout:
;   size    : uint64_t, amount of buckets
;   buckets : qword, memory address of bucket array

; HashMap Entry Layout:
;   next_entry   : qword, memory address of next entry
;   key     : qword, varying
;   value   : qword, varying

section .text

; hashmap_init
;   rcx : initial bucket count, unsigned, power of two
;   rdx  : memory address of dword error : -1 if memory failure, 0 if normal, 1 if improper bucket count
;   
;   rax : memory address of hashmap
global hashmap_init
hashmap_init:
    test rcx, rcx
    jz .quick_exit

    lea r8, [rcx - 1]
    test rcx, r8
    jz .quick_exit

    sub rsp, 40

    mov dword [rdx], 0
    mov [rsp + 48], rdx

    mov [rsp + 56], rdi
    mov [rsp + 64], rbx

    mov rdi, rcx

    imul rcx, rcx, 8           ; 8, entry pointer
    call calloc

    test rax, rax
    jz .exit_bucket_array
    
    mov rbx, rax

    mov rcx, 16                 ; 8 + 8, size + bucket_array
    call malloc

    test rax, rax
    jz .exit_error_cleanup

    mov [rax], rdi
    mov [rax + 8], rbx

.exit:
    mov rbx, [rsp + 64] 
    mov rdi, qword [rsp + 56]

    add rsp, 40

    ret

.exit_error_cleanup:
    mov rcx, rbx
    call memory_free

    xor rax, rax

.exit_bucket_array:
    mov rdx, qword [rsp + 48]
    mov dword [rdx], -1

    jmp .exit

.quick_exit:
    mov dword [rdx], 1
    xor rax, rax

    ret

; hashmap_insert
;   rcx : memory address of hashmap
;   rdx : qword key
;   r8  : qword value
;   
;   rax : dword operation status : -2 if invalid hashmap address, 0 if found key and replaced value, 1 if key unfound and new entry
global hashmap_insert
hashmap_insert:
    test rcx, rcx
    jz .abrupt_exit

    sub rsp, 40

    mov [rsp + 48], rcx
    mov [rsp + 56], rdx
    mov [rsp + 64], r8

    mov rcx, rdx
    call generic_int64_hash

    mov rcx, [rsp + 48]
    mov r9, [rcx]
    dec r9
    and rax, r9

    mov r10, [rcx + 8]
    lea r10, [r10 + rax * 8]

    mov rdx, [rsp + 56]

.loop:
    mov r11, [r10]

    test r11, r11
    jz .no_key

    cmp [r11 + 8], rdx
    je .found_key

    mov r10, r11
    jmp .loop

.no_key:

    mov [rsp + 48], r10

    mov rcx, 24                 ; 8 + 8 + 8 : next, key, value
    call malloc

    test rax, rax
    jz .exit_entry_create_fail

    mov [rax], qword 0

    mov rdx, [rsp + 56]
    mov [rax + 8], rdx

    mov r8, [rsp + 64]
    mov [rax + 16], r8

    mov r10, [rsp + 48]
    mov [r10], rax

    mov rax, 1
    jmp .exit

.found_key:
    mov rax, [rsp + 64]
    mov [r11 + 16], rax

    xor rax, rax
    jmp .exit

.exit_entry_create_fail:
    mov rax, -2

.exit:
    add rsp, 40

    ret

.abrupt_exit:
    mov rax, -1

    ret

; hashmap_get
;   rcx : memory address of hashmap
;   rdx : qword key
;   r8 : default value
;   
;   rax : qword value
global hashmap_get
hashmap_get:
    test rcx, rcx
    jz .exit_invalid_memory

    sub rsp, 40

    mov [rsp + 48], rcx
    mov [rsp + 56], rdx
    mov [rsp + 64], r8

    mov rcx, rdx
    call generic_int64_hash

    mov rcx, [rsp + 48]
    mov r9, [rcx]
    dec r9
    and rax, r9

    mov r10, [rcx + 8]
    mov r10, [r10 + rax * 8]

    mov rdx, [rsp + 56]

    test r10, r10
    jz .no_key

.loop:
    cmp [r10 + 8], rdx
    je .found_key

    mov r10, [r10]

    test r10, r10
    jnz .loop

.no_key:
    mov rax, [rsp + 64]

    jmp .exit

.found_key:
    mov rax, [r11 + 16]

.exit:
    add rsp, 40

    ret

.exit_invalid_memory:
    mov rax, r8

    ret

; hashmap_free
;   rcx : memory address of hashmap
;
;   rax : void
global hashmap_free
hashmap_free:
    sub rsp, 40

    test rcx, rcx
    jz .exit

    mov [rsp + 48], rbx
    mov rbx, rcx

    mov [rsp + 56], rdi
    mov rdi, [rcx + 8]

    test rdi, rdi
    jz .free_hashmap_object

    mov [rsp + 64], rsi
    xor rsi, rsi

    mov [rsp + 72], r12

.entry_loop_start:
    mov r12, [rdi + rsi * 8]

.entry_loop:
    test r12, r12
    jz .entry_loop_end

    mov rcx, r12
    mov r12, [r12]
    call memory_free
    
    jmp .entry_loop

.entry_loop_end:
    inc rsi

    cmp rsi, [rbx]
    jb .entry_loop_start

.free_bucket_array:
    mov rcx, rdi
    call memory_free

    mov rsi, [rsp + 64]
    mov r12, [rsp + 72]

.free_hashmap_object:
    mov rcx, rbx
    call memory_free

    mov rbx, [rsp + 48]
    mov rdi, [rsp + 56]

.exit:
    add rsp, 40

    ret

; generic_int64_hash
;   rcx : int64_t to hash
;
;   rax : hashed int64_t
global generic_int64_hash
generic_int64_hash:
    call SplitMix64

    ret

; SplitMix64
;   rcx : int64_t to hash
;
;   rax : hashed int64_t
SplitMix64:
    mov rdx, rcx
    shr rcx, 30
    xor rcx, rdx
    mov rax, 0xBF58476D1CE4E5B9
    imul rcx, rax

    mov rdx, rcx
    shr rcx, 27
    xor rcx, rdx
    mov rax, 0x94D049BB133111EB
    imul rcx, rax

    mov rax, rcx
    shr rcx, 31
    xor rax, rcx

    ret