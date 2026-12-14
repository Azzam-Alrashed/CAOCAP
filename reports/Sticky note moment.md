<!-- Research run 2026-12-14: 5 parallel researchers, a critic, a synthesis. Fact-checked the same day: 39 claims checked by 6 independent checkers plus a skeptic re-check, and against our own build of the Note. Corrections are applied in place; see section 9. -->
# Research: the "add a sticky note" moment in CAOCAP

## 1. Summary

The apps people love share one pattern. You tap once, the note appears somewhere useful, you can write on it straight away, and making the next note is even faster. FigJam and tldraw put the next note beside the last one. Freeform starts typing only when a keyboard is attached. Miro's Tab key makes the next note. CAOCAP can match this and go further in two areas no rival does well: **Arabic notes that work properly** (Miro has no native right-to-left support, requested since 2023) and **Apple Pencil Pro** (FigJam lists no Pencil Pro support; a user request is unanswered). PaperKit limits what we can do. It has **no shadows, no shrink-to-fit text, and no way for us to start typing on a note.** Its auto-size option fits the note to the text both ways, so it shrinks short notes too (we hit this in our build). Choosing where a note lands may also cost us undo and selection, which PaperKit gives us for free today. So before we polish anything, a small test on the iPad should come first.

## 2. How the best apps do it

