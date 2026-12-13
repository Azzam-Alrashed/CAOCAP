# Fact-check: ios_binary_growth.md

Checked 2026-12-12. I tried to prove each claim wrong by re-running the command or re-reading the source myself.

**Verdicts.**
- **CONFIRMED**: I re-checked it and it holds.
- **CORRECTED**: partly wrong, or right for the wrong reason. The fix is given.
- **UNVERIFIABLE**: I could not check it cheaply.

**How I re-checked.**
- **Mac binary:** `strings -a /System/Applications/Freeform.app/Contents/MacOS/Freeform` (74,313 lines), plus `nm -m` and a raw byte search (`LC_ALL=C grep -a`).
- **Freeform version:** 656.40.9.0.2. `sw_vers` reports macOS **27.2.1** (26B131). The note says 27.2.
- **iOS diffs:** I listed every iOS folder in blacktop/ipsw-diffs through the GitHub API (`gh api …/git/trees`). That found 158 pair folders, and **74** of them contain a Freeform diff. I downloaded all 74 as blobs and checked that each file's size matched the size the API reported.

## Summary

| # | Claim (short) | Verdict |
|---|---|---|
| 1 | The iOS Simulator's Freeform.app has no executable | CONFIRMED |
| 2 | Mac match-count table (iOS-only names 0; growCanvasAsNeeded 3; …) | CONFIRMED (small nuance) |
| 3 | List of Mac growth strings | CONFIRMED |
| 4 | List of Mac scroll-view strings | CONFIRMED |
| 5 | "0 `UIScrollView` and 0 `NSScrollView` literal strings" in the Mac binary | **CORRECTED** |
| 6 | iOS-only canvas source files in the 26.4 b2 diff | CONFIRMED, but the cited link is broken |
| 7 | `CRLUIScrollView` added in 26.4 b1, in an alphabetical run of `CRLUI*` names | CONFIRMED, but the cited link is broken |
| 8 | 26.4 b1 scroll-gesture symbols added and removed | CONFIRMED |
| 9 | 27.0 b1 visible-bounds rename ("Scoll" typo), `canvasWillScrollOrZoom`, `VmAutoscroll` removed | CONFIRMED (nuance) |
| 10 | 26.0 b6: `fixedScaledBounds` lost its `contentInset:` argument | CONFIRMED (nuance) |
| 11 | 26.2 b1: chrome-inset zoom symbols added, the version without insets removed | CONFIRMED, but the cited link is broken |
| 12 | Zoom and Scenes timeline (18.0 b4, 18.2 b1, 18.4 b1, 26.0 b1, 27.3 b1) | CONFIRMED |
| 13 | No canvas-growth symbol changed in any diff from 17.5.1 to 27.3 | CONFIRMED (the search list was incomplete) |
| 14 | Press-release quote "expands as content is added to the board" | CONFIRMED |
| 15 | No 16.x to 17.x pair exists in ipsw-diffs | CONFIRMED |
| 16 | All Freeform diffs come from iPhone IPSWs | CONFIRMED |
| 17 | (INFERRED) On the Mac, `CRLScrollView` wraps AppKit's NSScrollView | Supported by stronger evidence |

## Details

### 1. The simulator's Freeform.app has no executable: CONFIRMED (OBSERVED)
- **Command:** `ls` and `find -type f | xargs file | grep Mach-O` on `…/iOS 27.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app`. The runtime is mounted under `/private/var/run/com.apple.security.cryptexd/mnt/…8117…`.
- **Result:** the app has only `Extensions`, `Frameworks`, `PlugIns` and 56 `.lproj` folders. There is no Mach-O file anywhere inside it.

### 2. Mac match-count table: CONFIRMED (OBSERVED)
`grep -c` on the `strings -a` output gives exactly the counts in the note:

| Name | Count |
|---|---|
| Each of the 5 iOS-only names | 0 |
| `growCanvasAsNeeded` | 3 |
| `_shouldCanvasScrollingSizeGrowToFitBoardContent` | 2 |
| `isInfinite` | 2 |
| `CRLCanvasAutoscroll` | 15 |
| `fixedScaledBounds` | 3 |
| `visibleBoundsRectConfigurationUsingEnclosingScrollViewSize` | 1 |
| `canvasWillScrollOrZoom` | 1 |

