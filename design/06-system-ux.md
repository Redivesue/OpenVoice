# System UX spec: OpenVoice for macOS

The answer to "what does each part of OpenVoice do, and in what form
should people feel it?" Built on [journey map](01-journey-map.md),
[competitive surfaces](02-competitive-surfaces.md),
[job stories](03-job-stories.md), [opportunity tree](04-opportunity-tree.md)
and [prioritization](05-prioritization.md).
Prototype: <https://claude.ai/artifact/JEEFhK4mjtK6TM1yDP9gLk>

## 1 · Principle: put each capability where attention already is

OpenVoice is used *inside other apps*. The window is the place you visit
least. So capabilities are placed by **how often** and **where** the user
needs them, not by code module:

| Surface | How often | Attention | Job | Must never |
|---|---|---|---|---|
| **Floating bar** | Hundreds / day | Peripheral, while typing elsewhere | Show it's hearing you, what it heard, that it pasted | Take focus; cover the caret; need a click to finish |
| **Menu bar icon + menu** | Tens / day | A glance | Ready? Loading? Broken? Start a mode; recent; fix | Hide a problem behind "Settings…" |
| **Answer panel** | Several / day | Reading | Agent's answers, rewrites, action approvals | Paste or act without an explicit OK |
| **Notification** | Rare | Interrupting | Things that finish while you look away (download done, model crashed and restarted) | Be used for anything the bar or icon can show |
| **Hub (window)** | Weekly | Focused | Set up, understand, personalize, manage | Be required for daily use |

Rule of thumb: **if the user is speaking, the bar owns it; if the user is
deciding, the Hub owns it; the menu bar answers "is it OK?" in between.**

## 2 · One state, shown the same everywhere

All surfaces read one state (today spread over `HostSupervisor`,
`Permissions` and `DictationController`):

| State | Menu bar icon | Floating bar | Hub · Home |
|---|---|---|---|
| **Setting up** (permissions / no models) | Outline icon + dot | — (a key press shows *why* nothing happens) | Checklist |
| **Loading / downloading** | Ring with % | "Speech model loading · 42 %" on key press | Progress in checklist or banner |
| **Ready** | Solid icon | Resting (hidden, or a 4 px pill if the user wants it) | Green status line |
| **Listening** | Filled, pulsing | Capsule with level + live text | — |
| **Processing** | Filled, spinner | "Cleaning up…" | — |
| **Needs attention** | Icon + amber dot | Says what still works | Banner: one sentence + one fix |

## 3 · Surfaces

### 3.1 Floating bar (replaces today's card)

- **Gestures (Task 2):** hold ⌥ or Fn → push-to-talk, release pastes.
  Tap → hands-free, tap again or Esc stops. Same key for both.
- **States:** resting → listening (mode icon, level meter, latest words,
  hint "release to paste" or "tap ⌥ to stop" + timer) → processing →
  pasted (✓, 1 s) or fallback ("Copied — press ⌘V", "Can't paste into
  a password field"). Translate shows two lines: source (small) over
  translation (bold).
- **Right-click:** mode, translate target, microphone, hide bar.
- **Position:** bottom centre by default; draggable; never over the caret.

### 3.2 Menu bar icon and menu

- **Header:** state in words + next action ("Ready — hold ⌥ to talk").
- **Modes:** four rows with key caps; click to start (works with hotkeys off).
- **Attention row** (only when needed): the fix button itself, not a link.
- **Recent:** last three, click to copy.
- **Footer:** Open OpenVoice…, Pause hotkeys for 1 hour, Quit.

### 3.3 Answer panel (Agent window, restyled)

- Floats next to the bar; doesn't steal focus until clicked.
- Streams the answer; names notes used; Copy / Insert / Read aloud (Labs).
- **Rewrite:** shows a diff vs. the selection; Replace only if the same
  text is still selected.
- **Action card:** exact action + target; Allow / Decline; voice yes/no.

### 3.4 Notifications

Ask for permission only after the first download starts ("Tell me when
it's ready?"). Three kinds: ready, download failed, model restarted.

## 4 · Hub: sections, scope, capabilities, form

Sidebar grouped by intent. Each section owns one question.

**Everyday**

| Section | Answers | Capabilities offered | Comfortable form | Not here |
|---|---|---|---|---|
| **Home** | "Is it working, what do I do next, is it worth it?" | First-run checklist (this-Mac check → permissions → models → try it); status line with fix; today's value; mode cards with keys; running models row; recent | A status-first dashboard that **changes with the user's stage**: checklist until done, then status + value | Settings of any kind |
| **History** | "What did I say / send?" | Search, filter by mode, source ↔ translation, copy, retry failed, delete; keep-history switch | A searchable list, newest first; failed items pinned on top | Stats (Home) |

**Make it mine**

| Section | Answers | Capabilities offered | Comfortable form | Not here |
|---|---|---|---|---|
| **Modes & keys** | "How do I talk to it?" | Key per mode with recorder; hold / tap / both; mode options (clean-up, target language, edit selection, summary form); **per-app styles** list; Fn setup help | One card per mode, each with its own try-it; app list below | Model choice (Models) |
| **Dictionary** | "Does it know my words?" | Words + "heard as"; spoken phrases; suggestions learned from corrections | Two lists + a suggestion card on top; adding is one field | Notes folders (Knowledge) |
| **Knowledge & tools** | "What can Agent use?" | Notes folders + index state; web lookups; Mac actions; own MCP servers — each with what leaves the Mac | Toggles with a data-flow badge each; folders as a list | Model downloads |

**System**

| Section | Answers | Capabilities offered | Comfortable form | Not here |
|---|---|---|---|---|
| **Models & services** | "What runs on this Mac, and can it?" | This-Mac check + install plan (fresh); every hosted service with model, port, runtime, memory, disk, state; download / generate / stop / delete; speed; TTS (Labs) with voice + listen test; where each stage runs | **Fresh:** check + plan card. **Installed:** memory bar + service list + detail pane | Everyday settings |
| **Privacy** | "What leaves my Mac?" | Always-local vs. only-if-on summary; history, clipboard restore, local counters; delete all data | A receipt: two columns, then switches | Per-stage routing controls (Models) |
| **General** | "Everything else" | App language, pause length presets, launch at login, permissions, host status + log, Labs, about / updates | A plain settings list | Anything used weekly |

## 5 · What changes from today

| Today | New | Why |
|---|---|---|
| 5 tabs named after modules | 8 sections in 3 intent groups | Users look for jobs, not modules |
| Onboarding window, then gone | Home *is* onboarding until done | It never disappears mid-setup |
| Card at bottom, tap only | Floating bar, hold + tap, clear states | Matches the muscle memory Flow / 豆包 / Apple taught |
| Menu = status + recent | Menu = status sentence, modes with keys, fix row | Answers "is it OK?" without the window |
| Model tab with red ✕ | Models & services: plan when empty, health when installed | No errors before the user did anything |
| Paragraph per toggle | One line + "Learn more" | Reading load |

## 6 · Open questions

- Translate gesture: its own key (today ⌘) vs. a modifier while holding
  ⌥ (experiment S2c/S2d).
- Resting bar: hidden by default (calm) or a 4 px pill (discoverable)?
- Notifications permission: worth the prompt for three messages?
