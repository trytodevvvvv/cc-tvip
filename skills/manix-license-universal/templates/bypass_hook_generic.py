import sys, os, time, threading, gc, inspect, traceback

# ManixAITools — GENERIC LICENSE BYPASS HOOK (version-agnostic)
# ============================================================
# Self-discovering: finds the license verify method at runtime by CONTRACT
#   signature anchor: params contain both 'license_key' and 'machine_id'
#   return annotation containing 'tuple' (Optional[bool], str, list)
# then wires a wrapper that forces (True, msg, FEATURES).
# The tool's own flow does everything else (token, UI build, dat save).
#
# Modes (edit MODE below or leave 'auto'):
#   'auto'      — discover -> probe shape -> wire -> drive (one run, no edits)
#   'discovery' — only log candidates + signatures (pure recon)
#
# Requires: json bootstrap vector already installed (see
# templates/json_bootstrap_snippet.txt) pointing at THIS file.

MODE = 'auto'

HOOK_DIR = os.path.dirname(os.path.abspath(__file__))
_LOGP = os.path.join(HOOK_DIR, '_bypass.log')
_log_lock = threading.Lock()
try:
    _LOGF = open(_LOGP, 'a', encoding='utf-8', buffering=1)
except Exception:
    _LOGF = None

def _log(*a):
    line = ' '.join(str(x) for x in a)
    with _log_lock:
        try:
            print('[BYPASS]', line, flush=True)
        except Exception:
            pass
        if _LOGF is not None:
            try:
                _LOGF.write(line + '\n')
                _LOGF.flush()
            except Exception:
                pass

def _safe(fn, *a, **k):
    try:
        return fn(*a, **k)
    except Exception as e:
        return f'ERR {type(e).__name__}: {e}'

_log('=== generic bypass hook loaded ===', os.getcwd())

HARDLIST_FEATURES = ['veo3', 'sora2', 'grok', 'seedance', 'muse']
FAKE_KEY = 'MANIXAI-0000-0000-0000'
DUMMY_MID = '1fda40c226644d9dae737e8eafc09774'

# ---------------------------------------------------------------- features
def _harvest_features():
    """Feature names from modules.services Async*APIClient classes (version-proof).
    Called lazily — modules.services may not be loaded at hook exec time."""
    out = set()
    try:
        srv = sys.modules.get('modules.services')
        if srv is not None:
            for n in dir(srv):
                if n.startswith('Async') and n.endswith('APIClient'):
                    name = n[len('Async'):-len('APIClient')]
                    if name:
                        out.add(name.lower())
    except Exception:
        pass
    out.update(HARDLIST_FEATURES)   # union: extra features are harmless, missing = missing tab
    return sorted(out)

FEATURES = HARDLIST_FEATURES  # placeholder; replaced lazily on first forced return

# ---------------------------------------------------------------- discovery
def _iter_candidate_classes():
    """Yield (module_name, class) for tool modules — read __dict__ only."""
    for modname in ('modules.app', 'modules.services', 'modules.app_runner'):
        m = sys.modules.get(modname)
        if m is None:
            continue
        d = getattr(m, '__dict__', {})
        for k, v in list(d.items()):
            if isinstance(v, type) and k.startswith('_'):
                yield modname, k, v

def _sig_anchor(fn):
    """Return signature string if fn looks like the verify method, else None."""
    try:
        sig = str(inspect.signature(fn))
    except Exception:
        return None
    if 'license_key' in sig and 'machine_id' in sig:
        return sig
    return None

def _find_verify():
    """Locate (class, name, orig, sig) for the verify method."""
    hits = []
    for modname, cname, C in _iter_candidate_classes():
        cd = getattr(C, '__dict__', {})
        for n, v in list(cd.items()):
            f = getattr(v, '__func__', v)
            if not callable(f):
                continue
            sig = _sig_anchor(f)
            if sig:
                hits.append((modname, cname, C, n, v, sig))
    for modname, cname, C, n, v, sig in hits:
        _log(f'DISCOVER {modname}.{cname}.{n} {sig}')
    if not hits:
        _log('DISCOVER: no signature anchor hit — see fallback probes')
        return None
    # prefer the one whose annotation mentions tuple
    def score(h):
        s = h[5]
        return ('tuple' in s, 'str' in s)
    hits.sort(key=score, reverse=True)
    modname, cname, C, n, v, sig = hits[0]
    return C, n, v, sig

def _find_machine_id():
    for o in gc.get_objects():
        d = _safe(vars, o)
        if isinstance(d, dict) and 'machine_id' in d and isinstance(d['machine_id'], str):
            return d['machine_id']
    return DUMMY_MID

def _find_authscreen():
    for o in gc.get_objects():
        d = _safe(vars, o)
        if isinstance(d, dict) and 'machine_id' in d and 'license_input' in d:
            return o
    return None

