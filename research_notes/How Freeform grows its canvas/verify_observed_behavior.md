# Fact-check: observed_behavior.md

The question: how does Freeform make its canvas grow, and how should CAOCAP do the same on PaperKit?

I picked 17 claims from `observed_behavior.md` and tried to prove each one wrong.

Labels:
- **OBSERVED** means I saw it myself: a string, a symbol, a disassembled instruction, or a web page.
- **INFERRED** means it is my reading of that evidence.

Every binary check uses the Mac copy of Freeform 5.1. That is the only copy with an executable. Whatever the Mac does, the iPad may differ.

## Score

| Verdict | Count |
|---|---|
| Confirmed | 8 |
| Refuted or corrected | 7 |
| Unverifiable | 2 |

**The biggest corrections, in one picture:**

```
What the note says                     What the binary actually shows
-----------------------------------    --------------------------------------------------
"canvas has an infinite on/off flag"   The flag exists on the canvas layer, but every
                                       setInfinite: call goes to alignment GUIDES.
                                       It is not the growth switch.
"two separate growth paths"            One switch gates them all:
                                       shouldCanvasScrollingSizeGrowToFitBoardContent
                                       (the Mac board sets it to YES)
"empty margin size: unknown"           canvasScrollingOutset = 600 x 600 (a constant)
"contentPadding = canvas padding"      contentPadding belongs to an image HUD button.
                                       The canvas uses contentInset.
"never shrinks within a session"       It only refuses to shrink DURING a drag.
                                       Otherwise the size is recomputed from content,
                                       so it can shrink.
"growing up/left must work"            The size math counts only content right of and
                                       below (0,0). The anchor flips for right-anchored
                                       canvases (isAnchoredAtRight). Up/left is unproven.
```

## How I checked

Setup (scratch folder: `/private/tmp/claude-501/s/462396032985/scratchpad`):
- `strings -a …/Freeform > ff_strings.txt` (74,313 lines). Version from `defaults read …/Info.plist CFBundleShortVersionString` gives `5.1`.
- `otool -oV …/Freeform > ff_objc.txt`. I used this to find which class owns each property or ivar.
- `lipo -thin arm64e … -output ff_arm64e`, then `dyld_info -objc ff_arm64e` to get method addresses.
- `xcrun llvm-objdump -d --start-address … --stop-address … ff_arm64e` to disassemble.
- `dyld_info -fixups` to name the imported C functions.
- Small Python scripts that resolve the selector stubs and find every caller of a selector. I ran them with `python3 -I`.

---

## Claims

### 1. Apple says "The infinite canvas expands as content is added to the board"
- **Verdict: CONFIRMED (OBSERVED).**
- WebFetch of the Apple Newsroom page (Dec 2022) returned that exact sentence.
- It also returned "Users can seamlessly move around the board with support for built-in gestures" and "up to 100 collaborators in the same board".

### 2. XDA: 100% by default, 400% in, 10% out, "the only technical limits", "borderless"
- **Verdict: CONFIRMED (OBSERVED).**
- WebFetch of the XDA guide (Mahmoud Itani, updated May 10 2023) returned all four quotes as the note gives them.
- One small difference: the page reads "an infinite white space for expressing yourself". The note shortens this to "can just be an infinite white space".
- The page does not name a platform for the zoom range.

### 3. The Mac binary hard-codes a recommended zoom of 0.1 to 4.0
- **Verdict: CONFIRMED (OBSERVED).**
- `+[CRLInteractiveCanvasController minimumRecommendedViewScale]` at `0x100DFA408` loads the 64-bit pattern `0x3FB999999999999A`, which is 0.1.
- `+maximumRecommendedViewScale` at `0x100DFA41C` is `fmov d0, #4.0`.
- These are the "recommended" values. The canvas layer also has its own `mMinimumPinchViewScale` and `mMaximumPinchViewScale`, and I did not trace those.

### 4. "The canvas has an on/off infinite flag: `isInfinite`, `mInfinite`, `setInfinite:`"
- **Verdict: CORRECTED (OBSERVED).** The note mixes two different classes.
  - `TB,N,GisInfinite,VmIsInfinite` belongs to **`CRLCanvasLayer`**.
  - `TB,N,VmInfinite` (`mInfinite`) belongs to **`CRLCanvasAlignmentGuide`**. These are the snapping guide lines, not the canvas.
