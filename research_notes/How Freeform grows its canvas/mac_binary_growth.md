# Freeform Mac binary: canvas growth machinery

Scope: how the macOS Freeform app makes its canvas "grow", read straight from the app binary on this Mac (`/System/Applications/Freeform.app/Contents/MacOS/Freeform`, built Nov 6 2026, arm64e slice). Read-only. Nothing in system folders was changed.

Labels used everywhere below:
- **OBSERVED** = seen directly in the binary (a symbol name, a string, a number, or a few disassembled instructions).
- **INFERRED** = my reading of what the observed parts mean together.

"Unscaled" = canvas coordinates before zoom (model space). "Scaled" = after multiplying by the zoom level (`viewScale`).

How the evidence was made (each finding cites one of these):
- **[S1]** `strings -a Freeform > ff_strings.txt` and `grep` (74,313 strings).
- **[S2]** `lipo Freeform -thin arm64e -output ff_arm64e`, then `otool -arch arm64e -oV ff_arm64e` (Objective-C class, method, ivar and property lists). Method names in this binary are stored as relative pointers, so a small Python script (`resolve.py`) read the selector name behind each one. Ivar offsets come from the same `otool -oV` dump.
- **[S3]** `lldb --batch -o "disassemble -s <address> -c <n>" ff_arm64e`. Calls through `objc_msgSend` stubs were labelled with a small script (`stubs.py`) that reads which selector each stub loads (12,576 stubs mapped).
- **[S4]** `xref.py` scans every `bl` instruction (and every `adrp`+`add` pair) in `__text` to find who calls a selector or who uses a string.
- **[S5]** `dyld_info -fixups ff_arm64e` names the imported global behind a GOT slot (for example `CGSizeZero`).
- **[S6]** Same `strings` pass on iWork's drawing engine: `/Applications/Keynote Creator Studio.app/Contents/Frameworks/TSDrawables.framework/Versions/A/TSDrawables`.
- **[S7]** `plutil -p /System/Library/FeatureFlags/Domain/Freeform.plist`.

The scripts and dumps are in the session scratchpad at `/private/tmp/claude-501/s/462396032985/scratchpad/` (folder `growth_mac/`). That folder may be wiped, but every step can be re-run from the commands above.

---

## Which classes, methods and properties own canvas size and growth?

### Takeaway
Growth is split across three objects. **CRLInteractiveCanvasController** (the "brain") decides *how big* the canvas should be. **CRLCanvasLayer** (the big drawing surface) asks the brain for that rectangle and resizes itself and the scroll view. **CRLCanvasAutoscroll** pushes the view past the edge while you drag. A single Freeform switch, `shouldCanvasScrollingSizeGrowToFitBoardContent`, turns on the "grow in every direction to fit the board" mode, and Freeform's board view controller sets it to YES.

### Cited Findings

**The brain: `CRLInteractiveCanvasController` (ICC)** — OBSERVED [S2]:
- Methods: `growUnscaledCanvasLayerRect:withViewScale:`, `growCanvasAsNeededToSetContentOffset:scrollOptions:`, `growCanvasAsNeededToRestoreContentOffset:`, `p_updateCanvasSizeFromLayouts`, `defaultMinimumUnscaledCanvasSize`, `canvasScrollingOutset`, `shouldResizeCanvasToScrollView`, `resizeCanvasOnLayout` / `setResizeCanvasOnLayout:`, `i_shouldAttemptToPreserveContentOffsetAfterFixFrame`, `clampedUnscaledContentOffset:forViewScale:`, `visibleUnscaledRect`, `visibleUnscaledRectIgnoringLimit`, `visibleUnscaledRectForAutoscroll`, `allowAutoscroll`, `allowNegativeAutoscroll`, `canvasEdgeBackgroundColor`, `canvasWillUpdateRepsFromLayouts:`, `setContentOffset:source:scrollOptions:`.
- Property `shouldCanvasScrollingSizeGrowToFitBoardContent` (attribute string `TB,N,V_shouldCanvasScrollingSizeGrowToFitBoardContent`); its getter is `ldrb w0, [x0, #0x2b9]; ret` [S3 at 0x100399a18].
- Property `defaultMinimumUnscaledCanvasSize` (`T{CGSize=dd},R,N`).
- Ivars with offsets [S2]: `mResizeCanvasOnLayout` (0x78, BOOL), `mUnscaledRectToGrowCanvasDuringDynamicOperation` (0x80, CGRect), `mRectToIncludeWhenGrowingCanvasToFitContent` (0xa0, CGRect), `mHasCanvasEverLaidOut` (0x58, BOOL), `mIsDraggingToInsertBoardItems` (0x281, BOOL).

