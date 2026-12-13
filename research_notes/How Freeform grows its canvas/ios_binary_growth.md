# Freeform iOS/iPad build: scroll view and growth classes

Researched 2026-12-12. Current releases are iOS/iPadOS/macOS 27.2.

**What this note covers.** What public binary diffs show about how Freeform's iPad/iPhone canvas scrolls, zooms and grows, and how that compares with the Mac app on this computer.

**Labels.**
- **OBSERVED** = seen directly: a symbol in a diff, a string in the Mac binary, or text on an Apple page.
- **INFERRED** = my reading of what I saw.

**How the diffs were read.** Each Freeform diff from [blacktop/ipsw-diffs](https://github.com/blacktop/ipsw-diffs) was downloaded and searched in full. This replaces the partial, summarized reads in the earlier note.
- **Release pairs:** 68 pairs, from iOS 17.5.1 to 27.3 beta, taken from the README index.
- **Command:** `curl -sL https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/<pair>/MACHOS/Freeform.md`. Newer pairs use `…/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md`.
- **Search:** `grep -niE 'infinite|grow|autoscroll|ScrollView|contentInset|contentOffset|zoom|viewScale|unscaled|visibleRect|scroll…'`.
- **Mac side:** `strings -a /System/Applications/Freeform.app/Contents/MacOS/Freeform` (macOS 27.2, Freeform 656.40.9), then `grep -c`.

**One limit to keep in mind.** An ipsw-diff only lists strings that were **added or removed** between two builds. If a symbol never changed, it never shows up.
- So the absence of a growth symbol from the iOS diffs does **not** mean iOS lacks it.
- No full iOS Freeform symbol list was available. The iOS Simulator runtime's `Freeform.app` has no executable (`ls` of `…/iOS 27.2.simruntime/…/Applications/Freeform.app/` shows only Extensions, Frameworks, PlugIns and lproj folders).

## 1. Which iOS-only classes or symbols relate to the canvas scroll view, zoom, growth, autoscroll, content inset or "infinite"?

### Takeaway
On iPad, Freeform's canvas sits inside a UIKit scroll view that Freeform wraps in its own iOS-only classes:
- `CRLiOSCanvasView` and `CRLiOSCanvasViewController`;
- a gesture blocker, `CRLiOSPreventScrollGestureRecognizer`;
- a zoom control, `CRLiOSCanvasZoomControlViewController` (with a `ZoomButton`);
- since iOS 26.4, a class name `CRLUIScrollView`.

None of these names exist in the Mac binary. The Mac uses AppKit classes instead: `CRLScrollView` and `CRLMacCanvasView`/`CRLMacCanvasViewController`.

The **growth logic itself is shared code**, and the same names appear on both platforms:
- `CRLInteractiveCanvasController growCanvasAsNeeded…`
- `CRLCanvasLayer` "fixed scaled bounds"
- `CRLCanvasAutoscroll`

No growth symbol (`grow…Canvas`, `isInfinite`, `…GrowToFitBoardContent`) was added or removed in any iOS diff from 17.5.1 to 27.3. The growth design has been stable for at least that long.

### Cited Findings

**iOS-only canvas source files (OBSERVED).** These are build-path strings in the iOS 26.4 beta 2 diff (23E5218e), under `Sources/Freeform/src/freeform/Source/`. A compiled-in file path is evidence that the file exists. — [ipsw-diffs 26.4b1→b2](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_4_23E5207q__vs_26_4_23E5218e/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **Canvas core:** `CRLCanvas/CRLiOSCanvasView.m` and `CRLCanvas/CRLiOSCanvasViewController.m`.
- **Gestures:** `CRLCanvas/CRLiOSPreventScrollGestureRecognizer.m`, `CRLCanvas/CRLiOSPencilDownGestureRecognizer.m`, `CRLCanvas/CRLiOSKnobDragGestureRecognizer.m` and `CRLCanvas/CRLiOSMultiSelectGestureRecognizer.m`.
- **Pointer and menus:** `CRLCanvas/CRLiOSCanvasPointerInteractionDelegate.m` and `CRLCanvas/CRLiOSCanvasContextMenuInteractionDelegate.m`.
- **Drag and drop:** `CRLKit/CRLiOSCanvasDragInteractionDelegate.m`, `CRLKit/CRLiOSCanvasDraggingContext.m` and `CRLKit/CRLiOSCanvasDropInteractionDelegate.m`.
- **Zoom control:** `iOS/Views/CRLiOSCanvasZoomControlViewController.swift`.
- **Board screen and PencilKit:** `iOS/Views/CRLiOSBoardViewController.swift` and `iOS/Views/CRLiOSPencilKitCanvasViewController.swift`.

**Shared canvas files in the same iOS build (OBSERVED).** Same diff and same folder:
- `CRLCanvas/CRLCanvasAutoscroll.m`
- `CRLCanvas/CRLInteractiveCanvasController.m` and `.swift`
- `CRLCanvas/CRLCanvasLayer.m`, `CRLCanvas/CRLCanvas.m`, `CRLCanvas/CRLCanvasLayout.m` and `CRLCanvas/CRLCanvasLayoutController.m`
- `CRLCanvas/CRLTilingLayer.m` and `CRLCanvas/CRLSixChannelTilingLayer.m`
- `CRLCanvas/CRLCanvasDotGridBackground.swift` and `CRLCanvas/CRLCanvasDotGridLayer.swift`
- `CRLApplication/CRLBoardItem+CanvasPositioning.m`
- — [same diff](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_4_23E5207q__vs_26_4_23E5218e/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Where the iOS paths changed (OBSERVED).** The same iOS file paths appear as remove/add pairs whenever Apple's build folder changed:
- 26.1 → 26.2 b1: `Sources/Freeform/Source/…` became `Sources/Freeform/src/freeform/Source/…`.
- 26.3 → 26.4 b1 and 26.4 b1 → b2: temporary-directory prefixes.
- — [26.1→26.2b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_1_23B85__vs_26_2_23C5027f/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md); [26.3→26.4b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_3_23D127__vs_26_4_23E5207q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**`CRLUIScrollView` (OBSERVED).** Added in iOS 26.4 b1 (23E5207q). It sits in an alphabetical run of new strings: `CRLUIApplication`, `CRLUILayoutContainerView`, `CRLUIMenuController`, `CRLUIPageControl`, `CRLUIScrollView`, `CRLUISlider`, `CRLUITableViewCell`, `CRLUIView`. — [26.3→26.4b1, line ~2628](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_3_23D127__vs_26_4_23E5207q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Scroll-gesture symbols (OBSERVED).**
- **iOS 26.4 b1 added:** `configureScrollGestureForModeTransition(beginningMode:)`, `originalScrollGestureAllowedTouchTypes`, `TSUZoomAnimator` (imported from the embedded TSUtility framework) and `zoomAnimator`.
- **iOS 26.4 b1 removed:** `_isViewScrolling` and `_accessibilityScrollToVisible`.
- — [26.3→26.4b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_3_23D127__vs_26_4_23E5207q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **iOS 18.0 b4 (22A5316j) added:** `_didDisableScrolling`. — [18.0 b3→b4](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_0_22A5307i__vs_18_0_22A5316j/MACHOS/Freeform.md)

**Visible-area calculation (OBSERVED).** In iOS 27.0 b1:
- Removed: `p_visibleBoundsRectUsingSizeOfEnclosingScrollView:respectObscuredFrame:respectSafeArea:respectObscuringRects:respectAreaPastScollViewLimit:`. Note the misspelling "Scoll".
- Added: `visibleBoundsRectConfigurationUsingEnclosingScrollViewSize:respectObscuredFrame:respectSafeArea:respectObscuringRects:respectAreaPastScrollViewLimit:`.
- Also added: `canvasWillScrollOrZoom` / `canvasWillScrollOrZoom()`.
- Removed: the property string `T@"CRLCanvasAutoscroll",&,N,VmAutoscroll`.
- — [26.5→27.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Canvas size and content inset (OBSERVED).** In iOS 26.0 b5 → b6 (23A5297i), the Swift function `fixedScaledBounds(scrollViewSize:viewScale:contentInset:)` was replaced by `fixedScaledBounds(scrollViewSize:viewScale:)`. In other words, the content-inset argument was dropped. — [26.0 b5→b6](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_0_23A5287g__vs_26_0_23A5297i/MACHOS/Freeform.md)

**Zoom (OBSERVED).**
- **iOS 26.0 b1 added:**
  - `_TtCC8Freeform37CRLiOSCanvasZoomControlViewController10ZoomButton`, which is the Swift class `CRLiOSCanvasZoomControlViewController.ZoomButton`;
  - `zoom100PercentAction:`;
  - `Td,N,R,VcanvasViewScale`;
  - `attachedToZoomControlConstraints …Anchor`.
  - — [18.5→26.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_5_22F76__vs_26_0_23A5260n/MACHOS/Freeform.md)
- **iOS 26.2 b1:**
  - Added `-[CRLInteractiveCanvasController p_targetViewScaleForUnscaledRect:withChromeInsets:]` and `zoomWithAnimation:toUnscaledRect:withChromeInsets:` (plus a `…layoutOffscreenContent:completionBlock:` variant and `zoomWithAnimationToUnscaledRect:withChromeInsets:`).
  - Removed `-[CRLInteractiveCanvasController p_targetViewScaleForUnscaledRect:]`, the version without insets.
  - Added the icons `plus.magnifyingglass` and `minus.magnifyingglass`.
  - — [26.1→26.2b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_1_23B85__vs_26_2_23C5027f/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **iOS 18.4 b1 added:** `-[CRLCanvasLayer endAnimatingViewScaleExternallyWithToken:]`, `beginAnimatingViewScaleExternally` and `CRLCanvasLayer.ExternalViewScaleAnimation`. — [18.3.1→18.4b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_3_1_22D72__vs_18_4_22E5200s/MACHOS/Freeform.md)
- **iOS 27.0 b1 added:** `-[CRLCanvasLayer p_setViewScale:]`, with the assertion "p_setViewScale passed NaN newViewScale." — [26.5→27.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **iOS 27.3 b1 added:** `makeZoomMenuElement`. — [27.2→27.3b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/27_2_24B115_vs_27_3_24C5037i/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Jumping to a saved area: Scenes (OBSERVED).** iOS 18.2 b1 (22C5109p) added:
- the source file `CrossPlatformUI/Scenes/CRLScenesNavigatorViewController.swift`;
- `sceneScaleAndScrollNavigationAnimation(snapshotLayer:sceneRect:)`, `sceneNavigationAnimationType(forSceneRect:)`, `isAnimatingToScene` and `newClippedSnapshotLayerForSceneNavigation()`;
- `hideScrollIndicatorsForSnapshottingSceneCapture`, `viewScaleTransformAnimation` and `T{CGRect…},N,R,VsavedUnscaledRect`;
- the assertion text "From (…) and to (…) view scale values should be nearly the same for .scaleAndScroll animation".
- — [18.1→18.2b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_1_22B82__vs_18_2_22C5109p/MACHOS/Freeform.md)

**Things that matched the search but are not canvas growth (OBSERVED).** "Autogrow" strings are about **table cells**: "Cells automatically grow to fit content.", `isCellAutogrowOn` and `updateSizeForAutogrowCellIfNeeded(with:)`. The `_TSUGrowRectToPoint` and `_TSUNearestPointOnInfiniteLineToPoint` imports (26.4 b1) are geometry helpers from TSUtility. — [26.1→26.2b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_1_23B85__vs_26_2_23C5027f/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md); [26.3→26.4b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_3_23D127__vs_26_4_23E5207q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Mac side for comparison (OBSERVED).** Command: `strings -a /System/Applications/Freeform.app/Contents/MacOS/Freeform | grep …`.

| Kind of name | Count of matching lines in the Mac binary |
|---|---|
| iOS-only names: `CRLiOSCanvasView`, `CRLiOSCanvasViewController`, `CRLUIScrollView`, `CRLiOSPreventScrollGestureRecognizer`, `CRLiOSCanvasZoomControlViewController` | 0 each |
| Shared growth names: `growCanvasAsNeeded` | 3 |
| `_shouldCanvasScrollingSizeGrowToFitBoardContent` | 2 |
| `isInfinite` | 2 |
| `CRLCanvasAutoscroll` | 15 |
| `fixedScaledBounds` | 3 |
| `visibleBoundsRectConfigurationUsingEnclosingScrollViewSize` | 1 |
| `canvasWillScrollOrZoom` | 1 |

- **Mac growth strings:** `growCanvasAsNeededToRestoreContentOffset:`, `growCanvasAsNeededToSetContentOffset:scrollOptions:`, `TB,N,GisInfinite,VmIsInfinite`, `TB,N,VmInfinite`, `setShouldCanvasScrollingSizeGrowToFitBoardContent:`, and both `p_fixedScaledBoundsForScrollViewSize:viewScale:contentInset:` (ObjC) and `fixedScaledBounds(scrollViewSize:viewScale:)` (Swift).
- **Mac scroll-view strings:**
  - `CRLScrollView`, `CRLScrollViewDelegate` and `p_CRLScrollViewCommonInit`;
  - "CRLScrollView -reflectScrolledClipView workaround disabled";
  - `BouncelessScrollView`;
  - `p_setEnclosingScrollViewZoomParameters`, `p_calculatedSizeOfScrollViewEnclosingCanvas` and `p_scaledCanvasScrollViewBounds`;
  - `setViewScale:andScrollViewFrame:maintainPosition:animated:`;
  - `mHorizontallyCenteredInScrollView` and `mVerticallyCenteredInScrollView`;
  - `iOSBoardViewControllerScrollViewIdentifier`.
- **Mac canvas and zoom classes:** `CRLMacCanvasView`, `CRLMacCanvasViewController` and `CRLMacCanvasZoomMagnificationGestureRecognizer`.
- **Mac links AppKit** (`otool -L`). The binary has 0 `UIScrollView` and 0 `NSScrollView` literal strings.

### Inferences
- **(INFERRED) The scroll view is a platform layer; the growth brain is shared.** On the Mac, `CRLScrollView` wraps AppKit's NSScrollView: `reflectScrolledClipView` is an NSScrollView method. On iPad, the canvas lives in UIKit's UIScrollView via `CRLiOSCanvasView`/`CRLiOSCanvasViewController`, probably in a `CRLUIScrollView` wrapper since 26.4. The deciding code is shared and named the same on both platforms:
  - `CRLInteractiveCanvasController` decides when to grow (`growCanvasAsNeeded…`);
  - `CRLCanvasLayer` turns the board into a scrollable size (`fixedScaledBounds…`);
  - `CRLCanvasAutoscroll` handles scrolling while you drag near an edge.
  The binaries only show names, so this is a reading of names, not of behaviour.
- **(INFERRED) Why the shared code works on both.** Its parameter names are platform-neutral:
  - `scrollViewSize` and `EnclosingScrollView` (size of the enclosing scroll view);
  - `contentInset` and `ChromeInsets` (space taken by toolbars);
  - `respectAreaPastScrollViewLimit`.
  So each platform hands the shared controller a size and some insets. The controller decides how big the canvas is and where the view sits.
- **(INFERRED) The iPad-specific part is gestures and touch types.** These names point to code that changes which touches (finger, Pencil) may scroll when Freeform switches modes, such as drawing versus selecting:
  - `CRLiOSPreventScrollGestureRecognizer`;
  - `configureScrollGestureForModeTransition(beginningMode:)`;
  - `originalScrollGestureAllowedTouchTypes`, which echoes UIKit's `allowedTouchTypes` on gesture recognizers.
  This fits the "Select and Scroll" Apple Pencil setting covered in the earlier note.
- **(INFERRED) `respectAreaPastScrollViewLimit`** suggests that the visible-area calculation can count the area beyond the scroll view's edge (rubber-band overscroll) as visible. That matters when deciding whether to grow during a bounce.
- **(INFERRED) Dropping the inset argument in 26.0** (`fixedScaledBounds(…contentInset:)` → `(scrollViewSize:viewScale:)`) suggests insets moved elsewhere. This lines up with the iPadOS 26 Liquid Glass redesign, where content runs under the toolbars.
- **(INFERRED) The `CRLUI*` names in 26.4 b1** (`CRLUIView`, `CRLUIScrollView`, `CRLUISlider` …) look like the iOS half of a cross-platform wrapper set. The Mac binary has a matching `CRLScrollView`. They may equally be a list of class names, for example for accessibility, so whether `CRLUIScrollView` is the canvas scroll view is unconfirmed.

### Gaps
- **No full iOS symbol list.** It is not confirmed that `growCanvasAsNeeded…`, `isInfinite` and `_shouldCanvasScrollingSizeGrowToFitBoardContent` are in the iOS binary. They never changed in any diff, so they never showed up. Their source files (`CRLInteractiveCanvasController.m`, `CRLCanvasLayer.m`) are in the iOS build, so their presence is likely but not observed.
- **No iOS UIScrollView subclass name.** No name like `CRLCanvasScrollView` or `CRLiOSCanvasScrollView` was found in any diff. `CRLUIScrollView` is the only candidate.
- **No zoom limits or growth amounts.** No minimum or maximum zoom scale, growth padding or step size is visible. Numbers are usually not strings, so a disassembly or a hands-on test on an iPad would be needed.
- **No iPhone/iPad split.** All diffs are from iPhone IPSWs (see the earlier note). That the iPad binary is the same is inferred.

## 2. Across releases (iOS 16.2 → 27.x), did growth-related symbols appear or change? Do Apple's notes mention canvas size, scrolling, "infinite", board size, scroll to content or zoom to fit?

### Takeaway
- **Growth logic.** From 17.5.1 to 27.3 no canvas-growth symbol changed. The "infinite canvas expands as content is added" behaviour has been there since launch: Apple said so in the December 2022 press release.
- **What did change is how the user moves around:**
  - 18.2: Scenes navigation, with an animated scale-and-scroll to a saved rectangle;
  - 18.4: external view-scale animation;
  - 26.0: a new iOS zoom control with a 100% button;
  - 26.2: "zoom to a rectangle while respecting toolbar insets";
  - 26.4: scroll-gesture reconfiguration on mode switch and a zoom animator;
  - 27.0: the visible-bounds rewrite and `canvasWillScrollOrZoom`.
- **Apple's notes.** Apple's iPadOS release notes never mention canvas size, infinite, scrolling or zoom to fit. They mention Scenes (iPadOS 18) and Snap to Grid.
- **No data for 16.2 → 17.5.** ipsw-diffs has no 16.x → 17.x pair, so that span can't be checked.

### Cited Findings
- **Apple's launch press release (OBSERVED).** It says the infinite canvas "expands as content is added to the board". It also says users "move around the board with support for built-in gestures", and gives iOS 16.2 / iPadOS 16.2 / macOS 13.1 as launch versions. — [Apple Newsroom, Dec 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)
- **iPadOS 18 update notes (OBSERVED).**
  - Freeform items: Scenes ("organise your content into sections, then save, label and order them"), Send a Copy, Handwriting Recognition, Improved Diagramming, Snap to Grid and Maths Results.
  - iPadOS 18.2 adds image creation in Freeform.
  - Nothing about scrolling, zoom, navigation or canvas size.
  - — [About iPadOS 18 Updates](https://support.apple.com/en-au/121162)
- **Older iPad guide (OBSERVED via search summary).** The iPadOS 17 guide says to drag to move around a board, pinch to zoom, and tap the percentage at the lower left for precise zoom. — [iPad User Guide 17.0, Create a Freeform board](https://support.apple.com/en-lk/guide/ipad/create-a-freeform-board-ipade453ddaa/17.0/ipados)
- **Symbol timeline (OBSERVED).** Each row is a symbol added in that release; sources are in Q1.

| Release | Navigation and zoom symbols added |
|---|---|
| 18.0 b4 | `_didDisableScrolling` |
| 18.2 b1 | Scenes navigation and `savedUnscaledRect` |
| 18.4 b1 | `beginAnimatingViewScaleExternally` / `endAnimatingViewScaleExternallyWithToken:` |
| 26.0 b1 | `CRLiOSCanvasZoomControlViewController.ZoomButton`, `zoom100PercentAction:`, `canvasViewScale` |
| 26.0 b6 | `fixedScaledBounds` lost its `contentInset:` argument |
| 26.2 b1 | `zoomWithAnimation:toUnscaledRect:withChromeInsets:` and `p_targetViewScaleForUnscaledRect:withChromeInsets:` (the version without insets was removed) |
| 26.4 b1 | `CRLUIScrollView`, `configureScrollGestureForModeTransition(beginningMode:)`, `originalScrollGestureAllowedTouchTypes`, `TSUZoomAnimator` |
| 27.0 b1 | `visibleBoundsRectConfigurationUsingEnclosingScrollViewSize:…respectAreaPastScrollViewLimit:`, `canvasWillScrollOrZoom`, `p_setViewScale:` NaN assertion; `VmAutoscroll` property string removed |
| 27.3 b1 | `makeZoomMenuElement` |

- **Growth-name search came back empty (OBSERVED).** Searching all 68 downloaded diffs for `grow`, `infinite`, `GrowToFit` and `growCanvas` found only:
  - table-cell autogrow strings;
  - `_TSUGrowRectToPoint` and `_TSUNearestPointOnInfiniteLineToPoint`;
  - a Swift stdlib `growForAppend` symbol;
  - the subscription string "∞ (infinite, subscribed)".
  - No canvas-growth symbol. — command: `grep -HniE 'infinite|grow' *.md` over the downloaded diffs.

### Inferences
- **(INFERRED) Growth was settled before 17.5.** Apple's 2022 words match the Mac's surviving symbols: `growCanvasAsNeeded…` and "grow to fit board content". Apple's later work went into **moving around** a large board rather than into how it grows: Scenes, zoom to a rectangle, zoom controls, toolbar-aware insets.
- **(INFERRED) The "chrome insets" change in 26.2** means that when Freeform zooms to show a region (a scene, or zoom to fit), it leaves room for the floating toolbars so content isn't hidden under them. For CAOCAP's "endless feel" that is a design hint: "fit content" should subtract the toolbar areas.
- **(INFERRED) Scenes as camera moves.** Scenes are stored as an unscaled rectangle (`savedUnscaledRect`) and reached with an animated "scale and scroll". Navigating a growing canvas is treated as moving a camera to a canvas-coordinate rectangle, not as scrolling to a page.

### Gaps
- **16.2 → 17.5:** no ipsw-diffs pair, so nothing can be said from diffs.
- **Release notes:** no Apple note mentioning "zoom to fit", "scroll to content" or board size limits on iPad was found. Zoom to Fit Content is confirmed only in the Mac guide (earlier note).
- **No changelog says why** the 26.0/26.2/27.0 scroll and zoom changes were made. The Liquid Glass link is an inference.
