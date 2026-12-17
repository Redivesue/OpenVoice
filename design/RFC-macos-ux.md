# RFC: apps/macos — a control panel and system UX redesign (clickable prototype)

**Prototype:** <https://redivesue.github.io/OpenVoice/>
**Design docs:** [system UX spec](https://github.com/Redivesue/OpenVoice/blob/gh-pages/design/06-system-ux.md) ·
[PRD](https://github.com/Redivesue/OpenVoice/blob/gh-pages/design/PRD-control-panel.md) ·
[seven novice walkthroughs](https://github.com/Redivesue/OpenVoice/blob/gh-pages/design/07-novice-walkthroughs.md) ·
[all docs](https://github.com/Redivesue/OpenVoice/tree/gh-pages/design)

## Summary

The macOS app works, but it is hard to start and hard to read. This RFC
proposes one design for everything the user sees on macOS: a new control
panel (replacing the five-tab window), a floating bar with hold-to-talk,
a menu bar that says whether OpenVoice is OK, an answer panel and a few
notifications. A clickable prototype is linked above. I would like
feedback on the direction and the open questions before splitting it
into PRs.

## Try it (5 minutes)

The prototype's text is Chinese; the sidebar of the page explains each
board in English, and the control panel itself switches to English in
通用 › 外观与语言. All data is made up and nothing records audio.

1. **Control panel, 首次使用 (first run):** grant the three permissions,
   download the models, then hold the left ⌥ key in the try box.
2. **Control panel, 就绪 (ready):** add a word in 词典, search 历史,
   remove a model, read the privacy receipt in 隐私, move one stage to
   the cloud in 模型与服务 and see every page that promised "local"
   change with it.
3. **有问题 (a problem):** what the user sees when a model is down.
4. **Floating bar:** hold 按住 ⌥, release; try the scenarios (no text
   field, switched app, no sound, password field). Esc cancels.
5. **Answer panel:** the approval card only accepts a click.
6. Tweaks on the left switch dark mode, system language and the Mac's
   memory (8 / 16 / 36 GB).

## Problem

- **No path for a new user.** The window opens on an empty History; the
  models aren't downloaded; the backend shows red before the user did
  anything; nothing says what to do next. (#201, #247; #207 added a Get
  started step, which this design extends into Home.)
- **Organised by module, not by job.** Vocabulary / History / Notes &
  Tools / Model / Settings, with a paragraph per toggle.
- **Status is hard to read.** Loading, ready and broken look alike from
  the menu bar; the app's version isn't shown anywhere (#218).
- **Triggers are tap-only.** `HotkeyMonitor` rejects a hold over 0.5 s,
  so push-to-talk isn't possible and keys can't be customised (#204).

## Proposal

### 1. Put each capability where the user's attention already is

| Surface | How often | Job |
|---|---|---|
| Floating bar | Hundreds of times a day | Shows it's hearing you, what it heard, where the words went |
| Menu bar icon + menu | Tens of times a day | Ready? Loading? Broken? Start a mode, copy a recent result, fix a problem |
| Answer panel | Several times a day | Agent answers, rewrites, action approvals |
| Notification | Rarely | Only things that finish while you look away |
| Control panel | Weekly | Set up, understand, personalise, manage |

All surfaces read one state (setting up / loading / ready / listening /
processing / needs attention) and show it the same way.

### 2. Control panel: 8 sections in 3 groups

- **Everyday:** Home (setup checklist until done, then status, value and
  a key cheat sheet), History.
- **Make it mine:** Modes & keys, Dictionary, Knowledge & tools.
- **System:** Models & services (a this-Mac check and install plan when
  empty; every hosted service with model, port, memory and disk when
  installed; where each stage runs), Privacy (a receipt of what left the
  Mac), General (appearance and language, permissions, updates, Labs).

### 3. Floating bar with hold-to-talk

Hold ⌥ to talk, release to paste; tap the same key for hands-free.
Push-to-talk is the existing `vad: {"model": "off"}` option on
`/v1/listen`, so no new endpoint. The bar always says where the words
went ("Pasted into Slack · ⌘Z to undo", "Copied — no text field").

### 4. Appearance and language

The panel follows the system's dark mode and language. The prototype
offers 10 interface languages, each written in its own script, and
separates three settings people confused: interface language, the
language you speak (auto, or pinned), and the translation target.

### Project rules this design keeps

- **Local first:** nothing leaves the Mac unless the user turns on a
  cloud provider for that stage. When they do, the sidebar, Home, the
  privacy receipt and the uninstall text all say so.
- **MCP tools that change anything ask first,** and the approval accepts
  only a click: Return or saying "yes" doesn't count. Speaker labels
  never authorise an action.
- **TTS stays behind Labs,** off by default.
- **Audio only over `/v1/listen`.**

## What the walkthroughs changed

I walked the prototype seven times as a first-time user (and once as an
English-speaking colleague) and fixed what broke. The lessons that
matter for the real app:

1. First-timers need the physical key ("the ⌥ next to Space, on the
   left"), not a symbol.
2. Every failure needs a second step the user can take.
3. Always say where the words went.
4. Choosing a cloud stage must change every page that promised "local".
5. Theme and language are foundations: adding dark mode afterwards meant
   rewriting 54 hard-coded colours and still finding five contrast bugs.
   The SwiftUI work should start with semantic colours and a String
   Catalog.

## Rollout: 5 rounds, about 14 PRs

Each round ends with one change users can feel. A round is one
fast-forward of `main`: half-done work waits on `dev`, so a release never
ships half a panel. Each PR is small and works on its own.

| Round | What users notice | PRs | Why here |
|---|---|---|---|
| **0 · Foundations** | Almost nothing | 1. Semantic colours (light and dark) and a String Catalog; today the Chinese text is hard-coded. 2. One status model that `HostSupervisor`, `Permissions` and `DictationController` feed. | Adding theme and language afterwards is costly; every later surface reads the same state. |
| **1 · Works the first time** | A new user knows what to do next | 3. Sidebar shell, existing pages moved in unchanged. 4. Home as the setup guide (takes over `OnboardingView` and the Get started step from #207). 5. Models & services with the this-Mac check. | Highest-scoring items; fixes #201 and #247. Then a test with 6 real first-timers. |
| **2 · OK at a glance** | The menu bar shows ready / loading / problem | 6. Menu bar icon states and menu, and the app's version (#218). 7. Three notifications: ready, download failed, model restarted. | Small, because it reuses round 0's status model. |
| **3 · Hold to talk** | Hold ⌥ to talk, release to paste; the bar says where the words went | 8. `HotkeyMonitor` tells a hold from a tap (today a hold over 0.5 s is dropped); a hold uses `vad: {"model": "off"}` on `/v1/listen`. 9. Floating bar redesign (states, Esc to cancel, ⌘Z hint). 10. Custom hotkeys (#204). | The surface used most, and the riskiest change, so it comes once setup and status are stable. |
| **4 · The other pages, and languages for real** | History, Dictionary, Knowledge, Privacy and General in the new form; dark mode and the first languages ship | 11. History and Dictionary. 12. Knowledge & tools, the privacy receipt and General. | The privacy receipt needs the host to log outbound connections per stage, so it goes last. |
| **5 · Works wherever text goes** | Inserting text works in web editors, terminals and mail | 13. A per-app audit, then insert through Accessibility where it works, with paste as the fallback. 14. Per-app rules, in Modes & keys. | Needs the audit first; its design gets its own walkthrough round before code. |

**Not in this RFC:** Fn/Globe as a key, and Windows and HarmonyOS.

## Open questions

1. **Translate gesture:** keep its own key (⌘), or a modifier while
   holding ⌥?
2. **Resting bar:** hidden by default, or a small pill so people find it?
3. **Languages:** which interface languages ship first, and who
   translates and reviews them? Should the "language you speak" list
   include Cantonese, and does Qwen3-ASR support it well enough?
4. **Privacy receipt:** it needs the host to log outbound connections per
   stage. Is that acceptable in the host?
5. **Notifications:** worth one permission prompt for three messages?

Feedback on the direction, the section split and these questions is most
useful. If it looks right, I'll start with round 0.
