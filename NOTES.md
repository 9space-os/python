# 9space-python — Log

## 2026-12-25: the start
- Python 3.15.3; OpenSSL 3.5.10, the long-term branch (3.15's `_ssl.c` names 3.5).
- `configure.ac`: host `*-*-plan9*` (system `Plan9`), modules static, `dynload_stub.o`.
- OpenSSL: `Configurations/50-plan9.conf`; seeds from /dev/random; CA roots `/sys/lib/tls/ca.pem`.
- Into APE (tree) for it: `struct in_addr` of 32 bits (was 8 bytes on LP64, `inet_pton`
  wrote over its destination), `htonl` & co. 32 bits, `in_addr_t`, `INADDR_LOOPBACK`, `NI_MAXHOST`,
  `TCP_NODELAY`, const arguments as POSIX; `getrusage`, `nl_langinfo`, `timegm`, `hstrerror`; `getpwent`,
  `getgrent` from /adm/users; `dirent`'s `d_ino`; variadic `ioctl`; `FLT_ROUNDS` with gcc; libffi's
  closures (static trampolines: no memory both writable and executable).
- Python's own patch: `<sys/select.h>` and struct timeval named, strerror_r's GNU form, no
  `SA_RESTART`, mimalloc without a thread pointer (gcc's TLS is emulated).
- `PKG_CONFIG=false` in the cross build: configure took the host's readline, lzma and zstd.
- amd64 links: 89 modules in the program; missing _curses, _dbm, _decimal (Python's own takes over),
  _gdbm, _lzma, _sqlite3, _tkinter, _uuid, _zstd, readline. 15.5 MB stripped, the installed tree 44 MB.
- Not in APE, Python does without: posix_spawn, fdopendir, utimensat (times in seconds),
  getrandom (getentropy), siginterrupt, setitimer.

## 2026-12-25 (evening): Python's own tests on amd64
- `tests/run.sh $(cat tests/suite1.txt)`: 116 files (17,400 tests) in 4 minutes with
  `SMP=8 JOBS=8 MEM=12288 TIMEOUT=300`. What Plan 9, APE or the guest cannot do is in `tests/ignore.txt`,
  with the reason; test_ssl passes but leaves a file (`env changed`).
- `--timeout` counts per file, not per test: a short one kills good files.
- /tmp is a ramfs there: ext4srv resolves each path from the root again, trees a hundred
  directories deep (test_tarfile) take a quarter of an hour on it. `DISKTMP=1`: on the disk.
- Found by the tests and fixed where they were, in the tree: threads that change the directory,
  getpid in threads, poll that took a shared pipe's data, listeners over exec, connections refused beyond
  the tenth, SIGKILL lost in an exec, descriptors lost to a signal, rmdir that removed files, setsid's and
  setpgid's groups, a closed listener's port, ramfs (remove on close), poolrealloc.
- Python's own patches since: `subprocess` and the tests take `/bin/ape/sh`; `multiprocessing.heap` takes
  memfd_create (a temporary file cannot be mapped shared); asyncio without siginterrupt.
- Tools: `tests/probe.sh` (one script in the guest), `tests/relink.sh` (after a change to APE's libraries
  alone), `tests/round.sh`, `tests/eval.sh LOG` (a run's outcome in short).

## 2026-12-26: scope
- Kept on amd64 as a test program (the user): no CD, no update archive, no other arches, no further
  modules, no run on 9front itself. Security updates of Python and OpenSSL are not followed while
  nobody gets the program.
