[org 0x7c00]
[bits 16]

start:
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7c00
    mov [BOOT_DRIVE], dl

    ; Read kernel (loading more sectors now)
    mov ah, 0x02
    mov al, 32         ; READ 32 SECTORS (16KB) - C kernels are large!
    mov ch, 0
    mov dh, 0
    mov cl, 2          ; Start at sector 2 (matches Makefile seek=1)
    mov dl, [BOOT_DRIVE]
    mov bx, 0x1000     ; Load kernel to 0x1000
    int 0x13
    jc disk_error      ; If carry flag is set, disk read failed

    ; Switch to Protected Mode
    cli                     
    lgdt [gdt_descriptor]   
    mov eax, cr0
    or eax, 0x1             
    mov cr0, eax
    jmp 0x08:init_pm        

[bits 32]
init_pm:
    mov ax, 0x10        
    mov ds, ax
    mov ss, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    ; IMPORTANT: Set up the 32-bit stack for C code
    mov ebp, 0x90000
    mov esp, 0x90000

    ; DEBUG: Write 'P' to screen
    mov [0xb8002], byte 'P'
    mov [0xb8003], byte 0x0F

    jmp 0x1000          ; Jump to kernel entry point

disk_error:
    mov ah, 0x0e
    mov al, 'E'         ; Prints 'E' if disk fails
    int 0x10
    jmp $

; Minimal GDT
gdt_start:
    dq 0x0
gdt_code:
    dw 0xffff, 0x0, 0x9a00, 0x00cf
gdt_data:
    dw 0xffff, 0x0, 0x9200, 0x00cf
gdt_end:
gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

BOOT_DRIVE db 0
times 510-($-$$) db 0
dw 0xaa55