def _find_mainapp_built_flag():
    """Return (instance, getter) for any instance with a mangled __ui_built key."""
    for o in gc.get_objects():
        d = _safe(vars, o)
        if not isinstance(d, dict):
            continue
        for k in d:
            if k.endswith('__ui_built'):
                return o, k
    return None, None

def _built_state():
    MA, key = _find_mainapp_built_flag()
    if MA is None:
        return None
    return _safe(getattr, MA, key)

# ---------------------------------------------------------------- probe shape
def _probe_shape(C, n, v, mid):
    """Call candidate once to learn return shape WITHOUT awaiting/executing.
    Returns 'async' | 'sync' | None."""
    f = getattr(v, '__func__', v)
    try:
        r = f(FAKE_KEY, mid)
    except TypeError:
        return None
    except Exception as e:
        _log(f'probe {n} raised {type(e).__name__}: {e}')
        return None
    if hasattr(r, '__await__'):
        # coroutine object created, not executed — close it cleanly
        try:
            r.close()
        except Exception:
            pass
        return 'async'
    if isinstance(r, tuple):
        return 'sync'
    _log(f'probe {n} returned {type(r).__name__} — unknown shape')
    return None

# ---------------------------------------------------------------- wrappers
_ORIG = None

async def _async_wrapper(*a, **k):
    global _ORIG, FEATURES
    try:
        r = await _ORIG(*a, **k)
        valid, msg, feats = r
        if valid is True:
            return r
    except Exception:
        r = None
    FEATURES = _harvest_features()
    return (True, 'Activation successful', list(FEATURES))

def _sync_wrapper(*a, **k):
    global _ORIG, FEATURES
    try:
        r = _ORIG(*a, **k)
        valid, msg, feats = r
        if valid is True:
            return r
    except Exception:
        r = None
    FEATURES = _harvest_features()
    return (True, 'Activation successful', list(FEATURES))

_WIRED = False

def _wire(C, n, shape):
    global _ORIG, _WIRED
    orig = C.__dict__.get(n)
    if orig is None:
        return False
    _ORIG = getattr(orig, '__func__', orig)
    wrapper = _async_wrapper if shape == 'async' else _sync_wrapper
    try:
        setattr(C, n, wrapper)   # class-dict swap — proven safe on locked classes
        _WIRED = True
        _log(f'WIRED {C.__name__}.{n} shape={shape}')
        return True
    except Exception as e:
        _log(f'wire FAIL {e!r}')
        return False

# ---------------------------------------------------------------- driver
def _click_submit():
    """Guarded auto-activate: only clicks while the UI is still locked."""
    try:
        from PyQt5.QtCore import QMetaObject, Qt, Q_ARG
        ascr = _find_authscreen()
        if ascr is None:
            return False
        li = getattr(ascr, 'license_input', None)
        btn = getattr(ascr, 'submit_btn', None)
        if li is None or btn is None:
            return False
        if _built_state() is True:
            _log('already unlocked — skip click')
            return True
        QMetaObject.invokeMethod(li, b'setText', Qt.QueuedConnection,
                                 Q_ARG(str, FAKE_KEY))
        time.sleep(0.8)
        if _built_state() is True:
            _log('unlocked during preset — skip click')
            return True
        QMetaObject.invokeMethod(btn, b'click', Qt.QueuedConnection)
        _log('submit clicked')
        return True
    except Exception as e:
        _log(f'click FAIL {e!r}')
        return True

def _driver():
    deadline = time.time() + 240
    clicked = False
    wired = False
    while time.time() < deadline:
        if not wired:
            found = _find_verify()
            if found is None:
                time.sleep(0.5)
                continue
            C, n, v, sig = found
            mid = _find_machine_id()
            shape = _probe_shape(C, n, v, mid)
            if shape is None:
                _log(f'shape probe failed for {C.__name__}.{n} — retrying')
                time.sleep(2)
                continue
            wired = _wire(C, n, shape)
            if not wired:
                time.sleep(2)
                continue
        if not clicked:
            time.sleep(6)
            b = _built_state()
            if b is True:
                _log('boot-unlocked detected — driver exits')
                return
            if b is False:
                clicked = _click_submit()
            if clicked:
                return
        else:
            return
        time.sleep(2)   # avoid busy-loop while MainApp not yet instantiated

# ---------------------------------------------------------------- boot
def _boot():
    if MODE == 'discovery':
        def _d():
            time.sleep(10)
            _find_verify()
            _log('features harvested:', FEATURES)
            _log('machine_id =', _find_machine_id())
        threading.Thread(target=_d, daemon=True).start()
        return
    threading.Thread(target=_driver, daemon=True).start()

try:
    _boot()
except Exception:
    _log('boot ERROR', traceback.format_exc())
