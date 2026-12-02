/* Day 1: Dusty Shed
 * Assemble & link program:
 *   as day1.S -o day1.o
 *   ld day1.o -o day1
 *
 * Run program:
 *   ./day1 input.csv
 */

.section .bss
    .lcomm file_buf, 65536     
    .lcomm ids, 32768        
    .lcomm counts, 32768   
    .lcomm out_buf, 32     

.section .rodata
    err_msg: .asciz "Usage: ./day1 <file.csv>\n"
    err_len = . - err_msg

.section .text
    .globl _start

_start:
    movq (%rsp), %rdi      
    cmpq $2, %rdi
    jl .Lusage_err

    movq $2, %rax             
    movq 16(%rsp), %rdi         
    xorq %rsi, %rsi           
    xorq %rdx, %rdx
    syscall
    testq %rax, %rax
    js .Lexit_err
    movq %rax, %r12          

    xorq %rax, %rax           
    movq %r12, %rdi
    leaq file_buf(%rip), %rsi
    movq $65536, %rdx
    syscall
    testq %rax, %rax
    js .Lexit_err
    movq %rax, %r13          

    movq $3, %rax         
    movq %r12, %rdi
    syscall

    leaq file_buf(%rip), %rsi  
    leaq (%rsi, %r13), %r14    
    xorq %r15, %r15             

.Lparse_loop:
    cmpq %r14, %rsi
    jge .Lfind_top3

    movzbq (%rsi), %rax
    subq $'0', %rax
    cmpq $9, %rax
    jbe .Lparse_number
    incq %rsi
    jmp .Lparse_loop

.Lparse_number:
    xorq %rbx, %rbx
        
.Ldigit_loop:
    cmpq %r14, %rsi
    jge .Lrecord_id
    movzbq (%rsi), %rax
    subq $'0', %rax
    cmpq $9, %rax
    ja .Lrecord_id
    imulq $10, %rbx
    addq %rax, %rbx
    incq %rsi
    jmp .Ldigit_loop

.Lrecord_id:
    xorq %rcx, %rcx
    leaq ids(%rip), %rdi
    leaq counts(%rip), %rdx

.Lsearch_loop:
    cmpq %r15, %rcx
    jge .Linsert_new
    cmpq %rbx, (%rdi, %rcx, 8)
    je .Lfound_existing
    incq %rcx
    jmp .Lsearch_loop

.Lfound_existing:
    incq (%rdx, %rcx, 8)
    jmp .Lparse_loop

.Linsert_new:
    cmpq $4096, %r15      
    jge .Lparse_loop
    movq %rbx, (%rdi, %r15, 8)
    movq $1, (%rdx, %r15, 8)
    incq %r15
    jmp .Lparse_loop

.Lfind_top3:
    xorq %r8, %r8           
    xorq %r9, %r9            
    xorq %r10, %r10             
    xorq %r11, %r11          
    xorq %r12, %r12            
    xorq %r13, %r13           

    xorq %rcx, %rcx
    leaq ids(%rip), %rdi
    leaq counts(%rip), %rdx

.Ltop_loop:
    cmpq %r15, %rcx
    jge .Lcompute_product

    movq (%rdx, %rcx, 8), %rax  
    movq (%rdi, %rcx, 8), %rbx  

    cmpq %r8, %rax
    jle .Lcheck_second

    movq %r9, %r10
    movq %r12, %r13
    movq %r8, %r9
    movq %r11, %r12
    movq %rax, %r8
    movq %rbx, %r11
    jmp .Lnext_top

.Lcheck_second:
    cmpq %r9, %rax
    jle .Lcheck_third

    movq %r9, %r10
    movq %r12, %r13
    movq %rax, %r9
    movq %rbx, %r12
    jmp .Lnext_top

.Lcheck_third:
    cmpq %r10, %rax
    jle .Lnext_top

    movq %rax, %r10
    movq %rbx, %r13

.Lnext_top:
    incq %rcx
    jmp .Ltop_loop

.Lcompute_product:
    movq %r11, %rax
    mulq %r12                   
    mulq %r13               

    leaq out_buf+31(%rip), %rsi
    movb $'\n', (%rsi)
    movq $1, %r8            
    movq $10, %rcx

.Litoa_loop:
    xorq %rdx, %rdx
    divq %rcx               
    addb $'0', %dl
    decq %rsi
    movb %dl, (%rsi)
    incq %r8
    testq %rax, %rax
    jnz .Litoa_loop

    movq $1, %rax             
    movq $1, %rdi             
    movq %r8, %rdx
    syscall

    movq $60, %rax         
    xorq %rdi, %rdi
    syscall

.Lusage_err:
    movq $1, %rax
    movq $2, %rdi          
    leaq err_msg(%rip), %rsi
    movq $err_len, %rdx
    syscall

.Lexit_err:
    movq $60, %rax
    movq $1, %rdi
    syscall