- Every direct call to `setInfinite:` in the binary goes to a guide, never to the canvas layer. The callers are:
  - `-[CRLCanvasAlignmentGuide initWithType:offset:]`
  - `-[CRLCanvasSpacingGuide initForEdge:…]`
  - `-[CRLInteractiveCanvasController translateGuide:toContainerRect:]`
  - `clipGuideToContainer:atUnscaledPoint:`
  - `CRLTableLayout additionalGuides`
- The only reader of `isInfinite` I found is `-[CRLCanvasZoomTracker zoomWithScale:velocity:locationInView:phase:]`.
- INFERRED: `isInfinite` on the canvas layer is a zoom-time detail. It is not the switch that makes the board grow. See claim 5 for the real switch.

### 5. A flag `_shouldCanvasScrollingSizeGrowToFitBoardContent` exists
- **Verdict: CONFIRMED (OBSERVED).** It is stronger than the note says.
- It is a property on `CRLInteractiveCanvasController`, stored at byte offset `0x2b9`.
- `-[CRLMacBoardViewController setPencilKitCanvasView:]` sets it to **YES**: `mov w2, #0x1` at `0x100d31130`, then `setShouldCanvasScrollingSizeGrowToFitBoardContent:`.
- It is read in about 15 methods, including:
  - `clampedUnscaledContentOffset:forViewScale:`
  - `p_computeClampedUnscaledContentOffsetWithTargetRect:…`
  - `zoomToFitAllContent`
  - `-[CRLCanvasAutoscroll p_autoscrollIfPossibleWithDelta:]`
  - `-[CRLCanvasLayer p_fixFrameAndScrollView]`
  - `growUnscaledCanvasLayerRect:withViewScale:`
  - the zoom tracker
- INFERRED: this one flag is the master "board grows" switch. Scrolling, clamping, zoom and autoscroll all check it.

### 6. "Two separate growth paths": one grows to fit content, the other grows during a drag or a scroll-to-offset
- **Verdict: CORRECTED (OBSERVED).** They are one system behind one switch.
- `-[CRLInteractiveCanvasController growCanvasAsNeededToRestoreContentOffset:]` at `0x100383B78` does three things in order:
  1. Its first call is `shouldCanvasScrollingSizeGrowToFitBoardContent`.
  2. If that is NO, it fires the assertion "You shouldn't ask to grow the canvas if the canvas doesn't grow in general".
  3. It then calls `growCanvasAsNeededToSetContentOffset:scrollOptions:` with options 0.
- So "the canvas grows in general" means exactly that grow-to-fit flag is on.
- The method names in the note are all real (string counts ≥ 1).

### 7. A no-shrink guard; the note infers "a one-way ratchet within a session: the canvas layer refuses to shrink"
- **Verdict: The assertion text is CONFIRMED. The ratchet inference is REFUTED.**
- OBSERVED: the string "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect." is real. A code scan shows where it is referenced:
  - inside `-[CRLCanvasLayer p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:]` (offset `0x248`), which calls `growUnscaledCanvasLayerRect:withViewScale:`;
  - in a Swift twin next to the path `…/Animation/Canvas/CRLCanvasLayerAnimator.swift` and the string `fixedScaledBounds(scrollViewSize:viewScale:)`.
  - So the guard only protects one step: turning a grow request into layer bounds.
- OBSERVED: `-[CRLInteractiveCanvasController p_updateCanvasSizeFromLayouts]` (`0x100397C0C`) works like this:
  1. It computes a new size from the content.
  2. It calls `isInDynamicOperation` and branches with `cbz w0` at `0x100397cfc`.
  3. Only during a drag, resize or rotate does it keep `max(new, current canvasLayer.unscaledSize)` per axis, using the `fcmp`/`fcsel mi` pairs.
  4. Otherwise it calls `setUnscaledSize:` with the new value directly.
- INFERRED: the board does not shrink in the middle of a drag. Once the drag ends, the size is recomputed from the content. So it can shrink, for example after you delete things. This is unmeasured by hand.

