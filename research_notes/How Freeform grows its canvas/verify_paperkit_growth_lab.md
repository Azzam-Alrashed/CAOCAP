# Fact-check: paperkit_growth_lab.md

Date: 2026-12-12. Checker: adversarial pass. I tried to break each claim by re-reading the iOS 27.2 SDK files, the saved lab logs and lab code in the scratchpad, the two stroke screenshots, and the macOS Freeform binary (read-only).

Sources re-opened:
- SDK: `$(xcrun --sdk iphoneos --show-sdk-path)/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface` and `.swiftdoc` (iPhoneOS27.2.sdk).
- Lab logs: `/private/tmp/claude-501/s/462396032985/scratchpad/log_*.txt` (all 16 still exist).
- Lab code: `/private/tmp/claude-501/s/462396032985/scratchpad/growth_lab_code/PaperCanvas.swift`.
- Screenshots: `/private/tmp/claude-501/s/462396032985/scratchpad/far_stroke.png` and `near_stroke.png`.
- Freeform: `/System/Applications/Freeform.app/Contents/MacOS/Freeform`.

I did NOT re-run the simulator experiments. Experiment claims were checked against the raw logs and the lab code.

## Summary

| # | Claim (short) | Verdict |
|---|---|---|
| 1 | `PaperMarkup.bounds` is a settable property | CONFIRMED |
| 2 | "infinite / grow / unbounded / endless" appear 0 times in the SDK | CONFIRMED |
| 3 | `ScrollConfiguration` has no `contentSize` / `contentOffset`; `contentInset` doc quote | CONFIRMED |
| 4 | Doc quotes (bounds, crop, model coords, zoomRange default 1.0...1.0) | CONFIRMED |
| 5 | Growing right/down: 2.83 ms, offset unchanged, DidChangeMarkup fires twice inside the set | CONFIRMED |
| 6 | Exactly one `UIScrollView`, at depth 1 | CONFIRMED |
| 7 | Undo history survives; bounds changes are not on the undo stack | CONFIRMED (from logs) |
| 8 | Selection survives a bounds change | CONFIRMED |
| 9 | `contentVisibleFrame` / `setContentVisibleFrame` use bounds-relative coordinates, not model coordinates (contradicts the doc) | CONFIRMED |
| 10 | Replacing the markup: 40.82 / 26.17 ms, loses undo and selection, "about 10-50 times slower" | MOSTLY CONFIRMED; the ratio is understated |
| 11 | Huge bounds table (3,000 ... 10,000,000): same launch time and memory | CONFIRMED |
| 12 | Ink is bumpy at 5,000,000 points; 32-bit float steps of 0.5 there | CONFIRMED (screenshot + math); cause is still an inference |
| 13 | Stroke starting outside bounds is not created; inside-start stroke stored in full; outside shape kept | CONFIRMED (from logs); "not drawn" only from screenshots I could not see |
| 14 | `contentInset 1000` works; launch starts at visible (0,-172) | CONFIRMED |
| 15 | Auto-grow: public shift kills a fling, private `UIScrollView` shift keeps it; timings; memory 22.6 -> 46.3 MB | CONFIRMED; one wording is too strong |
| 16 | Freeform growth strings exist in the binary | CONFIRMED |
| 17 | "Freeform ... restore[s] the content offset after growth. That is the same shift trick" | NOT SUPPORTED (better reading below) |
| - | WWDC25 285 / WWDC26 372 / 203 quotes | UNVERIFIABLE here (not re-fetched) |

---

## 1. `PaperMarkup.bounds` is settable — CONFIRMED
- OBSERVED: swiftinterface line 23 `public struct PaperMarkup`, line 26 `public init(bounds: CoreFoundation::CGRect)`, lines 31-34 `public var bounds: CoreFoundation::CGRect { get set }`. Command: `sed -n 20,70p <swiftinterface>`.
- Also seen (not in the note, worth knowing): in iOS 27 `PaperMarkup` is `Identifiable` with `public var id: MarkupID<PaperMarkup> { get set }`. This fits the note's idea that a *new* `PaperMarkup` is a different model to PaperKit (Q4).

## 2. No "grow" words in the SDK — CONFIRMED
- OBSERVED: `grep -ciE "infinite|grow|unbounded|endless" arm64e-apple-ios.swiftinterface` -> `0`; same on `strings arm64e-apple-ios.swiftdoc` -> `0`.

