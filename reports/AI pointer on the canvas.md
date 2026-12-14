# AI pointer on the canvas — research pass

2026-12-14. Short research before building the first step: the AI's blue arrow
with the astronaut behind it appears on the canvas and glides to whatever you
select. No real AI yet.

Sources: Apple's PaperKit interface and docs in the iOS 27.2 SDK (read directly),
our own canvas code, and a light look at Miro and tldraw.

## 1. What the pointer needs

1. Sit on the canvas: stay over the same spot when you scroll and zoom.
2. Stay the same size on screen at any zoom, like a real pointer.
3. Not be saved into the board, and not be selectable or erasable.
4. Not block your Pencil or fingers.
5. Know what you selected, and where it is.
6. Move smoothly, with the astronaut trailing behind it on a soft spring.
7. Not flip in Arabic.

## 2. Knowing what you selected (solved by Apple)

- PaperKit tells us whenever the selection changes:
  `paperMarkupViewControllerDidChangeSelection`.
- `controller.selectedMarkup.contentsRenderFrame` gives the box around
  everything selected, in canvas coordinates. The pointer can glide to a corner
  of that box.
- Open: while you **drag** a selected item, PaperKit may only report the new
  spot when the drag ends (we saw this with markup changes on 2026-12-12). The
  pointer might then catch up after the drag instead of following along.
  Needs a quick test.

## 3. Two ways to draw the pointer

### A. Apple's "adornment" (built into PaperKit)

PaperKit has `MarkupAdornment`: a picture pinned to a spot on the canvas, drawn
above the drawings. Apple's docs: it can "scale with the zoom level or remain a
fixed size". It lives on the canvas controller, **not** in the board, so it is
never saved.

Covers needs 1, 2, 3, 7 out of the box. Bonus: PaperKit tells us when it's
tapped (useful later: "tap the AI"), and `dragRegion: .fixed` stops people
moving it.

Limits:
- It's one still picture. The astronaut trailing behind on a spring would need
  a second adornment that we move ourselves.
- To move it, we replace its spot. The docs don't say whether PaperKit
  **animates** that or just jumps. Unknown until tested.
- Unknown whether it sits above or below Apple's selection toolbar.

### B. Our own layer on top of the canvas

A see-through layer over the canvas that we draw ourselves. We already do this
for the dots: they follow every scroll and zoom using `contentVisibleFrame`.
The same maths places the pointer.

Covers everything, including the smooth glide, the spring, the astronaut's bob
and tilt, and later "thinking" animations. Touches pass through
(`isUserInteractionEnabled = false`). Not part of the board, so never saved.

Cost: a bit more code that's ours to keep working, and the pointer can't be
tapped unless we add that.

## 4. What others do

- **Miro**: its AI "Sidekicks" have a visible cursor on the board, and outside
  AI tools that work on a board get their own labelled cursor. No public detail
  on how it animates.
  ([Sidekicks overview](https://help.miro.com/hc/en-us/articles/29902701849618-Sidekicks-overview),
  [Sidekicks](https://miro.com/ai/sidekicks/))
- **tldraw**: an open-source "agent starter kit" where an AI reads and changes
  the canvas and streams its work onto it as it goes.
  ([Agent starter kit](https://tldraw.dev/starter-kits/agent))
- Neither uses Apple's tools, so they only confirm the idea, not the method.

## 5. Recommendation

Start with a **short test of A** in the simulator. It's Apple's own feature,
which fits the decision to build on PaperKit for an Apple-native feel. Check:

1. Does it glide when moved, or jump?
2. Does a second adornment (the astronaut) trail believably?
3. Does it sit above Apple's selection toolbar?
4. Does it follow a selected item while it's being dragged?

If it jumps or can't trail, switch to **B**, our own layer. It's a pattern we
already use for the dots and can do everything. Either way, the selection part
is solved by Apple.

## 6. Test results — option A (2026-12-14, iPad Air 13-inch simulator, iOS 27.2)

Throwaway test: `Canvas/AIPointerProbe.swift` (not committed). Two adornments
(blue arrow, simple astronaut). Every screen frame we move them a little toward
the target and hand them back to PaperKit.

| Question | Result |
|---|---|
| Does it show at the right spot? | **Yes.** The arrow's tip lands exactly where asked (`alignmentAnchor` works as "offset from the image centre"). |
| Does it glide? | **Yes, if we move it ourselves every frame.** PaperKit showed the new spot on every frame (checked in its own numbers and in a screen recording frame by frame). Cost: about 0.3–0.5 ms per frame. Whether PaperKit would animate a single jump by itself was not tested; we don't need it. |
| Can the astronaut trail? | **Yes.** A second adornment on a slower follow; the recording shows it arriving after the arrow. |
| Glides to what you select? | **Yes.** Adding a note or tapping one sends the pointer to the note's top-right corner. |
| Follows a note while it's dragged? | **No, catches up after.** PaperKit only reports the note's new spot when the drag ends; the pointer then glides there. |
| Above the selection toolbar? | Not seen overlapping in the test, but not tested directly yet. |
| Stays the same size when zooming? | Pinch didn't work in the simulator; check on the iPad. |

Small catch: when the selection-changed message arrives, PaperKit's selection is
sometimes still the old one. Reading it one moment later (next frame) gives the
right answer.

**Verdict:** option A works for this first step: Apple-native, cheap, smooth,
and the astronaut can trail. The only gap is following during a drag, which
would also be hard with option B because PaperKit doesn't share the live drag
position either.

## 7. Later the same day: building it out on the iPad

- **Look:** an exact copy of the iPad mouse pointer (traced from a
  screenshot: rounded arrowhead, notch, no stem), in system blue. Then, on
  request, 25% bigger with a soft shadow ("heavier").
- **CoCaptain** from CAOCAP v9 (`CopilotAvatarCocaptain`) replaces the
  placeholder astronaut, drawn at 26 pt.
- **Motion:** springs instead of easing (weight, a touch of overshoot), and
  a slow idle hover, arrow and CoCaptain out of step.
- **Where it points:** 12 screen points off the selection's bottom-right
  corner, facing it, clear of Apple's resize handle.

Bugs found and fixed:
- **Gap shrank while zooming:** CoCaptain's spring chased a spot in canvas
  units. Now his gap is kept in screen points.
- **Pointer lost after zooming out (iPad only):** the paper grew upward, and
  adornments are placed from the paper's top-left corner while our spots
  were board coordinates, so the pointer was drawn 4,800 pt off screen,
  even after restarts. Fix: subtract `markup.bounds.origin` when building
  the anchor.

Still open:
- When Apple's edit toolbar appears **below** the selection, it covers
  CoCaptain (adornments draw under it).
- Undecided: what the pointer does when the selected object is off screen
  (proposal: park at the screen edge on the object's side).
- Not tested: whether the pointer blocks touches on what's under it.
