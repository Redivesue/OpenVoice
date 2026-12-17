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

## Task 2 · Faster triggers  — not started (round 3)

Today every hotkey is a *tap* on a single modifier (`HotkeyMonitor`
rejects anything held longer than 0.5 s), and Fn/Globe cannot be chosen.

- [ ] Hold-to-talk: hold Option (or Fn) to dictate, release to paste
- [ ] Keep tap-to-toggle (hands-free) on the same key: tap = hands-free,
      hold = push-to-talk (`vad: {"model": "off"}` on `/v1/listen`)
- [ ] Fn / Globe as a hotkey (needs `flagsChanged` on `.function`, and a
      check that the system's own Fn action — emoji / dictation — is off)
- [ ] Double-tap and key-combo options; conflict detection in the UI
- [ ] Hotkey recorder control instead of a fixed dropdown

## Task 3 · Works wherever text goes  — not started (round 5)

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

## Implementation rounds

Each round ends with one change users can feel, and is one fast-forward
of `main` (every commit on `main` is released). Proposed in the
[RFC](RFC-macos-ux.md) ([upstream issue](https://github.com/ThinkFlowLab/OpenVoice/issues/269)).

### Round 0 · Foundations (no visible change)
- [ ] PR 1 · Semantic colours, light and dark; String Catalog for all UI text
- [ ] PR 2 · One status model fed by `HostSupervisor`, `Permissions`, `DictationController`

### Round 1 · Works the first time
- [ ] PR 3 · Sidebar shell; existing pages moved in unchanged
- [ ] PR 4 · Home as the setup guide (replaces `OnboardingView` and the Get started step)
- [ ] PR 5 · Models & services with the this-Mac check
- [ ] Test with 6 real first-timers before round 3

### Round 2 · OK at a glance
- [ ] PR 6 · Menu bar icon states and menu; show the app's version
- [ ] PR 7 · Notifications: ready, download failed, model restarted

### Round 3 · Hold to talk (Task 2)
- [ ] PR 8 · `HotkeyMonitor` tells hold from tap; hold uses `vad: {"model": "off"}` on `/v1/listen`
- [ ] PR 9 · Floating bar redesign: states, Esc to cancel, where the words went, ⌘Z hint
- [ ] PR 10 · Custom hotkeys and a hotkey recorder

### Round 4 · The other pages, and languages for real
- [ ] PR 11 · History and Dictionary
- [ ] PR 12 · Knowledge & tools, privacy receipt (needs host outbound logging), General
- [ ] First interface languages translated and reviewed

### Round 5 · Works wherever text goes (Task 3)
- [ ] Walkthrough round on the design first
- [ ] PR 13 · Per-app audit; insert via Accessibility where it works, paste as fallback
- [ ] PR 14 · Per-app rules in Modes & keys
