IDEAL
MODEL small
STACK 100h
DATASEG
; הערות לבגרות 
; להוסיף כפתור יציאה 
; להזיז ימינה חלק מהקוד כדי שהיה יותר קריא 
; לתקן את הבאג שהמשחק נתקע עם נלחץ על שחקן שלא יכול לזוז 
; --------------------------
; Your variables here
; --------------------------
; board array 
; bit 1 = color of the Square (0  white , 1 = black)
; bit 2 = black tool (0 = false , 1 = tue)
; bit 3 = white tool (0=false, 1 = true)
; bit 4 = if king or not (0 = regular , 1 = king
; bit 5 = if the player can move to this Square  (0 = no , 1 = yes)
board db 0,5,0,5,0,5,0,5
db 5,0,5,0,5,0,5,0
db 0,5,0,5,0,5,0,5
db 1,0,1,0,1,0,1,0
db 0,1,0,1,0,1,0,1 
db 3,0,3,0,3,0,3,0
db 0,3,0,3,0,3,0,3
db 3,0,3,0,3,0,3,0
turn db 0 ; 0= white turn , 1= black turn 
black_win db "the black player win",0
white_win db "the white player win",0
white_square_color db 42h
black_square_color db 0ah
white_tool_color db 0fh
blak_tool_color db 13h
border_color db 4h
x db 0
y db 0
winner db 0 ; 0=no winner , 10b =black win, 11 = white win
mouse_click db 0 ;(if the mouse preesed =1 and if not =0)
click_square db 0; the square cod of the square
king_color db 0eh ; yellow 
cheack_mod db 0 ; 0= cheack if clicked on tool on his turn 1= cheack if clicked on tool that you can go to
last_tool_clicked db 0 ; the last clicked on tool
is_legal db 0 ;cheack if the movment wat legal 0= true 1=false
CODESEG
start:
	mov ax, @data
	mov ds, ax
; --------------------------
; Your code here
; --------------------------
	call graphic_mode
	call set_mouse
	call draw_bord
main_loop:
	call check_win
	call cheack_king
	@@do_again:
	mov [cheack_mod],0
	call wait_for_mouse_click
	call cheack_move
	call cheack_eat 
	call cheak_legal
	cmp [is_legal],0
	jne @@do_again
	mov [cheack_mod],1
	call wait_for_mouse_click
	call make_move
	call eat
	call clean_bord
	xor [turn],1
	jmp main_loop
exit:
	mov ax, 4c00h
	int 21h
;=========================================
;
; 
;
;
;=========================================


proc graphic_mode
	push ax 
	mov ax,13
	int 10h
	pop ax
	ret
endp graphic_mode
;=========================================
; draw_square
; get the var from the stock
; first push = x (bp+10)
; second push = y (bp+8)
; third push = size (bp+6)
; the 4 push = color (bp+4)
; 
;=========================================
proc draw_square 
 
	push bp
	mov bp,sp 
	push ax
	push bx
	push cx
	push dx
	mov dx,[bp+8]
	mov bx,0
@@loop_big:
	mov cx,[bp+10]
	mov bl ,0
@@loop_small:
	push bx
	mov bx,0
	mov ah ,0ch
	mov al,[bp+4]
	int 10h
	pop bx
	cmp bl,[bp+6]
	inc bl
	inc cx
	jb @@loop_small
;end of the small loop 
	cmp bh,[bp+6]
	inc bh
	inc dx
	jb @@loop_big 
	pop dx 
	pop cx
	pop bx
	pop ax
	pop bp
	ret 8
endp draw_square
;=========================================
; draw_square2 
; draw the square with the date
; of the bord 
; first push = square cod (bp+4)
;=========================================
proc draw_square2 
	call hide_mouse
	push bp
	mov bp ,sp
	push ax
	push bx
	push cx
	push dx
	mov ax,[bp+4]
	push ax 
	call get_loction
	mov bx,[bp+4]
	mov al,[bx] ; נותן את המספר שבמיקום
	cmp al,0
	je @@draw_white_square
	cmp al,1
	je @@draw_black_square
	cmp al,3
	je @@draw_black_square_with_black_tool
	cmp al,5
	je @@draw_black_square_with_white_tool
	jmp @@cheacking_part2 ; בגלל שלקפיצה יש גבול


	jmp @@finish
@@draw_white_square:
	push cx 
	push dx
	push 25
	mov al,[white_square_color]
	mov ah,0
	push ax
	call draw_square
	jmp @@finish

@@draw_black_square:
	push cx 
	push dx
	push 25
	mov al,[black_square_color]
	mov ah,0
	push ax
	call draw_square
	jmp @@finish

@@draw_black_square_with_black_tool:
	push cx 
	push dx
	push 25
	mov al,[black_square_color]
	mov ah,0
	push ax
	call draw_square
	add cx,6
	add dx,6
	mov al,[blak_tool_color]
	push cx
	push dx 
	push 13
	push ax
	call draw_square
	jmp @@finish

@@draw_black_square_with_white_tool:
	push cx 
	push dx
	push 25
	mov al,[black_square_color]
	mov ah,0
	push ax
	call draw_square
	add cx,6
	add dx,6
	mov al,[white_tool_color]
	push cx
	push dx 
	push 13
	push ax
	call draw_square
	jmp @@finish

@@cheacking_part2:
	cmp al,17 
	je @@draw_black_square_with_Square_border
	cmp al,11
	je  @@draw_black_square_with_black_king
	cmp al,13
	je @@draw_black_square_with_white_king
	jmp @@finish

@@draw_black_square_with_Square_border:
	push cx
	push dx
	push 25 
	mov al,[black_square_color]
	mov ah,0
	push ax
	call draw_square
	push cx
	push dx 
	push 25
	mov al,[border_color]
	push ax
	call draw_square_border
	jmp @@finish

@@draw_black_square_with_black_king:
	push cx 
	push dx
	push 25
	mov al,[black_square_color]
	mov ah,0
	push ax
	call draw_square
	add cx,6 
	add dx,6
	mov al,[blak_tool_color]
	push cx
	push dx 
	push 13
	push ax
	call draw_square
	push cx
	push dx 
	push 13
	mov al,[king_color] ; beacuse the var is one byte and push is word
	mov ah,0
	push ax 
	call draw_square_border
	jmp @@finish

@@draw_black_square_with_white_king:
	push cx 
	push dx
	push 25
	mov al,[black_square_color]
	mov ah,0
	push ax
	call draw_square
	add cx,6 
	add dx,6
	mov al,[white_tool_color]
	push cx
	push dx 
	push 13
	push ax
	call draw_square
	push cx
	push dx 
	push 13
	mov al,[king_color] ; beacuse the var is one byte and push is word
	mov ah,0
	push ax 
	call draw_square_border
	jmp @@finish


@@finish:
	pop dx 
	pop cx 
	pop bx
	pop ax 
	pop bp
	call show_mouse
	ret 2
endp draw_square2
;=========================================
; get_loction
; give the x and y from the square cod
; return cx= x dx=y
; first push = square cod offset(bp+4)
; dx = y
; cx = x
;=========================================
proc get_loction
	push bp
	mov bp,sp
	push ax 
	push bx
	mov dl, 8
	mov ax,[bp+4]
	div dl
	mov cl,ah
	mov dl,al 
	mov ch,0

	mov  al,25
	mul dl
	mov ah,0
	push ax ; מכניס את ערך ה y
	mov  al,25
	mul cl
	mov cx,ax
	add cx,80
	pop dx ; מוציא את ערך ה y 
	pop bx 
	pop ax 
	pop bp
	ret 2
endp get_loction
;=========================================
; draw bord 
; use draw 2 64 times
; to draw the bord
;
;=========================================
proc draw_bord
	mov ax,0 ; the number of squares
@@here:
	push ax 
	call draw_square2
	inc ax
	cmp ax,64
	jb @@here
	mov ax,1
	int 33h
	ret
endp draw_bord

;=========================================
; debug 
; get char ascii 
; and print it
; first push ascii code (bp+4)
;=========================================
proc debug
	push bp 
	mov bp,sp 
	push ax
	push dx
	mov ah,2
	mov dl,[bp+4]
	int 21h
	pop dx 
	pop ax 
	pop bp
	ret 2 
endp debug

;=========================================
; check_win 
; check if the game end 
;  and if so will print on the screen who is the winner
;
;=========================================
proc check_win
	push ax
	call check_win_black
	call check_win_white
	cmp [winner],0
	je @@finish_checking
	cmp [winner],10b
	je @@black_win

;white win:
	mov ax,offset white_win
	push ax
	call print_char_arr
	call quit
	jmp @@finish_checking

@@black_win:
	mov ax, offset black_win
	push ax 
	call print_char_arr
	call quit

@@finish_checking:
	pop ax
	ret
endp check_win

;=========================================
; check_win_black
; check if the black player win  
; and if the black player win put 
;  10b on the winner var
; בודק אם במסך יש שחקן לבן ואם כן שם 
; cX=1 
;=========================================
proc check_win_black
	push ax 
	push bx
	push cx
	xor cx,cx
	mov bx,offset board
@@black_loop:
	mov al,[bx]
	cmp al,5
	je @@black2
	cmp al,13
	je @@black2
	jmp @@skip_black
@@black2:
	mov cx,1
@@skip_black:
	inc bx
	cmp bx,64
	jb @@black_loop
	cmp cx,0
	jne @@no_win
	mov [winner],10b
@@no_win:
	pop cx
	pop bx
	pop ax
	ret
endp check_win_black

;=========================================
; check_win_white
; check if the white player win  
; and if the white player win put 
;  11b on the winner var
; בודק אם במסך יש שחקן שחור ואם כן שם 
; cX=1 
;=========================================
proc check_win_white
	push ax 
	push bx
	push cx
	xor cx,cx
	mov bx,offset board
@@white_loop:
	mov al,[bx]
	cmp al,3
	je @@white2
	cmp al,11
	je @@white2
	jmp @@skip_white
@@white2:
	mov cx,1
@@skip_white:
	inc bx
	cmp bx,64
	jb @@white_loop
	cmp cx,0
	jne @@no_win
	mov [winner],11b
@@no_win:
	pop cx
	pop bx
	pop ax
	ret
endp check_win_white

;=========================================
; print_char_arr 
; get the offset of the first char 
; in the arr from the stock
; and print until zero 
; first push = offset of the first char (bp+4)
;=========================================
proc print_char_arr
	push bp
	mov bp,sp
	push ax 
	push bx 
	push dx
	mov bx,[bp+4]
@@print_loop:
	mov dh,[bx]
	cmp dh,0
	je @@end_print_loop
	mov ah,02
	mov dl,[bx]
	int 21h
	inc bx
	jmp @@print_loop
@@end_print_loop:
	pop dx
	pop bx
	pop ax
	pop bp
	ret 2
endp print_char_arr
;=========================================
; set mouse 
; show the mouse on the screen 
; and call the mouse proc
;
;=========================================
proc set_mouse
	mov ax,0 
	int 33h ; מהתחל עכבר
	;mov ax,1
	;int 33h ; מראה עכבר על המסך
	mov ax,seg mouse
	mov es,ax
	mov dx,offset mouse
	mov ax,0ch
	mov cx,4 ; עכבר אסניכרוני בשחרור לחיצה שמלאית
	int 33h
	ret
endp set_mouse
;=========================================
; עכבר אסניכרוני
; get the loction of the click 
;  cheack if the loction is legal
; change the loction to square cod 
; put the square code on var
;=========================================
proc mouse far
	mov [mouse_click],1
	shr cx,1
	sub cx,80
	mov ax,cx
	mov cx,25  ; ממיר את המיקום לקוד של הריבוע ואחר כך בודק האם תקין
	div cl
	mov cx,ax
	mov ax,dx
	mov dx,25
	div dl
	mov dx,ax 
	mov al,8
	mul dl
	add al,cl
	mov ah,0

; שומר את הריבוע שנלחץ 
	mov bx,ax
	mov al,[bx] ; כדי לבצע את הבדיקות בהמשך הפעולה
	mov [click_square],bl

	cmp [cheack_mod],1
	je @@cheack_move
	mov [last_tool_clicked],bl
; cheack if the player click on his tool 
	mov ah,[turn]
	cmp ah,1
	je @@case_black
;case white
	cmp al,5
	je @@end_mouse
	cmp al,13 
	je @@end_mouse
	jmp @@mouse_false
@@case_black:
	cmp al,3
	je @@end_mouse
	cmp al,11
	je @@end_mouse
	jmp @@mouse_false
; cheack if the player can go to this square 

@@cheack_move: 
	cmp al,17
	je @@end_mouse
	jmp @@mouse_false
; click not in the right place
@@mouse_false:
	mov [mouse_click],0
@@end_mouse:
	ret 
endp mouse
;=========================================
; wait_for_mouse_click 
; rest the mouse_click var 
; and wait unitl the mouse_click var =1 
;=========================================
proc wait_for_mouse_click
	mov [mouse_click],0
@@no_click:
	cmp [mouse_click],0
	je @@no_click
	ret
endp wait_for_mouse_click
;=========================================
; debug2 
;  wait for input and save ax
;=========================================
proc debug2
	push ax 
	mov ah,1
	int 21h 
	pop ax 
	ret 
endp debug2

;=========================================
; draw_square_border
;  first push = start x loction (bp+10)
; second push = start y loction (bp+8)
; third push = size (bp+6)
; the 4 push = color (bp+4)
;=========================================
proc draw_square_border
	push bp
	mov bp,sp 
	push ax 
	push bx 
	push cx 
	push dx
	push di 
	inc [byte bp+6]
	mov cx,[bp+10]
	mov dx,[bp+8]
	mov di,[bp+6]
	mov ax,[bp+4]
	push cx
	push dx 
	push di 
	push ax 
	call draw_horizontal_line
	push cx
	push dx 
	push di 
	push ax 
	call draw_vertical_line
	add dx,[bp+6] ; increes the y to drew the lower line 
	dec dx ; to get to the right point 
	push cx
	push dx 
	push di 
	push ax 
	call draw_horizontal_line
	sub dx,[bp+6] ; return dx to the start status 
	inc dx
	add cx,[bp+6] ; increes the x to draw the second horizontal line
	dec cx ; to increes to the right size 
	push cx
	push dx 
	push di 
	push ax 
	call draw_vertical_line
	pop di 
	pop dx 
	pop cx 
	pop bx 
	pop ax 
	pop bp
	ret 8 
endp draw_square_border

;=========================================
; מצייר קו אופקי 
; first push = star x loction (bp+10)
; second pus = start y loction (bp+8)
; third push = size (bp+6)
; the 4 push = color (bp+4)
;=========================================
proc draw_horizontal_line
	push bp 
	mov bp,sp 
	push ax
	push bx 
	push cx 
	push dx 
	push di ; loop counter
	xor di,di 
	mov ax,[bp+4]
	mov ah,0ch
	xor bx,bx
	mov cx,[bp+10]
	mov dx,[bp+8]
@@horizontal_loop:
	cmp di,[bp+6]
	jae @@finish_horizontal_loop
	inc di 
	int 10h
	inc cx 
	jmp @@horizontal_loop
@@finish_horizontal_loop:
	pop di 
	pop dx 
	pop cx
	pop bx 
	pop ax 
	pop bp 
	ret 8
endp draw_horizontal_line
;=========================================
;  מצייר קו אנכי
; first push = star x loction (bp+10)
; second pus = start y loction (bp+8)
; third push = size (bp+6)
; the 4 push = color (bp+4)
;=========================================
proc draw_vertical_line
	push bp 
	mov bp,sp 
	push ax
	push bx 
	push cx 
	push dx 
	push di ; loop counter
	xor di,di 
	mov ax,[bp+4]
	mov ah,0ch
	xor bx,bx
	mov cx,[bp+10]
	mov dx,[bp+8]
@@vertical_loop:
	cmp di,[bp+6]
	jae @@finish_vertical_loop
	inc di 
	int 10h
	inc dx 
	jmp @@vertical_loop
@@finish_vertical_loop:
	pop di 
	pop dx 
	pop cx
	pop bx 
	pop ax 
	pop bp 
	ret 8
endp draw_vertical_line
;=========================================
; cheack_move 
; cheack the square that the player can go to 
; and redraw them with red border 
; use the var [click_square] 
;=========================================
proc cheack_move
	push ax 
	push bx 
	push cx
	push dx 
	mov bl,[click_square]
	mov bh,0

	cmp [byte  bx],5
	je @@cheack_white_move
	cmp [byte bx],3
	je @@cheack__black_move
	cmp [byte bx], 13 
	je @@cheack_king_move
	mov ah,100b ;ערך כדי שהמלך השחור יוכל לאכול
	cmp [byte bx],11
	je @@cheack_king_move
	jmp @@finish_checking_move

@@cheack_white_move:
	cmp [byte bx+7],1
	jne  @@cheack_white_move2 ; jmp if cannot move to bx+7
	mov [byte bx+7],17
	add bx,7
	push bx
	call draw_square2
	sub bx,7
@@cheack_white_move2:
	cmp [byte bx+9],1
	jne @@finish_cheack_white_move
	mov [byte bx+9],17
	add bx,9
	push bx
	call draw_square2 ; draw the square that the player can go to 
	sub bx,9
@@finish_cheack_white_move:
	jmp @@finish_checking_move

@@cheack__black_move:
	cmp [byte bx-7],1
	jne  @@cheack_black_move2 ; jmp if cannot move to bx-9
	mov [byte bx-7],17
	sub bx,7
	push bx
	call draw_square2
	add bx,7
@@cheack_black_move2:
	cmp [byte bx-9],1
	jne @@finish_cheack_black_move
	mov [byte bx-9],17
	sub bx,9
	push bx
	call draw_square2 ; draw the square that the player can go to 
	add bx,9
@@finish_cheack_black_move:
	jmp @@finish_checking_move

@@cheack_king_move:
	cmp [byte bx+7],1
	jne  @@cheack_king_move2 ; jmp if cannot move to bx+7
	mov [byte bx+7],17
	add bx,7
	push bx
	call draw_square2
	sub bx,7
@@cheack_king_move2:	
	cmp [byte bx+9],1
	jne @@cheack_king_move3
	mov [byte bx+9],17
	add bx,9
	push bx
	call draw_square2 ; draw the square that the player can go to 
	sub bx,9
@@cheack_king_move3:
	cmp [byte bx-7],1
	jne  @@cheack_king_move4 ; jmp if cannot move to bx-9
	mov [byte bx-7],17
	sub bx,7
	push bx
	call draw_square2
	add bx,7
@@cheack_king_move4:
	cmp [byte bx-9],1
	jne @@finish_cheack_king_move
	mov [byte bx-9],17
	sub bx,9
	push bx
	call draw_square2 ; draw the square that the player can go to 
	add bx,9
@@finish_cheack_king_move:
	jmp @@finish_checking_move
@@finish_checking_move:
	pop dx
	pop cx
	pop bx
	pop ax 
	ret 
endp cheack_move

;=========================================
; cheack_eat 
; cheack if the clicked tool can eat 
; and change the square cod of the square 
; that the player can go to 
; use the var [click_square] 
;=========================================
proc cheack_eat
	push ax 
	push bx 
	push cx 
	push dx 
	mov bl,[click_square]
	mov bh ,0
	mov ah,100b ; המספר של השחקן השחור
	cmp [byte bx],5
	je  @@cheack_white_eat
	cmp [byte bx],3
	je  @@cheack_black_eat
	jmp @@cheack_eat_part2 ; קופץ למי'קום בין הבדיקה של השחור ללבן בגלל שהקפיצה גדולה מדי

@@cheack_white_eat:
	mov al,[byte bx+7]
	and al,10b ; כדי שיקפוץ גם אם השחקן ליד רגיל וגם אם הוא מלך
	cmp al,10b ; cheak if the left down square have black tool
	jne @@skip_cheaking_white_eat_left
	cmp [byte bx+14],1  ; cheack if they have where to go after eating
	jne @@skip_cheaking_white_eat_left
	add bx,14 
	mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
	push bx 
	call draw_square2
	sub bx,14 
@@skip_cheaking_white_eat_left:

; cheacking eat right down 
	mov al,[byte bx+9]
	and al,10b ; כדי שיקפוץ גם אם השחקן ליד רגיל וגם אם הוא מלך
	cmp al,10b
	jne @@skip_cheaking_white_eat_right
	cmp [byte bx+18],1
	jne @@skip_cheaking_white_eat_right
	add bx,18 
	mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
	push bx 
	call draw_square2
	sub bx,18
@@skip_cheaking_white_eat_right:
	jmp @@finish_checking_eat

@@cheack_eat_part2:
	cmp [byte bx],13
	je @@cheack_white_king_eat
	cmp [byte bx],11
	je @@cheack_king_eat
	jmp @@finish_checking_eat

@@cheack_black_eat:
	mov al,[byte bx-7]
	and al,100b
	cmp al,100b ; cheak if the right up square have white tool
	jne @@skip_cheaking_black_eat_right
	cmp [byte bx-14],1  ; cheack if they have where to go after eating
	jne @@skip_cheaking_black_eat_right
	sub bx,14 
	mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
	push bx 
	call draw_square2
	add bx,14 
@@skip_cheaking_black_eat_right:

; cheacking eat left up 
	mov al,[byte bx-9]
	and al,100b
	cmp al,100b
	jne @@skip_cheaking_black_eat_left
	cmp [byte bx-18],1
	jne @@skip_cheaking_black_eat_left
	sub bx,18 
	mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
	push bx 
	call draw_square2
	add bx,18
@@skip_cheaking_black_eat_left:
	jmp @@finish_checking_eat









@@cheack_white_king_eat:
	mov ah,10b ; המספר שמסמן שחקן שחור
@@cheack_king_eat:
	 mov al,[byte bx+7]
	 and al,ah ; כדי שיקפוץ גם אם השחקן ליד רגיל וגם אם הוא מלך
	 cmp al,ah ; cheak if the left down square have black tool
	jne @@skip_cheaking_king_eat_left
	cmp [byte bx+14],1  ; cheack if they have where to go after eating
	jne @@skip_cheaking_king_eat_left
	add bx,14 
	mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
	push bx 
	call draw_square2
	sub bx,14 
@@skip_cheaking_king_eat_left:



; cheacking eat right down 
	 mov al,[byte bx+9]
	 and al,ah ; כדי שיקפוץ גם אם השחקן ליד רגיל וגם אם הוא מלך
	 cmp al,ah
	jne @@skip_cheaking_king_eat_right
	cmp [byte bx+18],1
	jne @@skip_cheaking_king_eat_right
	add bx,18 
	mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
	push bx 
	call draw_square2
	sub bx,18
@@skip_cheaking_king_eat_right:



mov al,[byte bx-7]
and al,ah
cmp al,ah ; cheak if the right up square have the other color tool tool
jne @@skip_cheaking_king_eat_right2
cmp [byte bx-14],1  ; cheack if they have where to go after eating
jne @@skip_cheaking_king_eat_right2
sub bx,14 
mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
push bx 
call draw_square2
add bx,14 
@@skip_cheaking_king_eat_right2:

; cheacking eat left up 

	mov al,[byte bx-9]
	and al,ah
	cmp al,ah
	jne @@skip_cheaking_king_eat_left2
	cmp [byte bx-18],1
	jne @@skip_cheaking_king_eat_left2
	sub bx,18 
	mov [byte bx],17 ; מסמון שיכול להגיע למשבצת
	push bx 
	call draw_square2
	add bx,18
@@skip_cheaking_king_eat_left2:


@@finish_checking_eat:
	pop dx
	pop cx 
	pop bx 
	pop ax
	ret 
endp cheack_eat
;=========================================
; make move 
; use last tool clicked var
; and clicked square 
;
;=========================================
 proc make_move
	 push ax
	 push bx 
	 push cx 
	 push dx 
	 mov bh,0
	mov bl,[last_tool_clicked] 
	mov ah,[byte bx]
; cmp [byte bx],5
; je @@make_white_move 
; cmp [byte bx],3
; je @@make_black_move
; cmp [byte bx],13
; je @@make_white_king_move
; cmp [byte bx],11 
; je @@make_black_king_move
; jmp @@finish_move

; @@make_white_move:
	 mov bl, [click_square]
	 mov [byte bx],ah ; put whit tool on the click_square
	 push bx 
	 call draw_square2
	 call clean_last_tool_square
	 jmp @@finish_move

; @@make_black_move:
; mov bl, [click_square]
; mov [byte bx],3 ; put black tool on the click_square
; push bx 
; call draw_square2
; call clean_last_tool_square
; jmp @@finish_move

; @@make_black_king_move:
; mov bl,[click_square]
; mov [byte bx],11
; push bx 
; call draw_square2
; call clean_last_tool_square
; jmp finish_move

; @@make_white_king_move:
; mov bl,[click_square]
; mov [byte bx],13
; push bx 
; call draw_square2
; call clean_last_tool_square
; jmp finish_move

@@finish_move:
	pop dx 
	pop cx 
	pop bx
	pop ax 
	 ret 
endp make_move

;=========================================
;  hide mouse 
;  hide the mouse from the screen
; 
;
;=========================================
proc hide_mouse
	push ax 
	mov ax,2
	int 33h 
	pop ax 
	ret 
endp hide_mouse

;=========================================
; show_mouse 
; show the mouse on the screen 
;
;
;=========================================
proc show_mouse
	push ax 
	mov ax,1
	int 33h 
	pop ax 
	ret 
endp show_mouse

;=========================================
; eat 
; eat the tool 
; if the player dont eat in is last move 
; the proc will go to the end 
; if the player eat the proc 
; תחשב את ההפרש בין מספר המשבצת שהשחקן רוצה
; להגיע עליה לבין המשבצת שעליו הוא נמצא 
; תוסיף תהפרש למיקום הנוכחי וכך תקבל איזה שחקן צריך לאכול 
; use the vars [click_square], ][last_tool_clicked]
;=========================================
proc eat 
	push ax
	push bx
	push cx
	push dx
	xor ax,ax
	mov cl,[byte click_square]
	mov dl,[byte last_tool_clicked]
