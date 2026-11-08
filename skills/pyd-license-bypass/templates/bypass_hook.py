import sys, os, time, threading, traceback, inspect

# ============================================================
# ADAPT: <TOOL NAME> — license bypass hook
# Vector: <BASE_PY>\Lib\json\__init__.py exec's this file when
# cwd contains '<cwd-keyword>' (json is NOT frozen -> loads early,
# before the target module, and survives integrity scans that
# kill PYTHONPATH/.pth/sitecustomize/frozen patches).
# Strategy: minimal wraps only. Forge <Class>.<verify_method>
# to return <PROVEN SUCCESS TUPLE>.
# ADAPT checklist (search "ADAPT" in this file):
#   1. _LOGP / _debug flag path        -> your workspace
#   2. watcher module name             -> 'modules.app' or the real module
#   3. _VERIFY_TARGETS                 -> (class, method) from SPY phase
#   4. _DEFAULT_FORGE                  -> tuple from SPY result shape
#   5. _FORGE_PATH                     -> your workspace
#   6. AuthScreen/MainApp class names  -> real GUI classes (watch log)
#   7. handler list + kick method      -> real handler names
#   8. kick key text                   -> any junk key
#   9. _TOKEN_CANDS                    -> candidate feature tokens
# ============================================================

# ADAPT 1: workspace paths
_LOGP = r'D:\New folder (2)\_hook_log.txt'
_log_lock = threading.Lock()

try:
    if os.path.exists(_LOGP) and os.path.getsize(_LOGP) > 5_000_000:
        _LOGF = open(_LOGP, 'w', encoding='utf-8', buffering=1)
    else:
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
            except Exception:
                pass

# debug thread-dumps only on demand (flag file) — silent in normal use.
# Create _debug.txt BEFORE launching when the tool dies silently:
# the 8s stack dump shows exactly where every thread was when it died.
if os.path.exists(r'D:\New folder (2)\_debug.txt'):            # ADAPT 1
    import faulthandler
    try:
        _FDF = open(r'D:\New folder (2)\_fdump.txt', 'a', encoding='utf-8', buffering=1)
        faulthandler.dump_traceback_later(8, repeat=True, file=_FDF)
        _log('faulthandler armed (8s repeat)')
    except Exception as e:
        _log('faulthandler setup FAIL:', repr(e))

_KICK_STATE = {}

# ---------------- probe classes (debug toys; only used when
# _forge.txt contains the literal placeholders PROBE/TOKEN) ----

class _Probe:
    """Logs every protocol interaction. Drop into any tuple slot via
    the 'PROBE' placeholder to learn what the consumer does with it."""
    def __init__(self, label=''):
        self._l = label
    def _p(self, tag):
        return _Probe(self._l + tag)
    def __iter__(self):
        _log(f'PROBE {self._l}: __iter__')
        def gen():
            i = 0
            while True:
                _log(f'PROBE {self._l}: yielding element #{i}')
                yield self._p(f'.e{i}')
                i += 1
                if i > 50:
                    _log(f'PROBE {self._l}: cap reached, StopIteration')
                    return
        return gen()
    def __getitem__(self, k):
        _log(f'PROBE {self._l}: [{k!r}]')
        return self._p(f'[{k!r}]')
    def __getattr__(self, k):
        # guard internal names or this recurses/fails the forge load
        if k.startswith('_Probe') or k in ('_l',):
            raise AttributeError(k)
        _log(f'PROBE {self._l}: .{k}')
        return self._p(f'.{k}')
    def __call__(self, *a, **k):
        _log(f'PROBE {self._l}: called {a!r} {list(k.keys())!r}')
        return self._p('()')
    def __bool__(self):
        return True
    def __len__(self):
        _log(f'PROBE {self._l}: len')
        return 3
    def __contains__(self, k):
        _log(f'PROBE {self._l}: contains {k!r}')
        return True
    def __eq__(self, other):
        _log(f'PROBE {self._l}: == {other!r} (type {type(other).__name__})')
        return NotImplemented
    def __ne__(self, other):
        _log(f'PROBE {self._l}: != {other!r}')
        return NotImplemented
    def __hash__(self):
        _log(f'PROBE {self._l}: __hash__ (dict/set lookup!)')
        return hash(self._l)
    def __repr__(self):
        return f'<Probe {self._l}>'
    def __str__(self):
        return f'<Probe {self._l}>'

