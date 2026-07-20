# MD2Mail

**Markdown → Mail.** A tiny **native macOS** app (SwiftUI + WebKit, no Electron)
for editing Markdown with a live side-by-side preview — built to solve one
annoyance: getting Markdown from an AI into an email or doc **with formatting**,
without dragging your dark editor theme along.

![side-by-side editor and preview](#)

## Install

Grab the latest `MD2Mail.dmg` from
[**Releases**](../../releases), open it, and drag **MD2Mail** to Applications.
Or build it yourself (see below).

> **First launch (important).** The app is ad-hoc signed, not Apple-notarized,
> so macOS quarantines it after download and the Dock icon just *bounces and
> quits*. Clear the quarantine flag once:
>
> ```bash
> xattr -dr com.apple.quarantine "/Applications/MD2Mail.app"
> ```
>
> Then open it normally. (This is a one-time step per download.)

## Features

- **Side-by-side** live preview that updates as you type.
- **Independent themes**
  - Editor: **Dark** (default) or **Light**, with Markdown syntax highlighting.
  - Preview: **White** (default), **Sepia**, or **Dark** — chosen separately, so
    you can edit in dark and still preview/copy on white.
- **Syntax highlighting** in fenced code blocks (highlight.js), GFM tables, etc.
- **Copy for Email** (⇧⌘C): copies the rendered preview as rich **HTML + RTF**, so
  pasting into **Apple Mail, Gmail, Google Docs, Word, Slack** keeps the
  formatting (headings, bold, lists, tables, code). Whatever preview theme is
  active is what gets copied — keep it on **White** for clean email output.
  - You can also just select text in the preview and press **⌘C**.
- Open / Save Markdown files (**⌘O** / **⌘S**, **⇧⌘S** = Save As).
- Lightweight: a single ~MB executable, runs fully offline.

## Build

Requires only Apple's **Command Line Tools** (`swiftc`) — no Xcode.

```bash
./build.sh           # build MD2Mail.app in the project folder (for testing)
open "MD2Mail.app"

./build.sh install   # build AND install to /Applications as the single copy
```

`build.sh` downloads `marked` + `highlight.js` once into `Resources/` (cached),
compiles the Swift sources into `MD2Mail.app`, and ad-hoc code-signs it.
After the first build it works with no network.

`./build.sh install` replaces any existing `/Applications/MD2Mail.app`, removes
the local build, and refreshes LaunchServices — so you always end up with
exactly one copy installed (no duplicate "Open With" / Launchpad entries).

## Typical workflow

1. Paste Markdown from your AI tool into the editor (dark theme, like VS Code).
2. Leave the preview on **White**.
3. Hit **⇧⌘C** (Copy for Email) and paste into your email/doc — formatted, light,
   no dark background.

## Layout

```
Sources/        Swift source (App, AppState, editor, preview, content view)
Resources/      preview.html + bundled marked/highlight.js + theme CSS
Info.plist      bundle metadata
build.sh        fetch deps, compile, bundle, sign
```
