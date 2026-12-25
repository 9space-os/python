# 9space-python — Log

## 2026-12-25: the start
- Python 3.15.3; OpenSSL 3.5.10, the long-term branch (3.15's `_ssl.c` names 3.5).
- `configure.ac`: host `*-*-plan9*` (system `Plan9`), modules static, `dynload_stub.o`.
- OpenSSL: `Configurations/50-plan9.conf`; seeds from /dev/random; CA roots `/sys/lib/tls/ca.pem`.
- APE lacks (in none of its archives): posix_spawn dup3 siginterrupt pthread_kill
  clock_nanosleep getrandom fdopendir utimensat futimens preadv openpty forkpty nl_langinfo
  timegm crypt getrusage initgroups setitimer if_nameindex. What Python needs of them goes into APE.
- Nothing built yet: `build.sh` is untried.
