# Prioritization: first implementation release

Objective (from [04-opportunity-tree](04-opportunity-tree.md)): activated
fast, retained at week 4, trust intact. Scores are team estimates (1–10)
using **ICE** = Impact × Confidence × Ease. Impact leans on the
opportunity scores; Ease reflects the code as it is today.

| Solution | Surface | Impact | Conf. | Ease | ICE | Notes on effort |
|---|---|---:|---:|---:|---:|---|
| Home: checklist + status + value | Hub | 9 | 8 | 7 | **504** | Pure SwiftUI; moves `OnboardingView` logic in; reads `Permissions`, `HostSupervisor` |
| Menu bar icon states + menu (cheat-sheet, start mode, fix row) | Menu bar | 7 | 8 | 8 | **448** | `MenuBarContentView` rework; states exist in `HostSupervisor` |
| Models & services + this-Mac check | Hub | 7 | 7 | 7 | **343** | Ports/states exist; RAM via `ProcessInfo.physicalMemory`, disk via `volumeAvailableCapacityForImportantUsage`; per-process memory is new |
| Floating bar: hold-to-talk + clear states | Floating bar | 9 | 7 | 5 | **315** | `HotkeyMonitor` must report hold vs. tap; session with `vad: {"model": "off"}` on `/v1/listen`; overlay redesign |
| Notifications (ready, download done, model crashed) | Notification | 5 | 7 | 9 | **315** | `UNUserNotificationCenter`; one permission prompt, ask at the right time |
| Answer panel approval card polish | Answer panel | 5 | 7 | 7 | 245 | Allow/Decline exists in `AgentChatView`; restyle + exact action text |
| Privacy receipt page | Hub | 5 | 6 | 8 | 240 | Read-only view of stage routing + toggles |
| Per-app styles list | Hub | 5 | 6 | 6 | 180 | Host already has app-aware styles; needs an override store and API option |
| Mode switch inside the bar | Floating bar | 5 | 4 | 5 | 100 | Unproven vs. modifier chords (experiment S2c/S2d first) |
| Auto-learn dictionary from corrections | Hub + AX | 6 | 5 | 3 | 90 | Reading the field after paste via AX is app-dependent (Task 3) |
| Weekly digest | Notification | 3 | 4 | 7 | 84 | Needs local counters first |

## Top 5, in order

1. **Home** — the first screen decides activation (O1, O3, O7). Highest
   confidence; no host change.
2. **Menu bar icon + menu** — the always-visible surface; makes
   "ready / loading / broken" legible without opening anything (O3, O2).
3. **Models & services with the this-Mac check** — turns the scariest
   step (7 GB on an unknown Mac) into a plan (O1, O6).
4. **Floating bar with hold-to-talk** — the daily surface and Task 2's
   core. Lower ease (hotkey + session changes), highest daily impact.
5. **Notifications** — cheap, and they close the download wait loop.

## Trade-offs

- Floating bar ranks 4th on ICE but is the surface used hundreds of times
  a day; it ships in the same release, after 1–3, because it needs
  hotkey and session work and testing across apps.
- Notifications ride with the menu bar work (same state source).

## Deprioritized, and why

- **Auto-learn dictionary**: high value, but depends on reading other
  apps' fields — belongs with Task 3's AX audit.
- **Mode switch in bar**: wait for the S2c vs. S2d test.
- **Per-app styles UI**: host does it already; a UI is nice, not urgent.
- **Weekly digest**: needs counters and a privacy call first.