**The surface: `CRLCanvasLayer`** — OBSERVED [S2]:
- Methods: `setUnscaledSize:`, `setUnscaledSize:fixFrame:`, `fixFrameAndScrollView`, `p_fixFrameAndScrollView`, `p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:`, `setContentInset:`, `updateCanvasEdgeLayersIfNecessary`, `setInfinite:` / `isInfinite`, `setHorizontallyCenteredInScrollView:verticallyCenteredInScrollView:fixFrame:`, `p_scrollViewContentOffsetForUnscaledContentCenter:viewScale:contentInset:`.
- Properties: `unscaledSize` (`T{CGSize=dd},N,VmUnscaledSize`), `contentInset` (`T{NSEdgeInsets=dddd},N,VmContentInset`), `infinite` (`TB,N,GisInfinite,VmIsInfinite`), `horizontallyCenteredInScrollView`, `verticallyCenteredInScrollView`, `controller` (weak ICC).
- Four edge layers, as strings: `mTopEdgeLayer`, `mLeftEdgeLayer`, `mBottomEdgeLayer`, `mRightEdgeLayer` [S1].

**The model-side canvas: `CRLCanvas`** — OBSERVED [S2]: `unscaledSize` / `setUnscaledSize:`, `contentInset`, `unscaledRectOfLayouts` (the bounding box of all laid-out items), `convertUnscaledToBoundsRect:` and friends, `isAnchoredAtRight` (called on the canvas object in several places [S4]).

**The scroll view: `CRLScrollView`** (Mac, wraps NSScrollView) — OBSERVED [S2]: `contentSize`, `contentOffset`, `contentInset`, `adjustedContentInset`, `scrollableAreaBounds`, `scrollableAreaContentInsets`, `setContentOffset:animated:`, `scrollRectToVisible:animated:`.

**Autoscroll: `CRLCanvasAutoscroll`** — OBSERVED [S2]: `+startAutoscroll:unscaledPoint:`, `-p_startAutoscroll:unscaledPoint:unscaledDistancePastVisibleRect:unscaledInset:directions:repeatInterval:`, `p_unscaledDeltaForCount:`, `timerFired:`, `p_autoscrollIfPossibleWithDelta:`, `invalidate`; properties `unscaledInset`, `unscaledDistancePastVisibleRect`, `directions` (int), `repeatInterval`, `count`, `lastAutoscrollDelta`, `unscaledAutoscrollPoint`, `adjustedUnscaledAutoscrollPoint`, `target` (`NSObject<CRLCanvasAutoscrollDelegate>`); ivar `_timer` (NSTimer).
- Autoscroll "clients" (implement `unscaledStartAutoscrollThreshold`, `maximumAutoscrollDeltaForCount:`, `allowScrollingOutsideOfBounds`): `CRLRepDragGestureRecognizer`, `CRLKnobDragGestureRecognizer`, `CRLRectangularMarqueeGestureRecognizer`, `CRLDragToInsertController`, `CRLMacCanvasRepDragEventHandler`, `CRLMacCanvasKnobDragEventHandler`, `CRLMacRectangularMarqueeEventHandler`, `CRLWPEditor` (text) [S2].

**Who else plugs in** — OBSERVED [S2]:
- `CRLMacCanvasViewController` has `rectToIncludeWhenGrowingCanvasToFitContent` (the "layer host" can add its own rectangle).
- `CRLMacBoardViewController` (Swift) has `shouldResizeCanvasToScrollView`.
- `disallowCanvasGrowingWhileTracking` is a tracker method; the only Objective-C implementation found is on `CRLFreehandDrawingTracker`, and it returns YES (`mov w0, #0x1; ret`) [S2, S3].

**The switch is turned on by Freeform** — OBSERVED [S3, S4]: the only caller of `setShouldCanvasScrollingSizeGrowToFitBoardContent:` is Swift code in the `CRLMacBoardViewController` area (address 0x100d31134). It passes `mov w2, #0x1` (YES), right after `setWantsLayer:` and `setAlwaysShownPocketEdges:` on the scroll view.