# ADAPT 9: candidate feature tokens for the TokenProbe rotation.
# Each verify call consumes one candidate; the __eq__ log leaks the
# real token when the membership test collides with it.
_TOKEN_CANDS = [
    'ElevenLabs access', 'elevenlabs', 'ElevenLabs', 'tts', 'unlimited',
    'elevenlabs_access', 'access', 'unlimited_tts', 'tts_unlimited',
    'unlimited_tts_access', 'ElevenLabs Access', 'ELEVENLABS',
]
_TOK_IDX = [0]

class _TokenProbe:
    """Membership-test oracle. Consumer does `token in set(features)`:
    Python hashes this object (we return hash(candidate)) and on hash
    bucket collision calls __eq__ against the REAL token -> log it."""
    def __init__(self):
        i = _TOK_IDX[0] % len(_TOKEN_CANDS)
        self._cand = _TOKEN_CANDS[i]
        _TOK_IDX[0] += 1
        _log('TokenProbe created, candidate:', repr(self._cand))
    def __hash__(self):
        return hash(self._cand)
    def __eq__(self, other):
        _log(f'TokenProbe EQ!!! other = {other!r} (type {type(other).__name__})  <<< THE TOKEN')
        return NotImplemented
    def __ne__(self, other):
        return NotImplemented
    def __repr__(self):
        return f'<Tok:{self._cand!r}>'

# ---------------- forge spec ----------------------------------

# ADAPT 4: the proven success tuple (from SPY phase result shape +
# decoded consumer checks). val0 must be a real bool True.
_DEFAULT_FORGE = (True, 'OK', ['elevenlabs'])
# ADAPT 5: override file — ast.literal_eval'd on EVERY verify call
# (probes must be fresh objects each call). Literal 'PROBE' slots get
# _Probe instances, 'TOKEN' gets a _TokenProbe. Missing file = default.
_FORGE_PATH = r'D:\New folder (2)\_forge.txt'

def _sub_probes(v, labels):
    if isinstance(v, str) and v == 'PROBE':
        return _Probe(labels.pop(0) if labels else 'v?')
    if isinstance(v, str) and v == 'TOKEN':
        return _TokenProbe()
    if isinstance(v, tuple):
        return tuple(_sub_probes(x, labels) for x in v)
    if isinstance(v, list):
        return [_sub_probes(x, labels) for x in v]
    if isinstance(v, dict):
        return {k: _sub_probes(x, labels) for k, x in v.items()}
    return v

def _load_forge():
    try:
        import ast
        with open(_FORGE_PATH, encoding='utf-8') as f:
            txt = f.read().strip()
        if not txt:
            return None
        val = ast.literal_eval(txt)
        val = _sub_probes(val, ['v0', 'v1', 'v2'])
        return val
    except Exception:
        return None

def _force_tuple(orig, label):
    # re-read the forge spec on EVERY call so probes refresh;
    # falls back to the proven default tuple when no file
    def wrapper(self, *a, **k):
        result = _load_forge() or _DEFAULT_FORGE
        _KICK_STATE['verified'] = True
        _log(f'CALL {label} args={a!r} kw={list(k.keys())!r} -> FORGE {result!r}')
        if inspect.iscoroutinefunction(orig):
            async def fake():
                return result
            return fake()
        return result
    # keep original identity metadata — introspection elsewhere depends on it
    wrapper.__name__ = getattr(orig, '__name__', 'wrapped')
    wrapper.__module__ = getattr(orig, '__module__', 'modules.app')
    try:
        wrapper.__qualname__ = getattr(orig, '__qualname__', wrapper.__name__)
    except Exception:
        pass
    return wrapper

# ---------------- trace + auto-kick ----------------------------

