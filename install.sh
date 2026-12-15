#!/bin/sh
# Install the Toren lock surface.
#
# Puts the QML and the `run` wrapper in PREFIX, and a `toren-lock` command in
# BINDIR that starts the installed surface. Nothing here needs root; when the
# destination is not writable, point DESTDIR at a staging tree or run it with
# whatever privilege the destination needs.
#
#   ./install.sh                     # /usr/share/toren/session/toren-lock, /usr/bin
#   DESTDIR=/tmp/pkg ./install.sh    # staged, paths inside the tree unchanged
#   PREFIX=/opt/toren-lock BINDIR=/usr/local/bin ./install.sh
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

PREFIX=${PREFIX:-/usr/share/toren/session/toren-lock}
BINDIR=${BINDIR:-/usr/bin}
DESTDIR=${DESTDIR:-}

root=$DESTDIR
target=$root$PREFIX
bindir=$root$BINDIR

say() {
    printf '%s\n' "$*"
}

die() {
    printf 'install.sh: %s\n' "$*" >&2
    exit 1
}

[ -f "$HERE/shell.qml" ] || die "run this from the checkout: shell.qml is missing"
[ -f "$HERE/LockSurface.qml" ] || die "LockSurface.qml is missing"
[ -f "$HERE/Wallpaper.qml" ] || die "Wallpaper.qml is missing"
[ -f "$HERE/run" ] || die "run is missing"

if ! mkdir -p "$target" 2>/dev/null; then
    die "cannot create $target; set DESTDIR for a staging tree, or use the privilege it needs"
fi
if ! mkdir -p "$bindir" 2>/dev/null; then
    die "cannot create $bindir; set DESTDIR for a staging tree, or use the privilege it needs"
fi

for f in LockSurface.qml Wallpaper.qml shell.qml; do
    cp "$HERE/$f" "$target/$f"
    chmod 0644 "$target/$f"
    say "installed $target/$f"
done

cp "$HERE/run" "$target/run"
chmod 0755 "$target/run"
say "installed $target/run"

# The command in BINDIR is not the checkout's `run`: installed, the QML is not
# a sibling, so the surface's own path is written into it.
wrapper=$bindir/toren-lock
tmp=$wrapper.tmp.$$
cat > "$tmp" <<EOF
#!/bin/sh
# Toren's portable lock screen. Written by toren-lock's install.sh.
set -eu

SHELL_ENTRY=\${TOREN_LOCK_ENTRY:-$PREFIX/shell.qml}

if [ ! -r "\$SHELL_ENTRY" ]; then
    echo "toren-lock: cannot find the lock surface at \$SHELL_ENTRY" >&2
    exit 1
fi

exec "\${QUICKSHELL_BIN:-/usr/bin/quickshell}" -p "\$SHELL_ENTRY"
EOF
chmod 0755 "$tmp"
mv "$tmp" "$wrapper"
say "installed $wrapper"

if [ -n "$DESTDIR" ]; then
    say "staged under $DESTDIR; nothing was written outside it"
fi
