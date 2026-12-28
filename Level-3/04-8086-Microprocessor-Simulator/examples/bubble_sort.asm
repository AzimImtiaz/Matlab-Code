; Bubble sort of unsigned bytes. Shows: nested loops, XCHG with memory, flags.
org 100h
        mov  cx, 9              ; number of elements - 1
outer:  push cx
        mov  si, list
        xor  dl, dl             ; 1 if something was exchanged
inner:  mov  al, [si]
        cmp  al, [si+1]
        jbe  ok
        xchg al, [si+1]
        mov  [si], al
        mov  dl, 1
ok:     inc  si
        loop inner
        pop  cx
        test dl, dl
        jz   ready              ; already sorted
        loop outer
ready:  mov  ah, 4Ch
        int  21h
list    db 200, 13, 77, 0, 255, 42, 42, 9, 128, 1
