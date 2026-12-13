# Fact-check: mac_binary_growth.md

What I checked: the claims in `mac_binary_growth.md` that matter most for "how does Freeform make its canvas grow". I tried to prove each one wrong by redoing the work from scratch, without reusing the original scripts or dumps.

Binary: `/System/Applications/Freeform.app/Contents/MacOS/Freeform` (57,324,032 bytes, dated Nov 6, fat file with `arm64e` and `arm64e.x1` slices). I only read it.

## How I re-did the evidence (my own tools, not the original scripts)

- `lipo ... -thin arm64e -output ff_arm64e`, then `strings -a` (74,313 lines, the same count as the original).
- `otool -arch arm64e -oV ff_arm64e`. Then I wrote a new resolver (`mo.py` + `meth.py`) that turns each method name back into text and pairs it with its code address. Result: 22,286 methods, 5,401 of them on Swift classes.
- A new objc_msgSend stub labeller (`stubs.py`). It mapped 12,576 stubs, the same number as the original.
- `lldb --batch -o "disassemble -s <addr> -c <n>"` with those labels.
- A new caller scanner (`xref.py`) that checks every `bl` in `__text`.
- `dyld_info -fixups` to name the globals that code loads (GOT slots).
- `strings` and a byte search on Keynote's `TSDrawables`, plus `plutil -p` on the feature-flag plist.

Scripts are in `/private/tmp/claude-501/s/462396032985/scratchpad/vscripts/` and output is in `/private/tmp/claude-501/s/462396032985/scratchpad/vmac/`. Both folders may be wiped later.

Every method address the note gives matched my own mapping exactly. For example, 0x100388558 = `-[CRLInteractiveCanvasController growUnscaledCanvasLayerRect:withViewScale:]` and 0x100093cb4 = `-[CRLCanvasLayer p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:]`.

---

## Verdicts

| # | Claim (short) | Verdict |
|---|---|---|
| 1 | Switch `shouldCanvasScrollingSizeGrowToFitBoardContent` exists; getter is `ldrb w0,[x0,#0x2b9]; ret` | CONFIRMED |
| 2 | Only one place sets the switch (0x100d31134), and it passes YES | CONFIRMED |
| 3 | Growth formula: items + Scenes, inset by -1194, then union with passed rect, drag rect, visible rect, host rect and ivar 0xa0 | CONFIRMED |
| 4 | Margin constant -1194.0 at 0x10154d7f8, found once in Freeform and never in TSDrawables | CONFIRMED (with a counting caveat) |
| 5 | `canvasScrollingOutset` = 600 x 600 | CONFIRMED |
| 6 | `defaultMinimumUnscaledCanvasSize` = CGSizeZero | CONFIRMED |
| 7 | The "never shrink" check (line 897) keeps the base rectangle; anchored-at-right mirrors it with scale(-1, 1) | CONFIRMED |
| 8 | "You shouldn't ask to grow…" assertion is at line 3345, followed by the set-offset call with options 0 | CONFIRMED |
| 9 | `growCanvasAsNeededToSetContentOffset:` puts a rect in ivar 0xa0, fixes the frame, resets it to zero, then scrolls | CONFIRMED |
| 10 | Layout-change trigger; Pencil drawing tracker opts out (returns YES) | CONFIRMED |
| 11 | Name traps: `mInfinite`, `_boardItemsToCanvasBounds`, `contentPadding` are not about the canvas; `CRLCanvasLayer.infinite` is not the endless-feel switch | CONFIRMED |
| 12 | `p_fixFrameAndScrollView` call order (setFrameSize, bounds compare, setBounds, preserve offset) | CONFIRMED |
| 13 | `p_updateCanvasSizeFromLayouts`: quarter-plane clip with DBL_MAX, plus outset, max with current size during a drag | CONFIRMED |
| 14 | `i_shouldAttemptToPreserveContentOffsetAfterFixFrame` rule | CONFIRMED |
| 15 | Autoscroll edge band = 20 / viewScale | CONFIRMED, but 20 is only a fallback |
| 16 | 60.0 in `p_unscaledDeltaForCount:` means "speed as if at 60 fps" | CORRECTED |
| 17 | The listed clients "implement" `maximumAutoscrollDeltaForCount:` and `allowScrollingOutsideOfBounds`; "grow-to-fit skips the clamp" | CORRECTED (partly wrong) |
| 18 | Feature-flag plist has 33 flags | CORRECTED: it has 32 |
| 19 | TSD lineage (which names exist in TSDrawables and which are missing) | CONFIRMED (with a counting caveat) |

