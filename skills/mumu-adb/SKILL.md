---
name: mumu-adb
description: Operate the MuMuPlayer Pro Android emulator and any adb device on the Mac host — device lifecycle and ports via mumutool, shell/input/screencap via adb.
allowed-tools: Bash(mumutool:*) Bash(adb:*)
---

# MuMuPlayer Pro + adb on the Mac host

`mumutool` (symlinked into `~/.local/bin`) manages MuMuPlayer Pro; `adb`
(Homebrew) drives the Android side. MuMu may be **not running** — `adb devices`
then shows an empty list.

## Device lifecycle (mumutool)

```bash
mumutool show            # list all Android devices + MuMuPlayer Pro state
mumutool open <device>   # start a device (also: close, restart)
mumutool port            # server port of MuMuPlayer Pro (errors "invalidPort" while nothing runs)
mumutool info <device>   # device info
mumutool control <device> --action ... --package ...   # app-level control (all | 0 | 0,2,4)
```

`<device>` selection: `all`, an index (`0`), or a list (`0,2,4`) — see
`mumutool help <subcommand>`.

## adb side

```bash
adb devices -l                      # connected devices (MuMu appears once opened)
adb -s <serial> shell input tap 540 960
adb -s <serial> shell input text "hello"
adb -s <serial> shell screencap -p /sdcard/s.png && adb -s <serial> pull /sdcard/s.png ./s.png
adb -s <serial> shell getprop ro.product.model
```

If a MuMu device is missing from `adb devices`, open it first
(`mumutool show` → `mumutool open <device>`), then `adb connect 127.0.0.1:<port>`
with the port from `mumutool port` when the emulator listens on TCP instead of
the adb server.

## Notes

- Everything here runs on the Mac host as the logged-in user; no container wall.
- Screenshots: prefer `screencap` + `pull` over `exec-out screencap -p > f.png`
  when the shell redirect mangles PNG bytes.
