# RFC: apps/macos — a control panel and system UX redesign (clickable prototype)

**Prototype:** <https://redivesue.github.io/OpenVoice/>
**Spec for review:** [`docs/macos-ux.md`](https://github.com/Redivesue/OpenVoice/blob/docs/macos-ux-spec/docs/macos-ux.md) (docs PR: #270)
**Background notes (non-normative):** [walkthroughs, PRD, journey map](https://github.com/Redivesue/OpenVoice/tree/gh-pages/design)

> **Revised after review** (baseline `dev@5d8b5f0`). Thanks to the review bot for checking the first version
> against the code. Changes: the problem list no longer claims what #183, #208, #218 and #229–#235 already ship;
> approvals follow D-009 unchanged; V1 is narrowed, with checkable acceptance criteria per step; English and Chinese
> only; the spec moves into `docs/` through a PR.

## Summary

A redesign of what users see on macOS: a control panel with a sidebar instead of five tabs, one status shown the
same on every surface, a clearer floating bar and menu bar, and a restyled answer panel. The prototype is
clickable. I'd like a decision on the direction and the open questions before round 0.

## Try it (5 minutes)

The prototype's text is Chinese; the page's sidebar explains each board in English, and the control panel switches
to English in 通用 › 外观与语言. All data is made up and nothing records audio.

1. Control panel, 首次使用 (first run): grant permissions, download models, hold the left ⌥ key in the try box.
2. 就绪 (ready): click around; move one stage to the cloud in 模型与服务 and see Home, the sidebar and 隐私 change.
3. 有问题 (a problem): what the user sees when a model is down.
4. Floating bar: hold 按住 ⌥ and release; try the scenarios (no text field, switched app, no sound).
5. Answer panel, 需要批准: approve by clicking or by saying yes or no (D-009).

## Problem (at `dev@5d8b5f0`)

**Already shipped, kept as is:** hold-to-talk (#183, off by default), custom hotkeys and shortcuts (#208), the
version in About (#218), the Get started step (#207), and History's filters, retention, pins and export
(#229–#235). The open Getting Started stack (#250–#253) is not replaced: Home reuses its steps once it lands.

**Real gaps:**

1. **"Ready" while a model is down.** The menu bar's status and icon follow `DictationController.status`, with a
   loading hint and a missing-permission row on top, but no state for a model that failed or isn't downloaded.
2. **Red before anything happened.** The Model tab shows a red ✕ for any backend that isn't OK and isn't loading,
   including models that were never downloaded.
3. **Setup disappears.** Getting started lives in its own window; once it's closed, the main window doesn't say
   what is left to do.
4. **Organised by module, not by question.** Vocabulary / History / Notes & Tools / Model / Settings, with long,
   developer-level copy.
5. **Text and colour are hard to extend.** Strings are `tr(en, zh)` pairs in each view, so a third language or a
   consistent dark-mode check means touching every view.

## Proposal

Summarised here; [`docs/macos-ux.md`](https://github.com/Redivesue/OpenVoice/blob/docs/macos-ux-spec/docs/macos-ux.md)
has the tables and the acceptance criteria.

- **Each capability where attention already is:** floating bar (hundreds of times a day), menu bar (tens), answer
  panel (several), control panel (weekly).
- **One status model** fed by `HostSupervisor`, `Permissions` and `DictationController`; every surface shows the same
  six states.
- **Control panel:** Everyday (Home, History) · Make it mine (Modes & keys, Dictionary, Knowledge & tools) · System
  (Models & services, Privacy, General). Every current setting keeps a place.
- **Floating bar:** clear states and where the words went ("Pasted into Slack · ⌘Z to undo", "Copied, no text
  field"); Esc cancels. Hold-to-talk itself already exists.
- **Appearance and language:** system semantic colours, so dark mode follows macOS; a String Catalog with English and
  Chinese; the spoken-language list read from `/v1/capabilities` (today auto, English, Chinese).

**Kept:** Local First (D-001), ask before acting (D-009: click or say yes or no, 60 s timeout is no, any negation
wins), TTS behind Labs, audio only over `/v1/listen`.

## V1 rollout

| Round | Users notice | Steps |
| --- | --- | --- |
| 0 · Foundations | Nothing | String Catalog (EN, ZH); one status model |
| 1 · Works the first time | New users know what's next | Sidebar shell; Home (checklist, then status); Models & services without red-before-download |
| 2 · OK at a glance | A broken model shows on the menu bar | Menu bar header in words, fix row |
| 3 · Floating bar | The bar says where the words went | Bar states, fallback messages, Esc |
| 4 · The other sections | Everything in the new layout | History and Dictionary; Knowledge & tools, Privacy (where each stage runs), General (version) |

Each step's acceptance criteria are in the spec. Steps stay under 200 changed lines or become a stack.

**Not in V1.** Each has its own issue and decision:

- [ ] #271 Notifications: download finished or failed, a model stopped
- [ ] #272 Automatic updates
- [ ] #273 Uninstall, and delete all data, from the app
- [ ] #274 Privacy receipt: host records which stage sent data where (metadata only)
- [ ] #275 Local usage counters
- [ ] #276 Insert dictation through Accessibility, paste as the fallback
- [ ] #277 Per-app rules: style, mode, never-paste
- [ ] #278 Fn/Globe as a hotkey
- [ ] #279 Interface languages beyond English and Chinese
- [ ] #280 Cantonese as a spoken language, after measuring Qwen3-ASR
- Learn vocabulary from corrections is already tracked in #166 (History and vocabulary).

*Maintainers:* please attach #271–#280 to this issue as sub-issues; my account doesn't have triage access to do it.

## Open questions

1. **Hold-to-talk by default?** It ships off (#183). Should new users get hold = push-to-talk, tap = hands-free?
2. **Home and #250:** should Home take over the Getting Started window once #250–#253 land, or link to it?
3. **Translate gesture:** keep its own key, or a second key while holding ⌥?
4. **Resting bar:** hidden by default, or a small pill so people find it?

If the direction and V1 look right, I'll start with round 0.
