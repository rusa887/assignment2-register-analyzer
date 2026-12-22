section .data
    value_a dq 100
    value_b dq 250
    value_c dq 500
    byte_data db 0x3A
    word_data dw 0x1234
    
    numbers dq 10, 20, 30, 40, 50
    direct_result dq 0
    indirect_result dq 0
    indexed_result dq 0
    second_result dq 0
    third_result dq 0
    fifth_result dq 0
    
    bit_a db 0x3C
    bit_b db 0x0F
    and_result db 0
    or_result db 0
    xor_result db 0
    not_result db 0

section .text
global main

main:
    push rbp
    mov rbp, rsp
    push rbx

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]
    
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD
    
    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    mov rax, [numbers]
    mov [direct_result], rax

    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_result], rax

    mov rax, [rbx + 8]
    mov [second_result], rax

    mov rax, [rbx + 16]
    mov [third_result], rax

    mov rcx, 3
    mov rax, [rbx + rcx*8 + 8]
    mov [fifth_result], rax
    
    pop rbx
    
    mov rax, 25
    sub rax, 25

    mov ax, 3
    sub ax, 5

    mov al, 127
    add al, 1
    
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al

    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    mov al, [bit_a]
    not al
    mov [not_result], al

    xor rax, rax
    pop rbp
    ret