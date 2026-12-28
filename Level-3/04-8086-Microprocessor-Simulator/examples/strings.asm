; String instructions. Shows: REPNE SCASB, LODSB, STOSB, REP MOVSB, CMPSB, INT 21h.
org 100h
        cld
        mov  di, text1          ; length: search the terminating '$'
        mov  al, '$'
        mov  cx, 100
        repne scasb
        mov  ax, di
        sub  ax, text1 + 1
        mov  [length1], ax
        mov  cx, ax
        mov  si, text1          ; copy in capital letters
        mov  di, upper1
conv:   lodsb
        cmp  al, 'a'
        jb   write
        cmp  al, 'z'
        ja   write
        and  al, 0DFh
write:  stosb
        loop conv
        mov  al, '$'
        stosb
        mov  dx, upper1
        mov  ah, 9
        int  21h
        mov  ah, 4Ch
        int  21h
text1   db 'Intel 8086, 16 bits$'
length1 dw 0
upper1  db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
