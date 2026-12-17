# Novice walkthroughs: seven rounds on prototype v0.3 → v0.8

Method: play a first-time user, click through the prototype rendered
locally, say out loud what confuses, list the questions, fix the
prototype, then walk it again as a new first-timer.

Persona: **Xiao Zhou**. Writes a lot in Chinese and English, has never
used voice input on a Mac, doesn't know what a "model", "port" or
"Input Monitoring" is. Installed the DMG because a friend said "hold a
key and talk".

Severity: **S1** blocks or misleads; **S2** confuses or slows;
**S3** polish.

## Round 1 · First launch to first sentence

Path: open the window → step 1 permissions → step 2 download → step 3
try → History → Models & services → Modes & keys → the three daily
surfaces.

| # | Where | What Xiao Zhou says | Sev | Fix in v0.4 |
|---|---|---|---|---|
| 1.1 | Home · step 1 | "I clicked once and all three went green. What will macOS ask me? What if I click Don't Allow? Why restart?" | S1 | One row per permission, each with its own button and state (not allowed → allowed; Input Monitoring → "reopen needed" → reopen). Each row says what happens if you refuse. |
| 1.2 | Home · step 2 | "Speech model, text model, 7 GB: what are those? Do I need both? How long? Can I use it meanwhile?" | S1 | Two plain rows: *Speech → turns your voice into text (required)*, *Text → removes "um", translates, answers (recommended)*, with time on typical Wi-Fi and where files go. |
| 1.3 | Home · step 3 | "The button says hold to talk. Hold the mouse or the key? Which Option, left or right?" | S1 | Listen to the real **left ⌥** in the try box; draw where the key is; the mouse button is a labelled fallback. A mic level shows it hears you. |
| 1.4 | Sidebar | "It says *0 steps left to be usable* but it's not done?" and "The orange 3 looks like 3 errors." | S1 | Pill reads "Last step: open Home" when 3/3; setup badge is blue, orange stays for problems. |
| 1.5 | Home · done | "Done… and then? If I close this window, where is it?" | S1 | Done card shows the menu bar icon and the floating bar and says closing the window is fine. |
| 1.6 | History | "Lots of sentences I never said." | S2 | Fresh install shows an empty History, plus the try sentence if there is one. |
| 1.7 | Models & services | "*This Mac has no models yet* — but I just downloaded them." Ports, vLLM and Hugging Face mean nothing to me. | S2 | Title follows state. (Jargon handled in round 2.) |
| 1.8 | Modes & keys | "Hold / Tap / Either wrap onto two lines; I don't get the difference." "I press ⌘ all day, will it fire?" | S2 | Round 2. |
| 1.9 | Answer panel | "What's *Labs*? And it never answered *shorter please*." | S2 | Round 2. |
| 1.10 | Floating bar | "Where will the bar show up? I've never seen it." | S2 | Round 2. |

**Round 1 changes (v0.4-r1):** permissions are now one row each, in
order, with a mock of the macOS prompt and the System Settings switch,
"Don't Allow" leads to an "Open System Settings" path, and Input
Monitoring asks to reopen the app. Download lists the two models in plain
words with an estimated time. The try box answers the real left ⌥ (hold
= push-to-talk, quick tap = hands-free, explained in place), shows where
the key is and a live mic level. The sidebar says "Setting up · step N of
3", the badge is blue, the done card shows the menu bar icon and the
floating bar, and History starts empty.

## Round 2 · Day one after setup

New first-timer, same persona. Path: permissions with a refusal →
download → try with the keyboard → done → Home → Models & services →
Modes & keys → the daily surfaces.

