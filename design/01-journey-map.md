# Customer journey map: OpenVoice for macOS

Input for Task 1 (the management panel). Built from the code in
`apps/macos/` and six screenshots of the current window. No interview or
analytics data exists yet; every pain point below is a hypothesis to check
with 5–8 users (see "Validate" at the end).

## Persona

**Lin, 29, product manager at a cross-border SaaS team.** Writes 4–6 hours
a day in Slack, Lark, Notion, Gmail and Cursor. Chinese is her first
language; half her messages go out in English.

- **Job to be done:** *When I have a thought to get down, I want to say it
  and see clean text at my cursor, so I can write faster than I type —
  in English when the reader needs English.*
- **Constraints:** cares that voice and work notes don't leave the laptop;
  not a developer; won't read a README; gives a new tool ~5 minutes.
- **Alternatives:** macOS Dictation (Fn Fn), WeChat / Sogou voice input,
  Wispr Flow, Typeless, ChatGPT voice, typing.

## Journey map

Emotion: 😀 high · 🙂 ok · 😐 flat · 😟 low · 😫 very low

| Stage | Touchpoint | User action | Emotion | Pain point | Opportunity |
|---|---|---|---|---|---|
| Awareness | GitHub, X/小红书 post, friend | Reads "local voice input, Chinese→English" | 🙂 | Local-first + translation is the hook, but no demo video | 20-second demo GIF; "works offline" up front |
| Consideration | README, release page | Compares with Wispr Flow / macOS Dictation | 😐 | Needs Apple Silicon, macOS 15, ~7 GB of models — learned late | Requirements and download size before the download button |
| Acquisition | DMG | Drags to Applications, opens | 🙂 | Menu-bar only, no Dock icon: "did it open?" | First launch opens a visible welcome window, every time until set up |
| Onboarding · permissions | Walkthrough window | Grants Microphone, Input Monitoring, Accessibility | 😟 | Three system dialogs, drag-the-icon instructions, **must reopen** for Input Monitoring; dense copy | One permission per step, animated "drag here", auto-relaunch, progress (1/3) |
| Onboarding · models | Get started step | Clicks Download for 4.7 GB + 2.3 GB | 😫 | Long wait with nothing to do; closing the window hides progress; Model tab then shows three red ✕ | Single "Download everything (7 GB)" with ETA; progress in menu bar and on Home; let the user learn hotkeys meanwhile |
| Onboarding · first try | Try-it box | Taps ⌥, speaks | 😀 if it works / 😫 if not | Tap vs hold is not obvious; if models aren't ready the key does nothing visible | **Aha moment**: guided first dictation with a live waveform; clear "models still loading — 42%" instead of silence |
| Engagement | Any app + the card | Dictates in Slack, translates a reply | 😀 | Four modifier keys to memorise (⌥ ⌘ ⌃ right-⌥); ⌘ tap clashes with muscle memory; no hold-to-talk | Hold Option / Fn to talk; cheat-sheet on Home; mode switcher in the card |
| Engagement · settings | Settings tab | Changes translate language, pause cutoff | 😐 | One long scroll of toggles + paragraphs; "512 ms cutoff" means nothing | Group by job ("How I talk", "Where text goes"); plain-language presets (Short / Normal / Long pauses) |
| Personalization | Vocabulary, Notes & Tools | Adds names, points to notes folder | 😐 | Empty states say "No words yet" but not why it matters; misheard aliases hidden in copy; suggestions none | Suggest words from History corrections and notes; show "fixed 12 names this week" |
| Retention | History, menu bar | Looks up an earlier dictation | 😟 | History is **off by default** and empty; no stats; no sense of value gained | Home shows today's words, time saved, recent items; History on by default with clear local-only label |
| Troubleshooting | Model tab, menu | Something stops working | 😫 | Red ✕ "Backend status" with model repo names and a Refresh button; no cause, no fix | Health card: one sentence, one fix button ("Speech model not downloaded → Download") |
| Advocacy | Chat with colleagues | Recommends it | 🙂 | Nothing to show off | Shareable weekly stats; "translated 3,400 words" |

## Critical moments

- **Aha moment:** the first sentence appears at the cursor, cleaned up,
  and — for Lin — the first Chinese sentence lands as English. Today it is
  gated behind 3 permissions + 7 GB + a relaunch.
- **Moments of truth:**
  1. The Input Monitoring relaunch (users think it's broken).
  2. The model download (7 GB, no ETA, no feedback once the window closes).
  3. The first hotkey press that does nothing (models still loading).
- **Churn triggers:** silent failure of a hotkey; red ✕ backend status
  with no fix; forgetting which modifier does what; ⌘-tap misfires.

## Prioritized improvements

| # | Improvement | Impact | Effort | Track |
|---|---|---|---|---|
| 1 | Home screen with a single **readiness checklist** (permissions → models → first try) that stays until done | Very high | M | Task 1 |
| 2 | Health card that turns every error into one sentence + one fix button | High | S | Task 1 |
| 3 | Hold-to-talk on Option / Fn, tap for hands-free | High | M | Task 2 |
| 4 | Mode cards (Dictate / Translate / Ask / Summarize) with their key and a live "try it" | High | S | Task 1 |
| 5 | Sidebar IA with task-oriented sections instead of 5 tabs | High | M | Task 1 |
| 6 | Download everything with ETA, progress mirrored in the menu bar | Med-high | S | Task 1 |
| 7 | Dictionary suggestions from corrections and notes | Medium | M | Task 1 |
| 8 | Per-app rules (style, insert method) | Medium | L | Task 3 |

**Quick wins:** 2, 4, 6. **Big bets:** 1 + 5 (the new panel), 3.

## Validate

- 5 first-run sessions, screen-recorded, think-aloud: measure time from
  DMG open to first pasted sentence, and where they stall.
- Count how many keep History on, add a word, or open Settings in week 1.
- Ask "which key does Translate?" on day 3.
