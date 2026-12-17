# Competitive analysis: where each capability lives

**Date:** 2026-12-16 · **Analyzed:** 5 products (4 direct, 1 built-in).
Lens: *surfaces* — which part of the OS each product uses for each job,
not feature counts. Input to the system UX spec (`03-system-ux.md`).

Sources are public docs and reviews (listed at the end). Anything marked
*(unverified)* came from a single secondary source.

## Market overview

Voice input on the desktop has split into two shapes. **Cloud "flow"
tools** (Wispr Flow, Typeless) win on polish: hold one key, text lands,
a tiny bar shows state, and a hub window shows stats and history.
**Power tools** (Superwhisper) win on control: modes with their own prompt
and model, local models, a recording window you can resize or hide.
Chinese input methods (豆包, 微信输入法) now ship voice-first Mac
versions with mixed Chinese–English and dialect strength. macOS Dictation
is the free baseline, on-device on Apple silicon. Nobody combines
local-first, Chinese → English translation, and a voice agent with tools —
that is OpenVoice's space.

## Surfaces each product uses

| Surface | Wispr Flow | Superwhisper | Typeless | 豆包输入法 (Mac) | macOS Dictation |
|---|---|---|---|---|---|
| **Trigger** | Hold Fn (push-to-talk); Fn+Space or double-tap for hands-free; mouse button | Configurable shortcut per mode | Key shortcut *(hold-Fn unverified)* | Hold Fn, or double-tap ⌥ *(sources differ)*; must be the active input method | Fn twice, or the Mic key |
| **While speaking** | **Flow Bar**: small floating bubble at screen bottom, resting / recording / processing; draggable, dockable | **Recording window**: Classic, Mini (stays on screen, expands on hover) or None | Floating indicator | IME candidate area | Mic icon at the cursor |
| **Quick controls** | Right-click the bar: language, microphone | Menu bar: switch mode (checkmark) | — | IME menu | — |
| **Home / hub** | **Hub**: setup & warning cards, stats, history by date; tabs Home / Dictionary / Snippets | Settings window | App with personalization progress | — | System Settings |
| **Dictionary** | Learns words; shared in teams | Per-mode vocabulary | **Auto-adds a word when you correct it** after dictating | Cloud lexicon | — |
| **Styles / per-app** | Formal / Casual / Very casual per app category; context awareness opt-in | **Modes** = prompt + model, built-ins Message / Mail / Note / Super | Learns your tone | — | — |
| **Models** | Cloud | **Settings › Models library**: browse, download, remove; local or cloud per mode | Cloud | Cloud | On-device |
| **Translation** | — | Via custom mode | Translation mode with target language | — | — |
| **History** | In Hub, by date | In app | **On device only** | — | — |
| **Price** | Free 2,000 words/wk; Pro $15/mo (annual) | Paid tiers | Paid tiers | Free | Free |

## Feature comparison (what OpenVoice has vs. how it's shown)

| Capability | OpenVoice today | Flow | Superwhisper | Typeless | 豆包 |
|---|---|---|---|---|---|
| Hold-to-talk | ✗ (tap only) | ✓ Fn | ✓ | ✓ | ✓ Fn |
| Hands-free | ✓ tap | ✓ | ✓ | ✓ | ✓ |
| Live state on screen | Card at bottom | Flow Bar | Rec window | Indicator | IME |
| Clean-up | ✓ | ✓ | ✓ per mode | ✓ | ✓ |
| Translate while dictating | ✓ ⌘ key | ✗ | custom mode | ✓ | ✗ |
| Voice agent / tools (MCP) | ✓ ⌃ key | Command Mode (Pro) | Super mode | ✗ | ✗ |
| Edit selected text by voice | ✓ | Command Mode | ✓ | ✗ | ✗ |
| Notes knowledge base | ✓ local | ✗ | ✗ | ✗ | ✗ |
| Model library, local | ✓ (hidden in a tab) | ✗ | ✓ Settings › Models | ✗ | ✗ |
| Auto-learn dictionary | ✗ | ✓ | ✗ | ✓ | ✓ |
| Stats / value shown | ✗ | ✓ Hub | ✗ | ✓ progress | ✗ |
| Everything on device | ✓ | ✗ | partly | history only | ✗ |

## Positioning map

```
                     Local / private
                           ▲
        macOS Dictation    │    OpenVoice (today: powerful,
        (simple, local)    │     hard to discover)
                           │         ↘  target: OpenVoice
  Simple ◄─────────────────┼─────────────────► Powerful
                           │    Superwhisper (local option,
     Typeless · 豆包        │     power-user UI)
     Wispr Flow            │
                           ▼
                        Cloud
```

