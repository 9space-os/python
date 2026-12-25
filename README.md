# 9space-python

CPython 3.15 for 9space, with OpenSSL for its `ssl` and `hashlib`: cross-compiled on
Linux for the gcc-built tree (`TREE` of 9space's `dist/paths.env`), a static program over
APE with its C modules linked in (9space has no dynamic libraries, so no binary wheels).
In work: amd64 builds, not yet run on 9space; `NOTES.md` is the log.

- `python/`, `openssl/`: the releases (`sources.txt`, `fetch.sh`) as repositories of
  their own (ignored here), the port on branch `plan9`; `patches/` holds it.
- `scripts/build.sh host|openssl|cross`: the build machine's Python, OpenSSL's archives,
  python for `$objtype`. `scripts/patches.sh`: the branches to `patches/`.
- `scripts/install.sh`: the tree for `/$objtype/python` and its archive in `out/`;
  `tests/run.sh`: it in the guest.
- `scripts/regen-configure.sh`: `configure.ac`'s changes into `configure`.

Own files MIT (`LICENSE`); the patches under Python's (PSF-2.0) and OpenSSL's
(Apache-2.0) licences.
