; Double-precision and decimal arithmetic. Shows: ADC, SBB, DAA, 32/16 division.
org 100h
        mov  ax, [a1]           ; 32-bit addition a1 + b1
        add  ax, [b1]
        mov  [sum], ax
        mov  ax, [a1+2]
        adc  ax, [b1+2]         ; carry of the low word
        mov  [sum+2], ax
        mov  ax, [a1]           ; 32-bit subtraction a1 - b1
        sub  ax, [b1]
        mov  [diff], ax
        mov  ax, [a1+2]
        sbb  ax, [b1+2]
        mov  [diff+2], ax
        mov  al, 58h            ; packed BCD: 5839 + 2767 = 8606
        mov  bl, 39h
        add  bl, 67h
        xchg al, bl
        daa
        xchg al, bl
        adc  al, 27h
        daa
        mov  ah, al
        mov  al, bl
        mov  [bcd], ax
        mov  dx, 000Fh          ; 1000000 / 300 = 3333 remainder 100
        mov  ax, 4240h
        mov  cx, 300
        div  cx
        mov  [quot], ax
        mov  [rest], dx
        mov  ah, 4Ch
        int  21h
a1      dw 5678h, 1234h
b1      dw 0ABCDh, 00FFh
sum     dw 0, 0
diff    dw 0, 0
bcd     dw 0
quot    dw 0
rest    dw 0