**Name traps (not canvas growth)** — OBSERVED [S2]:
- `mInfinite` / `setInfinite:` from the earlier lead belongs to **`CRLCanvasAlignmentGuide`** (snapping guides that run forever), not the canvas.
- `_boardItemsToCanvasBounds` belongs to **`CRLBoardItemPositioner`** (placing items), not canvas size.
- `contentPadding` / `_contentPadding` belongs to **`CRLMacImageHUDPaddedButtonCell`** (a button), not the canvas.
- "Autogrow" strings are about **table cells and text boxes**, not the canvas.

### Inferences
- INFERRED: Think of it as three layers. (1) The **brain** (ICC) answers "what rectangle must the canvas cover?". (2) The **surface** (CRLCanvasLayer) turns that into a frame size and scroll-view geometry. (3) **Autoscroll** and **content offset requests** are the "pushes" that make the brain recompute.
- INFERRED: `CRLCanvasLayer.infinite` is not what makes Freeform feel endless. No caller of `setInfinite:` targets the canvas layer in the scan [S4: callers are only alignment/spacing guides and tables], and the setter is a plain one-byte store (`strb w2, [x8]` at 0x100094db4) [S3]. Its getter `isInfinite` is read by `CRLCanvasZoomTracker` [S4]. The endless feel comes from the grow-to-fit switch.

### Gaps
- The Swift function that sets the switch has no symbol name, so I can't say exactly which lifecycle step it is (probably view setup).
- Ivar names for some Swift-era ivars (for example offset 0x248) are unreadable in the dump; 0x248 is read by the getter of `shouldPreventSyncingContentOffset` [S2, S3].

---

## What triggers growth? Does it shrink? Does it grow up and left? How is the origin handled?

### Takeaway
Freeform's canvas covers **everything that matters, plus a wide margin, in every direction**: all items, all saved Scenes, what you can see right now, any rectangle someone asked to scroll to, and (during a drag) everything you've touched so far. Coordinates can go **negative** (up and left), so items never move when the canvas grows. Instead, the canvas view's bounds origin moves and the scroll position is corrected so nothing jumps on screen. It never shrinks below the base size. During a drag it only grows; it tidies up after the drag ends.

### Cited Findings

**1. The growth formula — `-[CRLInteractiveCanvasController growUnscaledCanvasLayerRect:withViewScale:]`** (0x100388558) — OBSERVED [S3], call order:
1. `shouldCanvasScrollingSizeGrowToFitBoardContent` → if NO, take the classic iWork branch (step 9).
2. If `mHasCanvasEverLaidOut` (ivar 0x58) is false → `layoutIfNeeded`.
3. `[mCanvas unscaledRectOfLayouts]` (box around all items).
4. For each item in `[[self board] sceneInfos]`: `savedUnscaledRect` → `TSUSizeExpandedToMatchAspectRatio(sceneSize, visibleUnscaledRect.size)` → `TSURectWithCenterAndSize` → `TSUUnionRect` into the content box.
5. `CGRectInset(contentBox, -1194.0, -1194.0)`. The value comes from a constant at 0x10154d7f8, which reads as the double **-1194.0**. Then `CGRectUnion` with the rectangle that was passed in.
6. If `isInDynamicOperation` → `CGRectUnion` with `mUnscaledRectToGrowCanvasDuringDynamicOperation` (ivar 0x80).
7. `CGRectUnion` with `visibleUnscaledRect`; then with `[layerHost rectToIncludeWhenGrowingCanvasToFitContent]`; then with `mRectToIncludeWhenGrowingCanvasToFitContent` (ivar 0xa0).
8. If `isInDynamicOperation` → store the result back into ivar 0x80 (`stp d11,d10,[x19,#0x80]` / `stp d9,d8,[x19,#0x90]`).
9. Classic branch, when the switch is NO: only if `[canvas isAnchoredAtRight]`, or (`resizeCanvasOnLayout` and `TSUUILayoutIsRTL()`), and `shouldPreventSyncingContentOffset` is NO. Then it unions in a 1-point-tall strip covering the visible rectangle's horizontal range, clamped so it never crosses x = 0. The function at 0x100335810 is just a branch to the `TSUUILayoutIsRTL` stub.