## 3. `ScrollConfiguration` members — CONFIRMED
- OBSERVED: swiftinterface lines 274-327 list exactly: visibleScrollIndicators, bounces, alwaysBounces, bouncesZoom, contentInset, adjustedContentInset (get only), contentInsetAdjustmentBehavior, isScrollEnabled, isDirectionalLockEnabled, scrollsToTop, vertical/horizontalScrollIndicatorInsets, zoomScale. `grep -n "contentSize\|contentOffset"` on the swiftinterface finds nothing.
- OBSERVED: swiftdoc has "The custom distance to inset the content view from the safe area or scroll view edges.", "Use this property to add additional scroll area around content." and "Default is `.zero`."

## 4. Doc quotes — CONFIRMED
All found with `strings <swiftdoc> | grep ...`:
- "The contents of the paper are positioned relative to its bounds."
- "To draw a cropped portion of a paper data model, modify the `bounds` of the paper being drawn."
- "The rectangle should be in the coordinate space of the data model." and "This method scrolls the content so that the area defined by rect is just visible."
- "Modifying this property immediately moves the canvas, to animate changing the visible rect use ``setContentVisibleFrame(_:animated:)``."
- "The default value is `1.0...1.0`." (zoomRange)
- "Tells the delegate when a person scrolls or zooms the content."
- Delegate method `paperMarkupViewControllerDidChangeContentVisibleFrame` is at swiftinterface line 332; `contentVisibleFrame` at line 420; `suggestedFrameForInserting` at line 388.

## 5. Growing right/down is instant and still — CONFIRMED
- OBSERVED: `log_grow1.txt` line 13 `[growRightDown-before]` bounds (0,0 3000x3000), visible (348.5,348.5); line 22 `set took 2.83 ms`; line 23 `[growRightDown-after]` bounds (0,0 5000x5000), visible (348.5,348.5).
- OBSERVED: Two `[didChangeMarkup]` lines at t=15.124 (lines 15, 19), both before the "set took" line. So the callback fires twice, inside the assignment.
- OBSERVED: Other timings 0.55 ms (`log_grow1.txt` line 35), 0.70 ms (`log_replace.txt` line 35), 0.58 ms (`log_sel.txt` line 34). All match.

## 6. One `UIScrollView` — CONFIRMED
- OBSERVED: The lab's `scrollViews(in:)` walks *all* subviews recursively (PaperCanvas.swift lines 38-40), so it would have found deeper ones.
- OBSERVED: Across all logs, 129 `scroll` lines, all `d1 UIScrollView`, and never more than one per LOG entry (`grep -h "scroll d" log_*.txt | awk '{print $2,$3,$4}' | sort | uniq -c` -> `129 scroll d1 UIScrollView`).

## 7. Undo survives growth — CONFIRMED (from logs)
- OBSERVED: `log_grow1.txt`: after two bounds changes the bounds are (-2000,-2000 7000x7000) with `elements=1 canUndo=true` (line 38). At t=50.820 (line 42) `elements=0`, bounds unchanged. At t=51.507 `canUndo=false`. So one undo removed the stroke and nothing else was left to undo, meaning the two bounds changes were never on the undo stack.
- Not checkable: that the t=50.820 change came from a tap on Apple's Undo button (no screenshot kept). The log pattern fits it.
- OBSERVED: `log_grow2.txt` line 14 `[added-blue-at-center] ... canUndo=false`. Programmatic insert on an empty canvas leaves nothing to undo.

## 8. Selection survives growth — CONFIRMED
- OBSERVED: `log_sel.txt` lines 37, 41: `[selGrow] selection right after = 2 (saved 2)` and `[selGrow+0.6s] selection=2 canUndo=true`.