| # | Where | What Xiao Zhou says | Sev | Fix |
|---|---|---|---|---|
| 2.1 | Home (just finished setup) | "I just installed it. How did I already speak 1,240 characters and translate 37 sentences? Whose Slack messages are these?" | S1 | Day-one Home: stats start at zero with what they will mean, Recent holds only the try sentence, and a "next, try it in…" card. |
| 2.2 | Models & services | "Setup said the fast model wasn't generated and notes were off. Now both are *running*?" | S1 | One "new user" flag drives every page, not only the checklist. |
| 2.3 | Models & services | "Ports, Qwen/…, OpenAI-compatible, Hugging Face. I just want to know if it works." | S2 | Simple view by default (what it can do, is it OK, memory use); "Technical details" switch shows the service list. |
| 2.4 | Home · step 1 | "Reopen OpenVoice in the middle? Will I lose my download?" | S2 | Order mic → Accessibility → Input Monitoring (reopen last); say the download keeps going and you come back here. |
| 2.5 | Home · step 1 | Denied the mic: "*Can't hear anything* — did I break it?" | S3 | "No problem: switch it on in System Settings." |
| 2.6 | Home | "Four keys to learn on day one?" | S2 | Learn one key first; the other three are folded under "later". |
| 2.7 | Modes & keys | "Hold / Tap / Either wraps and I don't get it." "Will ⌘C trigger Translate?" | S2 | "Hold to talk / Tap on-off / Both (recommended)" with one line each; note that only ⌘ pressed alone triggers. |
| 2.8 | Answer panel | "What's Labs?" and the follow-up never gets an answer. | S2 | Read aloud only shows with Labs on; the follow-up gets a shorter answer. |
| 2.9 | Floating bar | "I didn't know a bar would appear." | S2 | First time only: a caption under the bar explains it and how to stop. |
| 2.10 | Sidebar | The status pill wraps onto two lines. | S3 | Shorter text. |