**2. The surface applies it and refuses to shrink — `-[CRLCanvasLayer p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:]`** (0x100093cb4) — OBSERVED [S3, S5]:
- If `mUnscaledSize == CGSizeZero` (GOT 0x101902BD0 = `CoreGraphics/_CGSizeZero`), it returns `CGRectZero`.
- Base rectangle = `TSURectWithSize(unscaledSize)`, with origin (0,0). If `[canvas isAnchoredAtRight]` → `CGAffineTransformMakeScale(-1.0, 1.0)` + `CGRectApplyAffineTransform`, which mirrors the base rectangle into negative x.
- It calls `[controller growUnscaledCanvasLayerRect:… withViewScale:…]`, then checks `TSUNearlyContainsRect(grown, base)`. If the grown rectangle does not contain the base, it fires the assertion "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect." (line 897, `mov w4, #0x381`) and keeps the base rectangle.
- Then: `TSUMultiplyRectScalar` by viewScale, add `contentInset`. If there is an enclosing scroll view and `shouldResizeCanvasToScrollView` → make it at least as big as the scroll view minus `scrollableAreaContentInsets`, centring if `horizontallyCenteredInScrollView` / `verticallyCenteredInScrollView` (multiply by -0.5, `TSURoundForScale`). Finally `TSURoundedRectForScale` by `contentsScale`.

**3. Applying it to the view and fixing the scroll position — `-[CRLCanvasLayer p_fixFrameAndScrollView]`** (0x1000943b0) — OBSERVED [S3]:
- It reads `currentlyScrolling` and `isInDynamicOperation` near the top, and can return early.
- It saves `[controller contentOffset]`, then calls `sizeOfScrollViewEnclosingCanvas`, `contentInset` and `p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:`.
- `[canvasView setFrameSize:]`, then compares `bounds` (`CGRectEqualToRect`) and calls `[canvasView setBounds:]`.
- If `[controller i_shouldAttemptToPreserveContentOffsetAfterFixFrame]` → it recomputes using `contentOffset`, `scrollableAreaBounds`, `adjustedContentInset`, `viewScale`, `contentInset`, `isAnchoredAtRight` and `shouldCanvasScrollingSizeGrowToFitBoardContent`, then calls `[controller setContentOffset:source:scrollOptions:]`.
- `i_shouldAttemptToPreserveContentOffsetAfterFixFrame` (0x1003889ac): if grow-to-fit is on → returns NOT `shouldPreventSyncingContentOffset` (ivar 0x248). Otherwise → `resizeCanvasOnLayout && TSUUILayoutIsRTL()`, or `[canvas isAnchoredAtRight]` [S3].

**4. The "base size" path — `-[CRLInteractiveCanvasController p_updateCanvasSizeFromLayouts]`** (0x100397c0c) — OBSERVED [S3]:
- Start from `TSURectWithSize(defaultMinimumUnscaledCanvasSize)`. The base ICC returns `CGSizeZero` (GOT 0x101902BD0 → `_CGSizeZero`) [S3 at 0x100379fa8, S5]. If `isAnchoredAtRight`, x is shifted left by the width.
- `CGRectUnion` with `unscaledRectOfLayouts`, then `CGRectIntersection` with a quarter-plane rectangle: origin (0,0), height `DBL_MAX` (0x7fefffffffffffff), width `DBL_MAX` or `-DBL_MAX` when anchored at right.
- Add `canvasScrollingOutset` (`TSUAddSizes`). The base ICC returns **600 × 600** (a double 600.0 at 0x10154cc60, copied to both width and height) [S3 at 0x100381e3c].
- If `isInDynamicOperation`: width = max(new, current `canvasLayer.unscaledSize.width`), same for height. Then `[canvasLayer setUnscaledSize:]`.