### 8. "The size of the empty margin past content: unknown"
- **Verdict: CORRECTED (OBSERVED).** There is a concrete number.
- `-[CRLInteractiveCanvasController canvasScrollingOutset]` (`0x100381E3C`) loads one double from `__TEXT,__const` at `0x10154cc60` into both width and height. That value is **600.0**.
- It is called from `p_updateCanvasSizeFromLayouts`. The result goes through `TSGeometry/_TSUAddSizes`, resolved by `dyld_info -fixups`.
- `defaultMinimumUnscaledCanvasSize` loads `CoreGraphics/_CGSizeZero`, so the minimum canvas size is 0 x 0.
- INFERRED: canvas size = how far the content reaches from the origin, plus 600 unscaled points. I could not tell whether the 600 is added once or per side, or how the visible screen size is added on top. The method `sizeOfScrollViewEnclosingCanvas` exists, but I did not trace `p_fixFrameAndScrollView`.

### 9. "The scroll area is the bounding box of all items (from `_boardItemsToCanvasBounds`), plus padding, plus the visible screen"
- **Verdict: CORRECTED (OBSERVED).**
- `_boardItemsToCanvasBounds` is an ivar of **`CRLBoardItemPositioner`**, which places items. It does not feed the canvas size.
- The real calculation in `p_updateCanvasSizeFromLayouts` runs in this order:
  1. `defaultMinimumUnscaledCanvasSize` turned into a rect at the origin;
  2. `CGRectUnion` with `unscaledRectOfLayouts`;
  3. `CGRectIntersection` with a quadrant rect;
  4. take the size;
  5. `TSUAddSizes` with `canvasScrollingOutset`.
- The quadrant step is explained in claim 10. The "plus visible screen" part is unverified.

### 10. "Growing up and to the left must work"
- **Verdict: CONTESTED / REFUTED as reasoning. The outcome is unverified.**
- OBSERVED: in `p_updateCanvasSizeFromLayouts`:
  - `d12 = 0x7fefffffffffffff`, which is DBL_MAX (the largest double).
  - `d13` is set by `fcsel` to DBL_MAX or −DBL_MAX, depending on `[[self canvas] isAnchoredAtRight]`.
  - The content rect is then intersected with `CGRect(0, 0, d13, d12)`.
- OBSERVED: `-[CRLCanvas isAnchoredAtRight]` and `setIsAnchoredAtRight:` exist. Both `CRLCanvasLayer p_fixFrameAndScrollView` and the zoom tracker read it.
- OBSERVED: `-[CRLInteractiveCanvasController allowNegativeAutoscroll]` returns the constant YES (`mov w0, #0x1; ret`). It is read in `+[CRLCanvasAutoscroll startAutoscroll:unscaledPoint:]`.
- OBSERVED: `growCanvasAsNeededToRestoreContentOffset:` is a thin wrapper (see claim 6). Nothing in it suggests it exists to shift the origin when the canvas grows up or left. The note's reason for "must work" is unsupported.
- INFERRED: the size math only counts content to the right of and below (0,0). When the canvas is right-anchored, it counts content to the left of and below (0,0) instead. That is a right-to-left-friendly mode, and it matters for CAOCAP, which is Arabic-first.
  - How Freeform handles an item dragged above or before the origin (block it, shift everything, or something else) is unknown. Autoscroll toward negative coordinates is allowed.
  - This is the most important thing to test by hand.

### 11. `contentPadding` (`T{NSEdgeInsets=dddd},N,V_contentPadding`) is the canvas padding
- **Verdict: REFUTED (OBSERVED).**
- In the `otool -oV` dump it belongs to `CRLMacImageHUDPaddedButtonCell` and `CRLMacImageHudPaddedButton`, which are buttons in an image HUD.
- The canvas's own inset is `CRLCanvasLayer`'s `T{NSEdgeInsets=dddd},N,VmContentInset` (`mContentInset`).
- `Td,N,V_unscaledInset` is real and belongs to `CRLCanvasAutoscroll`. That is the edge zone for autoscroll, not padding.

