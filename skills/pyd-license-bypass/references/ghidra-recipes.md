# Ghidra MCP recipes — decode Cython .pyd license flow step by step

Ghidra MCP là read/annotate-only: mọi PATCH thật làm bằng python trên raw file. Section map của case mẫu (đọc lại section table cho binary mới, đừng assume): `.text` VA=0x1000 Raw=0x400; `.rdata` VA=0x110000 Raw=0x10ec00; `.data` VA=0x123000 Raw=0x121000. Image base 0x180000000.

Quy ước gọi tool trong session: qua `execute` → `tools.ghidra.<tool>(...)`.

## Bước 0 — xác nhận program

```
tools.ghidra.get_program_info()
```
Ghi image base + architecture. Mọi địa chỉ dưới đây cộng base.

## Bước 1 — raw scan string bằng python (KHÔNG dùng list_strings filter)

`list_strings(substring=...)` không filter thật — nó trả full list. Scan raw file:

```python
import re
P = r'<TOOL>\modules\<mod>.cpXXX-win_amd64.pyd'
d = open(P, 'rb').read()
SECS = [('.text', 0x1000, 0x400), ('.rdata', 0x110000, 0x10ec00), ('.data', 0x123000, 0x121000)]  # ADAPT

def va(off):
    best = None
    for name, vaddr, raw in SECS:
        if off >= raw:
            best = f'{name} VA=0x{0x180000000 + vaddr + off - raw:x}'
    return best

for s in [b'_mw7yihq', b'_K7tdcvc']:            # method/class names từ spy log
    for i in [m.start() for m in re.finditer(re.escape(s), d)]:
        print(hex(i), va(i))
```

## Bước 2 — xrefs string → PyMethodDef

```
tools.ghidra.get_xrefs_to({ address: '0x180111c28' })
```
Xref CUỐI (địa chỉ KHÔNG thuộc function nào, nằm .data) = **PyMethodDef** của method (case mẫu: 0x180124ae0). Các xref còn lại nằm trong wrapper/factory/body.

## Bước 3 — đọc PyMethodDef lấy ml_meth

PyStructSequence 4 qword: `ml_name, ml_meth, ml_flags, ml_doc`.

```
tools.ghidra.read_memory({ address: '0x180124ae0', length: 32 })
// hex little-endian: qword1 = name ptr, qword2 = ml_meth (wrapper FUN_...)
```

## Bước 4 — wrapper → factory → body

```
tools.ghidra.decompile_function({ name: 'FUN_180097db0' })   // wrapper
```
Trong decompile, hàm được gọi với param dạng "closure/factory" = **factory**. Disassemble factory, tìm `LEA RAX,[0x<addr>]` + `MOV [RDI+0x10],RAX` — addr đó là **body thật** (hàm sinh coroutine/run logic). Case mẫu: wrapper FUN_180097db0 → factory FUN_1800982e0 → LEA 0x180098500 → body FUN_180098500.

## Bước 5 — producer: decode tuple đóng gói

Body = producer. Decompile (nhỏ thì OK). Tìm pattern:

- `PyTuple_New(3)` + gán slot 3/4/5 (`plVar8[3] = Py_FalseStruct_exref`, `plVar8[4] = DAT_reason`, `plVar8[5] = PyList_New(0)`) → **fail shape** `(False, <reason str>, [])`.
- Success symmetric: `TrueStruct` ở slot đầu + list features thật.
- `DAT_xxx` pointer đọc ra 0 tĩnh là bình thường — Cython fill runtime, error text không quan trọng.

## Bước 6 — consumer khi decompile TIMEOUT

Consumer 21KB+ → decompile timeout vô hạn. Đường thay thế:

1. Tìm anchor địa chỉ: xref chuỗi lỗi Cython `"too many values to unpack (expected %zd)"` / `"need more than %zd value%.1s to unpack"` (raw scan `.rdata`) → xrefs → địa chỉ nằm trong consumer.
2. Mark marker:
```
tools.ghidra.set_disassembly_comment({ address: '0x1800be5f7', comment: 'MXDXX_UNPACK_NEEDMORE' })
```
3. Disassemble + filter cửa sổ:
```js
const d = await tools.ghidra.disassemble_function({ address: '0x1800bd810', limit: 20000 })
const lines = d.items.filter(it => { const a = parseInt(it.address,16); return a >= lo && a <= hi })
```
4. Đọc assembly cho các quyết định:
   - Unpack arity: tuple path đọc `[RBX+0x18/0x20/0x28]` trực tiếp = đúng 3 item; generic path iternext ×3.
   - **Identity check**: `CMP RAX, [0x1801105b8]` rồi JNZ fail-branch = `val0 is True` (so singleton `_Py_TrueStruct`). Literal Python `True` pass (CPython singleton), int 1 KHÔNG.
   - Truthy/falsy của val2: identity với None/True/False trước, fallback `PyObject_IsTrue` [0x180110558].
   - Membership: loop `PyObject_GetIter` + insert vào set + `__contains__`-style compare → build set rồi test token.
5. Branch targets quan trọng đặt tên: fail path, val2-truthy path, val2-falsy path.

## Bước 7 — IAT/extern pointers

Extern type pointers (`_Py_TrueStruct`, `PyList_Type`, `PyObject_Vectorcall`...) có label sẵn dạng `PTR__Py_TrueStruct_1801105b8`. Lấy bằng paging:

```js
const r = await tools.ghidra.list_data_items({ offset: 60, limit: 110 })
r.items.filter(it => it.address.startsWith('180110'))
```

Khi Ghidra thiếu label, parse PE imports raw:

```python
import struct
d = open(P, 'rb').read()
e = struct.unpack_from('<I', d, 0x3c)[0]
coff = e + 4
nsec, = struct.unpack_from('<H', d, coff + 2)
opt_size, = struct.unpack_from('<H', d, coff + 16)
opt = coff + 20
magic, = struct.unpack_from('<H', d, opt)
dd = opt + (0x70 if magic == 0x20b else 0x60)
imp_rva, = struct.unpack_from('<I', d, dd + 8)
sec_off = opt + opt_size
SECS = []
for i in range(nsec):
    o = sec_off + i * 40
    vsz, va, rawsz, raw = struct.unpack_from('<IIII', d, o + 8)
    SECS.append((va, vsz, raw, rawsz))
def r2o(rva):
    for va, vsz, raw, rawsz in SECS:
        if va <= rva < va + max(vsz, rawsz): return raw + rva - va
o = r2o(imp_rva)
while True:
    oft, ts, fc, name_rva, ft = struct.unpack_from('<IIIII', d, o)
    if oft == 0 and ft == 0: break
    j = 0
    while True:
        t, = struct.unpack_from('<Q', d, r2o(oft) + j * 8)
        if t == 0: break
        slot = 0x180000000 + ft + j * 8
        sym = d[r2o(t & 0x7fffffff)+2:].split(b'\0')[0].decode() if not t >> 63 else f'ord{t & 0xffff}'
        print(f'0x{slot:x} = {sym}')
        j += 1
    o += 20
```

Lưu ý case mẫu: 244 slot nhưng các slot Python-symbol nằm ngoài IAT parse bounds (chuỗi name của chúng nằm sát ranh giới descriptor) — Ghidra label là nguồn chính xác hơn, script chỉ để đối chiếu.

## Bước 8 — những gì KHÔNG đáng tìm

- Warning strings ("License valid but has no features", "does not include ... feature"): **f-string động**, không tồn tại trong bytes. Tin log runtime.
- Plaintext hash của main.py: binary so hash runtime, không lưu hex string — grep hex = 0 hits là bình thường.
- `plan/expire/token/status` strings: 0 hits — obfuscated. Flow decode qua structure, không qua string.
