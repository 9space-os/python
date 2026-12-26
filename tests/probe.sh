#!/bin/bash
# tests/prog/probe.py in the guest: single questions to the system, for finding a fault
# usage: [objtype=amd64] [FILES='a.py ...' CMDS='rc command'] tests/probe.sh [NAME...]	(the installed tree of tests/run.sh)
TOP=$(cd "$(dirname "$0")/.." && pwd)
. "$TOP/scripts/9space-paths.sh"
A=${objtype:-amd64}
P=/$A/python
O=$TOP/build/$A/test/$A/python
"$GCC_DIR"/build/$A/cross/bin/*-plan9-strip -o "$O/bin/python3.15" "$TOP/build/$A/obj/python"
args=; for a; do args="$args '$a'"; done
objtype=$A MEM=${MEM:-1024} GUEST_TIMEOUT=${GUEST_TIMEOUT:-500} "$RUST_DIR/tests/guest.sh" -x /sys/lib/tls/ca.pem="$(ls "$DISTFILES"/cacert-*.pem | tail -1)" \
	-D "$P=$O" -f "$TOP/tests/prog/probe.py" $FILES -- "ip/ipconfig loopback /dev/null 127.1; ip/ipconfig loopback /dev/null ::1 /128" \
	"${CMDS:-$P/bin/python3 /tests/probe.py$args}" 2>&1 | tr -d '\r' | tee "$TOP/logs/probe.log"
