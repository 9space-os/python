#!/bin/bash
# CPython for 9space, built on Linux.
#   host:    Python itself for the build machine, from the release unchanged (dl/), in
#            build/host/inst: a cross build runs a Python of the same version
#   openssl: libcrypto.a and libssl.a for $objtype, from openssl/ (branch plan9), in
#            build/$objtype/ssl; the CA roots are the system's, /sys/lib/tls/ca.pem
#   cross:   python for $objtype, from python/ (branch plan9), in build/$objtype/python:
#            one static program with all its C modules
# A stage's log is logs/$objtype-STAGE.log (host: logs/host.log).
# usage: [objtype=amd64|386|arm64|riscv64] [J=n] scripts/build.sh host|openssl|cross...
set -e
TOP=$(cd "$(dirname "$0")/.." && pwd)
. "$TOP/scripts/9space-paths.sh"	# GCC_DIR, ...
A=${objtype:-amd64}
case $A in
amd64)	T=x86_64-pc-plan9 S=plan9-x86_64 ;;
386)	T=i686-pc-plan9 S=plan9-x86 ;;
arm64)	T=aarch64-pc-plan9 S=plan9-aarch64 ;;
riscv64)	T=riscv64-unknown-plan9 S=plan9-riscv64 ;;
*)	echo "build.sh: objtype=$A: no port" >&2; exit 1 ;;
esac
ver(){ awk -F'\t' -v n="$1" '$1 == n { print $2 }' "$TOP/sources.txt"; }
V=$(ver python)
HOSTINST=$TOP/build/host/inst
CROSS=$GCC_DIR/build/$A/cross/bin
J=${J:-$(nproc)}
mkdir -p "$TOP/logs"
fail(){ echo "build.sh $1: failed, $2" >&2; exit 1; }
needcross(){ [ -x "$CROSS/$T-gcc" ] || { echo "build.sh: no $CROSS/$T-gcc (toolchain/gcc)" >&2; exit 1; }; }

host() {
	local b=$TOP/build/host log=$TOP/logs/host.log
	rm -rf "$b"
	mkdir -p "$b/src"
	tar -xf "$TOP/dl/Python-$V.tar.xz" -C "$b/src" --strip-components=1
	(cd "$b/src" && ./configure --prefix="$HOSTINST" --with-ensurepip=no &&
	 make -j"$J" && make install) > "$log" 2>&1 || fail host "$log"
	rm -rf "$b/src"
	echo "build.sh host: $HOSTINST ($("$HOSTINST/bin/python3" -V))"
}

openssl() {
	local b=$TOP/build/$A log=$TOP/logs/$A-openssl.log
	needcross
	rm -rf "$b/openssl" "$b/ssl"
	mkdir -p "$b/openssl"
	(cd "$b/openssl" && PATH=$CROSS:$PATH "$TOP/openssl/Configure" $S \
		--cross-compile-prefix=$T- --prefix="$b/ssl" --libdir=lib --openssldir=/sys/lib/tls \
		--with-rand-seed=devrandom no-tests no-docs no-apps no-engine no-legacy &&
	 PATH=$CROSS:$PATH make -j"$J" build_libs && PATH=$CROSS:$PATH make install_dev) \
		> "$log" 2>&1 || fail openssl "$log"
	echo "build.sh openssl: $b/ssl ($(ver openssl))"
}

cross() {
	local b=$TOP/build/$A log=$TOP/logs/$A-cross.log
	needcross
	[ -x "$HOSTINST/bin/python3" ] || { echo "build.sh cross: no host Python, run build.sh host" >&2; exit 1; }
	[ -f "$b/ssl/lib/libssl.a" ] || { echo "build.sh cross: no OpenSSL, run build.sh openssl" >&2; exit 1; }
	rm -rf "$b/obj" "$b/python"
	mkdir -p "$b/obj"
	# /dev/ptmx, /dev/ptc: configure cannot look on the target; 9space has neither.
	# PKG_CONFIG=false: else it takes the build machine's libraries (readline, zstd)
	(cd "$b/obj" && export PKG_CONFIG=false && PATH=$CROSS:$PATH "$TOP/python/configure" --host=$T --build="$(cc -dumpmachine)" \
		--with-build-python="$HOSTINST/bin/python3" --prefix=/$A/python --disable-shared \
		--with-openssl="$b/ssl" --with-ensurepip=no --disable-test-modules \
		ac_cv_file__dev_ptmx=no ac_cv_file__dev_ptc=no ac_cv_buggy_getaddrinfo=no ac_cv_func_mkfifo=no ac_cv_func_mkfifoat=no \
		ac_cv_broken_sem_getvalue=no ac_cv_func_link=no ac_cv_func_linkat=no ac_cv_func__getpty=no &&
	 PATH=$CROSS:$PATH make -j"$J" && PATH=$CROSS:$PATH make DESTDIR="$b/python" install) \
		> "$log" 2>&1 || fail cross "$log"
	echo "build.sh cross: $b/python/$A/python"
}

[ $# -gt 0 ] || { echo "usage: [objtype=amd64|386|arm64|riscv64] scripts/build.sh host|openssl|cross..." >&2; exit 1; }
for s; do
	case $s in
	host|openssl|cross) $s ;;
	*) echo "build.sh: no stage $s" >&2; exit 1 ;;
	esac
done
