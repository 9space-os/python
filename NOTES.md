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
  getrandom (getentropy), openpty, siginterrupt, setitimer.
- Not run on 9space yet.
