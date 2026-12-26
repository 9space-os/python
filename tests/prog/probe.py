# single questions to the system, each in a process of its own: probe.py [NAME...]
import sys, subprocess, os, time
P = {
'hostname': 'import socket; print(repr(socket.gethostname()))',
'gethostbyname': 'import socket; print(socket.gethostbyname("127.0.0.1"))',
'gethostbyname localhost': 'import socket; print(socket.gethostbyname("localhost"))',
'gethostbyname_ex': 'import socket; print(socket.gethostbyname_ex(socket.gethostname()))',
'gethostbyname own': 'import socket; print(socket.gethostbyname(socket.gethostname()))',
'getaddrinfo v6': 'import socket; print(socket.getaddrinfo("::1", 80))',
'getaddrinfo unknown': 'import socket\ntry: socket.getaddrinfo("no.such.host.invalid", 80)\nexcept OSError as e: print(repr(e))',
'fork in thread': 'import os,threading,time\nr=[]\ndef f():\n p=os.fork()\n if p==0: os._exit(7)\n r.append(p)\nt=threading.Thread(target=f);t.start();t.join()\nfor i in range(30):\n x=os.waitpid(r[0],os.WNOHANG)\n if x[0]: break\n time.sleep(.1)\nprint(x, os.WEXITSTATUS(x[1]))',
'fork': 'import os\np=os.fork()\nif p==0: os._exit(7)\nx=os.waitpid(p,0);print(os.WEXITSTATUS(x[1]))',
'alarm interrupts a write': 'import signal,os,time\ndef h(*a): 1/0\nsignal.signal(signal.SIGALRM,h)\nr,w=os.pipe()\nsignal.alarm(1)\nt=time.time()\ntry:\n while 1: os.write(w,b"x"*4096)\nexcept ZeroDivisionError: print("ok",time.time()-t)',
'alarm in a loop': 'import signal,os,time\ndef h(*a): 1/0\nsignal.signal(signal.SIGALRM,h)\nr,w=os.pipe()\nsignal.alarm(1)\ntry:\n while 1:\n  os.write(w,b"xy");os.read(r,2)\nexcept ZeroDivisionError: print("ok")',
'stack overflow': 'import faulthandler,sys\nfaulthandler.enable()\nfaulthandler._stack_overflow()',
'sigsegv': 'import faulthandler\nfaulthandler.enable()\nfaulthandler._sigsegv()',
'kill': 'import subprocess,time\np=subprocess.Popen(["/bin/sleep","100"]);p.kill();print(p.wait(10))\np=subprocess.Popen(["/bin/sleep","100"]);p.terminate();print(p.wait(10))',
'exec that fails': 'import subprocess\nfor c in ("/no/such","nosuch"):\n try: subprocess.run([c])\n except OSError as e: print(repr(e))',
'kill 20 times': 'import subprocess\nr=set()\nfor i in range(20):\n p=subprocess.Popen(["/bin/sleep","30"]);p.terminate();r.add(p.wait(5))\nprint(r)',
'mmap': 'import mmap,os\nf=open("/tmp/mm","wb+");f.write(b"a"*8192);f.flush()\nm=mmap.mmap(f.fileno(),8192);print(m[:3]);m[0]=98;m.flush();m.close();f.seek(0);print(f.read(2))',
'mmap anon': 'import mmap\nm=mmap.mmap(-1,8192);m[5]=1;print(m[5]);m.resize(16384);print(len(m))',
'multiprocessing': 'import multiprocessing as m\nif __name__=="__main__":\n print(m.get_all_start_methods())\n c=m.get_context("spawn")\n p=c.Pool(2);print(p.map(abs,[-1,-2]));p.close();p.join()',
'exit code': 'import subprocess,sys;print(subprocess.call([sys.executable,"-c","import sys;sys.exit(3)"]))',
'umask, chmod': 'import os\nopen("/tmp/cm","w").close();os.chmod("/tmp/cm",0o640);print(oct(os.stat("/tmp/cm").st_mode));print(oct(os.umask(0o22)))',
'utime': 'import os\nopen("/tmp/ut","w").close();os.utime("/tmp/ut",(1e9,1e9));print(os.stat("/tmp/ut").st_mtime)',
'pow': 'print(pow(2, float.fromhex("0x1.a934f0979a371p+1")) < 10, repr(2**3.3219280948873617), float.fromhex("0x0.ffffffffffffd6p-1022"), repr(5e-324*3))',
}
names = sys.argv[1:] or list(P)
for n in names:
    t = time.time()
    try:
        r = subprocess.run([sys.executable, '-c', P[n]], capture_output=True, timeout=20)
        out = (r.stdout + r.stderr[-600:]).decode(errors='replace').strip().replace('\n', ' | ')
        print('%s: [%s, %.1fs] %s' % (n, r.returncode, time.time()-t, out))
    except subprocess.TimeoutExpired as e:
        print('%s: TIMEOUT %r %r' % (n, e.stdout, (e.stderr or b'')[-300:]))
    sys.stdout.flush()