---

## Evidence, claim by claim

### 1. The grow-to-fit switch: CONFIRMED (OBSERVED)
- `strings`: `TB,N,V_shouldCanvasScrollingSizeGrowToFitBoardContent` is present.
- In the `otool -oV` property list of `CRLInteractiveCanvasController`, the property sits next to `TB,N,VmResizeCanvasOnLayout`.
- `disassemble -s 0x100399a18 -c 2` shows `ldrb w0, [x0, #0x2b9]` then `ret`.
- The setter `setShouldCanvasScrollingSizeGrowToFitBoardContent:` is at 0x100399a20.

### 2. Freeform turns the switch on in one place: CONFIRMED (OBSERVED)
- `xref.py` finds exactly one `bl` to the setter stub, at **0x100d31134**.
- The instructions just before it are `mov w2,#0x1; bl setWantsLayer:` (twice: the scroll view and its `contentView`), then `mov w2,#0x1; bl setAlwaysShownPocketEdges:`, then `mov w2,#0x1; bl setShouldCanvasScrollingSizeGrowToFitBoardContent:`. So it passes YES.
- Extra detail (OBSERVED): lldb says the surrounding function starts at 0x100d30c1c and has no name. The nearest named method just before it is the small Objective-C setter `CRLMacBoardViewController setPencilKitCanvasView:` (0x100d30bd4). That setter only stores and retains the value, so it is a different function. This agrees with the note's gap: "this Swift function has no name".

### 3. The growth formula: CONFIRMED (OBSERVED)
Disassembly of 0x100388558, in order:
1. `shouldCanvasScrollingSizeGrowToFitBoardContent`. If NO (`cbz`), it jumps to the classic branch at +768.
2. `ldrb w8,[x19,#0x58]`. If that byte is 0, it calls `layoutIfNeeded`.
3. `unscaledRectOfLayouts`.
4. `board` → `sceneInfos`, then a loop (`countByEnumeratingWithState:`) over `savedUnscaledRect` → `TSUCenterOfRect` → `visibleUnscaledRect` → `TSUSizeExpandedToMatchAspectRatio` → `TSURectWithCenterAndSize` → `TSUUnionRect`.
5. `adrp x8,4549; ldr d4,[x8,#0x7f8]; mov.16b v5,v4; bl CGRectInset`. So the same value is used for dx and dy. Then `CGRectUnion` with the incoming rectangle (saved at `[sp]`).
6. `isInDynamicOperation` → `ldp d4..d7,[x19,#0x80/#0x90]` → `CGRectUnion`.
7. `visibleUnscaledRect` → `CGRectUnion`; `layerHost.rectToIncludeWhenGrowingCanvasToFitContent` → `CGRectUnion`; `ldp [x19,#0xa0/#0xb0]` → `CGRectUnion`.
8. `isInDynamicOperation` → `stp d11,d10,[x19,#0x80]; stp d9,d8,[x19,#0x90]; b +940` (return). The drag branch does **not** fall into the classic branch.

Ivar offsets (OBSERVED, `otool -oV`): `mHasCanvasEverLaidOut` = 88 (0x58), `mResizeCanvasOnLayout` = 120 (0x78), `mUnscaledRectToGrowCanvasDuringDynamicOperation` = 128 (0x80, CGRect), `mRectToIncludeWhenGrowingCanvasToFitContent` = 160 (0xa0, CGRect). All match the note.

### 4. The -1194 margin: CONFIRMED (OBSERVED), with a caveat
- Page math: 0x100388000 + 4549 × 0x1000 + 0x7f8 = **0x10154d7f8**. Reading the double there gives **-1194.0**.
- Byte search for the packed double: **1** time in the thin Freeform arm64e slice, **0** times in TSDrawables.
- Caveat: TSDrawables is a fat file (`x86_64 arm64`). The note's other TSD counts (600.0 ×2, 20.0 ×9, 60.0 ×4) count both slices together. I got the same numbers, but they are hints, not per-architecture counts. The zero for -1194 holds either way.