**Round 2 changes (v0.4-r2):** a `day1` flag (new-user scenario) now
drives Home, History, stats and model states, not only the checklist.
Day-one Home: honest zero stats, a "try it in your apps" card (⌥ / ⌘ / ⌃
with done marks), the try sentence as the only Recent item, model chips
named by what they do. Models & services opens on a plain list of
abilities (understand speech, tidy and translate, faster text, answer from
notes, read aloud) with status, memory and one action each; a *Technical
details* switch shows ports, model IDs and the service list. Permissions
go mic → Accessibility → Input Monitoring, and the last one says the
download keeps going. The setup sidebar teaches one key; the other three
sit under "later". Modes & keys: "Hold / Tap on-off / Both", a line under
each choice and under each key ("only ⌘ on its own counts; ⌘C still
works"). Answer panel: no Labs button, the follow-up is answered. The
floating bar explains itself the first time.

## Round 3 · Small Mac, bad day

New first-timer on an **M1 with 8 GB and 3 GB free**, then the same app
on a day when the text model crashes. Path: blocked download → free space
→ recheck → download → Home → problem state → menu bar.

| # | Where | What Xiao Zhou says | Sev | Fix |
|---|---|---|---|---|
| 3.1 | Home (8 GB plan, no text model) | "It says speech *and text* models are running and tells me to try Translate. I pressed ⌘ and nothing came out." | S1 | Home tells the truth per Mac: dictation works (without tidying), Translate/Ask/Summary say "needs the text model" with an install button; the next-steps card swaps them for "install the text model when you're ready". |
| 3.2 | Home · step 2 | "Downloading 4.7 GB needs 6.8 GB free?" | S2 | Need = download + 1 GB headroom, said in those words; the optional fast model checks space when you make it. |
| 3.3 | Home · problem | "*View log*? I can't read logs. And if restarting doesn't help?" | S2 | "Restart" stays first; second is "Copy a problem report" (made locally, you choose where to paste it); after a failed restart: "Download the text model again". |
| 3.4 | Done card / menu bar | "My MacBook has a notch and too many icons. I can't see the OpenVoice icon." | S2 | Done card and menu-bar help: "Can't see the icon? Open OpenVoice again from Launchpad or Spotlight: this window comes back." Optional resting pill on the floating bar. |
| 3.5 | Anywhere | "In Terminal the key does nothing, no bar, no error." | S2 | Menu bar state *Hotkeys blocked*: names the app that turned on Secure Keyboard Entry and says the keys come back when you leave it. |
| 3.6 | Home sidebar card | The "left ⌥" key cap wraps onto two lines. | S3 | Key cap doesn't wrap. |

**Round 3 changes (v0.4-r3):** a `noLlm` state (8 GB plan, text model not
installed) makes Home, the mode cards, the stats and the next-steps card
say what really works, with "Install the text model (2.3 GB)" in place.
Disk need is download + 1 GB. The problem banner offers "Copy a problem
report" and, after a restart that doesn't help, "Download the text model
again". The done card and the menu bar artboard say how to get the window
back when the icon is hidden by the notch. The menu bar has a fifth
state, *Hotkeys blocked* (Secure Keyboard Entry), where modes start by
click. Key caps don't wrap; mode cards are wider so the three trigger
choices fit.

## Round 4 · Week two: make it mine

Xiao Zhou has used OpenVoice for a week (scenario *Ready*, M2 Pro
16 GB). Today's errands: a colleague's name keeps coming out wrong, they
want *Ask* to answer from their notes, the boss asks whether recordings
leave the laptop, the disk is nearly full, and they need yesterday's
translation again.

| # | Where | What Xiao Zhou says | Sev | Fix |
|---|---|---|---|---|
| 4.1 | Dictionary | "I typed 王小蒙 and pressed Add. Nothing happened. Did it save?" Same for the suggestion's Add and for phrases. | S1 | Add works (button and Return), the new word shows on top with a *New* tag and "no mishearings yet", and a line confirms it. Every word and phrase can be deleted. |
| 4.2 | Dictionary | "It suggests adding WorkSwarm, which is already in the list." | S2 | The suggestion is a word that isn't there (改过 3 次：王晓萌 → 王小蒙); adding it moves it into the list with the mishearing attached. |
| 4.3 | Dictionary | "*You corrected it 3 times*: are you watching me type?" | S1 | "How do you know?" explains: once, within 10 s after a paste, on this Mac, never in password fields. A Privacy switch, *Learn new words from my edits*, turns it off (and hides suggestions). |
| 4.4 | Dictionary | "*Spoken phrases*? And *[your email address]* looks broken." | S3 | Renamed *Shortcut phrases*: "say 签名, get your full sign-off". Real-looking examples. |
| 4.5 | Knowledge & tools | "I turned notes on. Now what? How do I ask? It's still indexing; can I use it?" | S2 | A try line under the folders: "hold left ⌃ and ask: 上周的 PRD 里定的发布日期是哪天？", plus "parts already indexed work now". When off, says what turning it on will do (index, or download 1.2 GB first). |
| 4.6 | Knowledge & tools | "*My own MCP server, mcpServers format*: is that for me?" "What does *asks you first* look like?" | S2 | *Connect more apps (advanced)*: says who it's for and that skipping is fine. *Mac actions* shows the question it will ask before adding a reminder. |
| 4.7 | Privacy | "My boss asks if our audio goes anywhere. The page says it doesn't, but can I show proof?" | S2 | A receipt at the top: *0 times in the past 7 days*, with voice/text, cloud models and web lookups listed, and "Copy this statement". Day one says "since install". |
| 4.8 | Privacy | "*The stage you moved to the cloud*: which stage? I never did that." | S2 | Says plainly: cloud models, none used. |
| 4.9 | Privacy / History | Turned *Save history* off "to see what it does" and 200 entries were gone, no warning. | S1 | Turning it off asks first, with the count: *Keep history* / *Turn off and delete*. |
| 4.10 | Privacy | "*Delete all local data*… what exactly? My models? My notes files?" | S2 | Confirmation lists what goes (with counts) and what stays (models, your note files). |
| 4.11 | Models & services | "The download screen said I could delete models here. Where? How much disk do they use?" | S2 | Simple view shows memory **and disk** per ability and in total; optional ones (fast speech, notes) have *Delete…* with what you lose and how to get it back. Required ones don't. |
| 4.12 | General | "How do I uninstall? If I drag it to the Bin, do the 10 GB stay?" | S2 | *Uninstall…* says dragging the app leaves the models behind, and does it all after a confirmation. *View log* became *Copy problem report* (as in round 3). |
| 4.13 | History | "Search does nothing. Copy gives no feedback. Delete has no undo." | S2 | Search filters by words, translation or app (with *Clear* and a "nothing found" line); Copy says *Copied ✓*; Delete shows *Deleted 1 · Undo*. |

Regression found while fixing: the new dictionary data and the privacy
receipt showed a week of fake activity on day one, the same mistake as
2.1. Day one now shows an empty dictionary with a line on how it will
fill up, and the receipt says "since install".

**Round 4 changes (v0.5):** the dictionary, history, privacy and
uninstall controls all do something and confirm it; anything that
deletes asks first and says what stays; learning from edits is explained
where it shows up and can be turned off; the privacy page leads with a
receipt someone can show their boss.

## Round 5 · A busy day in other apps

Two weeks in. Xiao Zhou never opens the control panel today: they
dictate in Slack, write an email, ask and rewrite with ⌃, approve a
reminder, and sit through a meeting. This round walks the floating bar,
the menu bar and the answer panel.

| # | Where | What Xiao Zhou says | Sev | Fix |
|---|---|---|---|---|
| 5.1 | Floating bar | "I clicked the desktop, held ⌥, talked. Where did my sentence go?" | S1 | No text field: nothing is pasted, the bar says "no text field here, copied to the clipboard; press ⌘V in any field. It's in History too." While listening, a chip shows where the text will go (*→ Slack* / *→ clipboard*). |
| 5.2 | Floating bar | "Halfway through I clicked Finder. Did it paste into Finder?" | S1 | If the focused app changed while you talked, it doesn't paste: "You switched to Finder, so nothing was pasted. Copied: go back to Slack and press ⌘V." |
| 5.3 | Floating bar | "The bars aren't moving. Is it even listening?" (AirPods connected, mic silent) | S2 | After about 2 s of silence the hint names the mic: "Heard nothing · mic: AirPods Pro · right-click the bar to change". On release: "heard nothing, nothing pasted". |
| 5.4 | Floating bar | "I said the wrong thing and it's already pasted." | S2 | The pasted state says "Pasted into Slack · said it wrong? ⌘Z undoes it" and stays 2.6 s instead of 1.6 s. |
| 5.5 | Floating bar | "It says *press Esc to cancel*. What happens to what I said?" | S2 | Esc works in the prototype and says "Cancelled, nothing pasted, not saved to History." |
| 5.6 | Floating bar / Modes | "I ⌥-dragged a file to copy it and it started listening." | S2 | Rule stated where the key is explained: ⌥ with a click, a drag or another key doesn't count. (Needs HotkeyMonitor to drop presses that overlap mouse events; see Still open.) |
| 5.7 | Answer panel | "*Insert at cursor*: which cursor? I clicked it and nothing happened. *Clear* does nothing either." | S2 | Insert says where ("into the Mail draft you came from") and the text appears there; Copy says *Copied ✓*; Clear empties the panel and says how to start again. |
| 5.8 | Answer panel | "It replaced my sentence and I liked the old one better." | S2 | After replacing: *↶ Put the original back*. |
| 5.9 | Answer panel | "*Allow*: just this once, or forever?" "My colleague said 好 next to me; does that count?" "What's create_reminder?" | S1 | The button names the action (*Add reminder*); it is click only, every time. Return and a spoken 好 don't count. The tool id becomes "from Mac actions (switch in Knowledge & tools)". |
| 5.10 | Menu bar | "I paused hotkeys for a meeting. Are they still paused? How do I turn them back on?" | S2 | New *Paused* state: grey icon, "Hotkeys paused · 52 min left", *Resume now*; the menu item flips to *Resume hotkeys*; modes still start by click. |
| 5.11 | Menu bar | Clicked a recent item: "Did it copy?" | S3 | Shows *Copied ✓*. |

Found while fixing: the first version of 5.9 offered "Return = Add".
A Return typed in Mail could then approve an action, so approval is
click-only; only Esc (decline) has a key.

**Round 5 changes (v0.6):** the floating bar has three new outcomes
(no text field, switched app, no sound), each saying where the words
went; Esc and ⌘Z are part of the bar's language; the answer panel's
buttons work, say where they act, and can be undone; approval names the
action and needs a click; the menu bar has a *Paused* state.

## Round 6 · Back after a month

Xiao Zhou is back from a month off (scenario *Ready*). They have
forgotten the keys, a friend says there's a new version, a client wants
Japanese, they try Summary for the first time, flip the Labs switch out
of curiosity, try to show the app in English to a colleague, and a
teammate says "just point the text model at our company's cloud".

| # | Where | What Xiao Zhou says | Sev | Fix |
|---|---|---|---|---|
| 6.1 | Sidebar | "Which key was Translate again?" The sidebar card only shows ⌥. | S3 | After day one the card becomes *Key cheat sheet* with all four keys and the current target language. |
| 6.2 | Anywhere | "Which version do I have? How do I update? Will it download 7 GB again?" | S2 | General shows the version and, when there is one, the new version with what it fixes, its size, and "models aren't downloaded again; dictionary, history and settings stay; it won't restart while you're talking". *Update and reopen* shows progress. Home has one quiet line linking there. |
| 6.3 | Modes · Translate | "*Translate to English ▾* does nothing. My client needs Japanese." | S2 | The button opens a language list; picking one changes the mode's name, description, the Home stat and the cheat sheet ("说中文，粘贴日文"). "Speak any language; it pastes in the one chosen here." |
| 6.4 | Modes · Summary | "If I stop to think, does it end? Where do my original words go? *Bullet points ▾* does nothing." | S2 | The description answers both (pausing doesn't end it, only right ⌥ again; the original is kept in History so you can redo the summary), and the output form is a working *Paragraph / Bullet points* switch. |
| 6.5 | General · Labs | Switched *Read answers aloud* on: "Nothing happened. What's vLLM-Omni?" | S2 | Turning it on opens a setup box: you need another computer with an NVIDIA GPU, this Mac can't run it; if you don't have one, switch it off and nothing breaks. Address field, *Test connection*, *Not now*. Until connected it says *Not connected*, and the Models page doesn't count it as on. |
| 6.6 | General | Picked *English*: "Nothing changed." | S3 | *Follow system / 中文 / English*, with "takes effect next time you open this window; the menu bar and floating bar switch too". |
| 6.7 | Models · where each stage runs | "*Change…* does nothing. If I point the text model at our cloud, what leaves my Mac?" | S1 | *Change…* offers *This Mac (recommended) / My own server / Cloud model*. Choosing a remote one shows address and key fields and says exactly what leaves (for the text model: the text of what you said), that only this stage does, and that Privacy logs each time. After confirming, the sidebar says "1 item not on this Mac", Home's status line and the Privacy page say which stage is remote. Switching back restores all three. |
| 6.8 | Home · Recent | Copy gives no feedback. | S3 | *Copied ✓*. |
| 6.9 | General · Permissions | All three rows say "undefined". | S2 | Bug from v0.4: the rows now show the same state as setup (*Allowed*). |

**Round 6 changes (v0.7):** version and update flow; a working
translate-language picker and summary form; Labs read-aloud asks for
its server instead of silently doing nothing; per-stage cloud choice
with consent that every page follows; keys cheat sheet; and a
permissions bug fixed.

## Round 7 · Dark at night, and a colleague who doesn't read Chinese

Asked for by the product owner: dark mode and more interface languages.
Two people walk it. Xiao Zhou opens the control panel at 11 pm with
macOS in Dark mode. Alex, an English-speaking colleague, installs
OpenVoice on a Mac set to English; later a German teammate and a
Japanese teammate try it too.

| # | Where | Who / what they say | Sev | Fix |
|---|---|---|---|---|
| 7.1 | Whole control panel | Xiao Zhou: "Everything else on my Mac is dark and this window is a white flash." | S2 | The panel follows the system appearance by default. General › *Appearance & language* offers *System / Light / Dark*. Colours are theme tokens with a light and a dark value, not fixed hex values. |
| 7.2 | Dark mode, all pages | First dark pass: page titles and numbers invisible (they inherited a dark text colour), red *Delete* buttons 3.2:1, blue key cap 3.3:1, the white ✓ on setup steps 2.7:1, the orange nav badge 2.3:1. | S2 | Root text colour is themed; separate tokens for danger fill, accent text, success fill and warning fill, so a colour used both as text and as a button fill gets the right value for each. A contrast scan of every page, in all three scenarios and with every confirmation open, now finds no text under 3.5:1 in either theme (only the dimmed decorative keys in the keyboard drawing, 3.3:1, on purpose). |
| 7.3 | General | Alex: "I can't read any of this. The language switch says 中文 / English, and English does nothing." | S1 | Ten interface languages (简体中文, 繁體中文, English, 日本語, 한국어, Español, Français, Deutsch, Português, Русский). Default follows the macOS language, so Alex sees English from the first launch. Changing it applies at once, menu bar and floating bar included. Each language is written in its own script, so someone who can't read the current one can still find theirs, and the switch sits in the same place in every language. |
| 7.4 | General / Modes | Xiao Zhou: "Interface language, the language I speak, translate to: three *languages* in two pages. Which one makes it understand Cantonese?" | S2 | One *Appearance & language* card with all three, each with one line: interface (menus and buttons), spoken (detected automatically; pin it if you always use one: 中文 / English / 粵語), translate to (what ⌘ pastes, changed in Modes). |
| 7.5 | Floating bar | Xiao Zhou: "On my dark desktop the bar melts into the background." | S3 | A thin light edge around the bar. |

The prototype translates the navigation, page titles and the language
card only, and says so in the card in every non-Chinese language; the
rest of the text stays Chinese. German labels were checked for length in
the sidebar and on buttons.

**Round 7 changes (v0.8):** theme tokens and a dark theme for the
control panel; *Appearance & language* in General with appearance,
ten interface languages, spoken language and translate target; Canvas
tweaks *System appearance* and *System language* to try it.

## After review (v0.9)

The RFC review (#269) checked the design against upstream `dev@5d8b5f0`:

- **Approval:** 5.9 made approval click-only. That contradicts D-009, which lets the user click or say yes or
  no (60 s timeout is no, any negation wins). The prototype now follows D-009; Allow is not a default button, so a
  stray Return still doesn't approve.
- **Languages:** 7.3's ten languages are a direction, not V1. V1 ships English and Chinese from a String Catalog;
  the prototype now offers only those and falls back to English for other system languages. 7.4's 粵語 option is
  gone: the spoken-language list comes from `/v1/capabilities` (auto, English, Chinese today).
- **Already shipped upstream:** hold-to-talk (#183), custom hotkeys (#208), version in About (#218).

## What the seven rounds taught

1. **The prototype lied more than the design did.** Most S1s were
   states that didn't follow each other (fake history on day one, "both
   models running" on a Mac that had one). Implementation should keep
   one state source for "what is installed and working" and derive every
   sentence from it ([06-system-ux.md §2](06-system-ux.md)).
2. **First-timers need the physical key, not the concept.** "Left ⌥,
   second key left of the space bar" did more than any description of
   hold vs. tap. Explaining the tap *when it happens* beat explaining
   it up front.
3. **Jargon is fine one click away.** The Models page works for both
   audiences once the default view names abilities and the technical
   view is a switch.
4. **Every failure needs a second step.** "Restart" alone leaves the
   user stuck when it doesn't work; the escalation (report, re-download)
   must be designed, not left to the log.
5. **A button that does nothing is worse than no button.** Round 4's
   S1s were dead controls and silent deletions. Each control in the
   real app needs three things: it acts, it says what it did, and if it
   destroys something it asks first and offers undo where it can.
6. **Always say where the words went.** Away from the control panel the
   one question is "where did my text go?". Every outcome of the
   floating bar names a place: pasted into an app, copied, or nothing,
   and why.
7. **Every choice that sends data away must change every page that
   promised it wouldn't.** Moving one stage to the cloud touched the
   sidebar, Home, Privacy and Models. In the real app these must read
   the same per-stage setting, or the privacy promise silently breaks.
8. **Theme and language are foundations, not features.** Adding dark
   mode afterwards meant rewriting 54 hard-coded colours and still
   finding five contrast bugs; every Chinese string is hard-coded too.
   The SwiftUI work should start with semantic colours (or asset-catalog
   colours with dark variants) and a String Catalog, and run a contrast
   check per theme.

## Still open

- Real macOS behaviour to verify in the app: whether Input Monitoring
  really needs a relaunch on macOS 15/26, whether
  `IsSecureEventInputEnabled()` can name the app, and how the menu bar
  extra behaves behind the notch.
- Problem report: what goes in it (host log tail, `/v1/health`, versions;
  no transcripts) needs a privacy review.
- *Learn from my edits* needs the Accessibility field read after paste
  (Task 3); check it skips secure fields and works in Electron apps
  before showing any suggestion.
- The privacy receipt needs the host to log every outbound connection
  (web lookups, any cloud stage) locally; it doesn't today.
- In-app uninstall: removing models and data is easy; moving the app
  itself to the Bin from inside needs a helper or a Finder handoff.
- Switched-app and no-field detection: compare the focused element at
  key-down and at paste time (Accessibility); check what counts as "no
  field" in Electron and web apps.
- ⌥ with a mouse click or drag must not start listening: HotkeyMonitor
  has to watch mouse events too, not only modifier flags.
- Silent-mic hint: pick the threshold (about 2 s below the noise floor)
  so it doesn't fire while someone is thinking.
- Summary: is there a length limit, and what happens at it? Does the
  original transcript really stay in History today?
- Translate: confirm the source language is auto-detected for every
  target language, and which 35 targets the host supports.
- Updates: how the app updates today (DMG only?) and whether an in-app
  updater is planned; the copy assumes models survive an update.
- Languages: which interface languages ship first, and who translates
  and reviews them; the spoken-language options must match what
  Qwen3-ASR actually recognises (Cantonese included?).
- Dark mode for the menu bar popover and the answer panel comes from
  system materials in SwiftUI; check them with the real app, and check
  Increase Contrast and larger text too.
- Run the same script with six real first-timers (see
  [04-opportunity-tree.md](04-opportunity-tree.md) experiments).

Preview locally without claude.ai: the prototype was walked through with
a small stand-in for the canvas runtime (`support.js`, kept out of the
repo) served from the prototype folder.
