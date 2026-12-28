; Scan a 4x4 keypad and show each key on a seven-segment digit.
; Hardware: 8255 at 60h-63h. Port A = rows (low active), port C0-C3 = columns,
; port B = segments. Ends after four keys.
org 100h
        mov  al, 10000001b      ; mode 0: A and B outputs, C lower half input
        out  63h, al
        mov  di, keys
        mov  bp, 4              ; keys to read
scan:   mov  bl, 0              ; number of the first key in the row
        mov  ah, 11111110b      ; row 0 low
row:    mov  al, ah
        out  60h, al
        in   al, 62h
        and  al, 0Fh
        cmp  al, 0Fh
        jne  found
        rol  ah, 1
        add  bl, 4
        cmp  bl, 16
        jb   row
        jmp  scan
found:  shr  al, 1              ; the zero bit is the column
        jnc  key
        inc  bl
        jmp  found
key:    mov  al, bl
        stosb
        mov  bx, table
        xlatb                   ; al = [bx + al]
        out  61h, al
release:                        ; wait until no key is pressed
        mov  al, 11111110b
        out  60h, al
        mov  al, 11110000b
        out  60h, al
        in   al, 62h
        and  al, 0Fh
        cmp  al, 0Fh
        jne  release
        dec  bp
        jnz  scan
        mov  ah, 4Ch
        int  21h
table   db 3Fh, 06h, 5Bh, 4Fh, 66h, 6Dh, 7Dh, 07h, 7Fh, 6Fh, 77h, 7Ch, 39h, 5Eh, 79h, 71h
keys    db 0, 0, 0, 0