### 5. 600 × 600 scrolling outset: CONFIRMED (OBSERVED)
- 0x100381e3c: `adrp x8,4555; ldr d0,[x8,#0xc60]; mov.16b v1,v0; ret`. That gives address 0x10154cc60, which holds **600.0**, used for both width and height.

### 6. Zero minimum size: CONFIRMED (OBSERVED)
- 0x100379fa8: `adrp x8,5513; ldr x8,[x8,#0xbd0]; ldp d0,d1,[x8]; ret`.
- `dyld_info -fixups`: `__got 0x101902BD0 bind CoreGraphics/_CGSizeZero`.

### 7. The "never shrink" check: CONFIRMED (OBSERVED)
In 0x100093cb4:
- `TSURectWithSize`, then `isAnchoredAtRight`, then `fmov d0,#-1.0; fmov d1,#1.0; bl CGAffineTransformMakeScale; bl CGRectApplyAffineTransform`.
- Then `growUnscaledCanvasLayerRect:withViewScale:` and `TSUNearlyContainsRect(grown, base)`.
- If the check fails, the code goes to the assertion with `mov w4,#0x381` (= 897). After that, at +648..+656, it loads the saved **base** rectangle back into the registers used for the result. So the base rectangle is the one kept, as the note says.
- After that: `TSUMultiplyRectScalar`, `enclosingScrollView`, `shouldResizeCanvasToScrollView`, `scrollableAreaContentInsets`, `horizontallyCenteredInScrollView`, `contentsScale`.

### 8. Restore-offset assertion: CONFIRMED (OBSERVED)
- 0x100383b78: `shouldCanvasScrollingSizeGrowToFitBoardContent` → assertion with `mov w4,#0xd11` (= 3345) → `mov x2,#0x0; bl growCanvasAsNeededToSetContentOffset:scrollOptions:`.
- Callers (OBSERVED): 8 call sites, all inside functions with no name, at 0x1008fddb8, 0x100d54564, 0x100e3b3cc and 0x1011dbb7c–0x1011e08cc.

### 9. Set-offset growth: CONFIRMED (OBSERVED)
- 0x100383d68: `visibleUnscaledRect` → `TSURectWithOriginAndSize` → `stp [x20,#0xa0]/[#0xb0]` → `canvasLayer fixFrameAndScrollView` → load GOT 0x101902BC8 (`dyld_info`: `CoreGraphics/_CGRectZero`) → `stp q0,q1,[x20,#0xa0]` → tail call `b 0x101423380` (`setContentOffset:scrollOptions:`).
- Callers (OBSERVED): `scrollRectToVisible:scrollOptions:` (0x100383990) and `growCanvasAsNeededToRestoreContentOffset:` (0x100383c8c). There are no others.

### 10. Layout trigger and the Pencil opt-out: CONFIRMED (OBSERVED)
- 0x10037a7e8 (`canvasWillUpdateRepsFromLayouts:`) runs `tmCoordinator.controllingTM.tracker` → `respondsToSelector` → `disallowCanvasGrowingWhileTracking`. If that returns YES, `tbnz` → +200 **skips both** `p_updateCanvasSizeFromLayouts` and `fixFrameAndScrollView`. Otherwise it calls `resizeCanvasOnLayout` → `p_updateCanvasSizeFromLayouts`, then `shouldCanvasScrollingSize…` → `layerHost.canvasLayer fixFrameAndScrollView`.
- `disallowCanvasGrowingWhileTracking` has exactly **one** implementation in the metadata: `CRLFreehandDrawingTracker` at 0x1001a8d3c, which is `mov w0,#0x1; ret`.