**Nuance.** The one Mac line that matches `canvasWillScrollOrZoom` is `p_canvasWillScrollOrZoom:`. That is a private Objective-C method, not the Swift `canvasWillScrollOrZoom()` that iOS 27.0 b1 added. So the two platforms have similar names, not the same symbol.

### 3. Mac growth strings: CONFIRMED (OBSERVED)
All of these are present in the Mac binary:
- `growCanvasAsNeededToRestoreContentOffset:` and `growCanvasAsNeededToSetContentOffset:scrollOptions:`
- `TB,N,GisInfinite,VmIsInfinite` and `TB,N,VmInfinite`
- `setShouldCanvasScrollingSizeGrowToFitBoardContent:`
- `-[CRLCanvasLayer p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:]` and `fixedScaledBounds(scrollViewSize:viewScale:)`

I also confirmed the leads from the brief:
- "You shouldn't ask to grow the canvas if the canvas doesn't grow in general"
- "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect."
- `growUnscaledCanvasLayerRect:withViewScale:`
- `_boardItemsToCanvasBounds`
- `-[CRLCanvasAutoscroll p_startAutoscroll:unscaledPoint:unscaledDistancePastVisibleRect:unscaledInset:directions:repeatInterval:]`

### 4. Mac scroll-view strings: CONFIRMED (OBSERVED)
Each of these occurs at least once:
- `BouncelessScrollView`
- `p_setEnclosingScrollViewZoomParameters`, `p_calculatedSizeOfScrollViewEnclosingCanvas` and `p_scaledCanvasScrollViewBounds`
- `setViewScale:andScrollViewFrame:maintainPosition:animated:`
- `mHorizontallyCenteredInScrollView` and `mVerticallyCenteredInScrollView`
- `iOSBoardViewControllerScrollViewIdentifier`
- `CRLScrollViewDelegate` and `-[CRLScrollView p_CRLScrollViewCommonInit]`
- "CRLScrollView -reflectScrolledClipView workaround disabled"
- `CRLMacCanvasView`, `CRLMacCanvasViewController` and `CRLMacCanvasZoomMagnificationGestureRecognizer`

`otool -L` shows that the binary links AppKit.

### 5. "0 NSScrollView literal strings": CORRECTED (OBSERVED)
- **Where the 0 comes from.** `strings -a | grep -c NSScrollView` does give 0. But that zero comes from how the `strings` tool reads the file, not from what is in the binary.
- **Raw byte search:** `LC_ALL=C grep -a -o 'NSScrollView[A-Za-z]*' Freeform` finds `NSScrollView` 8 times, plus `NSScrollViewWillStartLiveScrollNotification` and `NSScrollViewDidEndLiveScrollNotification`.
- **Imports:** `nm -m Freeform` lists `_OBJC_CLASS_$_NSScrollView (from AppKit)` and `_OBJC_METACLASS_$_NSScrollView (from AppKit)`.
- **`UIScrollView`:** really absent. Both `strings` and the raw search give 0.
- **Fix:** the Mac binary does use AppKit's NSScrollView class directly. It has no `UIScrollView`.

### 6, 7, 11. Contents correct, cited links broken: CONFIRMED with a citation fix (OBSERVED)
The content of each claim holds:
- **Claim 6 (26.4 b2):** every source path listed is present under `…/Sources/Freeform/src/freeform/Source/…`. Each appears twice, as a remove/add pair, for example `CRLCanvas/CRLiOSCanvasView.m`, `iOS/Views/CRLiOSCanvasZoomControlViewController.swift`, `CRLCanvas/CRLCanvasAutoscroll.m`, `CRLCanvas/CRLCanvasDotGridLayer.swift` and `CRLApplication/CRLBoardItem+CanvasPositioning.m`.
- **Claim 7 (26.4 b1):** at lines 2624–2631 the diff adds `CRLUIApplication`, `CRLUILayoutContainerView`, `CRLUIMenuController`, `CRLUIPageControl`, `CRLUIScrollView`, `CRLUISlider`, `CRLUITableViewCell` and `CRLUIView`. They appear as quoted strings among other plain text strings (tip-log messages), not among class symbols. That supports the note's own warning that this may only be a list of names.
- **Claim 11 (26.2 b1):** these lines are there: `+ -[CRLInteractiveCanvasController p_targetViewScaleForUnscaledRect:withChromeInsets:]`, `- -[CRLInteractiveCanvasController p_targetViewScaleForUnscaledRect:]`, the three `zoomWithAnimation…withChromeInsets…` variants, and `plus.magnifyingglass` / `minus.magnifyingglass`.

