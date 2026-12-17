# PRD: OpenVoice control panel (macOS)

Task 1 of the [desktop UX revamp](TASKS.md). Input: the
[journey map](01-journey-map.md). Prototype: [interactive canvas](https://claude.ai/artifact/JEEFhK4mjtK6TM1yDP9gLk) (source: `prototype/control-panel.dc.html`).

## 1. Summary

Replace the five-tab OpenVoice window with a sidebar control panel whose
first screen, **Home**, gets a new user from "just installed" to "first
sentence pasted" and then tells a daily user, at a glance, that everything
works and what each key does. Now, because Listen has all its features
(dictate, translate, ask, summarize, notes, tools) but users cannot find
or set them up.

## 3. Background

The current window (Vocabulary / History / Notes & Tools / Model /
Settings) mirrors the code's modules, not the user's jobs:

- A new user opens it to an empty History, three red ✕ in Model and no
  next step. Setup lives in a separate one-shot onboarding window that,
  once closed, never comes back.
- Settings is one long scroll of toggles, each with a paragraph of
  explanation. Terms like "Cutoff after pause 512 ms" or
  "Backend status · Qwen3-ASR-1.7B-4bit" are engineering words.
- Four modes sit on four different modifier keys. Nothing in the window
  shows them together.
- History is off by default, so the app never shows what it did for you.

## 4. Objective

Make OpenVoice feel set up and understood within the first five minutes,
and keep it self-explanatory after that.

Key results (first version, measured in moderated tests and, if the user
opts in, local-only counters):

1. Median time from first launch to first pasted sentence **≤ 5 min plus
   model download time** (baseline: not measured; hypothesis > 10 min).
2. **≥ 80 %** of test users can name the key for Translate on day 3.
3. **0** dead ends: every error state shown in the panel has a one-click
   fix or a plain next step.

## 5. Market segments

1. **Heavy writers who'd rather talk** (primary): write in chat, mail and
   docs all day; want text at the cursor, private, without setup pain.
2. **Cross-language professionals** (primary): speak Chinese, send
   English; need to trust numbers, names and negations.

Constraints: Apple Silicon, macOS 15+, ~7 GB of models, three macOS
permissions (one needs a relaunch). Local-first stays the default.

## 6. Value propositions

**Heavy writers**
- **Who:** people who write for hours a day on a Mac.
- **Why:** get thoughts down faster than typing; the problem is setup
  friction and not knowing what the app can do.
- **What before:** typing, or macOS Dictation (no clean-up, cloud for
  some languages); OpenVoice itself buried its features in tabs.
- **How:** a Home screen that walks through setup in one checklist, shows
  health in one line, and keeps a cheat-sheet of the keys.
- **What after:** dictating in any app on day one; when something breaks,
  one click fixes it.
- **Alternatives:** Wispr Flow / Typeless (cloud, subscription), macOS
  Dictation (weak clean-up). We win on privacy and clean-up quality.

> *Talk into any app, and see exactly what OpenVoice is doing — all on
> your Mac.*

**Cross-language professionals**
- **Who:** people who think in Chinese and write in English at work.
- **Why:** send correct English fast; the problem is checking the
  translation and finding the translate key.
- **What before:** write Chinese, paste into a translator, copy back.
- **How:** Translate is a first-class mode card with its key, language and
  a "try it" box; History shows source next to translation.
- **What after:** one key press from Chinese speech to English text, with
  the source kept for checking.
- **Alternatives:** DeepL / ChatGPT copy-paste loops; Sogou voice input.

> *Say it in Chinese, send it in English, and check both side by side.*

## 7. Solution

### 7.1 UX

The window is one of five surfaces; which capability lives where (floating
bar, menu bar, answer panel, notifications, window) is set in the
[system UX spec](06-system-ux.md). Window with a left sidebar
(≥ 860 × 600), sections grouped **Everyday** (Home, History), **Make it
mine** (Modes & keys, Dictionary, Knowledge & tools) and **System**
(Models & services, Privacy, General):

| Section | Replaces | Content |
|---|---|---|
| **Home** | (new) + onboarding | Readiness checklist until done; then status line, today's stats, mode cards with keys, recent items |
| **Modes & keys** | Settings → Hotkeys, Transcribe, Agent, Translation, Summary | One card per mode: key, behaviour (tap / hold), options, try-it box |
| **History** | History | Search, filter by mode, source ↔ output, retry failed |
| **Dictionary** | Vocabulary (Words + Shortcuts) | Words with "heard as" chips; spoken shortcuts; suggestions |
| **Knowledge & tools** | Notes & Tools | Notes folders with index status; Web, Mac actions, MCP servers, each with what leaves the Mac |
| **Models & services** | Model | Every service the host runs or talks to (host 8765, speech 8100 / fast 8103, text 8101, notes 8106, optional translation 8102, Labs TTS 8104): model repo, runtime, endpoint, memory, state, last warm-up; a detail pane per service with logs / restart / install; TTS voice, language and a listen test; where each stage runs (This Mac / your server / cloud, with consent) |
| **Privacy** | scattered | Keep history, clipboard restore, what each stage may send, delete all data |
| **General** | Settings rest | App language, pause length (presets), permissions, launch at login, host log, Labs |

Key flows: first run (checklist), first dictation (try-it box with live
waveform), fix a problem (health banner → fix), change a key (recorder
with conflict check).

### 7.2 Key features (first version)

1. **Readiness checklist** on Home: Permissions (3, one at a time) →
   Download models (one button, total size, ETA) → Try it. Stays until
   done; can be reopened from General.
2. **Health line**: green "Ready — tap ⌥ to talk", or one plain sentence
   plus one fix button. Mirrored as a badge on the menu bar icon.
3. **Mode cards** with key cap, one-line description and try-it.
4. **Sidebar IA** above; every setting moves, none is lost.
5. **Plain language**: paragraphs become one-line help + "Learn more".
   Pause cutoff becomes Short / Normal / Long (custom ms under Advanced).
6. **Where it runs** badge on every stage that can leave the Mac.
7. **Models & services** page: the hosted model servers, their ports,
   memory and state, with one detail pane each. Home shows a "Running
   models" row that links into it. TTS (Labs) shows its server, voices
   and a listen test; turning it on stays behind the Labs switch.

### 7.3 Technology

SwiftUI `NavigationSplitView`. Reuses `Permissions`, `HostSupervisor`,
`History`, `Vocabulary`, `AppSettings`; the onboarding window's logic moves
into Home. Labs-only features (TTS) stay behind the Labs switch in
General. Models & services reads `HostSupervisor` states and ports, the
host's `GET /v1/health` (per backend: `ok`, `model`, `local`, `host`) and
`GET /v1/capabilities` (VAD, speaker model, tools, notes, `speak.model`).
Two fields in the prototype have no source yet: memory per service (the
app would read each server process's footprint) and last warm-up time
(the host keeps it in `warm()` but doesn't report it; a small host
addition).

### 7.4 Assumptions and open questions

- *Assumption:* the checklist on Home beats a modal wizard for this
  audience (they may close a wizard and lose it).
- *Assumption:* local-only usage counters (words today, time saved) are
  acceptable if they never leave the Mac and can be turned off.
- *Open:* should History default to on? It improves retention but stores
  text; propose on with a clear local-only label — needs a privacy call.
- *Open:* hold-to-talk and Fn support (Task 2) change the key cards;
  the prototype shows them, the first panel release may not.

## 8. Release

- **V1:** sidebar shell, Home with checklist + health + mode cards, all
  existing settings moved into the new sections, plain-language copy.
- **Later:** dictionary suggestions, usage stats, per-app rules (Task 3),
  hold-to-talk and Fn (Task 2), hotkey recorder.
- **Not doing:** accounts, sync, cloud by default, a Dock-first app.
- **Size:** about 2–3 sprints for V1 as 4–6 small PRs (shell; Home;
  Modes & keys; Models; the rest).
