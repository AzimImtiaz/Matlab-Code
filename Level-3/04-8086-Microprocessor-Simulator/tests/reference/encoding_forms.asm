; Every instruction form of the subset, for comparison with FASM byte by byte.
org 100h
start:  mov ax, bx
 mov cl, dh
 mov ax, [bx+si+5]
 mov [bp+di-300], cx
 mov dl, [bx]
 mov [bp], al
 mov ax, [200h]
 mov [200h], al
 mov bx, [200h]
 mov byte [si], 12h
 mov word [di+2], 1234h
 mov ds, ax
 mov dx, es
 mov [bx], ss
 mov si, start
 add cx, 3
 add cx, 300
 add ax, 300
 add ax, 3
 add al, 5
 or bl, 80h
 adc word [bx], -1
 sbb byte [bp+si], 1
 and dx, 0Fh
 sub sp, 2
 xor ax, ax
 cmp byte [bp+2], 7
 cmp [si], dx
 cmp dx, [es:di]
 add [ss:bx+4], al
 test al, 1
 test ax, 8000h
 test cx, dx
 test byte [bx], 3
 xchg ax, bx
 xchg cx, ax
 xchg bx, cx
 xchg [bx], al
 lea si, [bx+di-2]
 push ax
 push ds
 push word [bx]
 pop dx
 pop es
 pop word [si+1]
 inc bx
 inc cl
 inc word [di]
 dec si
 dec byte [bx+1]
 not ax
 neg bl
 mul cx
 imul bl
 div word [bx]
 idiv cl
 rol ax, 1
 ror bl, cl
 rcl word [si], 1
 rcr dx, cl
 shl ax, 1
 shr byte [di], cl
 sar cx, 1
 jmp near1
near1: jo near1
 jno near1
 jb near1
 jae near1
 je near1
 jne near1
 jbe near1
 ja near1
 js near1
 jns near1
 jp near1
 jnp near1
 jl near1
 jge near1
 jle near1
 jg near1
 loop near1
 loope near1
 loopne near1
 jcxz near1
 jmp far1
 call far1
 call bx
 call word [bx+2]
 jmp ax
 jmp word [table1]
 int 21h
 into
 iret
 in al, 60h
 in ax, dx
 out 61h, al
 out dx, al
 cbw
 cwd
 pushf
 popf
 lahf
 sahf
 daa
 das
 aaa
 aas
 aam
 aad
 xlatb
 clc
 stc
 cmc
 cli
 sti
 cld
 std
 nop
 hlt
 rep movsb
 repne scasw
 repe cmpsb
 lodsw
 stosb
table1 dw start, far1, 'A', 10b
 db 'text, with comma; and semicolon', 0, 0FFh
 db 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
 db 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
far1: ret
 ret 4
