/*
 * detour_x64.c - the artifact that decides the language question.
 *
 * You cannot ship this as a Python script. Not because Python "can't call
 * VirtualProtect" (ctypes can), but because an in-process inline detour needs
 * to (1) run inside the target's address space at the moment of the call,
 * (2) copy the overwritten prologue into an executable trampoline, and
 * (3) do it without a 30 MB interpreter mapped into the victim - python313.dll
 * in the module list is a one-line detection.
 *
 * This is the classic 5-byte relative JMP detour with a 14-byte hotpatch-style
 * clone. Build as a DLL and inject, or link into a loader:
 *
 *     cl /LD /O2 /GS- detour_x64.c /Fe:detour.dll kernel32.lib
 *
 * The hook:
 *     48 83 EC 28 ...            original prologue
 *  => E9 <rel32>                jmp hook_fn      (5 bytes, prologue remainder padded with NOP)
 *
 * Restore is byte-exact: the original prologue is saved before the write and
 * the instruction cache is flushed with FlushInstructionCache - the step people
 * forget, which makes the hook "work 90% of the time" and crash under load.
 */
#include <windows.h>
#include <stdint.h>
#include <string.h>

typedef struct {
    void   *target;                 /* function to hook                */
    BYTE    orig[16];               /* saved prologue                  */
    DWORD   len;                    /* bytes overwritten (>=5)         */
    void   *trampoline;             /* orig prologue + jmp target+len  */
    int     active;
} Hook;

/* Minimal x64 prologue length scanner: enough for standard MSVC/Clang
 * prologues (sub rsp, push, mov [rsp+x], lea, endbr64). For arbitrary
 * binaries use a real length disassembler (Zydis/BeaEngine/Capstone) - this
 * is the exact spot where Python RE tooling hands off to native code. */
static DWORD prologue_len(const BYTE *p) {
    DWORD i = 0;
    for (;;) {
        if (p[i] == 0x48 && p[i + 1] == 0x83 && p[i + 2] == 0xEC) { i += 4; continue; } /* sub rsp, imm8  */
        if (p[i] == 0x48 && p[i + 1] == 0x81 && p[i + 2] == 0xEC) { i += 7; continue; } /* sub rsp, imm32 */
        if (p[i] >= 0x50 && p[i] <= 0x57) { i += 1; continue; }                          /* push r64       */
        if (p[i] == 0x41 && p[i] >= 0x50 && p[i] <= 0x57) { i += 2; continue; }          /* push r8-r15    */
        if (p[i] == 0x48 && p[i + 1] == 0x89) { i += 4; continue; }                      /* mov [rsp+x],r  */
        if (p[i] == 0xF3 && p[i + 1] == 0x0F && p[i + 2] == 0x1E && p[i + 3] == 0xFA) { i += 4; continue; } /* endbr64 */
        if (i >= 5) return i;
        if (i == 0) return 5;                                                            /* give up: 5-byte jmp */
        i++;
    }
}

static void make_rw_x(void *p, SIZE_T n) {
    DWORD old;
    VirtualProtect(p, n, PAGE_EXECUTE_READWRITE, &old);
}

int hook_install(Hook *h, void *target, void *replacement) {
    if (!h || !target || !replacement) return -1;
    memset(h, 0, sizeof *h);
    h->target = target;
    h->len = prologue_len((const BYTE *)target);
    if (h->len < 5 || h->len > sizeof h->orig) return -1;
    memcpy(h->orig, target, h->len);

    /* trampoline: [orig prologue][jmp target+len] */
    size_t tsz = h->len + 14;
    h->trampoline = VirtualAlloc(NULL, tsz, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
    if (!h->trampoline) return -1;
    memcpy(h->trampoline, h->orig, h->len);
    BYTE *t = (BYTE *)h->trampoline + h->len;
    t[0] = 0xFF; t[1] = 0x25; *(int32_t *)(t + 2) = 0;                /* jmp [rip+0] */
    *(uint64_t *)(t + 6) = (uint64_t)((BYTE *)target + h->len);

    /* patch: E9 rel32 + NOP padding */
    BYTE patch[16];
    memset(patch, 0x90, sizeof patch);
    patch[0] = 0xE9;
    *(int32_t *)(patch + 1) = (int32_t)((BYTE *)replacement - ((BYTE *)target + 5));

    make_rw_x(target, h->len);
    memcpy(target, patch, h->len);
    FlushInstructionCache(GetCurrentProcess(), target, h->len);
    h->active = 1;
    return 0;
}

void hook_remove(Hook *h) {
    if (!h || !h->active) return;
    make_rw_x(h->target, h->len);
    memcpy(h->target, h->orig, h->len);
    FlushInstructionCache(GetCurrentProcess(), h->target, h->len);
    __builtin___clear_cache((char *)h->target, (char *)h->target + h->len);
    if (h->trampoline) VirtualFree(h->trampoline, 0, MEM_RELEASE);
    h->active = 0;
}

/* ---- usage -------------------------------------------------------------
 * static Hook g_hook;
 * static int (WINAPI *real_MessageBoxW)(HWND, LPCWSTR, LPCWSTR, UINT);
 *
 * static int WINAPI fake_MessageBoxW(HWND w, LPCWSTR t, LPCWSTR c, UINT f) {
 *     return real_MessageBoxW(w, L"hooked", c, f);      // trampoline keeps
 * }                                                       // original semantics
 *
 * BOOL WINAPI DllMain(HINSTANCE hi, DWORD why, LPVOID r) {
 *     if (why == DLL_PROCESS_ATTACH) {
 *         void *t = (void *)GetProcAddress(GetModuleHandleA("user32.dll"), "MessageBoxW");
 *         hook_install(&g_hook, t, (void *)fake_MessageBoxW);
 *         real_MessageBoxW = (void *)g_hook.trampoline;   // call-through
 *     }
 *     return TRUE;
 * }
 */
