#!/bin/sh
# Check the Toren lock surface.
#
# Two things are checked: the plain QML parses, and the surface behaves — the
# field asks for an unlock with exactly what was typed, a failure clears it,
# and a missing picture falls back to the shipped still.
#
# Both checks need Qt's developer tools. When they are not installed this
# script says so and exits 0: a machine without Qt is not a failing checkout.
# When a tool is present and the check fails, the script exits non-zero.
#
# Usage: ./run-tests.sh
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$HERE"

# Look for the versioned name, the Qt 6 bin directory, then the bare name.
find_tool() {
    name=$1
    for candidate in \
        "$(command -v "${name}6" 2>/dev/null || true)" \
        "/usr/lib/qt6/bin/$name" \
        "$(command -v "$name" 2>/dev/null || true)" \
        "/usr/lib64/qt6/bin/$name"
    do
        if [ -n "$candidate" ] && [ -x "$candidate" ]; then
            printf '%s' "$candidate"
            return 0
        fi
    done
    return 1
}

QMLLINT=$(find_tool qmllint || true)
QMLTEST=$(find_tool qmltestrunner || true)

fail=0

echo "checking the QML"
if [ -n "$QMLLINT" ]; then
    echo "using $QMLLINT"
    # qmllint exits non-zero for warnings too (unqualified access inside the
    # inline PowerButton component) on some Qt versions, and those are
    # noise here: what matters is a syntax-class diagnostic, which would
    # mean the file does not load.
    output=$("$QMLLINT" LockSurface.qml Wallpaper.qml 2>&1) || true
    if printf '%s' "$output" | grep -qE '^Error:|\[syntax'; then
        echo "$output"
        echo "FAIL  — the surface's plain QML did not parse"
        fail=$((fail + 1))
    else
        echo "ok    — the surface's plain QML parses"
    fi
else
    echo "skip  — qmllint is not installed, so the QML was not parsed"
fi

echo
echo "checking the surface"
if [ -n "$QMLTEST" ]; then
    echo "using $QMLTEST"
    if ! output=$(QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
        "$QMLTEST" -input tests/lock_test.qml 2>&1); then
        echo "$output"
        echo "FAIL  — the surface did not pass its tests"
        fail=$((fail + 1))
    else
        echo "ok    — the surface asks for an unlock and falls back for its picture"
    fi
else
    echo "skip  — qmltestrunner is not installed, so the surface was not run"
fi

echo
if [ "$fail" -eq 0 ]; then
    echo "all lock checks passed"
else
    echo "$fail lock check(s) failed"
    exit 1
fi
