# Opportunity solution tree: OpenVoice for macOS

Built from [01-journey-map](01-journey-map.md),
[02-competitive-surfaces](02-competitive-surfaces.md) and
[03-job-stories](03-job-stories.md). No interview data yet: every
Importance / Satisfaction score below is a **team estimate**, to replace
with numbers from the first-run tests.

## Desired outcome

**Activated and retained, with trust.** A new user pastes a first
sentence within 5 minutes of the models being ready, and ≥ 40 % of
activated users still dictate in week 4 — without a single "does this
send my voice anywhere?" doubt left unanswered.

## Opportunities (scored)

Opportunity score = Importance × (1 − Satisfaction), 0–1.

| # | Opportunity (user's words) | Imp. | Sat. | Score |
|---|---|---:|---:|---:|
| O1 | "I can't tell if it will work on my Mac or what it will install." | 0.8 | 0.2 | **0.64** |
| O3 | "When it stops working I don't know why or how to fix it." | 0.8 | 0.2 | **0.64** |
| O2 | "I don't know which key does what, or tap vs. hold." | 0.9 | 0.3 | **0.63** |
| O7 | "I forget it's there / I don't see what it does for me." | 0.6 | 0.2 | 0.48 |
| O5 | "I fix the same names again and again." | 0.6 | 0.3 | 0.42 |
| O8 | "I can't check a translation before it's sent." | 0.6 | 0.4 | 0.36 |
| O4 | "While I talk I can't tell what's happening." | 0.7 | 0.5 | 0.35 |
| O6 | "I can't tell what leaves my Mac." | 0.7 | 0.5 | 0.35 |

Focus: **O1, O3, O2**, then O7.

## Tree

```
Outcome: activated fast · retained at week 4 · trust intact
│
├─ O1 Will it work here / what will it install?            (0.64)
│   ├─ S1a This-Mac check + adaptive plan on Home           → Hub · Home        ★ v0.2
│   ├─ S1b Same check at top of Models & services           → Hub · Models      ★ v0.2
│   ├─ S1c Requirements + size on the download page / DMG   → website (out of scope)
│   └─ S1d Download progress in the menu bar + notification → Menu bar · Notif. ★ v0.3
│
├─ O3 Broken, why, how to fix?                              (0.64)
│   ├─ S3a Status sentence + one fix button (banner)        → Hub · Home        ★ v0.1
│   ├─ S3b Menu bar icon "needs attention" state + fix row  → Menu bar          ★ v0.3
│   ├─ S3c Floating bar explains a no-op key press          → Floating bar      ★ v0.3
│   └─ S3d Self-heal: auto-restart a crashed model, then tell → Notification     (later)
│
├─ O2 Which key, tap or hold?                               (0.63)
│   ├─ S2a Hold = talk, tap = hands-free on the same key    → Floating bar      ★ v0.3
│   ├─ S2b Key cheat-sheet in the menu bar menu             → Menu bar          ★ v0.3
│   ├─ S2c One primary key; other modes as modifiers while
│   │      holding (⌥ = dictate, ⌥+⇧ = translate…)          → Hub · Speaking    (test vs. S2d)
│   └─ S2d Mode switch inside the floating bar              → Floating bar      ★ v0.3
│
├─ O7 Forget it / don't see value                           (0.48)
│   ├─ S7a Home leads with today's value (words, time saved) → Hub · Home       ★ v0.1
│   ├─ S7b Weekly notification digest (opt-in)              → Notification      (later)
│   └─ S7c Resting floating bar, docked & tiny (optional)   → Floating bar      ★ v0.3
│
├─ O5 Same names again                                      (0.42)
│   ├─ S5a Learn from corrections → suggestion card         → Hub · Dictionary  ★ v0.1
│   └─ S5b Pull names from notes automatically              → Hub · Knowledge   (exists in host)
│
├─ O8 Check translation first                               (0.36)
│   ├─ S8a Two-line floating bar: source over translation   → Floating bar      ★ v0.3
│   └─ S8b Highlight numbers / negations that differ        → Floating bar      (later)
│
├─ O4 What's happening while I talk                         (0.35)
│   └─ S4a Three bar states + level meter + "pasted" check  → Floating bar      ★ v0.3
│
└─ O6 What leaves my Mac                                    (0.35)
    ├─ S6a Where-it-runs badge on every stage               → Hub · Models      ★ v0.2
    └─ S6b Privacy page as a receipt                        → Hub · Privacy     ★ v0.1
```

## Experiments for the top branches

| Solution | Hypothesis | Method | Metric | Pass |
|---|---|---|---|---|
| S1a | Seeing the check + plan before downloading cuts abandon at the download step | 6 moderated first runs, half with the check hidden | Started the download | ≥ 5/6 with check vs. ≤ 4/6 without |
| S2a | Hold-to-talk on the same key is learned without reading | Prototype test: "put this sentence in Notes" with no instructions | Did it on 1st try | ≥ 4/6 |
| S2c vs S2d | Modifier chords beat an in-bar switch for translate | Two prototypes, same 6 people, counterbalanced | Time to send an English reply; errors | Faster with ≤ 1 wrong mode |
| S3b | Users find the fix from the menu bar without the Hub | Break the text model, ask them to translate | Fixed within 60 s | ≥ 5/6 |
| S7a | Value on Home increases day-7 return | Local counters, opt-in beta, 2 cohorts | Days active in week 1 | +1 day median |

## Picked for prototype v0.3

1. **Floating bar** (S2a, S2d, S3c, S4a, S7c, S8a): resting, listening
   (hold / hands-free), processing, pasted, translate two-line, error.
2. **Menu bar icon + menu** (S1d, S2b, S3b): four states, cheat-sheet,
   start-a-mode, fix row.
3. **Answer panel** (job 4.x): streaming answer, rewrite with Replace,
   approval card for an action.
4. **Notification** (S1d): "Ready — hold ⌥ to talk".
5. **Hub**: keep v0.2, with sections renamed per the spec.
