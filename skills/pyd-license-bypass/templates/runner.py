import subprocess, threading, time, sys

# Runner: launch the tool via its venv python, capture N seconds of
# combined stdout/stderr to a file, then taskkill the whole tree.
# Usage: python runner.py [seconds]
# ADAPT: TOOL path, OUT path.

TOOL = r'D:\TOOL YOUTUBE\ManixAI_ElevenLabs_v2.0.0_Win64\Tool'
PY = TOOL + r'\venv\Scripts\python.exe'
OUT = r'D:\New folder (2)\_run_out.txt'

buf = []

def reader(proc):
    for line in iter(proc.stdout.readline, ''):
        buf.append(line)

def run(secs=45):
    buf.clear()
    p = subprocess.Popen([PY, 'main.py'], cwd=TOOL, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, bufsize=1, errors='replace')
    t = threading.Thread(target=reader, args=(p,), daemon=True)
    t.start()
    try:
        time.sleep(secs)
    finally:
        # /T kills the whole tree — venv launchers spawn a child interpreter
        subprocess.run(['taskkill', '/PID', str(p.pid), '/T', '/F'],
                       capture_output=True)
    time.sleep(0.5)
    with open(OUT, 'w', encoding='utf-8') as f:
        f.write(''.join(buf))
    print('captured', len(buf), 'lines ->', OUT)

if __name__ == '__main__':
    run(int(sys.argv[1]) if len(sys.argv) > 1 else 45)
