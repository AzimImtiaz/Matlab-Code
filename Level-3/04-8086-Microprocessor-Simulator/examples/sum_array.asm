; Sum and largest element of an array of signed words.
; Shows: indexed addressing, LOOP, signed comparison.
org 100h
        mov  cx, [count]
        mov  si, data1
        xor  ax, ax             ; sum
        mov  bx, [si]           ; largest value so far
next:   add  ax, [si]
        cmp  [si], bx
        jle  skip
        mov  bx, [si]
skip:   add  si, 2
        loop next
        mov  [total], ax
        mov  [largest], bx
        mov  ah, 4Ch
        int  21h
data1   dw 120, -45, 300, 7, -1000, 255
total   dw 0
largest dw 0
count   dw 6
