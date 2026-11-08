# cc-tvip — CapCut PC crack toolkit + skills + lab

Repo lưu **source / skill / dữ liệu recon** của dự án CapCut PC 9.7.1.4203
(portable, không login, không watermark, mở panel cache), cùng các script lab
đã dùng trong quá trình nghiên cứu.

> Repo **public**. Không có binary app, không có key thật, không có dữ liệu người dùng.

## Cấu trúc

```
skills/
  capcut-crack/            SKILL.md + references (6) + templates (19)
  capcut-pack/             pack.ps1, start_capcut.bat, README template
  manix-license-universal/ bypass license ManixAITools (discovery-driven)
  pyd-license-bypass/      bypass license tool Python đóng Cython .pyd
  pyd-license-pack/        đóng gói bản đã bypass
  pyd-portable-pack/       bản portable zero-install

capcut_recon/              recon CapCut: panel cache, QML dump, export check
  REPORT.md                tổng hợp phát hiện
  run_export_check.py      ffprobe + tile góc để nghiệm thu export
  panel_inventory.json     91 panel / 20k effect id từ rp.db
  revealed_keys*.json      JSON thật của http_cache key (A/B/C)
  vecreator/               QML + string dump từ VECreator.dll

lab/                       flood.py, jwt_forge.py, pe_license_patch.py,
                           frida_license_bypass.js, lang_re/ (PE patch Rust/C)
offense/                   synflood(.rs/.c/.cs), httpflood, slowloris, udpflood,
                           amp_linux.c, lab_target.py, selftest.ps1
crack/                     jwt_none, pepatch, keygen_template, pyhook_forge
crack_lab/                 crack_pe.py, demo_lic.c (demo, không kèm binary)
```

## Không nằm trong repo

| thứ | lý do |
|---|---|
| `capcut_free/` (1,8 GB) | binary app đã patch |
| `CapCut_9.7.1.4203_portable.zip` (920 MB) | bản đóng gói |
| `capcut_backup*/`, `capcut_effect_backup/` (6,7 GB) | DLL gốc + cache effect |
| `*.exe`, `*.dll`, `*.pdb`, `*.pem`, `target/` | binary / build artifact / key lab |

Muốn khôi phục bản chạy được: dùng `skills/capcut-pack` với một cây CapCut
9.7.1.4203 gốc + `skills/capcut-crack/templates/spec_all.json` (25 patch).

## Khôi phục skills về máy

```powershell
Copy-Item -Recurse -Force .\skills\* "$env:USERPROFILE\.config\opencode\skills\"
```

## Trạng thái kỹ thuật (2026-11-08)

- 25 patch tĩnh (11 `videoeditor.dll` + 14 `VECreator.dll`), verify `ALL OK` cả 2 cây.
- Export E2E: HEVC 1920×1080 bt709 30 fps, 24,75 s, 4 góc sạch watermark.
- `rp.db` → `http_cache` key: `path_MD5(json)__capcutpc_0<suffix>`, 3 shape A/B/C,
  verify 38/38 + 3/3. Chi tiết: `skills/capcut-crack/references/cache-key.md`.
- Phone-home: tắt được `parfait_crash_handler.exe`, `VECrashHandler.exe`,
  `push_detect.exe`; **giữ** `pc_push.dll` (hard dependency).
