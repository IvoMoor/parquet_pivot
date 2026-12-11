"""Parquet Pivot launcher: no console window.
Starts the native engine in the background when it is not running yet, then opens the tool as an
app window (Edge/Chrome --app). Starting it again only opens one more app window.
Optional arguments: data files to open, and --port N."""
import json, os, shutil, subprocess, sys, time, urllib.parse, urllib.request

ROOT = os.path.dirname(os.path.abspath(__file__))
NOWIN = getattr(subprocess, 'CREATE_NO_WINDOW', 0)


def running(start=8765, count=25):
    for port in range(start, start + count):
        try:
            with urllib.request.urlopen('http://127.0.0.1:%d/ping' % port, timeout=0.4) as r:
                if json.loads(r.read().decode('utf-8')).get('app') == 'parquet-pivot':
                    return port
        except Exception:
            continue
    return None


def python_exe():  # python.exe (not pythonw) so the engine's output can be discarded cleanly
    d = os.path.dirname(sys.executable)
    p = os.path.join(d, 'python.exe')
    return p if os.path.exists(p) else sys.executable


def browser():
    for name in ('msedge', 'chrome'):
        p = shutil.which(name)
        if p:
            return p
    pf = [os.environ.get('ProgramFiles(x86)', ''), os.environ.get('ProgramFiles', ''), os.environ.get('LocalAppData', '')]
    for base in pf:
        for rel in (r'Microsoft\Edge\Application\msedge.exe', r'Google\Chrome\Application\chrome.exe'):
            p = os.path.join(base, rel)
            if base and os.path.exists(p):
                return p
    return None


def message(text):
    try:
        import ctypes
        ctypes.windll.user32.MessageBoxW(0, text, 'Parquet Pivot', 0x10)
    except Exception:
        pass


def main():
    args = sys.argv[1:]
    port0 = 8765
    if '--port' in args:
        i = args.index('--port')
        port0 = int(args[i + 1])
        del args[i:i + 2]
    files = [a for a in args if not a.startswith('--')]
    port = running(port0)
    if not port:
        py = python_exe()
        try:
            subprocess.run([py, '-c', 'import duckdb'], check=True, creationflags=NOWIN, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        except Exception:  # first start: install the engine package (hidden)
            subprocess.run([py, '-m', 'pip', 'install', 'duckdb'], creationflags=NOWIN, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            subprocess.run([py, os.path.join(ROOT, 'update.py'), '--auto'], cwd=ROOT, creationflags=NOWIN, timeout=60, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        except Exception:
            pass
        subprocess.Popen([py, os.path.join(ROOT, 'server.py'), '--no-browser', '--port', str(port0)], cwd=ROOT,
                         creationflags=NOWIN | getattr(subprocess, 'DETACHED_PROCESS', 0), stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(100):  # wait up to ~20 s
            time.sleep(0.2)
            port = running(port0)
            if port:
                break
        if not port:
            message('The Parquet Pivot engine did not start.\nRun start-native.cmd once to see the error message.')
            return
    url = 'http://127.0.0.1:%d/app.html' % port
    if files:
        url += '?' + '&'.join('open=' + urllib.parse.quote(os.path.abspath(f), safe='') for f in files)
    b = browser()
    if b:
        subprocess.Popen([b, '--app=' + url, '--window-size=1500,950'])
    else:
        import webbrowser
        webbrowser.open(url)


main()
