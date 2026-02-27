[org 0x0100]

jmp main

timer: dw 0
direction: db 'R'
location: dw 0
collision: db 0
msg1:db 'GAME-OVER';9 size
msg2:db 'GAME-WON';8 size
oldkeyboardisr:dd 0
oldtimerisr:dd 0
olddisp:times 2000 dw 0



clrscr:
pusha
mov ax,0xb800
mov es,ax
mov di,0
mov ax,0x7720;white space
mov cx,2000
l1:
stosw
loop l1
popa
ret


place_obstacles:
pusha
mov ax,0xb800
mov es,ax
mov ax,0x2220;green space

;printing right most vertical obs
mov di,158
mov cx,25
l2:
stosw
add di,158
loop l2

;printing first horizontal obs from right
mov di,1084
mov cx,10
l3:
stosw
loop l3

;printing first vertical obs from right
mov di,748
mov cx,5
l4:
stosw
add di,158
loop l4

;printing second vertical obs from right
mov di,1212
mov cx,5
l5:
stosw
add di,158
loop l5

;printing second horizontal obs from right
mov di,1000
mov cx,10
l6:
stosw
loop l6

;printing third horizontal obs from right
mov di,1966
mov cx,10
l7:
stosw
loop l7

;printing third vertical obs from right
mov di,820
mov cx,5
l8:
stosw
add di,158
loop l8

popa
ret

place_goal:
pusha
mov ax,0xb800
mov es,ax
mov di,0
mov ax,0x4420;red space
stosw
popa
ret

place_player:
pusha
mov ax,0xb800
mov es,ax
mov di,3920
mov word [location],di
mov word[es:di],0x712A;sterik with blue colour
popa
ret

gameover:
pusha
mov di,1992
mov ax,0xb800
mov es,ax
mov ah,0x07;black background with white msg
mov si,msg1
mov cx,9
gameover_loop:
lodsb
stosw
loop gameover_loop
popa
ret

gamewin:
pusha
mov di,1992
mov ax,0xb800
mov es,ax
mov ah,0x07;black background with white msg
mov si,msg2
mov cx,8
gamewin_loop:
lodsb
stosw
loop gamewin_loop
popa
ret

;function to save screen
save_screen:
pusha
push ds
push es

mov ax, 0xb800
mov ds, ax
mov ax, cs
mov es, ax
mov si, 0
mov di, olddisp
mov cx, 2000
cld
rep movsw

pop es
pop ds
popa
ret

;function to restore screen
restore_screen:
pusha
push ds
push es

mov ax, cs
mov ds, ax
mov ax, 0xb800
mov es, ax
mov si, olddisp
mov di, 0
mov cx, 2000
cld
rep movsw

pop es
pop ds
popa
ret

;code for delay
delay:
push cx
mov cx, 20 ; change the values to increase delay time
delay_loop1:
push cx
mov cx, 0xFFFF
delay_loop2:
loop delay_loop2
pop cx
loop delay_loop1
pop cx
ret


timer_isr:
pusha
cmp byte[cs:collision], 1  ; Check if game ended
je near chain_timer               ; Skip if game ended

inc word[timer]
cmp word[timer],2
je reset
mov al,0x20
out 0x20,al
popa
iret

reset:
mov word[timer],0
cmp byte[direction],'R'
jne check_left
mov di,[location]
mov ax,0xb800
mov es,ax
mov ax,0x7720;printing space on the present location
stosw
add word[location],2
mov di,[location]
cmp word[es:di],0x4420
jne next1
call gamewin
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
next1:
cmp word[es:di],0x2220
jne move_right;check for collision
;======================================================================
call gameover
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
move_right:
mov word[es:di],0x712A
mov al,0x20
out 0x20,al
popa
iret

check_left:
cmp byte[direction],'L'
jne check_up
mov di,[location]
mov ax,0xb800
mov es,ax
mov ax,0x7720
stosw
sub word[location],2
mov di,[location]
cmp word[es:di],0x4420
jne next2
call gamewin
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
next2:
cmp word[es:di],0x2220
jne move_left
;======================================================================
call gameover
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
move_left:
mov word[es:di],0x712A
mov al,0x20
out 0x20,al
popa
iret

check_up:
cmp byte[direction],'U'
jne check_down
mov di,[location]
mov ax,0xb800
mov es,ax
mov ax,0x7720
stosw
sub word[location],160
mov di,[location]
cmp word[es:di],0x4420
jne next3
call gamewin
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
next3:
cmp word[es:di],0x2220
jne move_up
;======================================================================
call gameover
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
move_up:
mov word[es:di],0x712A
mov al,0x20
out 0x20,al
popa
iret

check_down:
cmp byte[direction],'D'
jne chain_timer
mov di,[location]
mov ax,0xb800
mov es,ax
mov ax,0x7720
stosw
add word[location],160
mov di,[location]
cmp word[es:di],0x4420
jne next4
call gamewin
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
next4:
cmp word[es:di],0x2220
jne move_down
;======================================================================
call gameover
mov byte[cs:collision],1
mov al,0x20
out 0x20,al
popa
iret
move_down:
mov word[es:di],0x712A
mov al,0x20
out 0x20,al
popa
iret

chain_timer:
popa
pushf
call far [cs:oldtimerisr]
iret

keyboard_isr:
pusha
cmp byte[cs:collision], 1  ; Check if game ended
je chain_keyboard           ; Chain if game ended

in al,0x60;for keyboard scancode
cmp al,0x48;scan code for up
je up
cmp al,0x4B;scan code for left
je left
cmp al,0x4D;scan code for right
je right
cmp al,0x50;scan code for down
je down
jmp chain_keyboard

up:
mov byte[direction],'U'
jmp end_keyboard

left:
mov byte[direction],'L'
jmp end_keyboard

right:
mov byte[direction],'R'
jmp end_keyboard

down:
mov byte[direction],'D'
jmp end_keyboard

end_keyboard:
mov al,0x20
out 0x20,al
popa
iret

chain_keyboard:
popa
pushf
call far [cs:oldkeyboardisr]
iret

main:

call save_screen

call clrscr
call place_obstacles
call place_goal
call place_player

xor ax,ax
mov es,ax


mov ax,[es:8*4]
mov [oldtimerisr],ax
mov ax,[es:8*4+2]
mov [oldtimerisr+2],ax

mov ax,[es:9*4]
mov [oldkeyboardisr],ax
mov ax,[es:9*4+2]
mov [oldkeyboardisr+2],ax

; Hook interrupts
cli
mov word[es:8*4],timer_isr
mov word[es:8*4+2],cs

mov word[es:9*4],keyboard_isr
mov word[es:9*4+2],cs
sti

main_l:
cmp byte[collision],1
je end
jmp main_l
end:

call delay

call restore_screen

xor ax,ax
mov es,ax

cli
mov ax, [oldtimerisr]
mov bx, [oldtimerisr+2]
mov word[es:8*4], ax
mov word[es:8*4+2], bx

mov ax, [oldkeyboardisr]
mov bx, [oldkeyboardisr+2]
mov word[es:9*4], ax
mov word[es:9*4+2], bx
sti


mov ax, 0x4c00
int 21h