; בודק האם צריך להפעיל את האכילה על ידי כך שבודק האם התוזה הייתה של משבצת או שתי משבצות
	add dl,9
	cmp cl,dl
	je @@skip_eating
	sub dl,2
	cmp cl,dl
	je @@skip_eating
	sub dl,16; 7+9
	cmp cl,dl
	je @@skip_eating
	add dl,2
	cmp cl,dl
	je @@skip_eating
	add dl ,7

	cmp cl,dl 
	jnb @@dont_switch ; הופך את המספרים כדי שהממוצע שלהים יהיה חיובים 
	mov al,dl
	mov dl,cl
	mov cl,al 
@@dont_switch:

	sub cl,dl
	mov al,cl
	mov cl,2
	idiv cl ; חילוק בשטית המשלים ל2
	add dl,al
	mov dh,0
	mov bx,dx
	mov [byte bx],1
	push bx 
	call draw_square2
@@skip_eating:
	pop ax 
	pop bx
	pop cx
	pop dx 
	ret 
endp eat
;=========================================
; clean_last_tool_clicked
; clean last_tool_clicked var
;
;
;=========================================
proc clean_last_tool_square
	push bx
	xor bx,bx
	mov bl,[last_tool_clicked]
	mov [byte bx],1
	push bx 
	call draw_square2
	pop bx
	ret 
