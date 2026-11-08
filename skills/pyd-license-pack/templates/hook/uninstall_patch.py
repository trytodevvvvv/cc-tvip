"""Reverses install_patch.py: restores json\\__init__.py from the
.mxdx.bak backup and removes the hook directory.

Run with any python. Exit 0 on success, 2 on access denied.
"""
import os
import shutil
import sys

MARK = '# --- mxdx json bootstrap ---'

def main():
    base = sys.base_prefix if hasattr(sys, 'base_prefix') else sys.prefix
    jp = os.path.join(base, 'Lib', 'json', '__init__.py')
    bak = jp + '.mxdx.bak'
    rc = 0
    if os.path.exists(bak):
        try:
            shutil.copy2(bak, jp)
            os.remove(bak)
            print('[ok] restored', jp)
        except PermissionError:
            print('[!] access denied. Run UNINSTALL.bat as administrator.')
            rc = 2
    elif os.path.exists(jp):
        with open(jp, encoding='utf-8') as f:
            if MARK in f.read():
                print('[!] marker present but no backup — manual cleanup needed:', jp)
            else:
                print('[ok] no bootstrap in', jp)
    hook_dir = os.path.join(os.environ.get('LOCALAPPDATA', os.path.expanduser('~')), 'ManixAI_hook')
    if os.path.isdir(hook_dir):
        try:
            shutil.rmtree(hook_dir)
            print('[ok] removed', hook_dir)
        except PermissionError:
            print('[!] could not remove', hook_dir, '(file locked — close the tool first)')
            rc = rc or 2
    return rc

if __name__ == '__main__':
    sys.exit(main())
