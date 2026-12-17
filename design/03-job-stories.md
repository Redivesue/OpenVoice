# Job stories: OpenVoice for macOS, system-wide

Input to the system UX spec (`04-system-ux.md`). Each story names the
**surface** that serves it best. Surfaces:

- **Menu bar icon** — always there; state at a glance; the quickest menu.
- **Floating bar** — the non-activating capsule at the bottom of the
  screen while you speak (today's card, redesigned).
- **Answer panel** — Agent's floating window; never takes the paste.
- **Hub** — the OpenVoice window (today's 5 tabs, redesigned).
- **Notification** — macOS notification, only for things that finish
  while you look elsewhere.

Prototype: <https://claude.ai/artifact/JEEFhK4mjtK6TM1yDP9gLk>

---

## 1 · First run, nothing installed

### 1.1 Know it will run here before I wait for it
**When** I open OpenVoice for the first time on my Mac, **I want to** see
at once whether this Mac can run it and what it will download, **so I
can** decide to go ahead without finding out 7 GB later. — *Hub · Home*

1. The Hub opens by itself on first launch (the app has no Dock icon).
2. Chip and macOS are shown as met (a DMG that opens proves both).
3. Memory and free disk are checked; the plan adapts (8 GB → speech model
   only first; < needed space → download blocked, with how much to free).
4. The download size and the space it will take are shown before the
   button, not after.
5. "Recheck" re-reads free space without a relaunch.

### 1.2 Grant permissions without getting lost in System Settings
**When** macOS asks for Microphone, Input Monitoring and Accessibility,
**I want to** be walked through one at a time, **so I can** finish
without guessing why the key does nothing. — *Hub · Home checklist*

1. One permission per step, each with one sentence on why.
2. "Drag the icon here" helper appears next to System Settings.
3. Input Monitoring's relaunch is done for me and returns to the step.
4. A green dot per permission, updated within a second of granting.
5. Skippable; the menu bar icon keeps a badge until all three are on.

### 1.3 Not stare at a progress bar
**When** the models download, **I want to** keep going (learn the keys,
close the window), **so I can** use the wait. — *Hub · Home + menu bar
icon + notification*

1. One button downloads the recommended plan.
2. Progress with size and ETA in the Hub and in the menu bar icon.
3. Closing the window doesn't stop or hide the download.
4. A notification "Ready — hold ⌥ to talk" when the speech model loads.
5. Pause / resume; a failed download says why and retries.

### 1.4 Succeed once, right away
**When** the speech model is ready, **I want to** dictate one sentence
into a box and see it appear, **so I can** trust it works everywhere. —
*Hub · Home "Try it"*

1. The box is focused; the key to hold is shown as a key cap.
2. The floating bar appears exactly as it will in other apps.
3. Before models are ready the button explains why it is disabled.
4. After success, Home switches to the daily view.

---

## 2 · Dictating in another app

### 2.1 Talk instead of type, without leaving the app
**When** my cursor is in Slack, Mail or a doc, **I want to** hold a key,
speak, and release, **so I can** get clean text at the cursor without
switching windows. — *Floating bar*

1. Hold ⌥ (or Fn) = push-to-talk; release pastes. Tap = hands-free.
2. The bar shows listening (level), then processing, then a 1-second
   "pasted" check; it never takes focus.
3. Text lands where the cursor was, even if focus moved, or the bar
   offers Copy instead of pasting into the wrong window.
4. Esc cancels; nothing is pasted.
5. Secure fields: nothing is pasted, the bar says so.

### 2.2 Fix the one word it got wrong, once
**When** a name comes out wrong and I correct it, **I want** OpenVoice to
notice, **so I can** never correct it again. — *Floating bar → Hub ·
Dictionary*

1. A correction made in the field right after pasting is detected.
2. After the second time, a suggestion appears in the Hub (not a popup).
3. One click adds it; "heard as" is filled in.

---

## 3 · Translate to send

### 3.1 Speak Chinese, send English, and be sure
**When** I reply to an English thread, **I want to** speak Chinese and get
English at the cursor, **so I can** send it without a translator tab. —
*Floating bar (+ Translate panel when checking)*

1. A translate gesture distinct from dictate (its own key, or a modifier
   while holding).
2. The bar shows source above, translation below, before pasting.
3. Numbers, dates, negations are highlighted when they differ.
4. The side-by-side panel lets me edit the source and re-translate.
5. Target language is one click in the bar's right-click menu.

---

## 4 · Ask and act

### 4.1 Ask without leaving what I'm doing
**When** I have a quick question, **I want to** ask by voice and read the
answer next to my work, **so I can** keep my place. — *Answer panel*

1. The panel floats near the bar, streams the answer, doesn't paste.
2. Follow-ups keep context ("shorter", "in Chinese").
3. Sources from my notes are named under the answer.
4. Copy / Insert at cursor / Read aloud (Labs) under each answer.

### 4.2 Rewrite what I selected
**When** I've selected text, **I want to** say "more formal", **so I can**
replace it in place. — *Answer panel*

1. The panel shows the rewrite with a diff against the selection.
2. "Replace" puts it in place only if the same text is still selected.
3. The selection never leaves this Mac; the panel says so.

### 4.3 Let it do things, but only with my OK
**When** Agent wants to add a reminder or run a Shortcut, **I want to**
approve it, **so I can** trust it. — *Answer panel*

1. A card states the exact action and its target; Allow / Decline.
2. "Yes" / "No" by voice works; speaker labels never approve.
3. Nothing that changes anything runs without the card.

---

## 5 · Glance at status

### 5.1 Know it's ready without opening anything
**When** I'm about to talk, **I want to** see from the menu bar that it's
ready, **so I can** speak without wondering. — *Menu bar icon*

1. Four icon states: ready, listening, loading (with %), needs attention.
2. The menu's first line says the state in words and the next action.
3. The menu shows the four modes with their keys and lets me start one.

---

## 6 · Fix a problem

### 6.1 Get it working again in one click
**When** something stops working, **I want** one sentence on what and
one button to fix it, **so I can** get back to work. — *Menu bar icon →
Hub · Home banner*

1. Every error maps to a plain sentence and a fix (restart, download,
   grant, free space).
2. What still works is said ("dictation works, without clean-up").
3. Logs are one click away but never the first thing shown.

---

## 7 · Personalize

### 7.1 Make it write like me in each app
**When** I dictate in chat vs. email vs. a terminal, **I want** the right
style, **so I can** skip editing. — *Hub · Modes & apps*

1. App-aware style is visible: a list of apps with their style.
2. I can override per app (casual / formal / literal / never paste).

### 7.2 Use my notes
**When** I ask about my projects, **I want** answers from my notes,
**so I can** stop searching. — *Hub · Knowledge*

1. Add folders; see indexing progress and count.
2. Explicit: indexed on this Mac, never changed.

---

## 8 · Manage models and services

### 8.1 See what is running and what it costs
**When** my Mac feels slow or I'm curious, **I want to** see each model
service, its memory and state, **so I can** decide what to keep running.
— *Hub · Models & services*

1. Each service: model, port, runtime, memory, disk, state.
2. Stop / delete a model and see the space freed.
3. Fresh Mac: the same page shows the check and the plan, not red errors.
4. Labs TTS shows its server and a listen test.

---

## 9 · Check privacy

### 9.1 Know what left my Mac
**When** I wonder what OpenVoice sends anywhere, **I want** one page that
answers, **so I can** trust it. — *Hub · Privacy*

1. "Always on this Mac" vs. "only if you turn it on", per stage.
2. Each stage moved to a server shows the server and what it receives.
3. Delete all local data, with what is kept (models) said up front.
