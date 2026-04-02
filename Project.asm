org 100h

.data
mainMenu db 13,10,'===== NUMBER SYSTEM MENU ====='
         db 13,10,'1) Dec to Bin'
         db 13,10,'2) Dec to Hex'
         db 13,10,'3) Bin to Dec'
         db 13,10,'4) Hex to Dec'
         db 13,10,'Choice: $'

askNum   db 13,10,'Input value: $'
showRes db 13,10,'Output: $'

value dw 0
temp  db 20 dup(?)

.code
start:
    mov dx,offset mainMenu
    mov ah,09h
    int 21h

    mov ah,01h
    int 21h
    sub al,'0'

    cmp al,1
    je D2B
    cmp al,2
    je D2H
    cmp al,3
    je B2D
    cmp al,4
    je H2D
    jmp finish

; ===== READ DECIMAL =====
READ_DECIMAL:
    mov value,0
rd_loop:
    mov ah,01h
    int 21h
    cmp al,13
    je rd_done
    sub al,'0'
    mov ah,0
    mov bx,ax
    mov ax,value
    mov cx,10
    mul cx
    add ax,bx
    mov value,ax
    jmp rd_loop
rd_done:
    ret

; ===== DEC ? BIN =====
D2B:
    mov dx,offset askNum
    mov ah,09h
    int 21h
    call READ_DECIMAL

    mov ax,value
    lea di,temp
    mov cx,0
bin_loop:
    xor dx,dx
    mov bx,2
    div bx
    add dl,'0'
    mov [di],dl
    inc di
    inc cx
    cmp ax,0
    jne bin_loop

    mov dx,offset showRes
    mov ah,09h
    int 21h
print_bin:
    dec di
    mov dl,[di]
    mov ah,02h
    int 21h
    loop print_bin
    jmp finish

; ===== DEC ? HEX =====
D2H:
    mov dx,offset askNum
    mov ah,09h
    int 21h
    call READ_DECIMAL

    mov ax,value
    lea di,temp
    mov cx,0
hex_loop:
    xor dx,dx
    mov bx,16
    div bx
    cmp dl,9
    jbe hex_num
    add dl,55
    jmp save_hex
hex_num:
    add dl,'0'
save_hex:
    mov [di],dl
    inc di
    inc cx
    cmp ax,0
    jne hex_loop

    mov dx,offset showRes
    mov ah,09h
    int 21h
print_hex:
    dec di
    mov dl,[di]
    mov ah,02h
    int 21h
    loop print_hex
    jmp finish

; ===== BIN ? DEC =====
B2D:
    mov dx,offset askNum
    mov ah,09h
    int 21h
    mov value,0
bin_read:
    mov ah,01h
    int 21h
    cmp al,13
    je show_dec
    sub al,'0'
    mov ah,0
    mov bx,ax
    mov ax,value
    mov cx,2
    mul cx
    add ax,bx
    mov value,ax
    jmp bin_read

; ===== HEX ? DEC =====
H2D:
    mov dx,offset askNum
    mov ah,09h
    int 21h
    mov value,0
hex_read:
    mov ah,01h
    int 21h
    cmp al,13
    je show_dec

    cmp al,'a'
    jb skip
    cmp al,'f'
    ja skip
    sub al,32
skip:
    cmp al,'9'
    jbe digit
    sub al,'A'-10
    jmp cont
digit:
    sub al,'0'
cont:
    mov ah,0
    mov bx,ax
    mov ax,value
    mov cx,16
    mul cx
    add ax,bx
    mov value,ax
    jmp hex_read

show_dec:
    mov dx,offset showRes
    mov ah,09h
    int 21h
    mov ax,value
    call PRINT_DECIMAL
    jmp finish

; ===== PRINT DECIMAL =====
PRINT_DECIMAL proc
    mov cx,0
pd_loop:
    xor dx,dx
    mov bx,10
    div bx
    push dx
    inc cx
    cmp ax,0
    jne pd_loop
pd_out:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop pd_out
    ret
PRINT_DECIMAL endp

finish:
    mov ah,4Ch
    int 21h