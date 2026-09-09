#!/bin/bash
# Re-applies lgi's load_enum fix (GLib >= 2.86 changed TypeClass.ref/get and
# how enum values are exposed, breaking every require("gears") in awesome).
# Every rebuild of the lgi SlackBuild starts from a clean tarball, so this
# patch gets silently lost whenever lgi is rebuilt for any reason. Safe to
# run any time: it checks first and does nothing if already applied.
set -e

FFI=/usr/local/share/lua/5.1/lgi/ffi.lua
DIR=$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")
PATCH="$DIR/patches/lgi-glib286-load_enum.patch"
MARKER="GLib.check_version(2, 86, 0)"

if [ "$(id -u)" -ne 0 ]; then
    echo "patch-lgi-ffi.sh: must run as root (writes to /usr/local/share/lua)." >&2
    exit 1
fi

if [ ! -f "$FFI" ]; then
    echo "patch-lgi-ffi.sh: $FFI not found, is lgi installed?" >&2
    exit 1
fi

if grep -qF "$MARKER" "$FFI"; then
    echo "patch-lgi-ffi.sh: $FFI already patched, nothing to do."
    exit 0
fi

if ! patch --dry-run -p0 -d "$(dirname "$FFI")" -i "$PATCH" >/dev/null 2>&1; then
    echo "patch-lgi-ffi.sh: patch does not apply cleanly to $FFI (lgi changed upstream?)." >&2
    echo "Compare by hand against $PATCH" >&2
    exit 1
fi

cp "$FFI" "$FFI.bak-$(date +%Y%m%d%H%M%S)"
patch -p0 -d "$(dirname "$FFI")" -i "$PATCH"
echo "patch-lgi-ffi.sh: patched $FFI. Restart awesome (or any lgi-using app)."