## 9. Visible frame is bounds-relative (doc says model coordinates) — CONFIRMED
This is the most important surprise in the note, and the logs back it up three ways:
- OBSERVED: `log_neg.txt` line 4: bounds (-2000,-2000 5000x5000) but `visible=(0.0,0.0 1032x1376)`.
- OBSERVED: `log_neg.txt` line 10: a stroke drawn at screen (400,500)-(680,620) is stored at `(-1552,-1472 234x94)`, i.e. ends near (-1318,-1378) = screen (680,620) minus 2000. Only a 2000-point offset fits. (The start is about 48 points in from -1600; that is the finger stroke's first samples, not a mapping error.)
- OBSERVED: `log_grow2.txt` lines 28-31: after bounds became (-2000,-2000 5000x5000), `setContentVisibleFrame` with target `(116,288 800x800)` (a model-space rect around the shape at model 416,588) produced visible (115.9,154.7 800x1066.7), zoom 1.290, scroll offset (149.5,199.5). The scroll view went to 116 *from the bounds corner*, not to model 116. So the doc sentence "should be in the coordinate space of the data model" does not match measured behaviour once the origin is not zero.
- OBSERVED: `log_neg.txt` line 33 `[growKeep-after]`: after growing to (-4000,-4000 7000x7000) with the shift, visible is (2000,2000). Matches the KEEP+ fix.
- OBSERVED: The lab even has a working "GOTO2" that subtracts `bounds.minX/minY` before calling `setContentVisibleFrame` (PaperCanvas.swift `gotoContentShifted`). That is the practical fix.
- Small note: in `log_neg.txt` the KEEP+ run grew from (-2000,-2000) to (-4000,-4000), not from (0,0). The note's wording "after growing left/up by 2000" is still true.

## 10. Replacing the whole markup — MOSTLY CONFIRMED; ratio understated
- OBSERVED: `log_replace.txt` line 50 `took 40.82 ms`; `log_sel.txt` line 52 `took 26.17 ms`.
- OBSERVED: undo lost: `log_replace.txt` line 53 `[replace-after+0.5s] ... canUndo=false`; `log_sel.txt` line 61 `selection=0 canUndo=false`.
- OBSERVED: selection lost: `log_sel.txt` line 58 `selection after restore = 0`. Nuance: line 55 shows the selection was still `2` *right after* the swap; it dropped to 0 a few ms later (line 57 `[didChangeSelection] sel=0`).
- OBSERVED: `adjustedContentInset` t172 b172 right after, then 0 (`log_replace.txt` lines 51, 53).
- CORRECTION: "about 10-50 times slower". Same-run comparisons give 40.82 / 0.70 = **58x** (`log_replace.txt`) and 26.17 / 0.58 = **45x** (`log_sel.txt`). Across all runs the range is about 9x to 74x. Better: "roughly 45-60 times slower in the same run". The conclusion (do not use it) is unchanged.
- "element IDs change" is an inference (no IDs were logged), as the note itself labels in its Inferences.

## 11. Huge bounds cost nothing when empty — CONFIRMED
- OBSERVED: `grep "first async" log_big*.txt`: 127.1 / 136.0 / 135.1 / 135.5 ms. Memory at +1.5 s: 35.6 / 35.5 / 35.7 / 35.7 MB. contentSize 3000 / 100000 / 1000000 / 10000000 squared. Every table number matches.
- OBSERVED: `grep -ilE "error|warn|fault|exceed|too large" log_big*.txt` -> no files.
- OBSERVED: `log_far.txt` line 5 `min=0.010 max=4.000`; line 8-9 jump to offset (5000000,5000000).

## 12. Precision far from the origin — CONFIRMED
- OBSERVED: `log_far.txt` line 12 `PKStroke renderFrame=(5000398.0,5000698.0 164.0x119.0)`; `log_near.txt` line 10 `(398.0,698.0 164.0x119.0)` and `zoom=4.000`. Same stroke shape, two places.
- OBSERVED: I looked at both screenshots. `far_stroke.png` shows a beaded, lumpy outline along the whole stroke; `near_stroke.png` is smooth.
- CHECKED: 5,000,398 lies between 2^22 (4,194,304) and 2^23 (8,388,608), where a 32-bit float can only step by 0.5. At zoom 4 that is 2 screen points. The math in the note is right.
- Still INFERRED: that 32-bit floats in PaperKit/PencilKit rendering are the cause. It fits, but no code was seen.

## 13. Content past the edge — CONFIRMED (from logs)
- OBSERVED: `log_inset.txt`: after `[added-outside-negative]` at t=21.358 the next markup change is t=31.701, adding the inside-start stroke `(-292.0,-302.0 504.0x504.0)`. Mapping check: visible origin (-590,-1000), so screen (800,1200) -> model (210,200) and screen (300,700) -> model (-290,-300). Matches the stored frame. No markup change for the outside-start stroke, which fits "not created".
- OBSERVED: outside shape kept: `elements=1 renderFrame=(-500.0,-500.0 300.0x300.0)` while bounds are (0,0 3000x3000).
- OBSERVED: drag past the top: `log_drag.txt` line 17/19 `renderFrame=(20.0,-52.0 200.0x200.0)`, `canUndo=true`.
- UNVERIFIABLE: "not drawn / clipped at the corner / reappears after KEEP+". These rest on screenshots that were not saved; I could not see them.

## 14. contentInset adds dead scroll room — CONFIRMED (log parts)
- OBSERVED: `log_inset.txt` line 4 `inset=t1000 l1000 b1000 r1000 adjInset=t1000 l1000 b1000 r1000`, `visible=(0.0,-172.0 ...)` at launch; line 10 `visible=(-590.0,-1000.0 ...)`.
- The "dots drawn over the inset" part is screenshot-only: UNVERIFIABLE by me.

## 15. Auto-grow during a fling — CONFIRMED, with one wording fix
- OBSERVED: lab code (PaperCanvas.swift `autoGrow`) matches the snippet in the note: margin 600, step 2000, variant A sets `c.contentVisibleFrame = v.offsetBy(...)`, variant B adds `shift * zoomScale` to the internal scroll view's `contentOffset`. A `growing` flag stops re-entry.
- OBSERVED: `log_auto.txt` `[AUTOGROW #1..#4]` took 4.29 / 1.18 / 0.91 / 1.09 ms. #4: before `dragging=true decel=true`, after `dragging=false decel=false`. The log ends there.
- OBSERVED: `log_autosv.txt` #1..#4 took 0.82 / 1.10 / 0.96 / 1.07 ms. #4: after `dragging=true decel=true`, then `vis#200 (1025.5,2424.0)`, `vis#220 (934.0,2314.0)`, `vis#240 (920.0,2297.0)`. Momentum continued.
- OBSERVED: memory 22.6 MB at #1 and 46.3 MB at #4 in `log_autosv.txt`.
- WORDING FIX: "no further visible-frame events" after #4 in variant A. The lab only prints every 20th visible-frame event (`if frameEvents % 20 == 0`, PaperCanvas.swift line 291). So the log shows *fewer than about 20* more events, not zero. The direct proof of the stop is the `decel=true -> decel=false` flip in the same line, which is solid.
- Caution: only one fling per variant, simulator only, zoom 1 only.

## 16. Freeform growth strings — CONFIRMED
- OBSERVED: `strings -a /System/Applications/Freeform.app/Contents/MacOS/Freeform | grep -E "growCanvasAsNeededToRestoreContentOffset|expected canvas layer not to shrink|You shouldn't ask to grow the canvas|shouldCanvasScrollingSizeGrowToFitBoardContent|growUnscaledCanvasLayerRect"` returns:
  - `-[CRLInteractiveCanvasController growCanvasAsNeededToRestoreContentOffset:]`
  - "You shouldn't ask to grow the canvas if the canvas doesn't grow in general"
  - "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect."
  - `_shouldCanvasScrollingSizeGrowToFitBoardContent`, `growUnscaledCanvasLayerRect:withViewScale:`

## 17. "Freeform restores the content offset after growth — the same shift trick" — NOT SUPPORTED
- The note (Q8 Inferences) reads `growCanvasAsNeededToRestoreContentOffset:` as "grow, then put the offset back so the picture stays still".
- OBSERVED: the same binary also has `_savedContentOffset`, `_shouldRestoreScrollPointOnNextLayout` and `setP_shouldRestoreScrollPointOnNextLayout:` (`strings -a <Freeform> | grep -iE "RestoreContentOffset|savedContentOffset|RestoreScrollPoint"`). These point to a different meaning: "make the canvas big enough so that a *saved* scroll position can be restored" (for example when a board is reopened or re-laid out). Growth comes first so the old offset fits; it is not a shift to cancel a left/up growth.
- Corroboration (not my own disassembly; I could not get a clean disassembly at that address in this pass): `mac_binary_growth.md` line 112 and `verify_observed_behavior.md` (claim 6 and line 149) disassembled the method and describe it as a thin wrapper that asserts and then calls `growCanvasAsNeededToSetContentOffset:scrollOptions:`, with "nothing in it" about shifting the origin.
- Also: the Q8 Gap says Freeform "asserts it should *not* shrink during a session". The assertion text only says the canvas layer is not expected to shrink inside `-growUnscaledCanvasLayerRect:`. "During a session" is not in the text.
- Effect on the plan: none. The PaperKit shift trick is still needed for CAOCAP (claim 9 proves it). Just do not cite Freeform as using the same trick.

## Unverifiable here
- WWDC25 "Meet PaperKit" (285) uses `PaperMarkup(bounds: view.bounds)` and the quoted narration; WWDC26 "Unwrap PaperKit" (372) uses `pageSize` and says adornments "automatically track zoom and scroll"; WWDC26 203 is about handwriting. I did not re-fetch these pages.
- All screenshot-only claims (clipping, dots over the inset, palette disappearing once after REPLACE, "same screen spot" after KEEP+). The screenshots other than far/near were not kept.
- That the iOS 27.2 PaperKit runtime lives in the shared cache.

## Gist
The lab note holds up well. Every number I could re-check against the logs and SDK matched. The two big lessons are solid: (1) setting a bigger `bounds` on the same `PaperMarkup` is instant and keeps undo and selection, and (2) PaperKit's visible frame is measured from the bounds corner, so growing left/up needs a shift (Arabic users will hit this often). Fixes: replacing the markup is about 45-60x slower, not 10-50x; the "fling stopped" proof is the decel flag, not a total lack of events; and Freeform's `growCanvasAsNeededToRestoreContentOffset:` is most likely about restoring a *saved* scroll position, not the same shift trick.