endp clean_last_tool_square

;=========================================
; clean_bord
;  הפעולה עוברת על כול המשבצות
; בודקת אם הם מסומנות באדום 
; ואם כן מדפיסה אותם מחדש ללא הסימון
;=========================================
proc clean_bord
	push bx
	xor bx,bx 
@@clean_bord_loop:
	cmp [byte bx],17 
	jne @@skip_cleaning_square ; הריבוע אינו מסומן באדום ולכן לא צריך לשנות את ערכו 
	; הריבוע מסומן באדום ולכן הפעולה תדפיס אותו מחדש
	mov [byte bx],1
	push bx 
	call draw_square2
@@skip_cleaning_square:
	inc bx 
	cmp bx,64
	jb @@clean_bord_loop
	pop bx
	ret 
endp clean_bord
;=========================================
;  cheack_king 
;  cheack if there is any tool in the rival start row 
;
;
;=========================================
proc cheack_king
	push bx 
; cheack_black_king 
	mov bx,1 
@@black_king_loop:
	cmp [byte bx],3
	jne @@skip_black_king
	mov [byte bx],11
	push bx 
	call draw_square2
@@skip_black_king:
	add bx ,2
	cmp bx,8
	jb @@black_king_loop

;cheack_white_king
	mov bx,56
@@white_king_loop:
	cmp [byte bx],5
	jne @@skip_white_king
	mov [byte bx],13
	push bx 
	call draw_square2
