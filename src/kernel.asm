[bits 16]
[org 0x1000]

GRID_W      equ 40
GRID_H      equ 25
COLOR_BG    equ 0x00
COLOR_SNAKE equ 0x0a
COLOR_FOOD  equ 0x0c
COLOR_WALL  equ 0x09

kernel_start:
    ; set vga mode
    mov ax, 0x0013
    int 0x10

    ; point es to vga mem
    mov ax, 0xA000
    mov es, ax

reset_game:
    ; clear screen
    xor di, di
    mov cx, 320 * 200
    mov al, COLOR_BG
    rep stosb

    ; draw top and bottom walls
    mov cx, GRID_W
.draw_borders:
    mov bx, cx
    dec bx
    mov al, COLOR_WALL
    mov dx, 0
    call draw_block
    mov dx, GRID_H - 1
    call draw_block
    loop .draw_borders

    ; reset snake state
    mov word [snake_len], 3
    mov byte [dir_x], 1
    mov byte [dir_y], 0

    mov byte [snake_x], 10
    mov byte [snake_y], 12
    mov byte [snake_x + 1], 9
    mov byte [snake_y + 1], 12
    mov byte [snake_x + 2], 8
    mov byte [snake_y + 2], 12

    call spawn_food

game_loop:
    ; read keyboard input
    mov ah, 0x01
    int 0x16
    jz .no_key

    mov ah, 0x00
    int 0x16

    cmp al, 'w'
    je .up
    cmp al, 's'
    je .down
    cmp al, 'a'
    je .left
    cmp al, 'd'
    je .right
    jmp .no_key

.up:
    cmp byte [dir_y], 1
    je .no_key
    mov byte [dir_x], 0
    mov byte [dir_y], -1
    jmp .no_key
.down:
    cmp byte [dir_y], -1
    je .no_key
    mov byte [dir_x], 0
    mov byte [dir_y], 1
    jmp .no_key
.left:
    cmp byte [dir_x], 1
    je .no_key
    mov byte [dir_x], -1
    mov byte [dir_y], 0
    jmp .no_key
.right:
    cmp byte [dir_x], -1
    je .no_key
    mov byte [dir_x], 1
    mov byte [dir_y], 0

.no_key:
    ; erase tail
    mov bx, [snake_len]
    dec bx
    movzx dx, byte [snake_y + bx]
    movzx bx, byte [snake_x + bx]
    mov al, COLOR_BG
    call draw_block

    ; shift body
    mov cx, [snake_len]
    dec cx
.shift_loop:
    mov bx, cx
    mov al, [snake_x + bx - 1]
    mov [snake_x + bx], al
    mov al, [snake_y + bx - 1]
    mov [snake_y + bx], al
    loop .shift_loop

    ; move the head
    mov al, [dir_x]
    add [snake_x], al
    mov al, [dir_y]
    add [snake_y], al

    ; wrap left and right
    cmp byte [snake_x], 0
    jge .check_right
    mov byte [snake_x], GRID_W - 1
.check_right:
    cmp byte [snake_x], GRID_W
    jl .check_walls
    mov byte [snake_x], 0

.check_walls:
    ; check top and bottom wall collision
    cmp byte [snake_y], 0
    jle reset_game
    cmp byte [snake_y], GRID_H - 1
    jge reset_game

    ; check self collision
    mov cx, [snake_len]
    dec cx
    mov bx, 1
.self_check:
    mov al, [snake_x]
    cmp al, [snake_x + bx]
    jne .next_seg
    mov al, [snake_y]
    cmp al, [snake_y + bx]
    je reset_game
.next_seg:
    ; food collision
    mov al, [snake_x]
    cmp al, [food_x]
    jne .draw_head
    mov al, [snake_y]
    cmp al, [food_y]
    jne .draw_head

    ; copy current tail pos
    mov bx, [snake_len]
    mov al, [snake_x + bx - 1]
    mov [snake_x + bx], al
    mov al, [snake_y + bx - 1]
    mov [snake_y + bx], al

    inc word [snake_len]
    call spawn_food
.draw_head:
    movzx bx, byte [snake_x]
    movzx dx, byte [snake_y]
    mov al, COLOR_SNAKE
    call draw_block

    ; frame delay
    mov ah, 0x86
    mov cx, 0x0001
    mov dx, 0xADB0
    int 0x15

    jmp game_loop

spawn_food:
    mov ah, 0x00
    int 0x1A

    mov ax, dx
    xor dx, dx
    mov bx, GRID_W
    div bx
    mov [food_x], dl

    mov ax, cx
    add ax, [snake_len]
    xor dx, dx
    mov bx, GRID_H - 2
    div bx
    inc dl
    mov [food_y], dl

    movzx bx, byte [food_x]
    movzx dx, byte [food_y]
    mov al, COLOR_FOOD
    call draw_block
    ret

draw_block:
    push ax
    push bx
    push cx
    push dx

    imul di, dx, 2560
    shl bx, 3
    add di, bx

    mov cx, 8
.row_loop:
    push cx
    mov cx, 8
    rep stosb
    add di, 320 - 8
    pop cx
    loop .row_loop

    pop dx
    pop cx
    pop bx
    pop ax
    ret

snake_len dw 3
dir_x     db 1
dir_y     db 0
food_x    db 20
food_y    db 12
snake_x   times 256 db 0
snake_y   times 256 db 0

times 2048 - ($ - $$) db 0
