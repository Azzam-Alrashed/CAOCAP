# PaperKit: can our canvas grow? API study + simulator experiments

Date: 2026-12-12. SDK: iPhoneOS27.2.sdk (Xcode). Simulator: iPad Pro 13-inch (M5), iOS 27.2, id 4BF19535-E3E1-4535-B21E-3136CF82E62D, screen 1032 x 1376 points (portrait).

How to read this note:
- OBSERVED = seen directly (SDK text, a log number, a screenshot).
- INFERRED = my reading of what I saw.
- "Canvas points" = PaperKit's own coordinates (before zoom).

How the experiments were run (applies to every section below):
- Lab copy: `/private/tmp/claude-501/s/462396032985/scratchpad/growth_lab/caocap` (a copy of `iOS-app/caocap`). The real project was never edited.
- The lab code was saved to `/private/tmp/claude-501/s/462396032985/scratchpad/growth_lab_code/PaperCanvas.swift` and `PadView.swift`. The scratchpad can be wiped, so the key lines are quoted below. The lab added yellow debug buttons (LOG, GROW+, GROW-, REPLACE, BLUE, OUTSIDE, GOTO, GOTO2, SELALL, KEEP0, KEEP+, SELGROW, SELREPL) and an auto-grow mode. Launch arguments picked the starting bounds, inset, zoom range and touch mode.
- Build: `xcodebuild -project <copy>/caocap.xcodeproj -scheme caocap -destination 'platform=iOS Simulator,id=4BF19535-…' -derivedDataPath …/growth_lab_dd build`.
- Run and log: `xcrun simctl launch --terminate-running-process --console-pty 4BF19535-… com.Ficruty.caocap -labW 3000 … > log_<name>.txt`. Logs are in the scratchpad as `log_*.txt`.
- Each "LOG" line printed `markup.bounds`, `contentsRenderFrame`, the element count, `contentVisibleFrame`, `zoomScale`, `contentInset`, `undoManager.canUndo` and `selection.count`. It also printed memory (`phys_footprint`) and the one `UIScrollView` found inside `controller.view` (its `contentSize`, `contentOffset` and zoom).
- Touches were driven with the iOS Simulator tool: `touch_path` (one finger) and `touch2_path` (two-finger pan and pinch).
- At the end the original app was rebuilt from unmodified sources and reinstalled, and the lab app was terminated.

---

## Q1. What does the PaperKit SDK (and Apple) say about canvas size, growth and scrolling?

### Takeaway
PaperKit has **no "infinite" or "grow" option**. The paper is a fixed rectangle, `PaperMarkup.bounds`, but that rectangle is a plain **settable property**. The app can therefore grow the canvas itself by setting a bigger `bounds`. Apple's own samples always use a fixed size (the view's size, or a page size).

