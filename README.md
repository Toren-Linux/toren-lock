# Toren Lock

Toren OS's portable static-wallpaper lock and login surface: one still picture,
one password field, and PAM. Plain QML over Quickshell, with no dependence on
the rest of the Toren desktop.

Toren Lock is the **default lock screen in Toren OS**. `toren-shell lock`
starts it first; the desktop shell's own lock surface is the next fallback,
and `hyprlock` is only the last resort on a machine with neither. Safe Mode
binds Super+L straight to `toren-lock`. The login screen uses the same still
wallpaper rules through `toren greeter wallpaper`.

Toren OS vendors these same files at `session/toren-lock/` in the
[Toren Linux](https://github.com/Toren-Linux/Toren-Linux) tree. This repository
is the standalone home of the surface; see [VENDORED.md](VENDORED.md).

## What it is

The lock screen is a full-bleed still image with a light clock, the user's name,
and a password capsule over it. It owns no PAM state and no compositor state of
its own: `LockSurface.qml` draws and asks for an unlock, `shell.qml` answers with
Quickshell's `PamContext` and takes the session lock with `WlSessionLock`.

`LockSurface.qml` and `Wallpaper.qml` are plain QtQuick so they can be loaded by
`qmltestrunner` and drawn by a desktop that is not the Toren shell. `shell.qml`
is the Quickshell entry point.

## Run it

From a checkout:

```console
$ ./run
```

Installed:

```console
$ toren-lock
```

Either way it starts Quickshell on `shell.qml` inside a Wayland session. `run`
looks for the surface beside itself first, then at
`/usr/share/toren/session/toren-lock/shell.qml`. `TOREN_LOCK_ENTRY` names another
entry point, and `QUICKSHELL_BIN` another Quickshell binary.

## The wallpaper

The picture is resolved in this order:

1. `TOREN_LOCK_WALLPAPER`, when it is set and readable.
2. The desktop config's current wallpaper: the `thumbnailPath` recorded for it
   when it is a clip, otherwise the file behind
   `${XDG_CONFIG_HOME:-$HOME/.config}/toren/current/background`.
3. `/usr/share/toren/backgrounds/eva-berserk.jpg`, the still Toren ships.

A file that cannot be read falls back to the shipped still, so the surface never
comes up as a bare colour.

The background never animates. A video or animated image behind the password
field would keep decoding while the machine is meant to be still, and would show
the session moving; when the desktop wallpaper is a video, its recorded still is
what the lock draws.

## Unlocking

The password goes to PAM through Quickshell's `PamContext`, the same path the
Toren desktop's own lock uses. On success the login keyring is unlocked with
the same password (on Toren systems), the session lock is released, a frame
is allowed for the compositor to drop the surface, and the process exits. A
wrong password clears the field and says so.

Sleep, restart and shut down are offered only when the machine can do them;
`suspend` is hidden when `/sys/power/state` names no state logind can enter.

## Dependencies

- [Quickshell](https://quickshell.org/) with `Quickshell.Wayland` and
  `Quickshell.Services.Pam` (Qt 6).
- A Wayland compositor with `wlr-session-lock` — Hyprland, as Toren ships it.
- PAM, configured for the user's login service.
- The Toren background package for the fallback still
  (`/usr/share/toren/backgrounds/eva-berserk.jpg`).

## Install

```console
$ ./install.sh
```

Installs the three QML files and `run` into
`/usr/share/toren/session/toren-lock`, and a `toren-lock` command into
`/usr/bin`. `DESTDIR` stages the install into a package tree; `PREFIX` and
`BINDIR` move the destinations. The script assumes no privilege of its own.

## Tests

```console
$ ./run-tests.sh
```

Lints `LockSurface.qml` and `Wallpaper.qml` with `qmllint` and runs
`tests/lock_test.qml` under `qmltestrunner` with the offscreen platform. The
tests load the real surface against stand-ins for Quickshell: no PAM, no
compositor, no session lock. Both tools are optional — the script says it
skipped and exits 0 when they are absent, and exits non-zero when a check fails.

## Continuous integration

`.github/workflows/ci.yml` installs the Qt 6 developer tools on Ubuntu,
parses every shell script, lints the QML, runs `tests/lock_test.qml`, and
checks that no legacy upstream naming has crept back into the tree.

## Licence

GPL-3.0. See [LICENSE](LICENSE).