**5. When it runs (the triggers)** — OBSERVED [S3, S4]:
- **After items change layout:** `-[CRLInteractiveCanvasController canvasWillUpdateRepsFromLayouts:]` asks the current tracker `disallowCanvasGrowingWhileTracking`. Then, if `resizeCanvasOnLayout` → `p_updateCanvasSizeFromLayouts`. If `shouldCanvasScrollingSizeGrowToFitBoardContent` → `[canvasLayer fixFrameAndScrollView]`.
- **When code wants to scroll somewhere:** `growCanvasAsNeededToSetContentOffset:scrollOptions:` (0x100383d68) builds `TSURectWithOriginAndSize(offset, visibleUnscaledRect.size)`, stores it in ivar 0xa0 (`mRectToIncludeWhenGrowingCanvasToFitContent`), calls `[canvasLayer fixFrameAndScrollView]`, resets ivar 0xa0 to `CGRectZero`, then calls `setContentOffset:scrollOptions:`. Callers: `scrollRectToVisible:scrollOptions:` and `growCanvasAsNeededToRestoreContentOffset:` [S4].
- **When restoring a saved scroll position:** `growCanvasAsNeededToRestoreContentOffset:` asserts "You shouldn't ask to grow the canvas if the canvas doesn't grow in general" (line 3345, `mov w4, #0xd11`) when the switch is off, then calls the SetContentOffset version with options 0. Its callers are unnamed Swift functions [S4].
- **While dragging (autoscroll):** see the autoscroll findings under the next question. With grow-to-fit on, autoscroll is not clamped, and the "dynamic operation" rectangle keeps growing.
- **Pencil drawing is excluded:** `CRLFreehandDrawingTracker disallowCanvasGrowingWhileTracking` returns YES.

### Inferences
- INFERRED, in plain words: **the canvas = (items + Scenes) with a 1194-point margin on every side, plus wherever you are looking, plus wherever the app is about to scroll you.** Because "wherever you are looking" is always included, you can never be stuck "outside" the canvas. If you scroll toward an edge, the edge moves with you. That is the endless feel.
- INFERRED, on shrinking: two rules work together. (a) It never shrinks below the **base rectangle** (unscaledSize from the origin), and if it would, the assertion fires and the shrink is ignored. (b) **During a drag ("dynamic operation") it only grows**: both the base size (max with the current size) and the grown rectangle (stored in ivar 0x80 and unioned each time) can only get bigger. After the operation ends, the next recompute leaves out the old dynamic rectangle. So the canvas can get smaller then: down to content + 1194 margin + current view. I did not find the code that clears ivar 0x80, so the exact moment it "relaxes" is a gap.
- INFERRED, on up/left growth: yes. The grown rectangle comes from item rectangles and `CGRectInset(-1194)`, and nothing clips it to x ≥ 0 or y ≥ 0 in the grow-to-fit branch. Only the classic `p_updateCanvasSizeFromLayouts` path clips to the positive quarter-plane. So items keep their own (possibly negative) unscaled coordinates.
- INFERRED, on origin handling: the canvas view gets `setFrameSize:` (how big) **and** `setBounds:` (where its coordinate system starts). Putting the grown rectangle's origin (which can be negative) into the bounds origin lets the canvas extend up/left without moving any item. Then `p_fixFrameAndScrollView` recomputes and sets the content offset (`setContentOffset:source:scrollOptions:`), so what is on screen stays put. That is the "content offset compensation".
- INFERRED, RTL: `isAnchoredAtRight` and `TSUUILayoutIsRTL()` are built-in hooks for right-to-left layouts. In the classic path, an RTL canvas is mirrored into negative x (`scale(-1, 1)`) and grows to the left. This matters for an Arabic-first app.

### Gaps
- I could not see the exact early-return condition in `p_fixFrameAndScrollView` (whether resizing is skipped while scrolling outside a dynamic operation), because a register value was not traced. Some scroll-time guard exists (it calls `currentlyScrolling` and `isInDynamicOperation` before resizing), but its exact rule is unconfirmed.
- It is unconfirmed that `sceneInfos` / `savedUnscaledRect` are Freeform's user-facing "Scenes" (saved views). The names strongly suggest it.
- Who clears `mUnscaledRectToGrowCanvasDuringDynamicOperation` at the end of a drag was not found.

---

## Numeric constants (margins, minimum size, autoscroll)

### Takeaway
There are four key numbers: a **1194-point margin** around content (Freeform only), a **600 × 600 scrolling outset** (inherited from iWork), a **zero minimum canvas size**, and autoscroll tuned to a **20-point edge band** and **60-per-second** speed scaling.

