# 9space-python

CPython 3.15 for 9space, with OpenSSL for its `ssl` and `hashlib`: cross-compiled on
Linux for the gcc-built tree (`TREE` of 9space's `dist/paths.env`), a static program over
APE with its C modules linked in (9space has no dynamic libraries, so no binary wheels).

**What it is for:** a test program of APE and the kernel, on amd64: Python's own suite (`tests/run.sh
$(cat tests/suite1.txt)`, 116 files in about four minutes) after changes to them. It is not on the CDs nor in
the update archives, and has no packages: without dynamic libraries each one with C or Rust
in it (NumPy, cryptography) would have to be ported and linked into python. arm64, riscv64 and 386
have built, but were never run. `NOTES.md` is the log.

- `python/`, `openssl/`: the releases (`sources.txt`, `fetch.sh`) as repositories of
  their own (ignored here), the port on branch `plan9`; `patches/` holds it.
- `scripts/build.sh host|openssl|cross`: the build machine's Python, OpenSSL's archives,
  python for `$objtype`. `scripts/patches.sh`: the branches to `patches/`.
- `scripts/install.sh`: the tree for `/$objtype/python` and its archive in `out/`;
  `tests/run.sh`: it in the guest.
- `scripts/regen-configure.sh`: `configure.ac`'s changes into `configure`.

Own files MIT (`LICENSE`); the patches under Python's (PSF-2.0) and OpenSSL's
(Apache-2.0) licences.
