; Hardware interrupt: 8253 counter 0 -> 8259 IRQ0 -> INT 8 every 100 clocks.
; The main program sleeps in HLT and counts five ticks.
org 100h
        cli
        xor  ax, ax
        mov  es, ax
        mov  word [es:20h], tick ; vector 8 at 0000:0020
        mov  [es:22h], cs
        mov  al, 13h            ; 8259: ICW1 single, edge, ICW4 follows
        out  20h, al
        mov  al, 8              ; ICW2: IRQ0 = interrupt 8
        out  21h, al
        mov  al, 1              ; ICW4: 8086 mode
        out  21h, al
        mov  al, 11111110b      ; only IRQ0 enabled
        out  21h, al
        mov  al, 00110100b      ; 8253: counter 0, two bytes, mode 2
        out  43h, al
        mov  ax, 100
        out  40h, al
        mov  al, ah
        out  40h, al
        sti
wait1:  hlt
        cmp  byte [ticks], 5
        jb   wait1
        cli
        mov  ah, 4Ch
        int  21h
tick:   push ax
        inc  byte [ticks]
        mov  al, 20h            ; end of interrupt
        out  20h, al
        pop  ax
        iret
ticks   db 0
