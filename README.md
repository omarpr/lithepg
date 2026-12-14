# LithePG

[![CI](https://github.com/omarpr/lithepg/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/omarpr/lithepg/actions/workflows/ci.yml?query=branch%3Amain)

<!-- release-download:start -->
**Cask release:** [`v1.0.13`](https://github.com/omarpr/lithepg/releases/tag/v1.0.13) · [Download `LithePG-1.0.13.zip`](https://github.com/omarpr/lithepg/releases/download/v1.0.13/LithePG-1.0.13.zip) · Signed and notarized release

Install: `brew install --cask omarpr/tap/lithepg`
<!-- release-download:end -->

Website: [www.lithepg.app](https://www.lithepg.app)

LithePG is a lean, Mac-native PostgreSQL client with local-first AI. It is pure Swift on `postgres-nio` (no `libpq`), has a ~15 MiB stripped release executable and never sends prompts or database contents to an AI service.

![LithePG with a query on the customers table, its results with accented names and the schema browser](docs/assets/lithepg-app-snapshot.png)

*Screenshot shows the seeded demo database, not real data.*

## What you get

**Connections**

- Saved connections with passwords in the macOS Keychain, never on disk, tagged Development, Staging, Production or a custom environment. Production connections show a warning banner.
- Pasted connection strings just work, including Neon URLs, quoted strings and `psql` command copies.
- TLS modes matching `sslmode` (disable, prefer, require, verify-full) with an optional pinned CA, and SSH tunnels through a bastion.
- Text always arrives as UTF-8, so accents and other non-ASCII text display correctly even on LATIN1 or WIN1252 databases.
- A dropped connection is noticed right away: the header says "Connection lost" and one click reconnects, keeping your results and editor text.
- Optional Neon CLI scanning imports Neon project and branch databases you have not saved yet, with plain explanations (and a copyable fix) when the CLI needs a sign-in or Node.js.

**Writing SQL**

- Autocomplete for keywords, functions, tables and columns as you type, with columns from the tables your statement names and `alias.` narrowing to one table.
- With several statements in the editor, Run executes the one under the cursor (or the selection), and that statement is highlighted.
- Query tabs you can rename, syntax highlighting and opt-in query history.
- Ask in English drafting with Apple's on-device model by default, or with Ollama or LM Studio running on your Mac. It inserts SQL for review and never runs it.

**Results**

- A results grid with resizable columns, pages of 100 rows and numeric values shown exactly as PostgreSQL formats them.
- Edit cells in place: double-click, change the value or set NULL, review the exact `UPDATE`, then confirm. It matches the row by primary key and refuses to overwrite a row someone else changed.
- Filter results across every page with `⌘F`, ignoring case and accents.
- Format, compact and color JSON in the cell editor, for `json`, `jsonb` and text columns.
- Copy a cell with `⌘C`, right-click to copy a cell or row, and export results as CSV, TSV, JSON, Markdown or SQL inserts.
- One-click table preview: the sidebar's select action inserts and runs `SELECT * ... LIMIT 100`.

**Understanding the database**

- A schema sidebar with tables, views, columns, types and primary keys.
- EXPLAIN and EXPLAIN ANALYZE with an indented plan tree that flags the costliest node.
- A schema graph: tables as nodes, foreign keys as edges, columns and types in an inspector.

**The app**

- Light, dark and system appearance, and keyboard shortcuts you can change in Settings.
- A CLI smoke utility (`lithepg`) for plain TCP, TLS and SSH-tunneled checks.

## Status

The source is released under MIT. Releases are signed with a Developer ID, notarized by Apple and published to GitHub Releases and the project-owned Homebrew tap. Release history lives in [`CHANGELOG.md`](CHANGELOG.md).

## Install

### GitHub release archive

Each release publishes a versioned `LithePG-<version>.zip` plus a matching `.zip.sha256` file. Download both from [Releases](https://github.com/omarpr/lithepg/releases), run `shasum -a 256 -c LithePG-<version>.zip.sha256`, unzip and move `LithePG.app` to `/Applications`.

### Homebrew cask

```sh
brew install --cask omarpr/tap/lithepg
```

The cask pins an exact tag, release archive and SHA-256. New releases use versioned archive names. Running `brew upgrade --cask lithepg` moves to a newer version only after the tap is updated.

### Build from source

Requirements: macOS 14+ and an Xcode toolchain with Swift 6.2 or newer for development builds. Packaged builds (`make app` and `make install`) need Swift 6.4 or newer, because Swift 6.3.3 miscompiles code the app relies on.

```sh
git clone https://github.com/omarpr/lithepg.git
cd lithepg
make build && make test
make app
open dist/LithePG.app
```

Or rebuild, verify, install to `/Applications`, and launch in one step:

```sh
make install
```

The installer validates any existing `LithePG.app` before replacing it and uses
`sudo` only when `/Applications` is not writable. To install without launching,
run `./script/rebuild_and_install.sh --no-open`.

Repeated ad-hoc development builds have a changing code identity, so macOS may
ask again before releasing an existing LithePG Keychain item. For a stable local
identity without a paid Apple Developer membership, use Keychain Access's
**Certificate Assistant → Create a Certificate** to create a self-signed
**Code Signing** certificate named `LithePG Local Dev`. The package script detects
that identity automatically. This is only for local development; public builds
still require Developer ID signing and notarization. See Apple's
[self-signed certificate guide](https://support.apple.com/guide/keychain-access/kyca8916/mac).

## Local-first AI in plain language

Ask in English (`⇧⌘K`) drafts SQL from your request plus local schema metadata. On macOS 26, when Apple Intelligence is supported, enabled and ready, LithePG uses Apple's lightweight on-device `SystemLanguageModel.default` with guided structured output. It supplies a compact schema and foreign-key context, then admits only one read-only statement through a local safety gate. Apple's model is the default. When it is unavailable, drafting is disabled and the app explains how to restore it or how to switch provider.

Ollama and LM Studio are opt-in and off by default. Choose one in Settings → AI, pick a model and press Test. LithePG then sends the request and the same compact schema metadata to that server over loopback (`localhost`, `127.0.0.1` or `::1` only, redirects refused). Query results, passwords and connection URLs are never sent, and every reply passes the same read-only safety gate.

The draft lands in the editor for review and never runs automatically. LithePG makes no cloud AI call and downloads no model artifact; the system model is managed by macOS.

## Neon CLI scanner

When `neon` or `neonctl` is installed, the connection navigator can explicitly scan the user's Neon projects, branches and databases and save only endpoints LithePG does not already know. The scanner invokes machine-readable, read-only CLI commands with Neon analytics disabled. Generated passwords are never logged or written to JSON; imported passwords go directly to the macOS Keychain. Without the CLI, the scan button remains visible but disabled.

## CLI smoke utility

```sh
.build/debug/lithepg --url postgres://user:***@host:5432/db
.build/debug/lithepg --url postgres://user:***@host:5432/db --tls-mode verify-full --tls-ca /path/to/ca.pem
.build/debug/lithepg --url postgres://user:***@host:5432/db --tls-mode require
.build/debug/lithepg --url postgres://user:@127.0.0.1:5432/db --ssh user@bastion.example.com:22
```

Plain TCP, TLS, or an SSH tunnel through `/usr/bin/ssh -L`. Run with `--help` for usage. Without `--url` the binary launches the app instead of running a check. Pick a TLS mode with `--tls-mode <disable|prefer|require|verify-full>`, matching the PostgreSQL `sslmode` values of the same name. Without the flag the mode comes from the URL `sslmode`, defaulting to `verify-full` for remote hosts and `disable` for loopback.

`require` and `prefer` encrypt without checking the server certificate, which suits a self-signed or internal-CA server but gives no protection against an active machine in the middle. `verify-full` checks the certificate chain and hostname, and accepts an optional pinned CA through `--tls-ca`. That flag requires `--tls-mode verify-full`, since nothing else verifies certificates. `--tls-mode verify-full` with `--ssh` is rejected (tunneled TLS needs later SNI work).

A connection attempt is abandoned after 15 seconds, adjustable with `--timeout <seconds>`. PostgreSQL's own connect timeout only bounds the TCP connect, so without this a server that accepts the socket and then stalls would wait forever. Set `LITHEPG_DEBUG_ERROR=1` to print the redacted underlying error on failures.

## App shortcuts

These are the defaults. Change or remove any of them in **Settings → Keyboard**.

- `⌘↩` run the statement under the cursor (or the selection)
- `⌘.` cancel the running query
- `⌘T` / `⌘W` open / close a query tab
- `⇧⌘[` / `⇧⌘]` previous / next query tab
- `⇧⌘K` Ask in English
- `⌘E` / `⇧⌘E` Explain / Explain Analyze
- `⇧⌘G` schema graph

In the editor, `Esc` opens the autocomplete list; `↑` `↓` move through it, `Tab` or `↩` inserts and `Esc` closes it.

## Developer commands

```sh
make build        # swift build
make test         # swift test; add LITHEPG_KEYCHAIN_TESTS=1 for the real-keychain suite
make run          # build the debug app and open it
make app          # release bundle in dist/LithePG.app, verified
make verify       # re-run the package checks on dist/LithePG.app
make install      # rebuild, verify and install to /Applications
make release      # signed, notarized release (see docs/RELEASING.md)
make web-test     # build and check the website
make web-deploy   # deploy the website to Cloudflare Pages
```

Prefer these targets. Most wrap a helper in `script/`, which you can run directly when you need flags the targets do not pass.

Live Postgres, TLS and SSH integration tests are gated on env vars (`POSTGRES_TEST_URL` and friends) and auto-skip without them.

Running from Xcode: open the package folder (`xed .`), pick the `LithePGApp` scheme and hit run.

See [`CORE_TECHNOLOGIES.md`](CORE_TECHNOLOGIES.md) for what the app is built on and why.

## Project layout

- `Sources/LithePGCore/`: connector, schema introspection, AI drafting, export, shared logic.
- `Sources/LithePGApp/`: SwiftUI app, app state, persistence, Keychain store.
- `Sources/LithePGAppMain/`: thin executable launcher for packaging.
- `Sources/lithepg/`: CLI smoke utility.
- `Sources/LithePGBench/`: `lithepg-bench` query latency benchmark (median, p95, min and max).
- `Tests/`: Swift Testing suites; integration tests env-gated.
- `script/`: package, release and focused test helpers.
- `webapp/`: Vite + React promotional site and Cloudflare Pages deployment configuration for `www.lithepg.app`.
- `docs/`: architecture, tech stack, security and release documentation.

## Contributors

Thank you to the people building and improving LithePG.

<p>
  <a href="https://github.com/omarpr">
    <img src="https://github.com/omarpr.png?size=128" width="96" height="96" alt="Contributor avatar">
  </a>
</p>

[See every contributor and their commits](https://github.com/omarpr/lithepg/graphs/contributors).

## CI

Every push and PR runs `.github/workflows/ci.yml`: build and full test suite on macOS plus dependency, secret and static-analysis scans (osv-scanner, gitleaks, semgrep) on Linux. Actions are pinned by commit SHA and scanner binaries are checksum-verified.
