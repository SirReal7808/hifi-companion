# Releases

Version history, git tags, archived app builds, how to roll back, and how to bump the version.

## Versions

| Release | Tag → commit | Launch stamp / build | Archived app | What it is |
|---|---|---|---|---|
| **0.5.1** (current release) | `v0.5.1` → `2a22bbe` | `eq-liquid-glass-v1` / 52 | `Archives/HiFiCompanion-0.5.1.app.zip` + [GitHub Release](https://github.com/SirReal7808/hifi-companion/releases/tag/v0.5.1) | Same EQ curve at every sample rate (bands fitted to the 44.1 kHz curve), Auto Gain steady across rates, EQ window and FIX PEAK fixes |
| **0.5.0** | `v0.5.0` → `51fa885` | `eq-liquid-glass-v1` / 50 | `Archives/HiFiCompanion-0.5.0.app.zip` + [GitHub Release](https://github.com/SirReal7808/hifi-companion/releases/tag/v0.5.0) | First public download. Public release prep: Apps tab hidden, audio log opt-in, macOS 14.2 deployment target, app icon, Developer ID signing, Sparkle updates, notarized dmg |
| **0.4.2** | `v0.4.2` → `d07f4f0` | `eq-liquid-glass-v1` / 41 | `Archives/HiFiCompanion-0.4.2.app.zip` | Menu panel closes on Open Equalizer / Settings and follows the macOS appearance; EQ window in ⌘Tab / Dock, Save Profile name, display drag |
| **0.4.1** | `v0.4.1` → `c31580e` | `eq-liquid-glass-v1` / 36 | `Archives/HiFiCompanion-0.4.1.app.zip` | Bit-exact flat-equalizer path (tap drift compensation off), null test, dropout log, rate switches only at track changes |
| **0.4.0** | `v0.4.0` → `d4e788d` | `eq-liquid-glass-v1` / 29 | `Archives/HiFiCompanion-0.4.0.app.zip` | EQ window in native Liquid Glass styling. Includes the never-tagged 0.3.1 work |
| **0.3.0** | `v0.3.0` → `919e241` | `eq-footer-compact-v4` / 26 | `Archives/HiFiCompanion-0.3.0.app.zip` | Redesign R1–R5: follow macOS output, Parametric Equalizer switch, per-device curves, signal path, menu panel, Settings; code-review EQ fixes. Includes the never-tagged 0.2.1 work |
| **0.2** | `v0.2` → `a49ad4b` | `eq-footer-compact-v4` / 19 | `Archives/HiFiCompanion-0.2.app.zip` | Approved EQ: compact footer, laptop fit, side-panel UX |
| **0.1** | `v0.1` → `fd09485` | `window-chrome-v7` / 7 | `Archives/HiFiCompanion-0.1.app.zip` | Last working EQ **before** the side-panel UX redesign |

All tags are annotated and reachable from `main`. **Do not delete them** unless Mert retires a snapshot.

Note: the tagged builds still report `CFBundleShortVersionString` **0.1.0**. The marketing version became `0.2.0` when versioning moved to `project.yml` (2026-10-28, after the tag); the build number (19) is unchanged.

### 0.5.2 — in development

| Build | Stamp |
|---|---|
| 53 | `eq-liquid-glass-v1` |
| 54 | `eq-liquid-glass-v1` |

- **Build 54:** No more repeated short dropouts on audio interfaces that offer both 16-bit and 24-bit modes (Audient EVO8). Apple Music reports some tracks as both 16-bit and 24-bit, and each report switched the interface. 16-bit tracks now always play in the 24-bit mode, which carries them losslessly.
- **Build 53:** The equalizer now works with audio interfaces that also have inputs (for example the Audient EVO8). Before, turning the equalizer on with such an interface played no sound at all.

### 0.5.1 — 2026-11-23

Second public release (PR #68): `HiFiCompanion-0.5.1.dmg` and `appcast.xml` on the GitHub Release; Sparkle offers it to 0.5.0 users. Notes as published: `~/Library/Application Support/HiFiCompanion/Releases/HiFiCompanion-0.5.1.md`.

- **Build 52:** The equalizer curve now sounds the same at every sample rate. At 48 / 88.2 / 96 / 192 kHz each band is shaped to match what you hear at 44.1 kHz within about 0.1 dB (build 51 left up to 0.6 dB at 96 kHz).
- **Build 51:** Auto Gain no longer moves with each track's sample rate; the curve follows the 44.1 kHz shape at higher rates; a dropped EQ window stays where you put it; FIX PEAK no longer overwrites a band you set by hand; Apple Music no longer jumps in front after a Space swipe.

### 0.5.0 — 2026-11-19

First public release: `HiFiCompanion-0.5.0.dmg` (notarized, stapled) and `appcast.xml` on the GitHub Release, which is marked latest so Sparkle's feed resolves. Notes as published: `~/Library/Application Support/HiFiCompanion/Releases/HiFiCompanion-0.5.0.md`.


- **Build 50:** No change from build 49 except the version: the app reports 0.5.0, the first public, notarized download.
- **Build 49:** No visible change. Two automation flags for the README media (`--eq-appearance`, `--eq-demo-frames`) and `scripts/readme-media.sh`, which renders the dark / light EQ screenshots and the sweep → FIX PEAK GIF without playing a tone.
- **Build 48:** The EQ window no longer disappears for good (seen when opening the profile menu or moving it between displays). It now lives on one Space and comes to the Space you are on when the app is activated; if macOS still drops it, ⌘Tab or a Dock click brings it back.
- **Build 47:** Auto Gain reads the true peak of the curve and sets exactly its negative (no extra 0.5 dB margin). The EQ window logs its window events for diagnosis.
- **Build 46:** Apple Music Mode no longer switches the DAC part-way through a track when Apple Music briefly drops to a lower streaming quality on a slow connection (for example 96 kHz → 48 kHz and back); those seconds are resampled instead, with no gaps.
- **Build 45:** No visible change. Release builds no longer carry the debugger entitlement (`get-task-allow`) that Xcode adds by default, so Apple's notarization accepts them; the download is a notarized `.dmg`.
- **Build 44:** Release builds are signed with the Developer ID (`Mert Lafci (3R38CGHB29)`) instead of ad-hoc, so macOS keeps the System Audio Recording permission across future updates (this one time it asks again). Settings → General → **Updates**: Check for Updates… and an automatic-check switch, powered by Sparkle 2. The update feed goes live with the first public release.
- **Build 43:** The app has its own icon: a dark glass tile lit from the left in blue and from the right in orange (the FIX PEAK / FIX DIP edge light), with one curve that rises into a peak and falls into a dip. It is an Icon Composer document (`HiFiCompanion/AppIcon.icon`, one full-bleed artwork layer), so macOS 26+ adds the system glass rim and the dark / clear variants; Xcode also writes an `.icns` for macOS 14–15.
- **Build 42:** Settings → Apps is hidden (its list is still saved, the equalizer never honored it); the audio log is now opt-in: Settings → Diagnostics → Stream Health → **Save audio log** (off by default, since the log names the apps that play audio), and Show in Finder is disabled while it is off. Dropout and slow-cycle counts still show either way. The project's deployment target is now macOS 14.2, the version the app needs.

### 0.4.2 — 2026-11-13

Verified by Mert's tests of builds 37–40 (2026-11-01…13). Build 41 is build 40 with the version bumped.


- **Build 40:** dragging the Equalizer to the other display keeps it under the pointer (the toolbar strip moves the window itself instead of the system title-bar drag, which re-anchored the window when it crossed displays).
- **Build 39:** while the Equalizer, Settings or Welcome window is open the app shows in ⌘Tab and the Dock, so you can switch back to it; Save Profile… always opens with the active profile's name filled in (a sheet instead of an alert, whose field sometimes came up empty); EQ sizing waits until a window drag ends.
- **Build 38:** the menu bar panel always follows the macOS appearance, like Control Center; Settings → General → Appearance now applies to the Equalizer and Settings windows only (a forced Light panel under a dark menu bar looked muddy).
- **Build 37:** the menu bar panel now closes when you choose Open Equalizer… or Settings… (the panel window is resolved at click time instead of from a cached reference).

### 0.4.1 — 2026-11-01

Verified by Mert's listening tests (44.1 ↔ 96 kHz track changes, build 36).

- **Bit-exact when flat:** the tap's drift compensation is off on hardware-clocked outputs (USB, built-in, HDMI, …; still on for Bluetooth / AirPlay / aggregate / virtual). With it on, macOS resampled the tap and no sample reached the DAC unchanged (null test, DX5 II 44.1 kHz); off, the flat-equalizer path is bit-exact.
- **No mid-track reclock from the next track's preload:** Apple Music logs the next track's format ~20 s early (gapless); rate changes now wait for the track change unless AppleScript says the playing track has that rate, and every track change moves the DAC to the playing track's rate (also when no format line came).
- **No mid-track rebuilds for an unchanged DAC format:** detection sources can disagree on a track's bit depth (ALAC 16-bit vs AudioQueue 24-bit) while both land on the DAC's 24-bit container; a late second report used to stop and rebuild the tap mid-track (~0.2 s gap — found in the dropout log, 18:56:57). Now a switch that leaves the DAC as it is, with the tap already there, is accepted without touching audio.
- **Dropout log:** `~/Library/Logs/HiFiCompanion/audio-events.log` records tap start / stop / rebuilds, rate and track changes, and IOProc stream breaks (sample-time gaps, short tap buffers, macOS overloads) with millisecond times; Settings → Diagnostics → Stream Health shows the count and opens the log.
- `--null-test` / `scripts/null-test.sh`: plays a soft 24-bit test file through a flat-equalizer tap and checks the samples handed to the DAC are bit-exact (drift compensation on / off, bands at 0 dB). Measurement only; no change to normal playback.

### 0.4.0 — 2026-10-31

The EQ window redesign; 0.3.1 (builds 27–28) was never tagged on its own. Build 29 is build 28 with the version bumped.

- **EQ window, native Liquid Glass** (agreed from concept mockups with Mert, 2026-10-31): 790 pt wide; Undo / Redo in one glass capsule; graph with dB / Hz axis labels and glass handles, all gray while Bypass EQ is on; bands in one grouped container, lit from the leading edge in the band color (stronger when selected), FREQ / GAIN / Q as large values under small caps labels, larger reorder / mute / remove controls; ↑ / ↓ reorder slides the rows; side glass: OUTPUT stack beside Auto Gain / Bypass EQ (orange when on) / Gain Match, SWEEP section with LEVEL and FIX PEAK / FIX DIP lit from the edge; clipping warning as a glass pill with a Fix button; sweep needle line breaks around its (larger) label and is 2 pt while held; the dark strip under Add Band / Reset is gone (chips framed to the 30 pt the height math expects).

### 0.3.0 — 2026-10-31

Everything planned in [redesign-0.3.md](redesign-0.3.md) (R1–R5) plus the 0.2.1 code-review fixes below; 0.2.1 was never tagged on its own. Build 26 is build 25 with the version bumped.

- **Build 25 (R5):** the menu bar opens a panel (output + Sample Rate / Bit Depth header, signal path line with colored dot, Parametric Equalizer and Apple Music Mode switches, Profile, Output, Open Equalizer… ⌘E, Settings… ⌘,); a gray **Paused** next to Apple Music Mode while other apps play; optional menu bar title items (Device · Sample Rate / Bit Depth · Profile); Settings window with General (launch at login, title items, appearance), Output (preferred device, saved per-device curves), Apps (exclusion list — saved, not yet applied to the tap) and Diagnostics (signal path, input level meter, equalizer headroom, device formats / buffer / latency, Apple Music state); first-run explainer before the System Audio Recording prompt; Bluetooth outputs show **Bluetooth (lossy)** instead of Direct; test tone button removed.

### 0.2 — 2026-10-27

On top of 0.1:

- Side-panel UX: glass knobs on OUTPUT GAIN and GAIN LEVEL, ALL CAPS labels, FIX PEAK / FIX DIP, no steppers, framed OUTPUT GAIN like GAIN LEVEL, hairline above TONE GENERATOR, soft knob scroll with inverted trackpad, SF Pro.
- Laptop fit: H(N) clamps to `visibleFrame − 16`; graph shrinks first; middle hugs `max(band list, measured side)`.
- **Compact footer (locked):** no footer strip; Add Band / Reset on the window background; equal pad above / below; side glass corners and shadow unclipped.

### 0.1 — 2026-10-27

Menu-bar SB matching with exclusive-Music lock, process-tap Pass-through, 10-band PK / LS / HS PEQ, response graph + sweep + Peak / Dip, frosted-glass EQ window with exact height and no zoom, profiles, undo / redo, Auto output gain, Bypass + Gain Match. Window chrome: normal `NSWindow`, standard close button.

### 0.2.1 — folded into 0.3.0 (builds 20–24, never tagged)

EQ-focused fixes from the 2026-10-28 code review (no visual changes):

- Clicking a graph handle only selects it; drags move relative to where the press started (a click used to nudge the band up to ~1 dB / ~7 %).
- OUTPUT GAIN / GAIN LEVEL knob drags and scroll ticks are one undo step per continuous run (each 0.1 dB tick used to be its own step).
- OUTPUT GAIN knob drag is 0.1 dB per point (was ~1.4 dB per point).
- Band Q floor is 0.1 (what the DSP applies); frequencies near whole kHz keep their decimals (1.96 kHz no longer shows as 2 kHz).
- Apple Music detection: the AppleScript fallback runs only until `log stream` produces a format and only while Music is running, on the main thread; `log stream` lines split across reads are reassembled, and `log` restarts with backoff if it exits.
- Unit tests no longer start the app's services (the hosted test app used to run `log stream` and SB matching against the real DAC).
- Dead code removed; the DSP (`PeakingBiquad`) no longer depends on AVFoundation.
- **Build 21 (R1 + R2a):** EQ document extracted (`PEQDocument`). The equalizer follows the macOS output; a picked device becomes the preferred output (selected at launch / pick / plug-in, never forced back); unplug, replug and wake re-attach automatically; exclusive players suspend the equalizer; "Pass-through" is now the persisted **Parametric Equalizer** switch; "PEQ…" is "Open Equalizer… ⌘E"; System Default works with the equalizer.
- **Build 22 (R2b):** events replace the 0.4 s poll (5 s safety net; Signal meter only while the equalizer runs), so the idle app wakes ~12× less; no main-thread waits on the audio queue; sweep press no longer waits on the DAC wake engine.
- **Build 23 (R3):** per-device EQ curves (each output remembers its own; new devices start flat; the existing curve moves to the first device); saved curves and profiles tolerate missing fields; an unreadable profile file is backed up, never overwritten.
- **Build 24 (R4a + fixes):** Apple Music Mode switch; signal path line in the menu (Direct / Parametric Equalizer / Resampled / Mixed); no "Locked" wording; EQ window re-measures on reopen (footer chips no longer clipped); Spotlight shows one app.

### Docs and repo since 0.2

- 2026-10-28: onboarding docs pack, `CLAUDE.md`, versioning moved to `project.yml` (0.2.0 / 19), `main` fast-forwarded to the former live branch `cursor/eq-fit-laptop-970c` (PRs #1–#4 merged), old `cursor/*` branches deleted, docs reorganized.

## Rollback

Trigger phrases: "<version> sürümüne geri dönelim" — e.g. "0.4.0 sürümüne geri dönelim", "0.2 …". Every release in the table above has an archive and a tag.

The `v0.1` / `v0.2` tags contain the **app** only — the docs (`AGENTS.md`, `docs/`) were added after them. Prefer the archived binary; if you check out a tag, return to `main` for the docs afterwards.

Archives live zipped in `~/Library/Application Support/HiFiCompanion/Archives/` (since 2026-10-31), so Spotlight lists only the installed app.

**Run an archived build (no git change):**

```bash
pkill -x HiFiCompanion 2>/dev/null || true
rm -rf /tmp/hifi-rollback
ditto -x -k ~/Library/Application\ Support/HiFiCompanion/Archives/HiFiCompanion-0.2.app.zip /tmp/hifi-rollback   # or -0.4.2, -0.4.1, -0.4.0, -0.3.0, -0.1
open /tmp/hifi-rollback/*.app
```

Running from `/tmp` is a different path, so macOS may ask for System Audio Recording again; for real use, install it instead:

**Make an archive the installed app:**

```bash
pkill -x HiFiCompanion 2>/dev/null || true
rm -rf /tmp/hifi-rollback ~/Applications/HiFiCompanion.app
ditto -x -k ~/Library/Application\ Support/HiFiCompanion/Archives/HiFiCompanion-0.2.app.zip /tmp/hifi-rollback
ditto /tmp/hifi-rollback/*.app ~/Applications/HiFiCompanion.app
open ~/Applications/HiFiCompanion.app
```

**Inspect or rebuild the tagged sources:**

```bash
git fetch origin --tags
git checkout v0.2            # detached HEAD; rebuild + install per AGENTS.md if needed
git checkout main            # back to the live line (and the docs)
```

**Bring the code of a release back onto `main`:** do it on a branch and PR it like any other change — for example `git checkout -b revert-to-v0.2 main && git checkout v0.2 -- HiFiCompanion HiFiCompanionTests project.yml && xcodegen generate`, then build, test, and open a PR. Never `reset --hard` or force-push `main`.

## Bumping the version

**Scheme (Mert, 2026-10-28):** `0.MINOR.PATCH`. Every release bumps the third number (0.2.1, 0.2.2, …). An important change bumps the middle number and resets the third (0.3.0) — Mert decides when. The build number (`CURRENT_PROJECT_VERSION`) goes up by 1 for every build Mert installs, independent of the version.

1. Edit `project.yml`: `MARKETING_VERSION` (user-facing, e.g. `0.3.0`) and `CURRENT_PROJECT_VERSION` (build number, increment by 1 for every build Mert installs).
2. `xcodegen generate`. `Info.plist` picks both up via `$(MARKETING_VERSION)` / `$(CURRENT_PROJECT_VERSION)`. Never hand-edit `project.pbxproj`.
3. When the EQ window changes visibly, also change `PEQPanelController.buildStamp` so the launch log proves which binary runs.
4. Build, test, install, and check the launch log `stamp=` / `ver=`.

## Cutting a release

When Mert approves a build as a release:

1. Make sure it is merged on `main`.
2. Tag it: `git tag -a v0.N -m "HiFi Companion 0.N — <summary>" && git push origin v0.N`.
3. Archive the installed build as a zip (never as a second `.app`, which Spotlight would list): `ditto -c -k --keepParent ~/Applications/HiFiCompanion.app ~/Library/Application\ Support/HiFiCompanion/Archives/HiFiCompanion-0.N.app.zip`.
4. From 0.5.0: package it and publish a GitHub Release ([packaging](#packaging-a-release)).
5. Add a row and a section to this file.

The `/release` skill runs these steps.

## Packaging a release

`scripts/package-release.sh <version> [--notes notes.md]` turns the approved installed app into a download:

1. Checks the app's version, Developer ID signature, hardened runtime and secure timestamp.
2. Notarizes a zip of the app and staples the ticket to the app (so a copy dragged out of the dmg passes Gatekeeper offline).
3. Builds `HiFiCompanion-<version>.dmg` (the app plus an Applications link), signs it with the Developer ID, notarizes and staples it, and checks it with `spctl`.
4. Copies the dmg (and the notes as `HiFiCompanion-<version>.md`) into `~/Library/Application Support/HiFiCompanion/Releases/` and runs Sparkle's `generate_appcast` there: a new `<item>` with the EdDSA signature (key from the keychain), release notes embedded, download URL `…/releases/download/v<version>/HiFiCompanion-<version>.dmg`, no deltas. Earlier items stay, so **keep that folder**; it is the appcast's history.

`/release` then uploads the dmg and `appcast.xml` to the GitHub Release; the app's feed (`…/releases/latest/download/appcast.xml`) follows the release marked latest. `--skip-notarize` (with `--out <scratch dir>`) is a dry run for testing the pipeline only.

### Notarization

`notarytool` reads the keychain profile **`HiFiCompanion-notary`** (Apple ID + team `3R38CGHB29` + an app-specific password). Mert created it once with `xcrun notarytool store-credentials HiFiCompanion-notary --apple-id <his Apple ID> --team-id 3R38CGHB29`, typing an app-specific password from account.apple.com → Sign-In and Security → App-Specific Passwords. If Apple revokes it (Apple ID password change), create a new app-specific password and run the same command again. `xcrun notarytool history --keychain-profile HiFiCompanion-notary` checks it.

## Signing identity

**Developer ID Application: Mert Lafci (3R38CGHB29)**, created 2026-11-13, expires **2027-12-13**. It lives in the login keychain on Mert's Mac, together with Apple's `Developer ID Certification Authority` (G2) intermediate; `security find-identity -v -p codesigning` lists it. A test `codesign --timestamp --options runtime` with it worked without a keychain prompt. Release builds are signed with it since build 44 (`project.yml` → Release config; Debug and the unit tests stay ad-hoc). Since build 45 the Release config sets `CODE_SIGN_INJECT_BASE_ENTITLEMENTS: NO`: `xcodebuild build` otherwise adds `get-task-allow`, and notarization rejects it (`package-release.sh` checks for it). Xcode leaves Sparkle's nested helpers ad-hoc, so the build phase `scripts/sign-sparkle-helpers.sh` re-signs them before the app is signed; check with `codesign --verify --deep --strict` and `codesign -dvv` on `Sparkle.framework/Versions/B/Autoupdate`.

## Updates (Sparkle)

Sparkle 2 (Swift package, `project.yml` → `packages`). `Info.plist`: `SUFeedURL` = `https://github.com/SirReal7808/hifi-companion/releases/latest/download/appcast.xml` (an `appcast.xml` asset on every GitHub Release; reachable once the repo is public), `SUPublicEDKey` = the public half of the EdDSA key. The **private EdDSA key** was created 2026-11-13 by Sparkle's `generate_keys` and lives only in the login keychain (item "Private key for signing Sparkle updates"); `build.noindex/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys -p` prints the public key. Losing it means shipped apps can no longer accept updates, so it has an offline backup (export with `generate_keys -x <file>`, restore on a new Mac with `generate_keys -f <file>`). The Developer ID identity also has an offline backup as a password-protected `.p12` (import by double-clicking it). Where the backups live is kept out of this repo. Changing `SUFeedURL` or the key strands every installed copy on its current version.

**Renewing or recreating it:** Xcode → Settings → Accounts → Manage Certificates fails with "This operation can only be performed by the Account Holder", because Xcode sees Mert's team role as Admin even though App Store Connect lists him as Account Holder. Use the web portal: generate a key and CSR locally (`openssl req -new -newkey rsa:2048 -nodes …`), upload the CSR at developer.apple.com → Certificates → + → Developer ID Application (G2 Sub-CA), download the `.cer`, and import key + cert as a PKCS#12 built with `-keypbe PBE-SHA1-3DES -certpbe PBE-SHA1-3DES -macalg sha1` (macOS `security import` rejects OpenSSL 4's default PKCS#12 and a bare PEM key). Delete the key file afterwards.
