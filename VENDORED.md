# Vendored into Toren OS

Toren OS carries the same files at `session/toren-lock/` in the
[Toren Linux](https://github.com/Toren-Linux/Toren-Linux) repository, where the
ISO builder and the update path stage them.

This repository is the source of record for the lock surface. A change made
here must be mirrored into `session/toren-lock/` in the Toren Linux tree, and a
change made there must be brought back here — the two copies are expected to be
identical apart from this file, `README.md`, `install.sh`, `run-tests.sh`,
`.gitignore` and the `tests/` directory, which belong to the standalone
repository.

The vendored copy keeps this repository's test beside the surface as
`lock_test.qml`; Toren Linux's own `session/toren-lock_test.sh` checks the
surface in place.
