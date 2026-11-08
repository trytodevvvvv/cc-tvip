"""Build a fully PORTABLE pack (variant A): venv-shaped embedded runtime
+ pre-installed deps + tool + hook. End user extracts and runs — zero
install, zero internet, zero system modification.

Run ON THE DEV MACHINE once. ADAPT the PARAMS block, then:
    python build_portable.py

Layout produced (proven by testing — see skill pitfalls):
  pack\\START.bat            runs setcfg.ps1 (UTF-8 pyvenv.cfg!) then the tool
  pack\\setcfg.ps1           writes pyvenv.cfg as UTF-8-no-BOM — see pitfall #18
  pack\\README.txt
  pack\\hook\\bypass_hook.py  portable hook (state via _mxdx_dir global)
  pack\\Tool\\               robocopy of the original Tool, stripped
  pack\\Tool\\venv\\Scripts\\  python.exe + DLLs (REAL venv shape!)
  pack\\Tool\\venv\\Lib\\site-packages\\  pip-installed deps
  pack\\Tool\\venv\\pyvenv.cfg home -> pack\\base (rewritten by START.bat)
  pack\\base\\Lib\\           the STDLIB (json carries the exec bootstrap)
  pack\\base\\DLLs\\

WHY this shape (anti-tamper findings, do not "simplify"):
  - sys.prefix MUST live inside the Tool dir (venv topology) and the
    patched stdlib MUST live OUTSIDE it — the license pyd checks the
    distribution tree at a post-init checkpoint.
  - The hook bootstrap block must not reference bare `os` (only
    _mxdx_osj): a NameError inside the bootstrap is swallowed by its
    own except and silently disables the whole hook.
  - The hook must NOT wrap MainApp.boot: its mere presence at the
    checkpoint kills the process (silent exit 1). Forge + AuthScreen
    wraps cover the full unlock flow without it.
"""
import os
import shutil
import subprocess
import sys

# ------------------------- ADAPT -------------------------------
TOOL = r'D:\TOOL YOUTUBE\ManixAI_ElevenLabs_v2.0.0_Win64\Tool'   # original tool dir (has venv)
BASE_PY = r'D:\python'                                           # base python 3.13 install
WS_HOOK = r'D:\New folder (2)\ManixAI_Portable_Pack_src\hook'    # hook source (v5)
PACK = r'D:\New folder (2)\ManixAI_Portable_Pack'                # pack output
REQUIREMENTS = r'D:\New folder (2)\ManixAI_Portable_Pack_src\requirements.txt'
MAIN_PYD = 'app.cp313-win_amd64.pyd'                             # marker file inside modules\
# ----------------------------------------------------------------

MARK = '# --- mxdx json bootstrap ---'
VENV_EXES = ('python.exe', 'pythonw.exe', 'python3.dll', 'python313.dll',
             'vcruntime140.dll', 'vcruntime140_1.dll')


def run(cmd, **kw):
    print('[cmd]', ' '.join(cmd))
    r = subprocess.run(cmd, **kw)
    if r.returncode != 0:
        # robocopy: bit flags, < 8 = success
        if 'robocopy' in cmd[0].lower() and r.returncode < 8:
            return r
        print(f'[!] exit {r.returncode}: {" ".join(cmd)}')
        sys.exit(r.returncode)
    return r