### Cited Findings
- **-1194.0** — the `CGRectInset` amount in `growUnscaledCanvasLayerRect:withViewScale:`. Loaded by `adrp x8, 4549; ldr d4, [x8, #0x7f8]` → 0x10154d7f8. This double appears exactly once in Freeform and zero times in iWork's TSDrawables (Python byte search for the packed double) [S3, S6]. OBSERVED.
- **600.0 × 600.0** — `-[CRLInteractiveCanvasController canvasScrollingOutset]` returns the double at 0x10154cc60 (600.0) for both width and height [S3]. OBSERVED. TSDrawables also contains `canvasScrollingOutset` [S6]. OBSERVED.
- **CGSizeZero** — `-[CRLInteractiveCanvasController defaultMinimumUnscaledCanvasSize]` loads GOT 0x101902BD0 = `CoreGraphics/_CGSizeZero` [S3, S5]. OBSERVED.
- **DBL_MAX quarter-plane** — `0x7fefffffffffffff` and `-0x10000000000001` (= -DBL_MAX) used in `p_updateCanvasSizeFromLayouts` [S3]. OBSERVED.
- **20.0 / viewScale** — the first math in `+[CRLCanvasAutoscroll startAutoscroll:unscaledPoint:]` is `fmov d1, #20.0; fdiv d10, d1, d0` (d0 = `[icc viewScale]`). Then it reads `[target unscaledStartAutoscrollThreshold]` (also divided by viewScale), gets `visibleUnscaledRectForAutoscroll`, `CGRectInset`, `CGRectContainsPoint`, `allowAutoscroll` [S3]. OBSERVED.
- **Direction mask 15** — `mov w23, #0xf` before testing `allowedAutoscrollDirections` / `allowNegativeAutoscroll`. The code then sets values 1 and 2 per axis [S3]. OBSERVED.
- **`allowNegativeAutoscroll` = YES** in the base ICC (`mov w0, #0x1; ret` at 0x1003882d8) [S3]. OBSERVED.
- **60.0** — `p_unscaledDeltaForCount:` uses `mov x8, #0x404e000000000000` (= 60.0) and multiplies it by (time since last fire ÷ `repeatInterval`). It also calls `[target maximumAutoscrollDeltaForCount:]` [S3]. OBSERVED.
- **Timer** — `p_startAutoscroll:…` creates an `NSTimer` with `initWithFireDate:interval:target:selector:userInfo:repeats:` (repeats = YES) and adds it to the current run loop for two modes (`arrayWithObjects:count:` with 2). It asserts "This operation must only be performed on the main thread." (line 170) [S3]. OBSERVED.
- **Autoscroll clamp** — `p_autoscrollIfPossibleWithDelta:` reads `[target allowScrollingOutsideOfBounds]` and `shouldCanvasScrollingSizeGrowToFitBoardContent`, then clamps with `fminnm`/`fmaxnm` against `CGRectGetMaxX/MinX/MaxY/MinY`. It then calls `setContentOffset:source:scrollOptions:` and `[target updateAfterAutoscroll:]` [S3]. OBSERVED.

### Inferences
- INFERRED: 1194 is a wide margin: at 100% zoom, more than a screen width of empty space on each side of your content. You can always pan well past your last item, but not forever. The view rectangle keeps getting included, so panning further simply drags the boundary along.
- INFERRED: the 20-point value is an edge band measured in **screen points** (divided by zoom to get canvas units), so the "hot zone" feels the same at any zoom. The 60.0 factor makes autoscroll speed frame-rate independent ("as if at 60 fps").
- INFERRED: when grow-to-fit is on, `p_autoscrollIfPossibleWithDelta:` skips the clamp, so dragging an item past the edge keeps scrolling. The canvas then grows to follow (via the dynamic-operation rectangle).

### Gaps
- The exact values of `repeatInterval`, `unscaledStartAutoscrollThreshold` and `maximumAutoscrollDeltaForCount:` per client were not read. Their implementations are mostly Swift or protocol-only, and no plain Objective-C getter was found for the gesture recognizers.
- iOS/iPadOS Freeform might use different numbers. This is the Mac binary only.

---

## Lineage: the same machinery in iWork's TSD engine

### Takeaway
The whole growth system is inherited from iWork's drawing engine (TSD), renamed from TSD to CRL. Freeform added the "grow to fit the *board*" variant, the `growCanvasAsNeeded…` scroll helpers, the per-tracker "don't grow while drawing" opt-out, the Scenes input, and the 1194 margin.

