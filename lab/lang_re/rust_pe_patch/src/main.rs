// pe_patch - RVA-level byte patcher for PE files. Reference implementation #2.
//
// Zero dependencies on purpose: the whole point of the Rust build is a single
// static .exe you can drop on a machine that has no Python, no VC++ runtime,
// and no PyInstaller stub for AV to fingerprint. PE header walk is ~120 lines,
// not worth a crate.
//
// Usage:
//   pe_patch.exe <file> --rva 0x1200 --read 32
//   pe_patch.exe <file> --rva 0x1200 --expect 8BFF558BEC --write 9090558BEC
//   pe_patch.exe <file> --rva 0x1200 --restore

use std::env;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

struct Section {
    name: String,
    va: u32,
    vsize: u32,
    rawsize: u32,
    rawptr: u32,
}

fn rd16(b: &[u8], at: usize) -> u32 {
    u16::from_le_bytes([b[at], b[at + 1]]) as u32
}

fn rd32(b: &[u8], at: usize) -> u32 {
    u32::from_le_bytes([b[at], b[at + 1], b[at + 2], b[at + 3]])
}

fn sections(b: &[u8]) -> Vec<Section> {
    if b.len() < 0x40 || b[0] != b'M' || b[1] != b'Z' {
        panic!("not a PE: missing MZ");
    }
    let e_lfanew = rd32(b, 0x3C) as usize;
    if b.len() < e_lfanew + 24 || &b[e_lfanew..e_lfanew + 4] != b"PE\0\0" {
        panic!("not a PE: missing PE signature");
    }
    let nsec = rd16(b, e_lfanew + 6);
    let opt_size = rd16(b, e_lfanew + 20) as usize;
    let mut out = Vec::with_capacity(nsec as usize);
    let mut p = e_lfanew + 24 + opt_size;
    for _ in 0..nsec {
        if p + 40 > b.len() {
            panic!("section table truncated");
        }
        let name = String::from_utf8_lossy(&b[p..p + 8])
            .trim_end_matches('\0')
            .to_string();
        out.push(Section {
            name,
            vsize: rd32(b, p + 8),
            va: rd32(b, p + 12),
            rawsize: rd32(b, p + 16),
            rawptr: rd32(b, p + 20),
        });
        p += 40;
    }
    out
}

fn rva_to_off(secs: &[Section], rva: u32) -> usize {
    for s in secs {
        let span = s.vsize.max(s.rawsize);
        if rva >= s.va && rva < s.va.wrapping_add(span) {
            let delta = rva - s.va;
            if delta >= s.rawsize {
                panic!(
                    "RVA 0x{:x} is inside {} but past SizeOfRawData - no file bytes",
                    rva, s.name
                );
            }
            return (delta + s.rawptr) as usize;
        }
    }
    panic!("RVA 0x{:x} not inside any section", rva);
}

fn hex(s: &str) -> Vec<u8> {
    let s: String = s.chars().filter(|c| !c.is_whitespace() && *c != '_').collect();
    assert!(s.len() % 2 == 0, "hex string must have even length");
    (0..s.len())
        .step_by(2)
        .map(|i| u8::from_str_radix(&s[i..i + 2], 16).expect("bad hex digit"))
        .collect()
}

fn parse_int(s: &str) -> u32 {
    let s = s.trim();
    if let Some(h) = s.strip_prefix("0x").or_else(|| s.strip_prefix("0X")) {
        u32::from_str_radix(h.trim_start_matches("0x"), 16).expect("bad hex int")
    } else {
        s.parse::<u32>().expect("bad int")
    }
}

