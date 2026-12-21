
default rel

; Memory
extern calloc

; String
extern string_to_int64_t
extern int64_t_to_string

; HashMap Layout:
;   buckets : qword, memory address of bucket array
;   size    : uint64_t, amount of buckets

; HashMap Entry Layout:
;   entry   : qword, memory address of next entry
;   key     : varying
;   value   : varying

section .text

; hashmap_init
;   rcx : initial bucket count
;   rdx : byte count of key
;   r8  : byte count of value
;   r9  : memory address of dword error : -1 if memory failure, 0 otherwise
;   
;   rax : memory address of hashmap
global hashmap_init
hashmap_init:
    sub rsp, 40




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
    imul rcx, rcx, 0xBF58476D1CE4E5B9

    mov rdx, rcx
    shr rcx, 27
    xor rcx, rdx
    imul rcx, rcx, 0x94D049BB133111EB

    mov rax, rcx
    shr rcx, 31
    xor rax, rcx

    ret