| | **FigJam** | **Miro** | **Freeform** | **tldraw / others** |
|---|---|---|---|---|
| **Create** | Click the toolbar stack or press S, then click to place it. On iPad, tapping the tool adds it ready to edit | Press N, then click the board | Tap the Sticky Note button | tldraw: press N, then click. Microsoft Whiteboard: drag the note out |
| **Where it lands** | Where you click. Notes made from quick actions go to the screen centre | Where you click | Not documented | tldraw: where you click. It snaps beside a note only if you click within about 10 px of a free slot |
| **Right after** | iPad: opens ready to type | Pencil: no keyboard, handwriting is turned into text | Double-tap to type. You can type at once only if a keyboard is attached | Opens ready to type |
| **Look** | 240 × 240, grows taller with text, 10 light colours, author name at the bottom (can be hidden) | 199 × 228 (height includes the shadow), light yellow (#FFF9B1 per users), text centred, auto font size | Square, Stickies yellow, drop shadow, about 7 colours (third-party source; check on a device) | 200 × 200, 22 px text. It shrinks (to 14 px) only when one word is too wide; otherwise the note grows taller. Each note's shadow is slightly different |
| **Many notes** | ⌘Return makes a note to the right. The last colour used becomes the default | Tab (or ⌘D) makes the next note while typing | ⌥-Arrow duplicates in a direction (Mac documented; likely on iPad) | Tab / Shift-Tab go right / left (**left first in Arabic**), with a 10 px gap |

## 3. The moment, step by step (CAOCAP)

Each step is marked **Feasible** (we can build it), **Test** (we need a device test first) or **Not possible** (PaperKit can't do it).

**① Tap the Note in Apple's palette**
- Press-in to about 94% size when the finger or Pencil touches. Then the existing ruler-like rise and fall: about 0.3 s, a barely bouncy spring (bounce 0.15). **Feasible** (the throwaway test already does this).
- The pen does not change. **Feasible** (works in the throwaway test).
- The note icon takes on the last colour used, so the next note visibly "comes out" of the bar. **Feasible**.
- Long-press to choose a colour, or drag a note out of the bar. **Not possible** without deeper hacks.

**② Feedback**
- Haptic: one short, soft tap, only when the tap came from the Pencil. **Test**. A finger tap gets no buzz: the iPad itself has no haptic engine. Apple lists iPad haptics only through Apple Pencil Pro, some trackpads on certain iPad models, and game controllers.
- Sound: off by default. **Feasible**.
- Haptic when a dragged note snaps to a neighbour: **Not possible**, because PaperKit owns dragging.

**③ Where the note lands**
- **First note:** the centre of what you can see (not the centre of the page), snapped to the 24-pt dot grid. **Test**.
- **Next taps:** beside the previous note, toward the **left** (Arabic reading direction), with a 24-pt gap (one grid dot). If that spot is taken, the next free slot. This replaces today's pile-up. **Test**.
- **From a Pencil squeeze:** near the Pencil tip. Apple says Pencil actions should not affect "other parts of the screen". **Test**.
- **Catch:** today PaperKit picks the spot. Its insert path (the one we use) takes no position. Placing a note at a spot we choose goes through a different path (`insertNewShape(frame:)` or editing the board directly), and Apple doesn't say whether that keeps PaperKit's free undo and auto-selection. That is the first test.

**④ The note's look**
- 240 × 240 pt, which is 10 grid dots. **Built as a fixed square.** ~~It grows downward as text is added.~~ Corrected: PaperKit's auto-size fits the note to its text both ways, so a short note collapses to one line. A note that only grows (never smaller than 240) needs our own sizing: measure the text and set the height. **Feasible, not built.**
- Corner about 12 pt. **Feasible**. PaperKit probably scales the corner with the note's size (likely from its API, not documented), so **test** resizing before relying on it.
- Default colour warm yellow **#FFE299**, about 7 colours in total. **Feasible**.
- Text near-black **#1D1D1F**, always set on purpose. On yellow that gives 13:1 contrast; the minimum is 4.5:1. **Feasible**.
- Grey hint text (#8E8E93) fails contrast at 1.8–3:1, so use a darker tone.
- Text 22 pt (tldraw 22; FigJam Medium 24 is reported by users, not documented). **Built** (22 pt semibold, centred).
- Drop shadow, paper curl, a "lift" on landing: **Not possible**. PaperKit has no shadow.
- Shrinking the text to fit: **Not possible** cleanly; the text would visibly jump. Grow-downward only for v1.

**⑤ Arrival**
- The note itself can't be animated. A short glow or settle drawn on top (about 300 ms, inside NN/g's 100–500 ms range; no bounce above 0.15) that then fades away: **Test**.
- With Reduce Motion on: a 200 ms fade plus highlight, still showing "added" (Apple's rule). **Feasible** for our own animations.

**⑥ Write**
- The new note is selected. **Confirmed** in our build.
- Freeform's model as the realistic target: with a keyboard, type at once; otherwise double-tap. **Test**.
- Opening the keyboard ourselves: **Not possible**.
- Scribble (Pencil handwriting) straight into the note, in Arabic: **Test**. Arabic Scribble likely exists.

**⑦ Next note and the rest**
- ⌘-based "New Note" shortcut. **Feasible**. Single letters such as S or N type Arabic letters on an Arabic keyboard, so they are out as the main shortcut.
- ⌘Return / Tab for "note beside this one". **Test**.
- ⌥-Arrow to duplicate in a direction. **Test**.
- One tap = one undo step. **Confirmed** in our build (simulator).
- VoiceOver announces "تمت إضافة ملاحظة" ("Note added"). **Feasible**.
- VoiceOver actions on the note itself (duplicate, recolour): **Not possible** per note, but **feasible** as canvas actions that act on the selected note.

## 4. Options

**A. Calm Apple** (Freeform-like)
```
[palette: ✎ ✎ ▭ 🟨]   →   note fades in at centre, flat yellow
```
- **Pros:** least risk, feels native, no surprises.
- **Cons:** pile-ups stay, no personality, the same as Freeform.
- **Effort:** low (days).

**B. Playful FigJam** (speed and flow)
```
 🟨 ← 🟨 ← 🟨      notes line up leftward, ⌘Return / Tab = next
```
- Adds smart placement beside the last note, ⌘ shortcuts, colour memory and grid snap.
- **Pros:** brainstorming feels fast, no pile-ups.
- **Cons:** depends on placement tests; we may have to rebuild undo and selection ourselves.
- **Effort:** medium (1–2 weeks).

**C. CAOCAP Peek** (B plus our own touch)
```
 palette:  🟨 leans out, already in your last colour
 tap → bar icon "pops" → soft glow ring on the canvas → note settles
 Pencil squeeze → note drops near the tip, small buzz in the Pencil
```
- Adds colour-matched palette icon, a short space-glow on landing (a temporary overlay), squeeze-to-place, and small colour tweaks for the space theme.
- **Pros:** Apple-native feel plus our own character; Pencil Pro is a real edge over FigJam.
- **Cons:** the most unknowns (squeeze palette, overlay, Pencil haptic); more to maintain.
- **Effort:** medium–high (2–3 weeks, built in layers).

## 5. Recommendation and decisions

**Recommendation:** go for **C, built in layers**. Run the device test first, then build B's placement and shortcuts, then add the Peek touches one by one. Every layer can ship on its own.

Decisions for you:
1. Note size: **240 pt** (10 dots, FigJam) or **200 pt** (tldraw, more compact)?
2. Colours: about 7 calm colours (Freeform) or about 10 (FigJam)? Should some be tinted toward the space theme?
3. Repeated taps: line up **beside** (leftward), or **centre each time** and step diagonally?
4. Are you OK leaving PaperKit's default look (custom colour, corner, Arabic text), given it stays one real PaperKit object?
5. Should a Pencil squeeze be able to drop a note near the tip?

## 5b. One more finding: an official button slot

Apple's palette has **one official "do something" button slot** (since iOS 18). Apple's own example uses it to place a signature. A button there:
- does **not** select a tool, so the pen never moves; and
- needs **no hack**, so iOS updates won't break it.

The catch: there is only **one** slot, and it looks like a standard system button, not a leaning, colourful "Peek" object. So it could hold **Note** (the most-used tool) safely, while Shape, Text and Line keep the fragile hook. Or it could be a fallback if the hook ever breaks.

Decision 6 for you: put the Note in the official slot (safe, plainer look) or keep the Peek look with the hook (prettier, can break)?

## 6. Arabic-first notes

- **Direction:** every note starts right-to-left with "natural" alignment. Apple's rule: one or two lines follow the interface direction; three or more lines follow their own language. Detect direction per paragraph by its first strong letter, as tldraw does (Excalidraw checks the whole text block at once). FigJam right-aligns automatically when you type Arabic.
- **Font:** SF Arabic, the system font, with 9 weights. Give it a bit more line spacing, and check that diacritics don't clip at the top and bottom. Whether a custom Arabic font survives saving and reopening is **untested**.
- **Next note goes left**, like tldraw in right-to-left. ⌘ shortcuts and arrows mirror automatically.
- **The note icon is not flipped.** It shows a real-world object.
- **VoiceOver name** of the palette item: "ملاحظة لاصقة" (Sticky note). Keep it equal to the item's name, or the tap hook silently breaks.
- **Lesson from tldraw:** its exports cut off Arabic text. Test sharing and export early.
- **The gap is real:** Miro has no native right-to-left support, tldraw has an open bug cutting off Arabic in exports, and Excalidraw has open right-to-left (Hebrew) bugs.

## 7. Risks and unknowns to test first

One small device test before any polish:
1. Does a position we choose survive PaperKit's own insert? If not, does placing it ourselves keep undo and selection?
2. ~~Is one tap exactly one undo step?~~ **Answered: yes** (simulator).
3. ~~Is the new note selected?~~ **Answered: yes.** Still open: does a hardware keyboard start typing? Does Scribble (Arabic too) write into it? Does typed text keep our style?
4. In dark mode, does the text stay dark on yellow? Does the fill change colour?
5. Does our Note item show up in the Pencil **squeeze** mini-palette, and does the tap hook work there?
6. Does a VoiceOver double-tap fire our tap? Does VoiceOver read the note's text?
7. Does a Pencil tap on the palette make the Pencil buzz?
8. Do positions drift after the canvas has grown left or up?
9. **Fragility:** the tap hook relies on Apple's private views, so any iOS update can break it. Keep the fallback that catches taps after the fact.
10. **Open fact:** Freeform's note size and landing spot. Quickest answer: place one on your iPad and read its size.

## 8. Sources

- FigJam: https://help.figma.com/hc/en-us/articles/1500004414322 · https://help.figma.com/hc/en-us/articles/4502073572247 · https://help.figma.com/hc/articles/14477051168791 · https://help.figma.com/hc/en-us/articles/1500004291601 · https://help.figma.com/hc/en-us/articles/1500004291341 · https://developers.figma.com/docs/plugins/api/properties/figma-createsticky/ · https://help.figma.com/hc/en-us/articles/4972283635863 · https://forum.figma.com/suggest-a-feature-11/apple-pencil-pro-support-53972
- Miro: https://developers.miro.com/docs/stickynote_stickynote-1 · https://help.miro.com/hc/articles/360017572054 · https://community.miro.com/ideas/rapid-sticky-note-creation-using-tab-764 · https://help.miro.com/hc/articles/11997028019858 · https://community.miro.com/ideas/right-to-left-rtl-support-14207 · https://community.miro.com/ask-the-community-45/apple-scribble-1355?postid=74408
- Freeform: https://support.apple.com/guide/ipad/add-text-ipad5a22ec43/ipados · https://support.apple.com/guide/freeform/frfm6b59871e/mac · https://support.apple.com/guide/freeform/frfm46c25187e/mac · https://www.cultofmac.com/how-to/freeform-app (likely, not verified)
- tldraw / Excalidraw / others: https://tldraw.dev/sdk-features/note-shape · https://github.com/tldraw/tldraw/issues/8802 · https://github.com/excalidraw/excalidraw/issues/12352 · https://support.microsoft.com/en-us/whiteboard/add-notes-and-note-grids-in-whiteboard · https://www.inkandswitch.com/muse/
- Apple design rules: https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble · …/playing-haptics · …/motion · …/accessibility · …/right-to-left · …/keyboards · …/materials · https://developer.apple.com/help/app-store-connect/manage-app-accessibility/reduced-motion-evaluation-criteria
- Apple frameworks and talks: https://developer.apple.com/documentation/paperkit/shapemarkup · https://developer.apple.com/videos/play/wwdc2026/372/ · https://developer.apple.com/documentation/pencilkit/configuring-the-pencilkit-tool-picker · https://developer.apple.com/documentation/uikit/uicanvasfeedbackgenerator · https://developer.apple.com/videos/play/wwdc2023/10158/ · https://developer.apple.com/videos/play/wwdc2018/803/ · https://developer.apple.com/forums/thread/800076 · https://developer.apple.com/forums/thread/810390
- Timing: https://nngroup.com/articles/animation-duration · SwiftUI spring defaults (0.5 s, bounce 0) from the iOS 27.2 SDK
- Fact-check sources added: https://developer.apple.com/documentation/paperkit/markupautoresizing · https://github.com/figma/plugin-typings · https://help.figma.com/hc/en-us/articles/1500004291281 · https://github.com/tldraw/tldraw/blob/main/packages/tldraw/src/lib/shapes/note/NoteShapeUtil.tsx · https://community.miro.com/ask-the-community-45/sticky-note-hex-values-7604 · PencilKit headers PKToolPicker.h, PKToolPickerCustomItemConfiguration.h · UIKit UIPencilInteraction.h · /System/Library/Fonts/SFArabic.ttf (nine weights)
- Arabic Scribble (secondary sources): https://discussions.apple.com/thread/255134885
- Local files read: the iOS 27.2 PaperKit and PencilKit SDK files, and /Users/azzam-dev/CAOCAP/research_notes/Creation bar beside tool palette/probe5_tools_inside_apple_palette_Probe.swift


## 9. Fact-check (2026-12-14)

All 39 concrete claims went to 6 independent checkers, one per topic. Each checker tried to prove the claims wrong, using official docs, source code and Apple's iOS 27.2 SDK files. A skeptic then re-checked every claim a checker disputed. The text above is corrected in place.

**Result:** 19 confirmed, 19 needed a caveat, 1 was wrong. All the PaperKit limits behind the plan hold up: no shadows, no shrink-to-fit text, no way for us to start typing.

**The one wrong claim:**
- "The note grows downward as text is added." PaperKit's auto-size fits the note to its text both ways, so short notes collapse. We hit this exact bug in our build and fixed it with a fixed square.

**Caveats that matter for decisions:**
- **Placement:** PaperKit's insert path (the one we use now) takes no position. Picking the spot ourselves uses another path, whose undo and selection behaviour is undocumented. Device test #1 still decides option B.
- **Haptics:** some trackpads on certain iPad models can give haptics too, not only the Pencil Pro.
- **Squeeze palette:** Apple's files hint that custom tools appear in the squeeze palette but don't say so. Still a test.
- **Corner radius** probably scales with size. Test before relying on it.
- **VoiceOver:** per-note actions aren't possible, but canvas actions on the selected note are.

**Caveats about rivals (don't change the plan):**
- FigJam: S needs a click to place. Only quick-action notes go to the centre. Its 24-pt sticky text is reported by users, not documented.
- Miro's hex colour comes from users, and its 228 height includes the shadow. Tab-for-next-note is a shipped feature. Miro lacks *native* right-to-left support, which is less than "none at all".
- Freeform's look (shadow, 7 colours) comes from a third-party article, and ⌥-Arrow is documented for Mac only.
- tldraw shrinks text only for one long word. It snaps beside a note only when you click near a free slot.
- Excalidraw's open bug concerns Hebrew, not Arabic.
- NN/g's timing range is 100–500 ms, not 200–500.

**Confirmed by our own build:** the pen stays picked, the new note is selected, and one tap is one undo step.

**Still open, on the iPad:** placement at our own spot, a hardware keyboard and Scribble on a new note, typed text keeping our style, dark mode, the squeeze palette, VoiceOver, and the Pencil buzz.

---

**Gist:** Option C, "CAOCAP Peek", built in layers, is still the recommendation, and the fact-check left the plan standing: 19 of 39 claims confirmed, 19 needed small caveats, and 1 was wrong. The wrong one is that notes "grow downward": PaperKit shrinks them to fit the text, which we already hit and fixed with a fixed square. Undo and selection already work in our build. The big open question is unchanged: can we choose where a note lands without losing them? After that, six short decisions from you.
