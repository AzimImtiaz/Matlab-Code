/* Executes 8086 instructions on a real x86 processor and prints the results.
 * Build (32-bit): gcc -m32 -O0 x86_alu_reference.c -o alu && ./alu > x86_alu_reference.csv
 * Columns: operation, width in bytes, a, b, flags before, result, flags after. */
#include <stdio.h>
#include <stdlib.h>
typedef unsigned int u32;

#define TWO(name, ins)                                                          \
static void name##1(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "b %%cl, %%al\n pushfl\n popl %1\n"                  \
  : "+a"(*a), "+d"(*f) : "c"(b) : "cc"); }                                      \
static void name##2(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "w %%cx, %%ax\n pushfl\n popl %1\n"                  \
  : "+a"(*a), "+d"(*f) : "c"(b) : "cc"); }
#define ONE(name, ins)                                                          \
static void name##1(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "b %%al\n pushfl\n popl %1\n"                        \
  : "+a"(*a), "+d"(*f) : "c"(b) : "cc"); }                                      \
static void name##2(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "w %%ax\n pushfl\n popl %1\n"                        \
  : "+a"(*a), "+d"(*f) : "c"(b) : "cc"); }
#define SHIFT(name, ins)                                                        \
static void name##1(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "b %%cl, %%al\n pushfl\n popl %1\n"                  \
  : "+a"(*a), "+d"(*f) : "c"(b) : "cc"); }                                      \
static void name##2(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "w %%cl, %%ax\n pushfl\n popl %1\n"                  \
  : "+a"(*a), "+d"(*f) : "c"(b) : "cc"); }
#define ADJUST(name, ins)                                                       \
static void name##1(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "\n pushfl\n popl %1\n"                              \
  : "+a"(*a), "+d"(*f) : "c"(b) : "cc"); }
#define WIDE(name, ins)                                                         \
static void name##1(u32 *a, u32 b, u32 *f) { __asm__ __volatile__(              \
  "pushl %1\n popfl\n" ins "b %%cl\n pushfl\n popl %1\n"                        \
  : "+a"(*a), "+S"(*f) : "c"(b) : "cc", "edx"); }                               \
static void name##2(u32 *a, u32 b, u32 *f) { u32 d; __asm__ __volatile__(       \
  "pushl %1\n popfl\n" ins "w %%cx\n pushfl\n popl %1\n"                        \
  : "+a"(*a), "+S"(*f), "=d"(d) : "c"(b) : "cc"); *a = (*a & 0xFFFF) | (d << 16); }

TWO(add, "add") TWO(adc, "adc") TWO(sub, "sub") TWO(sbb, "sbb") TWO(cmp, "cmp")
TWO(and, "and") TWO(or, "or") TWO(xor, "xor") TWO(test, "test")
ONE(inc, "inc") ONE(dec, "dec") ONE(neg, "neg") ONE(not, "not")
SHIFT(shl, "shl") SHIFT(shr, "shr") SHIFT(sar, "sar") SHIFT(rol, "rol") SHIFT(ror, "ror")
SHIFT(rcl, "rcl") SHIFT(rcr, "rcr") WIDE(mul, "mul") WIDE(imul, "imul")
ADJUST(daa, "daa") ADJUST(das, "das") ADJUST(aaa, "aaa") ADJUST(aas, "aas") ADJUST(aam, "aam") ADJUST(aad, "aad")

typedef void (*fn)(u32 *, u32, u32 *);
static u32 pick(u32 m) {                        /* corner values and random values */
  static const u32 c[] = {0, 1, 0x7F, 0x80, 0xFF, 0x7FFF, 0x8000, 0xFFFF, 0x0F, 0x10};
  return (rand() % 3 == 0 ? c[rand() % 10] : (u32)(rand() ^ (rand() << 8))) & m;
}
static void go(const char *n, fn f, int w, int kind) {
  int i; u32 m = w == 1 ? 0xFF : 0xFFFF;
  for (i = 0; i < 60; i++) {
    u32 in = kind == 2 ? 0xFFFF : m, a = pick(in), b = pick(m), r = a, x;
    u32 fl = 0x202 | (rand() & 1) | (rand() & 0x10);
    if (kind == 1) b = rand() % 18;             /* shift count */
    if (kind == 2 && n[2] == 'm') a &= 0xFF;
    r = a; x = fl; f(&r, b, &x);
    if (kind != 3) r &= kind == 2 ? 0xFFFF : m;
    if (kind == 3 && w == 1) r &= 0xFFFF;
    printf("%s,%d,%u,%u,%u,%u,%u\n", n, w, a, b, fl & 0xFD5, r, x & 0xFD5);
  }
}
#define BOTH(n, k) go(#n, n##1, 1, k); go(#n, n##2, 2, k);
int main(void) {
  srand(8086);
  puts("operation,width,a,b,flagsBefore,result,flagsAfter");
  BOTH(add,0) BOTH(adc,0) BOTH(sub,0) BOTH(sbb,0) BOTH(cmp,0) BOTH(and,0) BOTH(or,0) BOTH(xor,0) BOTH(test,0)
  BOTH(inc,0) BOTH(dec,0) BOTH(neg,0) BOTH(not,0) BOTH(shl,1) BOTH(shr,1) BOTH(sar,1) BOTH(rol,1) BOTH(ror,1)
  BOTH(rcl,1) BOTH(rcr,1) BOTH(mul,3) BOTH(imul,3)
  go("daa", daa1, 1, 2); go("das", das1, 1, 2); go("aaa", aaa1, 1, 2); go("aas", aas1, 1, 2);
  go("aam", aam1, 1, 2); go("aad", aad1, 1, 2);
  return 0;
}