fn dump(rva: u32, chunk: &[u8]) {
    println!("RVA 0x{:x}  ({} bytes)", rva, chunk.len());
    for (i, row) in chunk.chunks(16).enumerate() {
        let hexs: Vec<String> = row.iter().map(|b| format!("{:02X}", b)).collect();
        println!("  {:08X}  {}", rva as usize + i * 16, hexs.join(" "));
    }
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().skip(1).collect();
    if args.is_empty() {
        eprintln!("usage: pe_patch <file> --rva <n> [--read N] [--expect HEX] [--write HEX] [--restore] [--force]");
        return ExitCode::from(64);
    }
    let target: PathBuf = PathBuf::from(&args[0]);
    let bak: PathBuf = PathBuf::from(format!("{}.orig", args[0]));

    let (mut rva, mut read, mut expect, mut write, mut restore, mut force) =
        (None::<u32>, None::<usize>, None::<Vec<u8>>, None::<Vec<u8>>, false, false);

    let mut i = 1;
    while i < args.len() {
        match args[i].as_str() {
            "--rva" => {
                rva = Some(parse_int(&args[i + 1]));
                i += 2;
            }
            "--read" => {
                read = Some(args[i + 1].parse().expect("bad --read"));
                i += 2;
            }
            "--expect" => {
                expect = Some(hex(&args[i + 1]));
                i += 2;
            }
            "--write" => {
                write = Some(hex(&args[i + 1]));
                i += 2;
            }
            "--restore" => {
                restore = true;
                i += 1;
            }
            "--force" => {
                force = true;
                i += 1;
            }
            other => {
                eprintln!("unknown arg {other}");
                return ExitCode::from(64);
            }
        }
    }

    if restore {
        if !bak.exists() {
            eprintln!("no backup at {}", bak.display());
            return ExitCode::from(1);
        }
        if let Err(e) = fs::copy(&bak, &target) {
            eprintln!("restore failed: {e}");
            return ExitCode::from(1);
        }
        println!("restored {} from {}", target.display(), bak.display());
        return ExitCode::SUCCESS;
    }

    let rva = match rva {
        Some(v) => v,
        None => {
            eprintln!("--rva is required");
            return ExitCode::from(64);
        }
    };

    let mut data = match fs::read(&target) {
        Ok(d) => d,
        Err(e) => {
            eprintln!("read {}: {e}", target.display());
            return ExitCode::from(1);
        }
    };
    let off = rva_to_off(&sections(&data), rva);

    if let Some(n) = read {
        let end = (off + n).min(data.len());
        dump(rva, &data[off..end]);
        return ExitCode::SUCCESS;
    }

    let new = match write {
        Some(v) => v,
        None => {
            eprintln!("nothing to do: pass --read, --write or --restore");
            return ExitCode::from(64);
        }
    };

    let cur = data[off..off + new.len()].to_vec();

    if let Some(want) = expect {
        let got = &data[off..off + want.len()];
        if got != want.as_slice() {
            eprintln!("EXPECT MISMATCH at RVA 0x{rva:x}");
            eprintln!("  want {}", hexstr(&want));
            eprintln!("  got  {}", hexstr(got));
            if !force {
                return ExitCode::from(2);
            }
            eprintln!("  --force: continuing anyway");
        }
    }

    if cur == new {
        println!("already patched at RVA 0x{rva:x} ({})", hexstr(&new));
        return ExitCode::SUCCESS;
    }

    if !bak.exists() {
        if let Err(e) = fs::copy(&target, &bak) {
            eprintln!("backup failed: {e}");
            return ExitCode::from(1);
        }
        println!("backup -> {}", bak.display());
    }

    data[off..off + new.len()].copy_from_slice(&new);
    if let Err(e) = fs::write(&target, &data) {
        eprintln!("write failed: {e}");
        return ExitCode::from(1);
    }

    let check = fs::read(&target).expect("re-read after patch");
    let off2 = rva_to_off(&sections(&check), rva);
    let got = &check[off2..off2 + new.len()];
    let ok = got == new.as_slice();
    println!(
        "patched RVA 0x{rva:x}: {} -> {}  [{}]",
        hexstr(&cur),
        hexstr(got),
        if ok { "OK" } else { "FAIL" }
    );
    if ok {
        ExitCode::SUCCESS
    } else {
        ExitCode::from(1)
    }
}

fn hexstr(b: &[u8]) -> String {
    b.iter().map(|x| format!("{x:02X}")).collect::<Vec<_>>().join("")
}

#[allow(dead_code)]
fn _unused(_p: &Path) {}
