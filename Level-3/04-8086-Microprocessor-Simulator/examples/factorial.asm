; 8! by recursion. Shows: CALL, RET, stack frame with BP, MUL.
org 100h
        mov  ax, 8
        push ax                 ; argument on the stack
        call fact
        mov  [result], ax
        mov  ah, 4Ch
        int  21h
fact:   push bp
        mov  bp, sp
        mov  ax, [bp+4]         ; argument n
        cmp  ax, 1
        jbe  base
        dec  ax
        push ax
        call fact               ; ax = (n-1)!
        mul  word [bp+4]        ; dx:ax = n (n-1)!
        jmp  done
base:   mov  ax, 1
done:   pop  bp
        ret  2                  ; remove the argument
result  dw 0