def main():
    if os.path.exists(PACK):
        shutil.rmtree(PACK)
    os.makedirs(PACK)

    # 1. tool (strip venv, caches, license state, author installer, dev workflows)
    tool_dst = os.path.join(PACK, 'Tool')
    run(['robocopy', TOOL, tool_dst, '/E',
         '/XD', os.path.join(TOOL, 'venv'), '__pycache__',
         '/XF', 'license_key.dat', 'install.bat',
         '/NFL', '/NDL', '/NJH', '/NP'])
    ud = os.path.join(tool_dst, 'user_data', 'elevenlabs')
    shutil.rmtree(os.path.join(ud, 'workflows'), ignore_errors=True)
    wo = os.path.join(ud, 'workflow_order.json')
    if os.path.exists(wo):
        os.remove(wo)

    # 2. runtime staging area (pruned base python, no site-packages yet)
    rt = os.path.join(PACK, '_rt')
    run(['robocopy', BASE_PY, rt, '/E',
         '/XD', os.path.join(BASE_PY, 'Lib', 'site-packages'),
                os.path.join(BASE_PY, 'Lib', 'test'),
                os.path.join(BASE_PY, 'Lib', 'idlelib'),
                os.path.join(BASE_PY, 'Lib', 'turtledemo'),
                os.path.join(BASE_PY, 'Scripts'),
                os.path.join(BASE_PY, 'Doc'),
                os.path.join(BASE_PY, 'include'),
                os.path.join(BASE_PY, 'libs'),
                os.path.join(BASE_PY, 'share'),
                os.path.join(BASE_PY, 'tcl'),
                '__pycache__',
         '/XF', 'LICENSE.txt', 'NEWS.txt',
         '/NFL', '/NDL', '/NJH', '/NP'])

    # 3. split into REAL venv shape inside Tool + bare stdlib outside
    venv = os.path.join(tool_dst, 'venv')
    os.makedirs(os.path.join(venv, 'Scripts'))
    os.makedirs(os.path.join(venv, 'Lib', 'site-packages'))
    for f in VENV_EXES:
        shutil.move(os.path.join(rt, f), os.path.join(venv, 'Scripts', f))
    # stdlib + DLLs live OUTSIDE the Tool tree
    shutil.move(os.path.join(rt, 'Lib'), os.path.join(PACK, 'base', 'Lib'))
    shutil.move(os.path.join(rt, 'DLLs'), os.path.join(PACK, 'base', 'DLLs'))
    if os.path.exists(os.path.join(rt, 'tcl')):
        shutil.move(os.path.join(rt, 'tcl'), os.path.join(PACK, 'base', 'tcl'))
    shutil.rmtree(rt)

    # 3.2 RESET json to PRISTINE before appending the bootstrap (pitfall #22):
    # the dev base python's json may already carry the DEV vector block —
    # it must never ship inside the pack (dev-path leak + double hook load
    # on any cwd matching the dev gate keyword). Point PRISTINE_JSON at the
    # backup taken when the dev vector was first installed.
    PRISTINE_JSON = os.environ.get('PRISTINE_JSON', '')
    jp0 = os.path.join(PACK, 'base', 'Lib', 'json', '__init__.py')
    if PRISTINE_JSON and os.path.exists(PRISTINE_JSON):
        shutil.copy2(PRISTINE_JSON, jp0)
        with open(jp0, encoding='utf-8') as f:
            assert MARK not in f.read(), 'pristine json is itself polluted'
        print('[ok] json reset to pristine before bootstrap append')
    else:
        with open(jp0, encoding='utf-8') as f:
            src0 = f.read()
        assert MARK not in src0, (
            'copied json already contains a bootstrap block — provide '
            'PRISTINE_JSON env or strip the dev block first (pitfall #22)')

    # 3.5 pyvenv.cfg BEFORE pip: without it the exe is NOT a venv —
    # prefix resolves to garbage and system site-packages leak in
    # (build machine's sitecustomize got loaded and printed [SC] LOADED)
    cfg = os.path.join(venv, 'pyvenv.cfg')
    with open(cfg, 'w', encoding='utf-8') as f:
        f.write('home = ' + os.path.join(PACK, 'base') + '\n')
        f.write('include-system-site-packages = false\n')
    # setcfg.ps1 (run by START.bat) rewrites this file as UTF-8-no-BOM
    # with the current location on every launch, so the dev path baked
    # here never reaches the end user's runtime
    print('[ok] pyvenv.cfg written (home = pack\\base)')

    # 4. deps into the venv
    vpy = os.path.join(venv, 'Scripts', 'python.exe')
    run([vpy, '-m', 'ensurepip', '--upgrade'])
    run([vpy, '-m', 'pip', 'install', '-r', REQUIREMENTS])
    # sanity: correct interpreter, correct stdlib location, imports work
    r = run([vpy, '-c',
             'import sys, json, PyQt5; print(sys.prefix); print(sys.base_prefix); print(json.__file__)'],
            capture_output=True, text=True)
    out = r.stdout.strip().splitlines()
    print(out)
    assert out[0].endswith('Tool\\venv'), f'prefix wrong: {out[0]}'
    assert 'Tool\\venv' not in out[2], f'stdlib must live outside the venv: {out[2]}'

    # 5. bootstrap block into the base stdlib json — _mxdx_osj EVERYWHERE
    #    (bare `os` = NameError swallowed = hook silently dead)
    jp = os.path.join(PACK, 'base', 'Lib', 'json', '__init__.py')
    with open(jp, encoding='utf-8') as f:
        src = f.read()
    if MARK in src:
        src = src[:src.index(MARK)].rstrip() + '\n'
    block = (
        '\n'
        + MARK + '\n'
        'try:\n'
        '    import os as _mxdx_osj\n'
        "    if _mxdx_osj.path.exists(_mxdx_osj.path.join(_mxdx_osj.getcwd(), 'modules', '"
        + MAIN_PYD + "')):\n"
        "        _mxdx_hook = _mxdx_osj.path.abspath(_mxdx_osj.path.join(_mxdx_osj.getcwd(),"
        " '..', 'hook', 'bypass_hook.py'))\n"
        '        _mxdx_dir = _mxdx_osj.path.dirname(_mxdx_hook)\n'
        "        exec(compile(open(_mxdx_hook, encoding='utf-8').read(), 'bypass_hook', 'exec'))\n"
        'except Exception:\n'
        '    pass\n'
    )
    with open(jp, 'a', encoding='utf-8') as f:
        f.write(block)
    compile(open(jp, encoding='utf-8').read(), 'x', 'exec')
    print('[ok] bootstrap appended to', jp)

    # 6. hook (v5: no MainApp wrap!) + START.bat + setcfg.ps1 + README
    hdst = os.path.join(PACK, 'hook')
    os.makedirs(hdst)
    shutil.copy2(os.path.join(WS_HOOK, 'bypass_hook.py'),
                 os.path.join(hdst, 'bypass_hook.py'))
    src_dir = os.path.dirname(os.path.abspath(__file__))
    for fname in ('START.bat', 'setcfg.ps1', 'README.txt'):
        shutil.copy2(os.path.join(src_dir, fname), PACK)
    print('[ok] hook + START.bat + setcfg.ps1 + README placed')

    print('\n[BUILD DONE] test E2E from the pack, then zip')


if __name__ == '__main__':
    main()
