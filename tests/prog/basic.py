# what a program needs first: the modules, files, processes, threads, sockets, ctypes, TLS
import sys, os, time, subprocess, threading, socket, tempfile, json, hashlib, zlib, bz2, ssl, ctypes, math, signal, select, pwd, platform
n = bad = 0
def check(name, ok, detail=''):
    global n, bad
    n += 1
    if ok:
        print('ok', name)
    else:
        bad += 1
        print('FAIL', name, detail)
    sys.stdout.flush()
def case(name):
    def run(f):
        try:
            r = f()
            check(name, r is None or r is True, repr(r))
        except BaseException as e:
            check(name, False, '%s: %s' % (type(e).__name__, e))
    return run
print(sys.version, sys.platform, platform.machine())
@case('int, float, str')
def _(): return 2**200 % 97 == pow(2, 200, 97) and '%.17g' % 0.1 == '0.10000000000000001' and 'äöü'.upper() == 'ÄÖÜ' and math.sqrt(2)**2 - 2 < 1e-15
@case('file encoding is UTF-8')
def _(): return sys.getfilesystemencoding() == 'utf-8' or sys.getfilesystemencoding()
@case('files')
def _():
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'grüße'); open(p, 'w').write('x'*100000)
        os.rename(p, p+'2')
        with os.scandir(d) as it: e = [(x.name, x.is_file(), x.inode() == os.stat(x.path).st_ino) for x in it]
        return e == [('grüße2', True, True)] and os.path.getsize(p+'2') == 100000
@case('subprocess')
def _():
    r = subprocess.run(['/bin/rc', '-c', 'cat; exit bad'], input=b'hallo', capture_output=True, timeout=30)
    return (r.stdout == b'hallo' and r.returncode != 0) or r
@case('subprocess: python itself')
def _(): return subprocess.run([sys.executable, '-c', 'print(6*7)'], capture_output=True, timeout=60).stdout == b'42\n' or sys.executable
@case('threads')
def _():
    c = [0]; l = threading.Lock()
    def w():
        for i in range(10000):
            with l: c[0] += 1
    t = [threading.Thread(target=w) for i in range(8)]
    for x in t: x.start()
    for x in t: x.join(60)
    return c[0] == 80000 or c
@case('signal')
def _():
    got = []
    signal.signal(signal.SIGUSR1, lambda s, f: got.append(s))
    os.kill(os.getpid(), signal.SIGUSR1)
    for i in range(100):
        if got: break
        time.sleep(.01)
    return got == [signal.SIGUSR1] or got
@case('inet_aton, inet_pton')
def _(): return socket.inet_aton('192.168.1.14') == b'\xc0\xa8\x01\x0e' and socket.inet_ntoa(b'\x7f\0\0\1') == '127.0.0.1' and socket.inet_pton(socket.AF_INET6, '::1')[-1] == 1
@case('TCP on the loopback')
def _():
    s = socket.create_server(('127.0.0.1', 0)); port = s.getsockname()[1]
    def srv():
        c, a = s.accept()
        with c:
            while d := c.recv(65536): c.sendall(d)
    t = threading.Thread(target=srv, daemon=True); t.start()
    c = socket.create_connection(('127.0.0.1', port), 30); c.sendall(b'a'*50000); got = b''
    while len(got) < 50000:
        d = c.recv(65536)
        if not d: break
        got += d
    c.close(); s.close()
    return got == b'a'*50000 or len(got)
@case('compression, hashes')
def _(): return zlib.decompress(zlib.compress(b'x'*9999)) == b'x'*9999 and bz2.decompress(bz2.compress(b'y'*9999)) == b'y'*9999 and hashlib.sha256(b'').hexdigest()[:8] == 'e3b0c442' and hashlib.new('sha512', b'').hexdigest()[:8] == 'cf83e135'
@case('ctypes: a callback from C')
def _():
    T = ctypes.CFUNCTYPE(ctypes.c_int, ctypes.c_int, ctypes.c_double)
    fs = [T(lambda a, b, k=k: int(a*b) + k) for k in range(300)]	# more than one table
    return [f(6, 7.0) for f in fs] == [42+k for k in range(300)]
@case('ssl: version, roots')
def _():
    c = ssl.create_default_context(); n = c.cert_store_stats()['x509_ca']
    print(ssl.OPENSSL_VERSION, ssl.get_default_verify_paths().cafile, n)
    return n > 50 or n
@case('os.urandom')
def _(): return len(set(os.urandom(4096))) > 200
@case('user')
def _(): return pwd.getpwuid(os.getuid()).pw_name and any(p.pw_name for p in pwd.getpwall())
@case('times')
def _():
    a = time.monotonic(); time.sleep(.05); return time.monotonic() - a >= .05 and time.time() > 1.7e9
if len(sys.argv) > 1:
    @case('https')
    def _():
        import urllib.request
        with urllib.request.urlopen(sys.argv[1], timeout=60) as r: return r.status == 200 and len(r.read()) > 100
print('basic: %d ok, %d failed' % (n-bad, bad))
sys.exit(bad != 0)