**The problem.** The links the note gives for 26.4 b1, 26.4 b2 and 26.2 b1 use the path `…/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md`, and that returns **HTTP 404**. The working path for these three pairs is `…/MACHOS/Freeform.md`.

In the repo tree, the staged-app path is used by only 19 of the 74 Freeform diffs: 26.5→27.0 b1 and later, plus a few 26.6 pairs. The note's link for 26.5→27.0 b1 works, and so does its 27.2→27.3 b1 link.

### 8. 26.4 b1 scroll-gesture symbols: CONFIRMED (OBSERVED)
- **Added:** `configureScrollGestureForModeTransition(beginningMode:)` (line 3823), `originalScrollGestureAllowedTouchTypes` (4350), `zoomAnimator` (4992) and `_OBJC_CLASS_$_TSUZoomAnimator` (895).
- **Removed:** `_accessibilityScrollToVisible` and `_isViewScrolling`.

### 9. 27.0 b1 visible-bounds rewrite: CONFIRMED, with a nuance (OBSERVED)
- **Removed:** `p_visibleBoundsRectUsingSizeOfEnclosingScrollView:…respectAreaPastScollViewLimit:`, with the "Scoll" typo.
- **Added:** `visibleBoundsRectConfigurationUsingEnclosingScrollViewSize:…respectAreaPastScrollViewLimit:`, plus `canvasWillScrollOrZoom` and `canvasWillScrollOrZoom()`.
- **Removed:** `T@"CRLCanvasAutoscroll",&,N,VmAutoscroll`.
- **Added:** `-[CRLCanvasLayer p_setViewScale:]` with the assertion "p_setViewScale passed NaN newViewScale."

**Nuance.** The Mac 27.2 binary still contains `T@"CRLCanvasAutoscroll",&,N,VmAutoscroll`, `mAutoscroll` and `p_startAutoscroll:…`. So autoscroll was not removed on iOS. Only one property declaration that the iOS build compiled was dropped. (INFERRED) Most likely an iOS-only class stopped holding its own autoscroll object.

### 10. `fixedScaledBounds` lost `contentInset:` in 26.0 b6: CONFIRMED, with a nuance (OBSERVED)
In the 26.0 b5→b6 diff:
- line 206 adds `fixedScaledBounds(scrollViewSize:viewScale:)`;
- line 235 removes `fixedScaledBounds(scrollViewSize:viewScale:contentInset:)`.

**Nuance.** On the Mac 27.2 binary, the Objective-C method `-[CRLCanvasLayer p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:]` still takes an inset. Only the Swift name dropped the argument. (INFERRED) The inset is probably now read from the layer's own state instead of being passed in. "Insets were removed" would be wrong.

### 12. Zoom and Scenes timeline: CONFIRMED (OBSERVED)
- **18.0 b4:** `_didDisableScrolling` (line 128).
- **18.2 b1:**
  - the path `…/CrossPlatformUI/Scenes/CRLScenesNavigatorViewController.swift`;
  - `sceneScaleAndScrollNavigationAnimation(snapshotLayer:sceneRect:)`, `sceneNavigationAnimationType(forSceneRect:)`, `isAnimatingToScene` and `newClippedSnapshotLayerForSceneNavigation()`;
  - `hideScrollIndicatorsForSnapshottingSceneCapture`, `viewScaleTransformAnimation` and `T{CGRect=…},N,R,VsavedUnscaledRect`;
  - the "…should be nearly the same for .scaleAndScroll animation" assertion.