def _trace_coro(orig, label):
    def wrapper(self, *a, **k):
        _log(f'CALL {label} args={a!r} kw={list(k.keys())!r}')
        try:
            r = orig(self, *a, **k)
        except Exception as e:
            _log(f'{label} RAISED {type(e).__name__}: {e}')
            raise
        # ADAPT 7: '<AuthClass>.boot' — schedule the auto-activate kicker (once)
        if label == 'AuthScreen.boot' and not _KICK_STATE.get('done'):
            _KICK_STATE['done'] = True
            try:
                import asyncio
                loop = asyncio.get_running_loop()
                async def _kick():
                    await asyncio.sleep(2)
                    try:
                        # no Qt binding import needed: scan via QObject API
                        # (venv may not expose PySide6 even though the app uses Qt)
                        edits = []
                        stack = [self]
                        while stack:
                            w = stack.pop()
                            for c in w.children():
                                try:
                                    cn = c.metaObject().className()
                                except Exception:
                                    continue
                                if cn == 'QLineEdit':
                                    try:
                                        if not c.isReadOnly():
                                            edits.append(c)
                                    except Exception:
                                        edits.append(c)
                                stack.append(c)
                        _log('kick: editable lineedits found:', len(edits))
                        for w in edits:
                            w.setText('AAAA-BBBB-CCCC-DDDD')          # ADAPT 8
                    except Exception as e:
                        _log('kick scan FAIL:', repr(e))
                    for i in range(14):
                        # stop when unlocked, or the auth screen is gone
                        # (hidden or C++ object destroyed -> exception)
                        try:
                            vis = self.isVisible()
                        except Exception:
                            vis = False
                        if _KICK_STATE.get('unlocked') or not vis:
                            _log(f'kick#{i}: stopping (unlocked={_KICK_STATE.get("unlocked")} auth_visible={vis})')
                            break
                        try:
                            # ADAPT 7: activate-handler method. It is
                            # asyncSlot-decorated: calling it SCHEDULES the
                            # coroutine and returns a Task. Do NOT
                            # asyncio.create_task() the return value.
                            r = self._mzpoam6(False)
                            _log(f'kick#{i}: handler scheduled ->', repr(r)[:60])
                        except Exception as e:
                            _log('kick FAIL:', repr(e))
                        await asyncio.sleep(2.5)
                loop.create_task(_kick())
                _log(f'{label}: kick scheduled')
            except Exception as e:
                _log(f'{label}: schedule FAIL:', repr(e))
        # ADAPT 7: '<MainClass>.boot' after auth boot AND a verified
        # verify -> the app transitioned -> unlocked
        if label == 'MainApp.boot' and _KICK_STATE.get('done') and _KICK_STATE.get('verified'):
            _KICK_STATE['unlocked'] = True
            _log('UNLOCKED: MainApp.boot re-entered after auth')
        # ADAPT 7: save-handler runs right after "license saved" —
        # first one post-verify means the app accepted the license
        if label == 'AuthScreen._m0122zj' and _KICK_STATE.get('verified') and not _KICK_STATE.get('unlocked'):
            _KICK_STATE['unlocked'] = True
            _log('UNLOCKED: activation save accepted (_m0122zj)')
        _log(f'RET  {label} -> {r!r}')
        # surface handler failures (asyncSlot swallows into _error_handler)
        if label.endswith('._mzpoam6') and hasattr(r, 'add_done_callback'):
            def _done(t, _lbl=label):
                try:
                    exc = t.exception()
                except Exception as e2:
                    exc = e2
                if exc is None:
                    _log(f'{_lbl} task OK')
                else:
                    _log(f'{_lbl} task FAILED: {type(exc).__name__}: {exc}')
            try:
                r.add_done_callback(_done)
            except Exception:
                pass
        return r
    return wrapper

# ---------------- patcher --------------------------------------

# ADAPT 3: which methods to forge. Start with ONLY the method the SPY
# phase confirmed. Do NOT forge sibling/alternate verify paths unless
# you spied their shape too — forging a method whose consumer expects
# a different tuple shape makes the app die silently (C-level exit).
_VERIFY_TARGETS = (('_K7tdcvc', '_mw7yihq'),)