### Cited Findings
- OBSERVED: `PaperMarkup` is a struct with `public init(bounds: CGRect)` and `public var bounds: CGRect { get set }`. — `arm64e-apple-ios.swiftinterface` lines 23–34 (`$(xcrun --sdk iphoneos --show-sdk-path)/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface`)
- OBSERVED: The doc comment for `bounds` reads "The bounds of the paper. The contents of the paper are positioned relative to its bounds." — `strings arm64e-apple-ios.swiftdoc` (same folder)
- OBSERVED: The `draw(in:frame:)` doc says "To draw a cropped portion of a paper data model, modify the `bounds` of the paper being drawn." So `bounds` acts as a crop window over the content. — swiftdoc strings
- OBSERVED: `PaperMarkup` also has `contentsRenderFrame` ("The frame that tightly fits the rendered contents on the paper"), `append(contentsOf: PaperMarkup)`, `append(contentsOf: PKDrawing)`, `transformContent(_:)` and `subelements` (iOS 27). — swiftinterface lines 35–48, 55–68; swiftdoc
- OBSERVED: The words infinite, grow, unbounded and endless appear **0 times** in the swiftinterface and 0 times in the swiftdoc. — `grep -ciE "infinite|grow|unbounded|endless"` on both files
- OBSERVED: `PaperMarkupViewController.ScrollConfiguration` (iOS 27) exposes `visibleScrollIndicators`, `bounces`, `alwaysBounces`, `bouncesZoom`, `contentInset`, `adjustedContentInset` (read-only), `contentInsetAdjustmentBehavior`, `isScrollEnabled`, `isDirectionalLockEnabled`, `scrollsToTop`, scroll indicator insets and `zoomScale`. These are UIScrollView-style settings. It has **no** `contentSize` or `contentOffset`. — swiftinterface lines 274–327
- OBSERVED: The `contentInset` doc reads "The custom distance to inset the content view from the safe area or scroll view edges. Use this property to add additional scroll area around content. Default is `.zero`." — swiftdoc strings
- OBSERVED: `contentVisibleFrame { get set }` is documented as "The visible area of content in the scroll view. Modifying this property immediately moves the canvas, to animate changing the visible rect use setContentVisibleFrame(_:animated:)". — swiftinterface line 420; swiftdoc
- OBSERVED: The `setContentVisibleFrame(_:animated:)` doc says the rect "should be in the coordinate space of the data model", and "This method scrolls the content so that the area defined by rect is just visible." — swiftdoc. **Q3 below measured that this is not quite true once `bounds` has a non-zero origin.**
- OBSERVED: `suggestedFrameForInserting(contentInFrame:)` "Returns the suggested frame for inserting shapes and other content… Use this value to transform a `PaperMarkup` before inserting it." — swiftdoc. (Not tested here.)
- OBSERVED: `zoomRange` "specifies the minimum and maximum scale factor… The default value is `1.0...1.0`." — swiftdoc
- OBSERVED: The delegate has `paperMarkupViewControllerDidChangeContentVisibleFrame` ("Tells the delegate when a person scrolls or zooms the content"). — swiftinterface line 332; swiftdoc
- OBSERVED: WWDC25 "Meet PaperKit" (session 285) creates the model with `PaperMarkup(bounds: view.bounds)`. The narration says the container is configured "to match the view's bounds to ensure proper layout and rendering context". — [Meet PaperKit, WWDC25](https://developer.apple.com/videos/play/wwdc2025/285/) (page fetched with curl, transcript text extracted)
- OBSERVED: WWDC26 "Unwrap PaperKit" (session 372) builds a markup with `PaperMarkup(bounds: CGRect(origin: .zero, size: pageSize))`. It says adornments "automatically track zoom and scroll". I found no sentence about growing, infinite canvases or canvas size limits. — [Unwrap PaperKit, WWDC26](https://developer.apple.com/videos/play/wwdc2026/372/)
- OBSERVED: WWDC26 session 203 is "Read between the strokes with PencilKit" (handwriting). It has nothing on canvas size. — [WWDC26 203](https://developer.apple.com/videos/play/wwdc2026/203/)

### Inferences
- INFERRED: PaperKit is designed around a "page" (markup on a document, image or page). An endless board is not a built-in mode. Growth has to be our own code: watch the visible frame, then set a bigger `bounds`.
- INFERRED: `bounds` acts as a **window/crop** over the content, not as a container that owns it (see Q5: content outside `bounds` is kept but not drawn). That is exactly what an app-managed "grow as you go" needs.

### Gaps
- I found no Apple text that states a maximum `bounds` size or recommends a size for whiteboard-style use.
- `suggestedFrameForInserting` was not tested.
- The iOS 27.2 PaperKit runtime binary was not string-searched. It is not at the expected path inside the simulator runtime (probably in the shared cache). I only had the iOS 26.5 runtime copy, so no private-symbol evidence is included.

---

## Q2 (Experiment 1). Can `markup.bounds` change after creation, live? Does the scroll position jump? Is undo kept? Is selection kept?

### Takeaway
Yes. Read `controller.markup`, set a bigger `bounds`, and assign it back. The scrollable area grows immediately (in under 3 ms), the view does not move when growing right/down, and the undo history and selection survive. **The change itself is not undoable**, which is good: the user's undo stays about their own edits.

### Cited Findings
Code used (lab `Lab.growBounds`):
```swift
guard let c = controller, var m = c.markup else { return }
m.bounds = CGRect(x: m.bounds.minX, y: m.bounds.minY,
                  width: m.bounds.width + 2000, height: m.bounds.height + 2000)
c.markup = m
```
- OBSERVED: Before the change, the bounds were (0,0 3000x3000), the internal `UIScrollView` contentSize was 3000x3000 and the offset was (348.5,348.5). Right after `c.markup = m` the bounds were (0,0 5000x5000), contentSize 5000x5000 and the offset still (348.5,348.5). The set took **2.83 ms**. — `log_grow1.txt`, lines `[growRightDown-before]`, `[growRightDown-after]`, `[growRightDown] set took 2.83 ms`
- OBSERVED: Other runs of the same change took 0.55, 0.70 and 0.58 ms. — `log_grow1.txt`, `log_replace.txt`, `log_sel.txt`
- OBSERVED: `paperMarkupViewControllerDidChangeMarkup` fired twice, synchronously, during the assignment. — `log_grow1.txt` (two `[didChangeMarkup]` lines at t=15.124)
- OBSERVED: PaperKit has exactly **one `UIScrollView`** (depth 1 under `controller.view`), and its `contentSize` equals `bounds.size` at zoom 1. — every `LAB scroll d1 UIScrollView contentSize=…` line
- OBSERVED: Undo survives. After a finger stroke (canUndo=true) and **two** bounds changes, tapping Apple's Undo removed the stroke (elements 1 → 0) and left `bounds` at (-2000,-2000 7000x7000). — `log_grow1.txt` at t=50.820. The bounds changes are not on the undo stack.
- OBSERVED: Programmatic inserts made by assigning `controller.markup` (`insertNewShape`) leave `canUndo=false` and grey out the Undo button. — `log_grow2.txt` `[added-blue-at-center] … canUndo=false`; screenshot after BLUE (Undo arrow greyed)
- OBSERVED: Selection survives a bounds change. After selecting 2 elements in code (`controller.selection = Set(markup.subelements.ids)`) and growing in the same call, `selection.count` was still 2 right after and 0.6 s later. — `log_sel.txt` `[selGrow] selection right after = 2`, `[selGrow+0.6s] selection=2 canUndo=true`
- OBSERVED (test trap): tapping one of my SwiftUI debug buttons cleared PaperKit's selection **before** the button's action ran. That is why an earlier run showed sel=0. — `log_replace.txt`, `[growRightDown-before] … sel=0` right after a `[didChangeSelection] sel=2`

### Inferences
- INFERRED: Growing to the right or down is "free". Nothing moves on screen; the canvas just becomes scrollable farther.
- INFERRED: The earlier finding "setting markup inside the change callback doesn't redraw" (memory note `paperkit-findings`) did not apply here, because growth was triggered from a button or the visible-frame callback, not from `DidChangeMarkup`. Avoid growing from inside `paperMarkupViewControllerDidChangeMarkup`.

### Gaps
- Not tested: growing while the user is mid-stroke with the Pencil, or mid-drag of a shape (a live gesture over the replaced model).
- Not tested on a real iPad (simulator only).

---

## Q3 (Experiment 3). Is a negative origin accepted? Where does the view start? What happens when growing left/up?

### Takeaway
Negative origins are accepted, and the view starts at the **top-left corner of `bounds`**. But `contentVisibleFrame` and `setContentVisibleFrame` work in **"distance from the bounds corner"** coordinates, not in the model's coordinates (this contradicts the doc). So growing left or up makes all content **jump** on screen by the amount grown, unless the app shifts the view by the same amount. Shifting by `+grown` fixes it exactly.

### Cited Findings
- OBSERVED: Launching with `-labX n2000 -labY n2000 -labW 5000` gave `markup.bounds=(-2000.0,-2000.0 5000.0x5000.0)`, `contentVisibleFrame=(0.0,0.0 1032x1376)` and scroll offset (0,0). — `log_neg.txt` `[launch]`
- OBSERVED: In that canvas, a finger stroke drawn at screen (400,500)–(680,620) was stored at `renderFrame=(-1552.0,-1472.0 234.0x94.0)`. Screen (400,500) maps to model (-1600,-1500), so the screen's top-left shows the model's (-2000,-2000). — `log_neg.txt` t=4.419
- OBSERVED: In the same canvas, the "BLUE" button placed a shape at the centre of `contentVisibleFrame` = model (416,588). It was **not visible**, because the visible area actually showed model (-2000…-968, -2000…-624). — `log_neg.txt` t=5.435 plus screenshot (stroke visible, no blue square)
- OBSERVED: Growing left/up with no correction (GROW- / KEEP0): the bounds went (0,0 3000x3000) → (-2000,-2000 5000x5000), and the scroll offset and `contentVisibleFrame` stayed (0,0). The blue square that was on screen **disappeared** (it moved 2000 points right and down, off screen). — `log_grow2.txt` `[growKeep-after] … visible=(0.0,0.0 …)` plus screenshots before and after
- OBSERVED: After that change, `setContentVisibleFrame(contentsRenderFrame.insetBy(-300))` with target (116,288 800x800) produced `visible=(115.9,154.7 800x1066.7)` at zoom 1.290 with offset (149.5,199.5). The screen stayed empty, because the content was really at offset 2416,2588. — `log_grow2.txt` `[goto-before]`/`[goto-after]`
- OBSERVED: Correct fix (KEEP+): after growing left/up by 2000, set `controller.contentVisibleFrame = oldVisible.offsetBy(dx: 2000, dy: 2000)`. The visible frame became (2000,2000 1032x1376), the offset (2000,2000), and the stroke **stayed at the same place on screen** (screenshots before and after match). — `log_neg.txt` `[growKeep-after]`; screenshots
- OBSERVED: Our `contentView` (the dot background) lives in the same bounds-relative space. When its frame was set to `m.bounds` (negative origin) the dots vanished. Setting it to `CGRect(origin: .zero, size: bounds.size)` keeps them right. — screenshots after GROW-/KEEP+; auto-grow runs used the `.zero` origin and the dots stayed

### Inferences
- INFERRED: Model coordinate = `bounds.origin + contentVisibleFrame` point. Any code that converts between "where I look" and "where content is" (our dot grid, AI pointer, adornments math) must add `bounds.origin`.
- INFERRED: For Arabic-first (right-to-left) use, people will often extend **left**, so left/up growth must always come with the shift. It is a two-line fix but easy to forget.

### Gaps
- I did not check whether adornment anchors (`.canvas(location:)`) use model or bounds-relative coordinates after a negative-origin change.

---

## Q4 (Experiment 2). Replacing `controller.markup` with a bigger new `PaperMarkup` plus `append(contentsOf: old)`

### Takeaway
It works visually, but it is **worse** than just setting `bounds`. It is about 10–50 times slower, it **wipes the undo history**, and it **drops the selection** (element IDs change). Do not use it for growth.

### Cited Findings
Code used (lab `Lab.replaceBigger`):
```swift
var fresh = PaperMarkup(bounds: CGRect(x: b.minX, y: b.minY, width: b.width + 2000, height: b.height + 2000))
fresh.append(contentsOf: old)
c.markup = fresh
```
- OBSERVED: Time was **40.82 ms** and **26.17 ms** (2 elements: one stroke, one shape). — `log_replace.txt` `[replace] took 40.82 ms`; `log_sel.txt` `[replace] took 26.17 ms`
- OBSERVED: Undo was lost. `canUndo` was true immediately after, then **false 0.5 s later** (the earlier stroke was no longer undoable). — `log_replace.txt` `[replace-after+0.5s] … canUndo=false`; `log_sel.txt` `[selGrow+0.6s] selection=0 canUndo=false`
- OBSERVED: Selection was lost. Restoring the saved selection IDs gave `selection after restore = 0`. — `log_sel.txt`
- OBSERVED: The scroll offset was kept ((0,0) → (0,0)). `adjustedContentInset` briefly read t172 b172 right after, then returned to 0. — `log_replace.txt` `[replace-after]`
- OBSERVED (once): after one REPLACE, Apple's tool palette disappeared from the screen. The next tap at the Undo button's spot hit the canvas and showed a "Paste | Select All" menu. A second REPLACE run did not hide the palette. — screenshots in the `log_replace` and `log_sel` runs

### Inferences
- INFERRED: `append(contentsOf:)` copies elements with **new IDs**, and swapping in a different `PaperMarkup` makes PaperKit reset its undo stack. Mutating `bounds` on the same model keeps its identity.

### Gaps
- The cost of `append(contentsOf:)` with hundreds or thousands of elements was not measured.

---

## Q5 (Experiment 4). Very large bounds: 100,000 / 1,000,000 / 10,000,000 points

### Takeaway
An empty canvas of any of these sizes launches just as fast and uses the same memory as 3000 x 3000. The real limit is **precision far from the origin**. At about 5,000,000 points from the corner, ink drawn there looks **visibly bumpy** when zoomed in, while the same stroke near the origin is smooth. Very small zoom (0.01) is accepted.

### Cited Findings
- OBSERVED (empty canvas, `-labW <size>`; time from `makeUIViewController` to its first `DispatchQueue.main.async`; memory = `phys_footprint` 1.5 s after launch). — `log_big3000.txt`, `log_big100000.txt`, `log_big1000000.txt`, `log_big10000000.txt`

| bounds (square) | first-async time | memory at +1.5 s | UIScrollView contentSize |
|---|---|---|---|
| 3,000 | 127.1 ms | 35.6 MB | 3000x3000 |
| 100,000 | 136.0 ms | 35.5 MB | 100000x100000 |
| 1,000,000 | 135.1 ms | 35.7 MB | 1000000x1000000 |
| 10,000,000 | 135.5 ms | 35.7 MB | 10000000x10000000 |

- OBSERVED: No error, warning or fault lines appeared in any of these logs. — `grep -iE "error|warn|fault|exceed|too large" log_big*.txt` (no output)
- OBSERVED: `zoomRange = 0.01...4` was accepted. The scroll view reported `min=0.010 max=4.000`. — `log_far.txt`
- OBSERVED: On the 10,000,000 canvas, jumping to (5,000,000, 5,000,000) via `contentVisibleFrame` worked (offset 5000000,5000000). — `log_far.txt` `[jumped-to-center …]`
- OBSERVED: Precision test. The same 9-point finger stroke and the same pinch-zoom gesture were run once at model (5,000,398, 5,000,698) and once at (398, 698), both ending at zoom 4.0. The far stroke has a **lumpy, beaded outline**; the near one is smooth. — screenshots saved as `/private/tmp/claude-501/s/462396032985/scratchpad/far_stroke.png` and `…/near_stroke.png`; `log_far.txt` `PKStroke renderFrame=(5000398.0,5000698.0 164.0x119.0)`; `log_near.txt` `[manual] … zoom=4.000`

### Inferences
- INFERRED: The bumps come from 32-bit float math somewhere in ink rendering. At about 5 million, a 32-bit float can only step in roughly 0.5-point increments, which is visible at 4x zoom. This is the same reason Freeform-style engines keep coordinates near the origin.
- INFERRED: "Just make it huge" (say 1,000,000) is cheap in memory, but people will not travel that far in practice, so precision is fine **if we keep the starting view near the middle-but-not-far**. Growing on demand from a modest size keeps coordinates small by design, which is a point in favour of growth over a giant fixed canvas.
- INFERRED: A huge canvas still has hard walls, and the scroll indicators would show a tiny thumb. Growth avoids both.

### Gaps
- Memory and smoothness with a lot of content far apart (for example 500 strokes spread over 1,000,000 points) was not measured.
- I did not find the exact distance where the bumps first become visible (only 5,000,000 was tested, against near 0).
- Simulator only (GPU and precision behaviour may differ on a real iPad).

---

## Q6 (Experiment 5). Drawing past the edge, or dragging a shape past it

### Takeaway
PaperKit **keeps** content that goes outside `bounds` but **does not draw it** (it is clipped at the edge). A stroke that *starts* outside the bounds is **not created at all**. Growing the bounds later **reveals** the hidden part. Shapes can be dragged across the edge (no snapping back); the outside part is just clipped.

### Cited Findings
Setup: 3000 x 3000 bounds at origin 0, `-labInset 1000`, so the view could scroll 1000 points outside the bounds. The view was scrolled to `contentVisibleFrame=(-590,-1000 …)`, which puts the bounds corner at screen (590,1000). — `log_inset.txt` `[manual]`
- OBSERVED: A finger stroke that **started outside** (screen 300,700 = model -290,-300) and ended inside was **not recorded**: no `didChangeMarkup`, elements stayed 0, and nothing showed on screen. — `log_inset.txt`; screenshot
- OBSERVED: A stroke that **started inside** (screen 800,1200) and ran outside to (300,700) was recorded **in full**, `renderFrame=(-292.0,-302.0 504.0x504.0)`. On screen, though, it was **cut off at the bounds corner** (the line stops at about screen 600,1000). — `log_inset.txt`; screenshot
- OBSERVED: A shape inserted in code at (-500,-500 300x300) was kept in the data (`elements=1`, `renderFrame=(-500.0,-500.0 …)`) but **not drawn**. — `log_inset.txt` `[added-outside-negative]`; screenshot (no orange square)
- OBSERVED: After growing the bounds left/up by 2000 with the shift (KEEP+), the hidden orange square and the **whole** stroke appeared, and the stroke stayed in the same screen spot. — screenshot after KEEP+ in the inset run
- OBSERVED: Dragging a selected shape (selection touch mode) from model (416,416) up past the top edge left it at `renderFrame=(20.0,-52.0 200.0x200.0)`, with `canUndo=true`. The part above the edge (y < 0) was clipped on screen; the selection handles were still drawn above the edge. — `log_drag.txt`; screenshot

### Inferences
- INFERRED: This is friendly to a "grow as you go" design. Growing *before* the user reaches the edge (a margin) means they never see clipping. If something does land outside (a fast drag, a paste, AI-inserted content), we can grow to `contentsRenderFrame` and it shows up.
- INFERRED: A good rule for CAOCAP is "bounds = union(contentsRenderFrame, visible area) + margin", checked on every visible-frame change and after every markup change.

### Gaps
- Pencil (not finger) strokes, the lasso and paste near the edge were not tested.
- Not tested whether starting a stroke inside the *inset* area but outside the bounds is ever accepted at other zoom levels.

---

## Q7 (Experiment 6). Can `scrollConfiguration.contentInset` give extra space beyond `bounds`?

### Takeaway
Yes. The inset adds real scroll room around the bounds (the view could go 1000 points past the corner). But that room is **dead space**: you can't start drawing there, and anything there is not shown. Use it as a visual "breathing margin", not as canvas.

### Cited Findings
- OBSERVED: With `contentInset = 1000` on all sides, `adjustedContentInset` was t1000 l1000 b1000 r1000 and the view scrolled to offset (-590,-1000). — `log_inset.txt` `[manual]`
- OBSERVED: At launch with inset 1000, the start position was `visible=(0.0,-172.0 …)`, so the top inset was partly applied at start. — `log_inset.txt` `[launch+1.5s]`
- OBSERVED: Our dot grid kept drawing over the inset area, because DotGridView follows `contentVisibleFrame` and is not clipped. The paper edge is therefore invisible to the user. — screenshot in the inset run
- OBSERVED: Strokes cannot start in the inset area, and content there is clipped (see Q6).

### Inferences
- INFERRED: Inset alone cannot make the canvas feel endless. Combined with growth, a small inset could hide the moment just before growth happens. It is probably unnecessary if growth uses a margin of about one screen.

### Gaps
- The interaction between inset and zooming far out (where the bounds become smaller than the screen) was not tested.

---

## Q8 (Bonus experiment). A working "auto-grow" prototype: does it feel continuous while scrolling and flinging?

### Takeaway
Yes, with one caveat. Growing from inside `paperMarkupViewControllerDidChangeContentVisibleFrame` takes about 1 ms, works mid-drag and keeps the picture still. But the left/up shift **kills a fling's momentum** if done through the public `contentVisibleFrame`. Shifting the internal `UIScrollView.contentOffset` instead keeps the momentum going (that is not public API).

### Cited Findings
Code used (lab `Lab.autoGrow`, called from the visible-frame callback; margin 600 points, step 2000 points):
```swift
let v = c.contentVisibleFrame              // bounds-relative (see Q3)
if v.minX < margin { nb.origin.x -= step; nb.size.width += step; shift.x = step }
if v.minY < margin { nb.origin.y -= step; nb.size.height += step; shift.y = step }
if v.maxX > size.width - margin  { nb.size.width += step }
if v.maxY > size.height - margin { nb.size.height += step }
m.bounds = nb; c.markup = m
// variant A (public):  c.contentVisibleFrame = v.offsetBy(dx: shift.x, dy: shift.y)
// variant B (private): scrollView.contentOffset += shift * zoomScale
background.frame = CGRect(origin: .zero, size: nb.size)
```
- OBSERVED (variant A, public API): 4 growths during flings, each 0.91–4.29 ms. Growth #2 and #3 happened while dragging (`dragging=true` before and after), so the drag continued. Growth #4 happened while decelerating: before `dragging=true decel=true`, after `dragging=false decel=false`, and no further visible-frame events, so **the fling stopped dead**. — `log_auto.txt` `[AUTOGROW #1…#4]`
- OBSERVED (variant B, `-labShift sv`): growth #4 during deceleration went from `decel=true` to `decel=true`, and the visible frame kept moving afterwards (2424 → 2314 → 2297), so **momentum continued**. Each growth took 0.82–1.10 ms. — `log_autosv.txt` `[AUTOGROW #4]` and `vis#200…#240`
- OBSERVED: Memory over 4 growths went from 22.6 MB to 46.3 MB (it also includes the scrolling itself). — `log_autosv.txt`
- OBSERVED: At launch, auto-grow immediately grew left/up (the view starts at the corner, inside the margin): bounds became (-2000,-2000 5000x5000) and the view moved to (2000,2000). — `log_auto.txt` `[AUTOGROW #1]`

### Inferences
- INFERRED: A "grow ahead of the user" loop is cheap and feasible on PaperKit today. The open design choice is how to shift for left/up growth during a fling:
  1. Public API only: accept that a fling into the top/left edge stops (soften it with a bigger margin and step, so it rarely happens mid-fling).
  2. Reach into PaperKit's internal `UIScrollView` (found by walking `controller.view`'s subviews). It works now but could break in any iOS update.
  3. Avoid the problem: start with a big negative origin (for example -50,000) so left/up growth is rare, and grow mostly right/down. Coordinates stay small enough (Q5).
- INFERRED: This matches the Freeform leads (`growCanvasAsNeededToRestoreContentOffset:`, "expected canvas layer not to shrink…"): Freeform also appears to grow its scrollable canvas on demand and restore the content offset after growth. That is the same shift trick (inferred from symbol names only).

### Gaps
- How it feels on a real iPad with ProMotion, Pencil and a trackpad was not judged (simulator plus logs only, no frame-time measurement).
- Shrinking the bounds when content is removed (Freeform asserts it should *not* shrink during a session) was not tested. A SHRINK button exists in the lab but was not run.
- Not tested: growth while zoomed (zoom ≠ 1). Variant B multiplies by `zoomScale`; variant A's behaviour at other zooms was not measured.
