---
name: vphone-ios
description: Operate vphone iOS VMs on the Mac host (e.g. the Cherry test machine) — VM lifecycle, guest tap/screen/unlock, file push/pull via vphone-launchpad-cli, and in-guest app instrumentation via frida.
allowed-tools: Bash(vphone-launchpad-cli:*) Bash(frida:*) Bash(frida-ps:*) Bash(frida-ls-devices:*) Bash(python3:*) Bash(ls:*)
---

# vphone iOS VMs (Cherry) via vphone-launchpad-cli

Machines live in `~/.vphone/machines` (Cherry = the iPhone trade-app test VM,
plus Coconut-27.2, Kumquat). `vphone-launchpad-cli` (on PATH) drives a running
launchpad, starting it if needed: **progress on stderr, result JSON on stdout** —
parse stdout.

## VM lifecycle

```bash
vphone-launchpad-cli status                 # host/bundle readiness + machine counts (JSON)
vphone-launchpad-cli vm list                # machines, run state, bound bundle
vphone-launchpad-cli vm start Cherry --wait # until vphoned answers on vphone.sock
vphone-launchpad-cli vm stop Cherry
vphone-launchpad-cli vm log Cherry --lines 50
```

## Guest control (machine must be running)

```bash
# raw vphone.sock request — taps use guest pixel coordinates
vphone-launchpad-cli guest send Cherry '{"t":"tap","x":645,"y":1398}'
# call a vphoned method (params = one JSON object); --screen for screen methods
vphone-launchpad-cli guest rpc Cherry screen.unlock
# file transfer both ways, any size
vphone-launchpad-cli guest push Cherry ./report.json /tmp/report.json
vphone-launchpad-cli guest pull Cherry /tmp/out.png ./out.png
# turn the screen on and unlock (passcode optional)
vphone-launchpad-cli guest unlock Cherry --timeout 15
```

`vphone-launchpad-cli exec <args...>` runs the low-level `vphone-cli` with the
default bundle (vm/fw/patch pipelines) when needed.

## Frida inside the guest

The VM shows up to frida as a **usb device named "iPhone"** (id
`0000FE01-4FBFDBB314F1D6DE` — re-check with `frida-ls-devices`). Attach to a
guest app (e.g. `IHexin`, the 同花顺 iOS app) with the python frida tools under
`~/Library/Python/3.9` (frida 17.x):

```python
import frida
d = frida.get_device("0000FE01-4FBFDBB314F1D6DE", timeout=10)
s = d.attach("IHexin")
a = s.create_script(open("probe.js").read())   # or + the objc bridge
a.on("message", lambda m, d: print(m))
a.load()
```

QuickJS-runtime pitfalls (frida 17): use `p.readUtf8String(n)` /
`p.writeUtf8String(s)` / `p.readByteArray(n)` — there is no `readCString` /
`scan` on Memory. In arm64 Interceptor callbacks the return address is
`context.lr`. Prefer `Interceptor.replace` or static binary patches over
`new NativeFunction` from a callback (Go stack-guard crashes).

Older working artifacts (dylib injection overriding the trade-server address,
probe/trace scripts) live in `~/Documents/VPhone/reports/` — reuse their
patterns before writing new ones.

## Notes

- The guest's tunnel IP (e.g. 192.168.127.3) may have no host route; do not
  rely on it — use `guest send/rpc/push/pull` and frida instead.
- `vm create` rebuilds a machine from IPSW presets; heavy — prefer start/stop.