# ADAPT 7: GUI class + handler names (discover by tracing boot first,
# then reading the log for which methods fire on button clicks)
_AUTH_HANDLERS = ('_mzpoam6', '_m0122zj', '_m5rjgws', '_mctquz6')

def _patch(mod):
    forced = 0
    for cls_name, meth in _VERIFY_TARGETS:
        cls = getattr(mod, cls_name, None)
        if cls is None:
            continue
        d = getattr(cls, '__dict__', {})
        cur = d.get(meth)
        if cur is not None and getattr(cur, '_mxdx_wrapped', False):
            forced += 1
            continue
        if cur is not None:
            try:
                w = _force_tuple(cur, f'{cls_name}.{meth}')
                w._mxdx_wrapped = True
                setattr(cls, meth, w)
                forced += 1
            except Exception as e:
                _log(f'{cls_name}.{meth} forge FAIL:', repr(e))

    # ADAPT 7: 'AuthScreen' GUI class name
    auth = getattr(mod, 'AuthScreen', None)
    if auth is not None:
        orig_boot = auth.__dict__.get('boot')
        if orig_boot is not None and not getattr(orig_boot, '_mxdx_wrapped', False):
            try:
                w = _trace_coro(orig_boot, 'AuthScreen.boot')
                w._mxdx_wrapped = True
                setattr(auth, 'boot', w)
                _KICK_STATE['AuthScreen.boot'] = True
                _log('AuthScreen.boot TRACED')
            except Exception as e:
                _log('AuthScreen.boot wrap FAIL:', repr(e))
        for h in _AUTH_HANDLERS:
            orig_h = auth.__dict__.get(h)
            if orig_h is not None and not getattr(orig_h, '_mxdx_wrapped', False):
                try:
                    w = _trace_coro(orig_h, f'AuthScreen.{h}')
                    w._mxdx_wrapped = True
                    setattr(auth, h, w)
                    _KICK_STATE[f'AuthScreen.{h}'] = True
                    _log(f'AuthScreen.{h} TRACED')
                except Exception as e:
                    _log(f'AuthScreen.{h} wrap FAIL: {e!r}')

    # ADAPT 7: 'MainApp' class name
    main_cls = getattr(mod, 'MainApp', None)
    if main_cls is not None:
        orig_mb = main_cls.__dict__.get('boot')
        if orig_mb is not None and not getattr(orig_mb, '_mxdx_wrapped', False):
            try:
                w = _trace_coro(orig_mb, 'MainApp.boot')
                w._mxdx_wrapped = True
                setattr(main_cls, 'boot', w)
                _KICK_STATE['MainApp.boot'] = True
                _log('MainApp.boot TRACED')
            except Exception as e:
                _log('MainApp.boot wrap FAIL:', repr(e))

    return forced

# ---------------- module watcher -------------------------------

# ADAPT 2: module name holding the license logic
_TARGET_MODULE = 'modules.app'

def _watch():
    deadline = time.time() + 120
    logged = False
    _last = None
    while time.time() < deadline:
        mod = sys.modules.get(_TARGET_MODULE)
        if mod is not None and getattr(mod, '__file__', ''):
            if not logged:
                _log(f'{_TARGET_MODULE} detected')
                logged = True
            try:
                # retry while the module is still mid-import: sys.modules
                # gets the entry BEFORE classes are defined (race is real)
                forced = _patch(mod)
                state = (forced >= len(_VERIFY_TARGETS),
                         bool(_KICK_STATE.get('AuthScreen.boot')),
                         bool(_KICK_STATE.get('MainApp.boot')))
                if state != _last:
                    _log('patch state:', state)
                    _last = state
                if all(state):
                    _log('PATCH COMPLETE')
                    return
            except Exception:
                _log('PATCH ERROR:', traceback.format_exc())
        time.sleep(0.1)
    _log('patch incomplete at deadline:', _KICK_STATE)

t = threading.Thread(target=_watch, daemon=True)
t.start()
