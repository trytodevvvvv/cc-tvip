/*
 * frida_license_bypass.js - generic runtime license-check bypass template.
 *
 * Use when you cannot (or do not want to) touch the file on disk: attach to the
 * running process, locate the verify routine, force its result.
 *
 *   frida -l frida_license_bypass.js -n app.exe
 *   frida -l frida_license_bypass.js -p 1234
 *
 * Fill CONFIG before running. Everything else is reusable.
 *
 * Two targeting modes:
 *   module + offset   -> fixed RVA (what you get from IDA/Ghidra/objdump)
 *   module + pattern  -> byte pattern with ?? wildcards (survives small rebuilds)
 *
 * Two result modes:
 *   "tuple"  -> returns (True, "ok", features)   C++ std::tuple / struct return
 *   "bool"   -> returns 1                        plain bool/int in rax
 *   "patch"  -> rewrites the first bytes to `xor eax,eax; ret` (or mov al,1; ret)
 */

'use strict';

const CONFIG = {
    // ---- target selection -------------------------------------------------
    module: 'app.exe',            // module name as shown in Process.enumerateModules()
    offset: 0x1a2b0,              // RVA of the verify function (ignore if pattern is set)
    pattern: null,                // e.g. '48 89 5C 24 ?? 57 48 83 EC 20'
    patternOffset: 0,             // bytes to add to the pattern hit

    // ---- behaviour --------------------------------------------------------
    mode: 'bool',                 // 'bool' | 'tuple' | 'patch'
    forcedReturn: 1,              // used by 'bool' and 'patch' (1 = valid)

    // tuple mode: what the verify function should hand back
    tuple: {
        valid: true,
        message: 'ok',
        features: ['pro', 'export', 'ai'],   // adjust to the app's feature list
    },

    // patch mode
    patchBytes: null,             // null -> derived from forcedReturn
    verbose: true,
};

function log() {
    if (CONFIG.verbose) console.log.apply(console, ['[lic]'].concat([].slice.call(arguments)));
}

function resolveTarget() {
    const mod = Process.enumerateModules().find(
        m => m.name.toLowerCase() === CONFIG.module.toLowerCase());
    if (!mod) throw new Error('module not loaded: ' + CONFIG.module);

    if (CONFIG.pattern) {
        const ranges = mod.enumerateRanges('r-x');
        for (const r of ranges) {
            const hit = Memory.scanSync(r.base, r.size, CONFIG.pattern);
            if (hit.length) {
                const addr = hit[0].address.add(CONFIG.patternOffset);
                log('pattern hit', addr, 'in', r.base);
                return addr;
            }
        }
        throw new Error('pattern not found: ' + CONFIG.pattern);
    }
    return mod.base.add(CONFIG.offset);
}

function bytesFor(value) {
    // x86-64: mov al,1; ret   /   xor eax,eax; ret
    return value ? [0xB0, 0x01, 0xC3] : [0x31, 0xC0, 0xC3];
}

function install() {
    const addr = resolveTarget();
    log('target', addr);

    if (CONFIG.mode === 'patch') {
        const bytes = CONFIG.patchBytes || bytesFor(CONFIG.forcedReturn);
        Memory.protect(addr, bytes.length, 'rwx');
        addr.writeByteArray(bytes);
        log('patched', bytes.map(b => b.toString(16).padStart(2, '0')).join(' '));
        return;
    }

    if (CONFIG.mode === 'bool') {
        Interceptor.replace(addr, new NativeCallback(function () {
            log('bool ->', CONFIG.forcedReturn);
            return CONFIG.forcedReturn;
        }, 'int', []));
        return;
    }

    if (CONFIG.mode === 'tuple') {
        // Generic: write the result into the sret pointer (rcx / args[0] on Win64).
        // For a returned struct in rax, the caller-provided buffer is args[0].
        Interceptor.attach(addr, {
            onEnter(args) {
                this.out = args[0];
            },
            onLeave(ret) {
                log('tuple call, ret =', ret);
                try {
                    // Layout assumption: { bool valid; char msg[?]; void* features }
                    // Most MSVC small structs: bool at +0, then padding, then msg ptr.
                    this.out.writeU8(CONFIG.tuple.valid ? 1 : 0);
                    log('wrote valid flag at', this.out);
                } catch (e) {
                    log('write failed:', e.message);
                }
            },
        });
        return;
    }

    throw new Error('unknown mode: ' + CONFIG.mode);
}

try {
    install();
    log('ready');
} catch (e) {
    console.error('[lic] install failed:', e.message);
}
