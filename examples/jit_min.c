// Copyright (c) 2026 S Ramprasath
// Distributed under the Boost Software License, Version 1.0 (see the file LICENSE).
// SPDX-License-Identifier: BSL-1.0
// jit_min.c: f = (a | b) & (c | d) on 256 patterns at once, compiled while the program runs
// build: gcc -O2 -o jit_min jit_min.c   (x86-64 with AVX2, Linux)
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/mman.h>

enum { LOAD = 0x6F, STORE = 0x7F, AND = 0xDB, OR = 0xEB, XOR = 0xEF }; // opcodes
enum { INPUTS = 4, GATES = 3 };                                         // at most 8 gates: ymm0 to ymm7
struct gate { int op, a, b; };                                          // value INPUTS + g = a op b
// Values 0 to 3 are a, b, c and d, in slots 0 to 3. The result of gate g is value 4 + g. It stays in
// register ymm<g>, and only the last one, f, is stored: to slot 4.
static const struct gate gates[GATES] = {{OR, 0, 1}, {OR, 2, 3}, {AND, 4, 5}};
typedef void (*Code)(uint64_t *);

static uint8_t code[256], *end = code, *at[32];
static int count;
// One instruction: ymm<d> = ymm<s> op x. x is ymm<r>, or for r < 0 the 32 bytes at [rdi + 32 * slot].
static void encode(int opcode, int d, int s, int r, int slot)
{
    at[count++] = end;
    *end++ = 0xC5, *end++ = 0x85 | (~s & 15) << 3, *end++ = opcode; // prefix: 256 bits, and s; then the opcode
    if (r >= 0) *end++ = 0xC0 | d << 3 | r;                         // x is a register
    else if (slot < 4) *end++ = 0x47 | d << 3, *end++ = 32 * slot;  // x is in memory, the offset in one byte
    else *end++ = 0x87 | d << 3, memcpy(end, (int32_t[]){32 * slot}, 4), end += 4; // the offset in four bytes
}

int main(void)
{
    for (int g = 0; g < GATES; ++g)
    {
        int a = gates[g].a, b = gates[g].b, s = a - INPUTS; // a is in register s if it is the result of a gate
        if (a < INPUTS) encode(LOAD, s = g, 0, -1, a);      // if it is an input: vmovdqa ymm<g>, [slot a]
        encode(gates[g].op, g, s, b - INPUTS, b);           // vpor or vpand ymm<g>, ymm<s>, ymm<b - 4> or [slot b]
    }
    encode(STORE, GATES - 1, 0, -1, INPUTS); // vmovdqa [slot 4], ymm<2>
    at[count++] = end;
    memcpy(end, "\xC5\xF8\x77\xC3", 4), end += 4; // vzeroupper; ret

    // the bytes go to fresh memory, which is then made executable
    void *mem = mmap(NULL, sizeof code, PROT_READ | PROT_WRITE,
                     MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    if (mem == MAP_FAILED) return 1;
    memcpy(mem, code, end - code);
    if (mprotect(mem, sizeof code, PROT_READ | PROT_EXEC)) return 1;

    // the inputs take all 16 patterns, one in each lane; then one call
    static const uint64_t in[INPUTS] = {0xAAAAAAAAAAAAAAAA, 0xCCCCCCCCCCCCCCCC, 0xF0F0F0F0F0F0F0F0,
                                        0xFF00FF00FF00FF00};
    static _Alignas(32) uint64_t slot[INPUTS + 1][4];
    for (int v = 0; v < INPUTS; ++v)
        for (int w = 0; w < 4; ++w) slot[v][w] = in[v];
    ((Code)mem)(slot[0]);

    printf("%d bytes of code:", (int)(end - code));
    at[count] = end;
    for (int i = 0; i < count; ++i)
        for (uint8_t *p = at[i]; p < at[i + 1]; ++p) printf("%s%02x", p == at[i] ? "\n" : " ", *p);
    for (int v = 0; v <= INPUTS; ++v)
        printf("\nslot %d word 0: %016llx", v, (unsigned long long)slot[v][0]);
    printf("\n");
    return 0;
}
