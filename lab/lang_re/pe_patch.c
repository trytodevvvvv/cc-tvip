/*
 * pe_patch.c - RVA-level byte patcher, Win32 API edition. Reference implementation #3.
 *
 * Build (MSVC x64 Native Tools prompt):
 *     cl /O2 /GS- pe_patch.c /Fe:pe_patch.exe kernel32.lib
 *
 * Why this exists next to the Python version: same 90 lines of logic, but zero
 * runtime. The .exe is ~12 KB, has no python313.dll, no PyInstaller bootstrap,
 * and does not touch the disk twice - it modifies the mapped image in place
 * through MapViewOfFile, which is also the primitive you need when the file is
 * locked by a running process and CopyFile fails (open with FILE_SHARE_WRITE,
 * map, patch, FlushViewOfFile).
 *
 * Usage:
 *     pe_patch.exe <file> <rva-hex> read  <n>
 *     pe_patch.exe <file> <rva-hex> write <hexbytes> [expect-hex]
 *     pe_patch.exe <file> <rva-hex> restore      (needs <file>.orig)
 */
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { char name[9]; DWORD va, vsize, rawsize, rawptr; } SEC;

static int hexval(int c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

static size_t parsehex(const char *s, BYTE *out, size_t cap) {
    size_t n = 0;
    while (*s) {
        if (*s == ' ' || *s == '_') { s++; continue; }
        int hi = hexval((unsigned char)s[0]);
        int lo = hi < 0 ? -1 : hexval((unsigned char)s[1]);
        if (hi < 0 || lo < 0 || n >= cap) { fprintf(stderr, "bad hex\n"); exit(64); }
        out[n++] = (BYTE)((hi << 4) | lo);
        s += 2;
    }
    return n;
}

static int rva2off(const BYTE *img, size_t len, DWORD rva, DWORD *out) {
    if (len < 0x40 || img[0] != 'M' || img[1] != 'Z') return -1;
    DWORD e = *(const DWORD *)(img + 0x3C);
    if (e + 24 > len || memcmp(img + e, "PE\0\0", 4)) return -1;
    WORD nsec = *(const WORD *)(img + e + 6);
    WORD optsz = *(const WORD *)(img + e + 20);
    const BYTE *p = img + e + 24 + optsz;
    for (WORD i = 0; i < nsec; i++, p += 40) {
        const SEC *s = (const SEC *)p;  /* field order matches PE spec */
        DWORD span = s->vsize > s->rawsize ? s->vsize : s->rawsize;
        if (rva >= s->va && rva < s->va + span) {
            DWORD d = rva - s->va;
            if (d >= s->rawsize) return -1;   /* in .bss-style tail, no file bytes */
            *out = d + s->rawptr;
            return 0;
        }
    }
    return -1;
}

int main(int argc, char **argv) {
    if (argc < 4) {
        fprintf(stderr, "usage: %s <file> <rva-hex> read <n> | write <hex> [expect] | restore\n", argv[0]);
        return 64;
    }
    const char *path = argv[1];
    DWORD rva = strtoul(argv[2], NULL, 16);
    const char *op = argv[3];

    if (!strcmp(op, "restore")) {
        char bak[MAX_PATH];
        snprintf(bak, sizeof bak, "%s.orig", path);
        if (!CopyFileA(bak, path, FALSE)) { fprintf(stderr, "restore: %lu\n", GetLastError()); return 1; }
        puts("restored");
        return 0;
    }

    HANDLE h = CreateFileA(path, GENERIC_READ | GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE,
                           NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    if (h == INVALID_HANDLE_VALUE) { fprintf(stderr, "open: %lu\n", GetLastError()); return 1; }
    DWORD size = GetFileSize(h, NULL);
    HANDLE m = CreateFileMappingA(h, NULL, PAGE_READWRITE, 0, 0, NULL);
    BYTE *img = (BYTE *)MapViewOfFile(m, FILE_MAP_ALL_ACCESS, 0, 0, 0);
    if (!img) { fprintf(stderr, "map: %lu\n", GetLastError()); return 1; }

    DWORD off;
    if (rva2off(img, size, rva, &off)) { fprintf(stderr, "rva 0x%lX not mapped\n", rva); return 1; }

    int rc = 0;
    if (!strcmp(op, "read")) {
        DWORD n = (DWORD)atoi(argv[4]);
        for (DWORD i = 0; i < n && off + i < size; i++) {
            if (i % 16 == 0) printf("\n  %08lX ", (unsigned long)(rva + i));
            printf("%02X ", img[off + i]);
        }
        printf("\n");
    } else if (!strcmp(op, "write") && argc >= 5) {
        BYTE want[256], expect[256];
        size_t n = parsehex(argv[4], want, sizeof want);
        if (argc >= 6) {
            size_t m2 = parsehex(argv[5], expect, sizeof expect);
            if (m2 != n || memcmp(img + off, expect, n)) {
                fprintf(stderr, "expect mismatch at rva 0x%lX\n", rva);
                return 2;
            }
        }
        char bak[MAX_PATH];
        snprintf(bak, sizeof bak, "%s.orig", path);
        if (GetFileAttributesA(bak) == INVALID_FILE_ATTRIBUTES) CopyFileA(path, bak, FALSE);
        memcpy(img + off, want, n);
        FlushViewOfFile(img + off, n);
        printf("patched 0x%lX (%zu bytes)\n", rva, n);
    } else {
        fprintf(stderr, "unknown op\n");
        rc = 64;
    }

    UnmapViewOfFile(img);
    CloseHandle(m);
    CloseHandle(h);
    return rc;
}
