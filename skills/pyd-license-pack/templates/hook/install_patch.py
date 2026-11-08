"""Appends the json bootstrap to the BASE python's Lib\\json\\__init__.py.

Run with the venv python (sys.base_prefix then points at the base
python that owns the json module the venv actually imports).

Exit codes: 0 = patched/already present, 2 = access denied (needs admin).
Idempotent: skips when the marker is already present. Backs up the
original once to __init__.py.mxdx.bak.
"""
import os
import shutil
import sys

MARK = '# --- mxdx json bootstrap ---'
# Gate on a tool-marker FILE (modules\<main pyd>) instead of a folder-name
# keyword: the user can extract/rename the pack anywhere and the hook still
# loads — a name-based gate silently disables the bypass (pitfall #16).
CWD_MARKER = ('modules', 'app.cp313-win_amd64.pyd')

def main():
    base = sys.base_prefix
    jp = os.path.join(base, 'Lib', 'json', '__init__.py')
    if not os.path.exists(jp):
        print('[!] json not found at', jp)
        return 1
    with open(jp, encoding='utf-8') as f:
        src = f.read()
    if MARK in src:
        print('[ok] bootstrap already present:', jp)
        return 0

    hook = os.path.join(os.environ.get('LOCALAPPDATA', os.path.expanduser('~')),
                        'ManixAI_hook', 'bypass_hook.py')
    if not os.path.exists(hook):
        print('[!] hook missing:', hook)
        return 1

    bak = jp + '.mxdx.bak'
    if not os.path.exists(bak):
        try:
            shutil.copy2(jp, bak)
        except PermissionError:
            print('[!] access denied (admin python). Run INSTALL.bat as administrator.')
            return 2

    marker_expr = "os.path.join(_mxdx_osj.getcwd(), '{}', '{}')".format(*CWD_MARKER)
    block = (
        '\n' + MARK + '\n'
        'try:\n'
        '    import os as _mxdx_osj\n'
        f'    if os.path.exists({marker_expr}):\n'
        f"        exec(compile(open({hook!r}, encoding='utf-8').read(), 'bypass_hook', 'exec'))\n"
        'except Exception:\n'
        '    pass\n'
    )
    try:
        with open(jp, 'a', encoding='utf-8') as f:
            f.write(block)
    except PermissionError:
        print('[!] access denied (admin python). Run INSTALL.bat as administrator.')
        return 2
    print('[ok] patched', jp)
    return 0

if __name__ == '__main__':
    sys.exit(main())