- **18.4 b1:** `-[CRLCanvasLayer endAnimatingViewScaleExternallyWithToken:]`, `beginAnimatingViewScaleExternally` and `CRLCanvasLayer.ExternalViewScaleAnimation`.
- **26.0 b1:** `_TtCC8Freeform37CRLiOSCanvasZoomControlViewController10ZoomButton`, `zoom100PercentAction:`, `Td,N,R,VcanvasViewScale` and four `attachedToZoomControlConstraints …Anchor` strings.
- **27.3 b1:** `makeZoomMenuElement` (line 999).

### 13. No canvas-growth symbol in any diff: CONFIRMED, with a correction to the search list (OBSERVED)
- **Search:** `grep -ciE 'growCanvas|isInfinite|mInfinite|GrowToFit|growUnscaledCanvasLayerRect|boardItemsToCanvasBounds'` over all 74 Freeform diffs gives **0 hits in every file**.
- **Pair count:**
  - The repo has **73** Freeform diffs from 17.5.1→18.0 b1 to 27.3 b1→**b2** (24C5049d), plus one folder named `iPhone17_5`.
  - 5 of them are missing from the README index: 18.5 b-pairs, 18.6 b→RC, 26.6→26.6.1 and 27.3 b1→b2.
  - That explains the note's "68": 73 − 5 = 68. The extra 5 do not change the result.
- **Search list was incomplete.** A broad `grep -iE 'infinite|grow'` also finds things the note's list leaves out:
  - `void CRLGrowPathBoundsAtTFromTypeAndPoints(…)` (27.0 b1), which is about path bounds;
  - `setIsAutogrowingTextBox:` and `TB,N,VisAutogrowingTextBox`, plus `calculateAnchorForAutogrowingTextBox…`, which are about text boxes;
  - `_TtC8Freeform30CRLCommandTableSetCellAutogrow`, which is about table cells.

  None of these is about growing the canvas, so the conclusion stands.

### 14. Press release: CONFIRMED (OBSERVED)
The Apple Newsroom page from December 2022 contains:
- "The infinite canvas expands as content is added to the board";
- "move around the board with support for built-in gestures";
- "iOS 16.2, iPadOS 16.2, or macOS Ventura 13.1".

### 15. No 16.x to 17.5 pair: CONFIRMED (OBSERVED)
The only 16.x folders are `16_7_13→16_7_14` and `16_7_14→16_7_15` (security updates). Neither contains a Freeform diff. The first Freeform diff is `17_5_1_21F90__vs_18_0_22A5282m`.

### 16. iPhone IPSWs only: CONFIRMED (OBSERVED)
- The pair README for 26.3→26.4 b1 lists `iPhone18,1_…_Restore.ipsw`.
- The README index does have an "iPadOS 17.7" section with two pairs, but neither pair folder contains a Freeform diff.

### 17. (INFERRED) `CRLScrollView` wraps NSScrollView: supported by stronger evidence
- `reflectScrolledClipView:` is declared in the macOS SDK's `NSScrollView.h`, at line 68.
- The binary imports `_OBJC_METACLASS_$_NSScrollView`. An app usually needs the metaclass symbol only when it subclasses the class.

So `CRLScrollView` is very likely an NSScrollView subclass. This is still INFERRED, because the superclass was not read from the class data.

## Not checked (UNVERIFIABLE here)
- The "About iPadOS 18 Updates" page content and the iPadOS 17 user-guide summary. I did not re-fetch them, and the note itself says it took the 17.0 guide from a search summary.
- Every behaviour reading: how the shared growth "brain" actually decides when to grow, whether `respectAreaPastScrollViewLimit` means rubber-band overscroll, and the link to Liquid Glass. These are reasonable readings of names; no binary string can prove them.

## What this means for CAOCAP
- **The core story holds.** Canvas growth lives in shared engine code:
  - `CRLInteractiveCanvasController` grows the canvas;
  - `CRLCanvasLayer` turns the board into a fixed scaled size;
  - `CRLCanvasAutoscroll` scrolls while you drag near an edge.

  The platform scroll view underneath is plain AppKit on the Mac and UIKit on iPad. This growth code has not changed since at least iOS 17.5.
- **Two small corrections to carry forward:**
  - The Mac does use NSScrollView. It shows up in the binary; the `strings` tool just doesn't print it.
  - The inset argument moved inside the layer; it was not dropped.