### 11. Name traps and `infinite`: CONFIRMED (OBSERVED)
- Owners from the ivar lists: `mInfinite` → `CRLCanvasAlignmentGuide` (`TB,N,VmInfinite`). `_boardItemsToCanvasBounds` → `CRLBoardItemPositioner` (an `NSMapTable`). `_contentPadding` → `CRLMacImageHUDPaddedButtonCell`.
- `CRLCanvasLayer setInfinite:` (0x100094db4) is a plain 1-byte store.
- Every `setInfinite:` call site sits inside a method about guides or tables:
  - `CRLCanvasAlignmentGuide initWithType:offset:`
  - `CRLCanvasSpacingGuide initForEdge:…`
  - ICC `translateGuide:toContainerRect:`
  - ICC `clipGuideToContainer:atUnscaledPoint:`
  - `CRLTableLayout additionalGuides` (×2)
- The only `isInfinite` caller is `CRLCanvasZoomTracker zoomWithScale:velocity:locationInView:phase:`.
- Limit (INFERRED): a scan of selector call sites cannot prove which class receives the message. But none of these callers is about canvas size.

### 12. `p_fixFrameAndScrollView`: CONFIRMED (OBSERVED)
- At 0x1000943b0 the calls come in this order: `currentlyScrolling`, `isInDynamicOperation`, `contentOffset`, `p_fixedScaledBounds…`, `setFrameSize:`, `bounds`, `CGRectEqualToRect`, `currentlyScrolling` (a second check before setBounds), `setBounds:`, `i_shouldAttemptToPreserveContentOffsetAfterFixFrame`, `contentOffset`, `setContentOffset:source:scrollOptions:`.
- Small addition: `currentlyScrolling` is asked a second time, right before `setBounds:`.

### 13. `p_updateCanvasSizeFromLayouts`: CONFIRMED (OBSERVED)
- `defaultMinimumUnscaledCanvasSize` → `TSURectWithSize` → `isAnchoredAtRight` with `fcsel`.
- `mov x8,#0x7fefffffffffffff` and `mov x8,#-0x10000000000001` (DBL_MAX and -DBL_MAX).
- Then `unscaledRectOfLayouts` → `CGRectUnion` → `CGRectIntersection` → `canvasScrollingOutset` → `TSUAddSizes`.
- Then `isInDynamicOperation` → `canvasLayer.unscaledSize` twice, with `fcmp/fcsel` (a max on each axis), and finally `setUnscaledSize:`.

### 14. Preserve-offset rule: CONFIRMED (OBSERVED)
- 0x1003889ac: `shouldCanvasScrollingSize…`. If YES, it returns `ldrb [x19,#0x248] ^ 1`.
- Otherwise: `resizeCanvasOnLayout` → `0x100335810` (the RTL check) → `isAnchoredAtRight`.

### 15. 20-point edge band: CONFIRMED, with an important nuance (OBSERVED)
- 0x100130600: `viewScale` → `fmov d1,#20.0; fdiv d10,d1,d0`.
- Then: **if the target responds to** `unscaledStartAutoscrollThreshold`, `d10` is **replaced** by the target's value divided by `viewScale`. So 20 is only the default.
- Then `CGRectInset(visibleUnscaledRectForAutoscroll, d10, d10)`. If the point is still inside that inset rectangle, autoscroll does not start.
- Classes that implement `unscaledStartAutoscrollThreshold` (OBSERVED): only `CRLCanvasKnobTracker` (returns `fmov d0,#20.0`, so 20 again), `CRLKnobDragGestureRecognizer` (reads an ivar) and `CRLMacCanvasKnobDragEventHandler` (computes it). Item drags and marquee selection use the default 20.

### 16. The 60.0 number: CORRECTED
- The note says (INFERRED) that 60.0 "makes autoscroll speed frame-rate independent ('as if at 60 fps')". Disassembly of 0x100131108 shows something else (OBSERVED):
  ```
  bl maximumAutoscrollDeltaForCount:   ; only if target responds
  ucvtf d8, x22                        ; d8 = target's max delta
  b +156
  mov x8,#0x404e000000000000; fmov d8,x8   ; else d8 = 60.0 (fallback)
  timeIntervalSinceReferenceDate - [x20,#0x10] -> d9 (time since last fire)
  d0 = d8 * (d9 / repeatInterval)
  if count <= 24 (0x18): result *= 1 / (26 - count)
  ```
