#!/usr/bin/env bash
# The SDK ladder for this port, inside one build-slot lease:
#
#   ports/tools/build-slot.sh run --job slice-mns-check --port ports/mns \
#       --step build -- ports/mns/tools/check.sh
#
# It runs from the port directory (the slot runner may forward it, where the
# working directory is the port itself) and never passes --target-dir.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

export TMPDIR=${TMPDIR:-$PWD/target/tmp}
mkdir -p "$TMPDIR"
export HORIZON_SDK_BASE=$PWD/../_shared/sdk/11cd443/channel

status=0
step() {
    echo "== $*"
    "$@" || status=1
}

step env CARGO_INCREMENTAL=0 cargo test --offline
step env CARGO_INCREMENTAL=0 cargo clippy --offline --all-targets -- -D warnings
step env CARGO_INCREMENTAL=0 cargo fmt --check
# `cargo test` writes a root Cargo.lock, and the packer would ship it: the package carries the
# crate's sources and content, never the lock (the launcher resolves against its own SDK).
rm -f Cargo.lock
step env CARGO_INCREMENTAL=0 cargo horizon-mod build
step cp target/horizon-mod/mns.hmod ./mns.hmod
step sha256sum mns.hmod
cp mns.hmod target/first.hmod 2>/dev/null || true
step env CARGO_INCREMENTAL=0 cargo horizon-mod build
if cmp -s target/horizon-mod/mns.hmod target/first.hmod; then
    echo "== rebuild byte-identical"
else
    echo "== REBUILD DIFFERS"
    status=1
fi
step cp target/horizon-mod/mns.hmod ./mns.hmod
step cargo horizon-mod check mns.hmod
step cargo horizon-mod fits mns.hmod --build 11cd4438f756aa5ed1fb90802dfde0cf7a9e38be
step python3 tools/apply_patches.py --check
step python3 tools/verify_content.py
echo "== package"
stat -c '%s bytes  %n' mns.hmod || status=1
sha256sum mns.hmod || status=1
echo "CHECK_EXIT:$status"
exit $status