### Cited Findings
- Present in Keynote's `TSDrawables` [S6], OBSERVED: `TSDInteractiveCanvasController`, `TSDCanvasLayer`, `TSDCanvasAutoscroll`, `growUnscaledCanvasLayerRect:` (one argument, no `withViewScale:`), `shouldCanvasScrollingSizeGrowToFitContent` (no "Board"), `mUnscaledRectToGrowCanvasDuringDynamicOperation`, `rectToIncludeWhenGrowingCanvasToFitContent`, `p_updateCanvasSizeFromLayouts`, `p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:`, `defaultMinimumUnscaledCanvasSize`, `canvasScrollingOutset`, `isAnchoredAtRight`, `i_shouldAttemptToPreserveContentOffsetAfterFixFrame`, `allowNegativeAutoscroll`, `unscaledStartAutoscrollThreshold`, `startAutoscroll:unscaledPoint:`, and the identical assertion "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect."
- Not found in TSDrawables strings [S6], OBSERVED: `growCanvasAsNeededToSetContentOffset:scrollOptions:`, `growCanvasAsNeededToRestoreContentOffset:`, `disallowCanvasGrowingWhileTracking`, "You shouldn't ask to grow the canvas if the canvas doesn't grow in general".
- TSD's autoscroll has `-[TSDAutoscroll i_startAutoscroll:unscaledPoint:directions:repeatInterval:]`. Freeform's adds `unscaledDistancePastVisibleRect:` and `unscaledInset:` [S1, S6]. OBSERVED.
- The double -1194.0 appears 0 times in TSDrawables. 600.0 appears 2 times, 20.0 appears 9 times, 60.0 appears 4 times [S6 byte search]. OBSERVED. (A count is only a hint; the same number can be used for other things.)

### Inferences
- INFERRED: iWork documents (pages, slides) grow only right and down, from a fixed origin (the quarter-plane clip in `p_updateCanvasSizeFromLayouts`), with optional right-anchoring for RTL. Freeform kept that path and layered an "all directions" growth on top.

### Gaps
- I did not disassemble TSD's `growUnscaledCanvasLayerRect:` to compare its formula line by line.

---

## User defaults and feature flags related to canvas size or growth

### Takeaway
I found no user-default key or feature flag that controls canvas size, growth, "infinite" or edge padding. Growth is hard-wired on by the board view controller.

### Cited Findings
- `/System/Library/FeatureFlags/Domain/Freeform.plist` lists 33 flags, all "FeatureComplete": for example `AdaptiveCanvas`, `SnapToGrid`, `EasierConnectionLines`, `MacDrawing`, `Spatial`, `Tables`. None mentions size, growth or infinite canvas [S7]. OBSERVED.
- `AdaptiveCanvas` is about appearance (light/dark), not size. Related symbols: `toggleAdaptiveCanvas unable to resolve a non nil NSAppearance`, `CRLAdaptiveCanvasBackgroundLayer`, `CRLCanvasDotGridBackground setAdaptiveCanvasMode:`, `CRLFeatureFlagGroup isAdaptiveCanvasEnabled` [S1, S2]. OBSERVED.
- A `strings` grep for defaults-style keys with Canvas/Grow/Infinite/Edge/Scroll found only notification/userInfo keys (for example `CRLInteractiveCanvasControllerViewScaleKey`) and per-board state like `isCanvasDotGridEnabled` (a board init parameter), but no size or growth key [S1]. OBSERVED.

### Inferences
- INFERRED: growth behaviour is fixed in code (the switch set to YES by the board view controller, plus constants), not tunable by settings.

### Gaps
- Swift-only `UserDefaults` keys built at runtime would not show up as plain strings. A dynamic check (for example `defaults read com.apple.freeform` after using the app) was not done.

---

### Picture for a designer (INFERRED summary of everything above)

```
                 ┌──────────────────────── grown canvas ─────────────────────────┐
                 │                 1194 pt margin (every side)                    │
                 │    ┌──────── items ∪ Scenes ────────┐                          │
                 │    │  ▢   ▢                          │      ┌─ what you see ─┐  │
                 │    │        ▢          ▢             │      │  (always       │  │
                 │    └─────────────────────────────────┘      │   included)    │  │
                 │                                             └────────────────┘  │
                 │   + any rect the app is about to scroll to                      │
                 │   + during a drag: everything touched so far (only grows)       │
                 └─────────────────────────────────────────────────────────────────┘
 Coordinates can be negative (up/left). The canvas view's bounds origin moves and the
 scroll offset is corrected, so items never jump on screen.
```