- What 60 really is: the **default maximum autoscroll step per timer tick**. It is used only when the client doesn't supply its own. The `elapsed / repeatInterval` factor is what evens out timer jitter.
- A part the note missed: an **ease-in ramp**. For the first 24 ticks the step is divided by (26 − count), so autoscroll starts slowly and reaches full speed after about 25 ticks.

### 17. Autoscroll clients and the clamp: CORRECTED (partly wrong)
- The note says the listed classes "implement `unscaledStartAutoscrollThreshold`, `maximumAutoscrollDeltaForCount:`, `allowScrollingOutsideOfBounds`". In the class method lists (22,286 methods, Swift classes included), **no class implements `maximumAutoscrollDeltaForCount:` or `allowScrollingOutsideOfBounds`**. Those two names appear only in protocol method lists (optional protocol methods). Only three classes implement the threshold (see 15).
- The clamp in `p_autoscrollIfPossibleWithDelta:` (0x100131304) works like this. If the target responds to `allowScrollingOutsideOfBounds`, its answer is used (`mov x25,x0`). **Otherwise** the code falls back to `shouldCanvasScrollingSizeGrowToFitBoardContent` (`mov x25,x0`). If that flag is true (`tbnz w25`), the code skips the `fminnm`/`fmaxnm` clamp against the `CGRectGetMax/Min X/Y` edges.
- Net result (INFERRED): no client overrides `allowScrollingOutsideOfBounds`, so in practice the note's conclusion holds: with grow-to-fit on, dragging past the edge keeps scrolling without a clamp. But the mechanism is a fallback, not a direct rule.

### 18. Feature flags: CORRECTED
- `plutil -p /System/Library/FeatureFlags/Domain/Freeform.plist` lists **32** top-level flags, all `"DevelopmentPhase" => "FeatureComplete"`. The note said 33.
- A case-insensitive grep for size/grow/infinit/edge/canvas matches only `AdaptiveCanvas`. The conclusion "no growth flag" still holds.

### 19. TSD lineage: CONFIRMED (OBSERVED)
`strings` on TSDrawables, with the number of matches:
- Present: `growUnscaledCanvasLayerRect:` (6), `shouldCanvasScrollingSizeGrowToFitContent` (2), `canvasScrollingOutset` (2), `mUnscaledRectToGrowCanvasDuringDynamicOperation` (2), "expected canvas layer not to shrink…" (4), `-[TSDAutoscroll i_startAutoscroll:unscaledPoint:directions:repeatInterval:]`.
- Missing (0): `growUnscaledCanvasLayerRect:withViewScale:`, `…GrowToFitBoardContent`, `growCanvasAsNeeded`, `disallowCanvasGrowingWhileTracking`, "You shouldn't ask to grow", `unscaledDistancePastVisibleRect`.

---

## Could not verify (static reading only)

- **"Always including the visible rectangle is what makes it feel endless."** The union with `visibleUnscaledRect` is OBSERVED. That it *feels* endless is a behaviour claim. You would need to run the app to check it.
- **Negative coordinates and moving the bounds origin.** `setBounds:` is called (OBSERVED), but I did not trace the bounds origin value to confirm it is negative when the canvas grows up or left.
- **Who clears ivar 0x80 after a drag**, so the canvas can "relax" again. The note also lists this as a gap.
- **`sceneInfos` / `savedUnscaledRect` = the user-facing Scenes.** The names suggest it, but I did not prove it.
- **Whether iPad Freeform uses the same numbers** (1194, 600, 20, 60). This is the Mac binary only.
- **The exact early-return rule** in `p_fixFrameAndScrollView` while scrolling. I did not trace it.

## What this means for CAOCAP (INFERRED)
The core recipe holds up:
- **canvas = (content ∪ Scenes) grown by 1194 on each side ∪ what you can see now ∪ any rectangle you are about to scroll to.**
- During a drag it only grows. It never shrinks below a base size.
- Pencil strokes don't make it grow while you draw.
- Edge autoscroll uses a 20-point screen-space band, and the edge is not clamped when grow-to-fit is on.

One correction for building autoscroll: copy the **ease-in ramp** (step × 1/(26 − tick) for the first ~24 ticks, with a default maximum step of 60). Do not treat 60 as a frame-rate constant.