@@skip_white_king:
	add bx ,2
	cmp bx,63 ;מספר המיקום המקסימלי ששחקן יכול להיות בוא 
	jb @@white_king_loop

	pop bx
	ret 
endp cheack_king

;=========================================
; cheak_legal
; cheack if the movment wat legal and
; if the player have were to go
; if saw [is_legal]=0 and if not [is_legal]=1
;=========================================
proc cheak_legal
	push bx
	push cx
	xor cx,cx
	xor bx,bx
	mov [is_legal],0
@@cheak_legal_loop:
	cmp [byte bx],17
	jne @@illegal
	inc cx
@@illegal:
	inc bx 
	cmp bx,64
	jb @@cheak_legal_loop
	cmp cx,0
	jne @@legal
	mov [is_legal],1
@@legal:
	pop cx
	pop bx
	ret
endp cheak_legal
;=========================================
; quit
; get nothing 
; finish the run of the game
;
;========================================
proc quit 
	mov ax, 4c00h
	int 21h
	ret 
endp quit
;=========================================
; 
; 
;
;
;=========================================



proc ShowAxDecimal
	   push ax
       push bx
	   push cx
	   push dx
	   
	   ; check if negative
	   test ax,08000h
	   jz PositiveAx
			
	   ;  put '-' on the screen
	   push ax
	   mov dl,'-'
	   mov ah,2
	   int 21h
	   pop ax

	   neg ax ; make it positive
PositiveAx:
       mov cx,0   ; will count how many time we did push 
       mov bx,10  ; the divider
   
put_mode_to_stack:
       xor dx,dx
       div bx
       add dl,30h
	   ; dl is the current LSB digit 
	   ; we cant push only dl so we push all dx
       push dx    
       inc cx
       cmp ax,9   ; check if it is the last time to div
       jg put_mode_to_stack

	   cmp ax,0
	   jz pop_next  ; jump if ax was totally 0
       add al,30h  
	   mov dl, al    
  	   mov ah, 2h
	   int 21h        ; show first digit MSB
	       
pop_next: 
       pop ax    ; remove all rest LIFO (reverse) (MSB to LSB)
	   mov dl, al
       mov ah, 2h
	   int 21h        ; show all rest digits
       loop pop_next
		
	   mov dl, ','
       mov ah, 2h
	   int 21h
   
	   pop dx
	   pop cx
	   pop bx
	   pop ax
	   
	   ret
endp ShowAxDecimal
END start