The target is the top right **without** Superwhisper's settings-heavy
feel: Flow-level calm on the surface, power one click deeper.

## Why competitors made these choices

- **A floating bar, not a window, while speaking.** Dictation happens in
  another app; anything that takes focus breaks the paste. Flow and
  Superwhisper both use a non-activating floating element with three
  states. OpenVoice's card already is one — it needs the same calm,
  smaller resting state and quick controls on right-click.
- **Hold for short, tap/double-tap for long.** Flow's default is
  push-to-talk with hands-free as the second gesture; macOS teaches
  "Fn twice". Users bring that muscle memory.
- **The hub opens on status + value**, not settings: setup/warning
  cards first, then stats and history. Settings sit behind it.
- **Learning beats asking.** Typeless and Flow add dictionary words from
  corrections; nobody expects users to fill an empty vocabulary list.
- **Power lives in one place.** Superwhisper puts models and modes in a
  library; it doesn't scatter them across tabs.

## Differentiation opportunities

1. **"Nothing leaves this Mac", shown, not claimed** — a Where-it-runs
   badge on every stage and a Privacy page that reads like a receipt.
   Only Typeless (history) and Apple come close.
2. **Chinese → English as a first-class mode** with source and
   translation side by side, editable, re-translatable. Flow has none;
   Chinese IMEs don't translate.
3. **A voice agent that asks before acting** (MCP), working on the
   selection — shown in its own answer panel, never pasted silently.
4. **Your notes make dictation smarter** — names from notes spelled
   right. Nobody else has a local knowledge base.
5. **Transparent local model library** (ports, memory, state) for people
   who care — the developer-friendly corner of the market.

## Competitive threats

1. **豆包 / 微信 on Mac**: free, strong Chinese, hold Fn. *Response:*
   match the trigger (hold Fn/⌥), win on privacy and translation.
2. **macOS 27 on-device model** improves Apple Dictation punctuation
   (English, M3+, ≥12 GB). *Response:* clean-up, translation and agent
   are beyond it; make our first run as easy as Apple's.
3. **Flow's polish** sets the expectation for the floating bar and hub.
   *Response:* table stakes below.

## Recommendations

- **Double down on:** local-first proof, translation, agent with ask-first
  tools, notes.
- **Close the gap on (table stakes):** hold-to-talk on Fn/⌥, a calm
  floating bar with resting state, a hub that opens on status + value,
  auto-learned dictionary, onboarding that ends in a first success.
- **Ignore for now:** teams / shared dictionaries, mobile, meeting
  notetaker (that is our Meetings milestone), pricing tiers.

## Sources

- [Wispr Flow — Use Flow hands-free](https://docs.wisprflow.ai/articles/6391241694-use-flow-hands-free)
- [Wispr Flow — Navigating the app](https://docs.wisprflow.ai/articles/5096240724-navigating-the-wispr-flow-app-desktop-ios-and-android)
- [Wispr Flow — Move and dock the Flow Bar](https://docs.wisprflow.ai/articles/1790396454-move-and-dock-the-flow-bar-on-desktop)
- [Wispr Flow — changelog, new Flow Bar](https://roadmap.wisprflow.ai/changelog/pointup2-new-flow-bar-flow-pro)
- [Wispr Flow — features](https://wisprflow.ai/features)
- [Superwhisper — Modes](https://superwhisper.com/docs/modes), [Recording window](https://superwhisper.com/docs/get-started/interface-rec-window), [Choose your model](https://superwhisper.com/docs/get-started/choose-your-model), [Switching modes](https://superwhisper.com/docs/modes/switching-modes)
- [Typeless](https://typeless.com/), [Typeless macOS release notes](https://www.typeless.com/ko/help/release-notes/macos)
- [豆包输入法 Mac 版上线（凤凰科技）](https://tech.ifeng.com/c/8t9fuG5oTwD), [知乎：豆包 vs Typeless](https://www.zhihu.com/tardis/jm/art/2042013121229968287), [知乎：Mac 豆包输入法痛点](https://www.zhihu.com/tardis/jm/art/2056195642201056051), [ddooo 软件站](https://www.ddooo.com/softdown/132509.htm)
- [Apple — Dictate messages and documents on Mac](https://support.apple.com/guide/mac-help/mh40584)
