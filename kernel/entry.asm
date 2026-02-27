[bits 32]
global _start
extern kernel_main

section .text._start
_start:
    ; Print 'K' to the top-left of the screen to prove we are here
    ; 0xb8000 is the start of VGA memory
    mov [0xb8000], byte 'K'      ; Character
    mov [0xb8001], byte 0x0f      ; White text on black background

    call kernel_main             ; Call your C function
    jmp $                        ; Infinite loop if the kernel returns