### 12. Autoscroll near the edge: `-[CRLCanvasAutoscroll p_startAutoscroll:unscaledPoint:unscaledDistancePastVisibleRect:unscaledInset:directions:repeatInterval:]` and `visibleUnscaledRectForAutoscroll`
- **Verdict: CONFIRMED (OBSERVED).**
- Both strings are present. `visibleUnscaledRectForAutoscroll` is a property of `CRLInteractiveCanvasController`.
- `p_autoscrollIfPossibleWithDelta:` checks the grow-to-fit flag twice.

### 13. `BouncelessScrollView` exists; no `RubberBand`, `rubberBand` or `Elastic`; it may be a helper view, not the canvas
- **Verdict: CONFIRMED (OBSERVED).**
- The counts are 1, 0, 0, 0. A case-insensitive search for "bounce" finds only `BouncelessScrollView`, `debounceInterval` and `viewportChangeDebounceTimer`.
- INFERRED, and supporting the note: the strings next to `BouncelessScrollView` are `CRLMacOutlineViewDelegate`, `CRLMacOutlineView` and `CRLEmptyFolderView`. That points to the sidebar or folder list, not the canvas.
- Also OBSERVED: `setPencilKitCanvasView:` turns on the board scroll view's scrollers (`setHasVerticalScroller: YES`, `setHasHorizontalScroller: YES`, `setAutohidesScrollers: YES`).

### 14. "No symbol names overscroll growth"
- **Verdict: CONFIRMED (OBSERVED).** `overscroll` and `Overscroll` both have 0 matches.
- INFERRED: this fits claim 8. The "endless" feel comes from a 600-point margin past the content, not from growing as you pan into empty space.

### 15. Menu strings and selectors: "Zoom to Fit Content", "Zoom to Selection", `zoomToFitAllContent:`, `minimumViewScale` / `maximumViewScale`, `_initialViewScale`
- **Verdict: CONFIRMED (OBSERVED).** All are present.
- Precision:
  - `minimumViewScale` and `maximumViewScale` are on the Swift class `CRLMacBoardViewController`.
  - `_initialViewScale` and `visibleUnscaledBoundsAtEndOfZoom` are on `CRLCanvasZoomTracker`.
  - `zoomToFitAllContent` reads the grow-to-fit flag and `defaultMinimumUnscaledCanvasSize`.

### 16. `SpatialFreeform.loctable` is in the Mac app
- **Verdict: CONFIRMED (OBSERVED).** `find …/Resources -maxdepth 2 -name "*.loctable"` lists it.
- The link to the visionOS edition is the note's inference. I did not check it.

### 17. `visibleUnscaledRectIgnoringLimit` means "some limit applies to the visible rect"
- **Verdict: UNVERIFIABLE.**
- The symbol exists: `-[CRLInteractiveCanvasController visibleUnscaledRectIgnoringLimit]` at `0x100388258`, and there is also `visibleBoundsRectIgnoringLimit`.
- I did not trace what "limit" means.

### 18. "Mac and iPad share the controller, so the growth rules are likely the same"
- **Verdict: UNVERIFIABLE.** The Simulator copy has no executable, and I had no iPad binary.
- Note that the Mac sets the switch inside a Mac-only class (`CRLMacBoardViewController`). Where the iPad sets it is unknown.

---

## What this means for CAOCAP on PaperKit (INFERRED)

1. **Use one "grows" switch, then compute the size from content.** Freeform's recipe on Mac:
   - take the content rect, joined with the origin;
   - clip it to one quadrant (which quadrant depends on the anchor side);
   - add a 600-point margin;
   - set that as the canvas size.

   The PaperKit equivalent: recompute the `PaperMarkup` bounds as content bounds plus margin, instead of the fixed 3000 x 3000.
2. **Do not shrink during a drag.** Keep `max(old, new)` while a drag is active, and allow shrinking only after it ends.
3. **Grow before navigating.** Zoom-to-fit, restoring a saved position and similar jumps should grow the area first, then scroll. That is what `growCanvasAsNeededToSetContentOffset:scrollOptions:` does.
4. **Think about the anchor for right-to-left.** Freeform's `isAnchoredAtRight` flips which side the canvas grows toward. CAOCAP is Arabic-first, so it should decide on purpose whether the board grows toward the left.
5. **Test by hand before building:** drag a note past the top-left (and top-right) edge, and delete content to see whether the board shrinks. The binary leaves both of these open.
