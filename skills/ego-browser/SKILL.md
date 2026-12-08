---
name: ego-browser
description: Drive the ego lite Chromium browser on the Mac host (agent-visible pages, TaskSpace/Page API) through the ego-browser CLI.
allowed-tools: Bash(ego-browser:*)
---

# ego lite browser via the ego-browser CLI

`ego-browser` (on PATH at `~/.local/bin/ego-browser`) drives the **ego lite** app
(A Citro Labs Chromium browser) on this Mac. Scripts run in its embedded Node.js
runtime, not in the shell and not in the web page.

## Run a script

```bash
ego-browser nodejs <<'EOF'
const task = await taskSpace("inspect example page");
const page = task.page("p1");
await page.goto("https://example.com");
console.log({ taskSpaceId: task.spaceId, page: page.label });
console.log(await page.snapshot());
EOF
```

If a heredoc is blocked by the sandbox, use `ego-browser nodejs -e '<code>'`
(single quotes around the code, double quotes for JS strings).

Run `ego-browser skill` once per session for the version-matched guide; re-run
after `ego-browser upgrade` or when the output says to.

## Rules that matter

- **Not Playwright.** Only the TaskSpace / Page / FileChooser / mouse / keyboard
  APIs the guide lists exist. No `locator()`, `getByRole()`, `context()`,
  `expect()`, `route()`. When an operation is not covered, use
  `page.evaluate()` or `page.cdp()` instead of guessing.
- One user goal keeps **one TaskSpace** across replies; a new space starts with
  page `p1` — `goto()` on it instead of opening pages. JS variables do not
  persist between invocations; spaces, tabs and labels do.
- Node runtime is **ESM**; no shell env is inherited (`process.env` is empty) —
  write every input into the script; use absolute paths for files; load built-ins
  with `await import("node:fs/promises")`.
- Browser-side JS goes inside `page.evaluate()`; `window`/`document`/DOM do not
  exist in the script scope.
- Pointer actions (`click`, `dblclick`, `hover`, `dragAndDrop`, `mouse.click`,
  `mouse.move`, `mouse.wheel`) accept an optional `label` (concise 3–6 words)
  that keeps the visible agent cursor text in sync. `fill`, `press`, `focus`,
  `selectOption`, `keyboard.*`, `mouse.down/up` **reject** a label.
- Times are milliseconds.

## TaskSpace / Page surface

- State: `spaceId`, `name`, `ownership`, `page(label)`, `userPage()`
- Pages: `await task.pages()`, `await task.tabs()`, `newPage()`,
  `adopt(page, { as? })`, `release(label)`
- Control: `waitForControl(options)`, `handOff()`, `finish({ keep })`
- `help()` or `help("page.click")` prints exact signatures — call it instead of
  inferring options.

## Profiles

Do not inspect or select profiles unless a specific ego lite profile is
requested; `profileId` applies only when creating a space
(`help("profiles")` for the workflow).
