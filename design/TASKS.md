# Desktop UX revamp: task list

Status of the three tracks that rework OpenVoice's macOS experience.
Source material: the code in `apps/macos/Sources/OpenVoice/` and six
screenshots of the current window (Vocabulary, Shortcuts, History,
Notes & Tools, Model, Settings), taken 2026-12-14.

## Task 1 · A management panel, designed from 0 to 1  — in progress

Today the window is five top tabs (Vocabulary / History / Notes & Tools /
Model / Settings) of long toggle rows and explanatory paragraphs. A new
user lands on an empty History, models are not downloaded, the backend is
red, and nothing says what to do next.

- [x] Map the first-run and daily-use journeys ([01-journey-map.md](01-journey-map.md))
- [x] PRD: information architecture, modules, success metrics ([PRD-control-panel.md](PRD-control-panel.md))
- [x] Interactive prototype of the new panel, v0.1 ([live prototype](https://redivesue.github.io/OpenVoice/))
- [x] v0.2: Models & services (hosted services, TTS detail); fresh-install
      state with a this-Mac check (memory, disk) and an adaptive plan
- [x] System-level pass: [competitive surfaces](02-competitive-surfaces.md),
      [job stories](03-job-stories.md), [opportunity tree](04-opportunity-tree.md),
      [prioritization](05-prioritization.md), **[system UX spec](06-system-ux.md)**
- [x] v0.3 prototype: experience map; floating bar; menu bar + notifications;
      answer panel; sidebar in three groups
      (sources in [prototype/](../prototype/))
- [x] Seven novice walkthroughs → v0.8 ([07-novice-walkthroughs.md](07-novice-walkthroughs.md))
- [x] RFC for maintainers ([RFC-macos-ux.md](RFC-macos-ux.md))
- [ ] Run the first-run test with 6 real first-timers (see 04 experiments)
- [x] Break into implementable SwiftUI pieces: 5 rounds, about 14 PRs
      (see *Implementation rounds* below)

Modules to cover (from the code): Home / status, guided setup,
modes and hotkeys, History, Dictionary (words + spoken shortcuts),
Notes & tools (knowledge base, web, Mac actions, MCP), Models & where each
stage runs, Privacy, General (language, pause detection, permissions,
host log), Labs.

## Task 2 · Faster triggers  — hold-to-talk and custom keys shipped upstream (#183, #208)

Today every hotkey is a *tap* on a single modifier (`HotkeyMonitor`
rejects anything held longer than 0.5 s), and Fn/Globe cannot be chosen.

- [ ] Hold-to-talk: hold Option (or Fn) to dictate, release to paste
- [ ] Keep tap-to-toggle (hands-free) on the same key: tap = hands-free,
      hold = push-to-talk (`vad: {"model": "off"}` on `/v1/listen`)
- [ ] Fn / Globe as a hotkey (needs `flagsChanged` on `.function`, and a
      check that the system's own Fn action — emoji / dictation — is off)
- [ ] Double-tap and key-combo options; conflict detection in the UI
- [ ] Hotkey recorder control instead of a fixed dropdown

## Task 3 · Works wherever text goes  — not started (after V1)

Today text lands by clipboard + ⌘V (`TextInjector`), with app-aware
styles sent to the host.

- [ ] Audit target apps: browsers, Electron apps (Slack, VS Code,
      Notion), terminals, IDEs, password / secure fields, Office, WeChat
- [ ] Prefer AX insert (`kAXSelectedTextAttribute`) where it works; fall
      back to paste; never type into a secure field
- [ ] Per-app rules editable in the panel (style, mode, never-paste)
- [ ] Clear fallback when there is nowhere to paste (card + copy)
- [ ] Context from the focused field (selection, surrounding text) where
      the user allows it

## Implementation rounds (V1)

Revised after review on the [RFC](https://github.com/ThinkFlowLab/OpenVoice/issues/269), against upstream
`dev@5d8b5f0`. The spec with acceptance criteria is in the docs PR
[#270](https://github.com/ThinkFlowLab/OpenVoice/pull/270) (`docs/macos-ux.md`). Already shipped upstream and
not redone: hold-to-talk (#183), custom hotkeys (#208), version in About (#218), History filters, retention and
export (#229–#235). Approvals follow D-009 unchanged (click or say yes or no). Interface: English and Chinese.

- [ ] Round 0 · Foundations: String Catalog (EN, ZH); one status model
- [ ] Round 1 · Works the first time: sidebar shell; Home; Models & services without red-before-download
- [ ] Round 2 · OK at a glance: menu bar header in words, fix row
- [ ] Round 3 · Floating bar: states, where the words went, Esc
- [ ] Round 4 · The other sections: History and Dictionary; Knowledge & tools, Privacy, General

Not in V1, each with its own upstream issue: notifications #271, automatic updates #272, uninstall and
delete-all-data #273, privacy receipt with host logging #274, usage counters #275, Accessibility insert #276 and
per-app rules #277 (Task 3), Fn/Globe #278, more interface languages #279, Cantonese #280. Learn-from-corrections
is tracked in #166. Sub-issue links to #269 need a maintainer (no triage access).
