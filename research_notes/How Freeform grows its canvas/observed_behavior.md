# What users see: Freeform canvas edges, growth, limits

How to read this note:
- **OBSERVED** means seen directly: Apple's own words, a review's exact words, or a symbol or string in the Mac Freeform 5.1 binary.
- **INFERRED** means my reading of that evidence.
- I did **not** run Freeform by hand on the iPad or the Mac in this pass. So the exact feel at the edges (does it bounce, does it grow up and left, does it shrink) is **not measured**. The evidence is Apple's docs, one review, and binary names. A 10-minute hands-on test closes most of the gaps (see the last section).

Binary commands used (Mac, Freeform 5.1, read from `CFBundleShortVersionString`):
- `strings -a /System/Applications/Freeform.app/Contents/MacOS/Freeform | grep -i -E "infinite|growCanvas|ScrollingSize|BoardContent|ZoomToFit|Zoom to|bounce|maximumViewScale|minimumViewScale|unscaledInset|contentPadding|visibleUnscaledRect" | sort -u`
- `strings -a … | grep -E "BouncelessScrollView|RubberBand|rubberBand|Elastic|elastic|growUnscaledCanvasLayerRect|canvas doesn't grow|shrink"`

---

## 1. Does the board grow, in which directions, and when?

### Takeaway
Apple says the canvas "expands as content is added to the board". The Mac binary shows two separate growth paths. One grows the canvas to fit the board's content. The other grows it during a live drag and when scrolling to a new offset. A guard stops the canvas layer from ever shrinking while it grows. Whether growth also works up and left, and whether the board shrinks after you delete things, is not documented anywhere I found.

### Cited Findings
- OBSERVED (Apple doc text): "The infinite canvas expands as content is added to the board". Apple also says users "can seamlessly move around the board with support for built-in gestures", and "iPhone and iPad users can draw anywhere on the canvas". — [Apple Newsroom, Dec 13 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)
- OBSERVED (review text): "A board is also borderless, so no matter how much your ideas expand, you can still move around and cover new white space." Also: boards "can just be an infinite white space". — [XDA Developers, Mahmoud Itani, updated May 10 2023](https://www.xda-developers.com/apple-freeform-app-guide/)
- OBSERVED (binary): the canvas has an on/off "infinite" flag: `TB,N,GisInfinite,VmIsInfinite`, `TB,N,VmInfinite`, `setInfinite:`. — strings command above
- OBSERVED (binary): a flag for growing to fit content, `TB,N,V_shouldCanvasScrollingSizeGrowToFitBoardContent`, plus `rectToIncludeWhenGrowingCanvasToFitContent` / `mRectToIncludeWhenGrowingCanvasToFitContent`. — strings command above
- OBSERVED (binary): growth during a live gesture, `mUnscaledRectToGrowCanvasDuringDynamicOperation`. ("Dynamic operation" is iWork's term for a drag, resize or rotate in progress.) — strings command above
- OBSERVED (binary): growth when scrolling, `growCanvasAsNeededToSetContentOffset:scrollOptions:` and `growCanvasAsNeededToRestoreContentOffset:`. — strings command above
- OBSERVED (binary): auto-scroll when you drag near the edge, `-[CRLCanvasAutoscroll p_startAutoscroll:unscaledPoint:unscaledDistancePastVisibleRect:unscaledInset:directions:repeatInterval:]` and `visibleUnscaledRectForAutoscroll`. — strings command above
- OBSERVED (binary): a no-shrink guard, "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect." The method is `growUnscaledCanvasLayerRect:withViewScale:`. — second strings command
- OBSERVED (binary): "You shouldn't ask to grow the canvas if the canvas doesn't grow in general". — second strings command
- OBSERVED (binary): a per-item bounds map, `_boardItemsToCanvasBounds` and `canvasBoundsOfBoardItem:`. — strings command above
- OBSERVED (earlier note): a patent reading lists "The canvas grows as content approaches its border" among the mechanics described in Apple's board patents. — [patents.md in the earlier deep dive](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/patents.md)
- OBSERVED (Apple guide, Mac): Apple's tip for marking off a work area is to add a large rectangle, which implies the board itself shows no page edge. — [Freeform User Guide for Mac, "Change a board's appearance"](https://support.apple.com/guide/freeform/frfm000074a4e/mac), per search summary; the fetched page did not repeat this line, so treat it as unconfirmed.

### Inferences
- INFERRED: The scrollable area is not fixed. It is the bounding box of all items (from `_boardItemsToCanvasBounds`), plus padding, plus the visible screen. It grows in three cases:
  - (a) content is added or moved (fit-to-content);
  - (b) during a drag that goes past the edge, which also auto-scrolls the view (dynamic-operation growth plus `CRLCanvasAutoscroll`);
  - (c) code scrolls to an offset outside the current area: zoom-to-fit, scenes, Follow mode, restoring the saved position (`growCanvasAsNeededToSetContentOffset:`).
- INFERRED: "Grow" here is a one-way ratchet *within a session*: the canvas layer refuses to shrink. Whether it shrinks after a reload once content is deleted is unknown. The fit-to-content rule suggests it would.
- INFERRED: Growing up and to the left must work. Users can drag items there, and `growCanvasAsNeededToRestoreContentOffset:` exists to keep the view still when the origin moves. That is the classic problem when a scroll view grows toward negative coordinates: the content offset must be shifted so nothing visibly jumps. Not confirmed by a hands-on test.
- INFERRED: Plain scrolling into empty space probably does **not** grow the board on its own. No symbol names "overscroll" growth. Growth is tied to content and to set-offset calls. So the "endless" feel likely comes from a generous margin around the content, not from true unlimited panning. Unconfirmed.

### Gaps
- No Apple doc, review or forum post says whether you can pan forever into empty space, or how much empty margin surrounds the content.
- No source says whether the area shrinks after deleting items, or after reopening the board.
- Up/left growth is not stated anywhere; my reading comes only from symbol names.

---

## 2. Scrolling past content, bounce, zoom-to-fit, scenes, zoom range

### Takeaway
Zoom runs from 10% to 400%. The default is 100%. The Mac binary hard-codes 0.1 to 4.0. One review gives the same range, without saying which platform. Apple documents "Zoom to Fit Content" and "Zoom to Selection" on Mac, and a tappable zoom percentage in the bottom-left on iPad. The Mac binary contains a class named `BouncelessScrollView`, which hints that at least one scroll view in Freeform turns off rubber-band bounce. Whether the main canvas bounces is unmeasured.

### Cited Findings
- OBSERVED (Apple guide, iPad): "Move around your board by dragging your finger, and zoom in or out by pinching open or closed." "To magnify more precisely, tap the current percentage in the bottom-left corner." — [iPad User Guide, "Create a Freeform board"](https://support.apple.com/en-lk/guide/ipad/create-a-freeform-board-ipade453ddaa/17.0/ipados)
- OBSERVED (Apple guide, Mac):
  - Zoom buttons are "in the lower-left corner of the board".
  - "choose View > Zoom > Zoom to Selection".
  - "Choose View > Zoom > Zoom to Fit Content".
  - Pan by "Click and drag the canvas while pressing the Space bar".
  - On a trackpad or mouse, use "pinch and swipe".
  - Source: [Freeform User Guide for Mac, "Change a board's appearance"](https://support.apple.com/guide/freeform/frfm000074a4e/mac)
- OBSERVED (binary, Mac): menu strings "Zoom to Fit Content" and "Zoom to Selection". Selectors `zoomToFitAllContent:`, `zoomToFitSelection`, `zoomToFitAllContent_MenuItemTag`. — strings command above
- OBSERVED (review): "By default, the board is at 100% zoom. You can zoom in up to 400% and zoom out up to 10%." Also: "The mentioned zooming percentages are the only technical limits", which "could make viewing all elements on a very large board challenging." — [XDA Developers](https://www.xda-developers.com/apple-freeform-app-guide/)
- OBSERVED (earlier ledger): the Mac 5.1 `CRLInteractiveCanvasController` hard-codes recommended view scale 0.1 to 4.0. The iPad was not checked, because the Simulator copy of Freeform has no executable. — [verification_ledger.md, c23](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/verification_ledger.md)
- OBSERVED (binary): `minimumViewScale`, `maximumViewScale`, `_initialViewScale`. — strings command above
- OBSERVED (binary): class/string `BouncelessScrollView`. Searches for `RubberBand`, `rubberBand` and `Elastic` found no matches. — second strings command
- OBSERVED (binary): padding and inset properties `T{NSEdgeInsets=dddd},N,V_contentPadding` and `Td,N,V_unscaledInset`. — strings command above
- OBSERVED (earlier note, patent): a scene is a saved region plus zoom level. The scene's aspect ratio follows the device or window, and a wider screen shows more of the surrounding board. — [patents.md](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/patents.md)

### Inferences
- INFERRED: Zoom-to-fit and scenes can ask for a view that lies partly outside the current scroll area, for example a scene saved before content was deleted. `growCanvasAsNeededToSetContentOffset:scrollOptions:` exists so those jumps never get clamped. CAOCAP needs the same rule: navigation calls grow the area first, then scroll.
- INFERRED: `BouncelessScrollView` may be a small helper view, like a sidebar or a popover, not the canvas. Its existence alone does not prove the canvas has no bounce.
- INFERRED: On iPad, UIKit scroll views bounce by default. If the iPad canvas is a UIScrollView subclass and grows to fit content plus padding, a user would feel a rubber-band at the edge of the padding. Unmeasured.

### Gaps
- iPad and iPhone zoom range: unverified. XDA's 10–400% does not name a platform.
- The size of the empty margin past content, in points or screen fractions: unknown.
- Whether the canvas bounces at its edge on iPad or Mac: unknown.
- How "Zoom to Fit" is reached on iPad (menu, gesture, or button): not found in Apple's iPad guide pages I could fetch. The dedicated iPad Freeform guide URLs returned 404.

---

## 3. Known limits: board size, item count, performance, complaints

### Takeaway
Apple documents no board size or item-count limit. The only documented hard cap is 100 collaborators. A review calls the zoom range the "only technical limits". I found no Freeform-specific forum threads about hitting an edge, being unable to scroll further, or content lost off-board. The only performance complaint I found is one Mac thread about hangs.

### Cited Findings
- OBSERVED: "up to 100 collaborators in the same board". — [Apple Newsroom, Dec 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)
- OBSERVED (earlier note): Apple documents no board-size limit. — [sync_crdt_collaboration.md §5](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/sync_crdt_collaboration.md)
- OBSERVED (review): the zoom percentages are "the only technical limits". — [XDA Developers](https://www.xda-developers.com/apple-freeform-app-guide/)
- OBSERVED (forum, by search summary only): a Mac user turned off grid dots and kept boards small, but Freeform still sometimes hung or needed a force quit. — [Apple Community 256252166, "Freeform slow/unresponsive on Mac"](https://discussions.apple.com/thread/256252166)
- OBSERVED (binary): `visibleUnscaledRectIgnoringLimit` exists, so some limit applies to the visible rect. Its value is unknown. — strings command above
- OBSERVED (for contrast, other apps):
  - A FigJam answer says the board needs "some defined bounds" to reserve memory for coordinates. — [Figma forum](https://forum.figma.com/ask-the-community-7/i-ve-run-out-of-free-space-on-the-board-in-figjam-17185), per search summary
  - Muse avoided the "lost in a white void" problem by stopping scrolling into fully empty space. — [Muse memo, "Infinite canvas"](https://museapp.com/memos/2020-12-infinite-canvas), per search summary

### Inferences
- INFERRED: Freeform's "infinite" is practically unbounded for users. It is still finite in code: floating-point canvas coordinates, a growing layer rect, and the `IgnoringLimit` name. Nobody seems to hit the limit in practice, since no complaints surfaced.
- INFERRED: Performance is protected by tiling (`CRLTilingLayer`, from the earlier dive) and by clipping reps to the visible rect (`visibleUnscaledRectForClippingReps`), not by limiting board size.

### Gaps
- No numeric maximum board size or item count from any source.
- Reddit and MacStories, Six Colors and The Verge reviews were not searched in this pass: tool budget. Their hands-on impressions of the edges remain unchecked.

---

## 4. A new empty board, and platform differences

### Takeaway
New boards open at 100% zoom. Apple's documented navigation is: finger drag and pinch on iPad, Space-drag, pinch, swipe and menus on Mac. The Pencil can be set to scroll on iPad. I found no source describing what scrolling feels like on an empty board, or any visionOS-specific canvas behavior.

### Cited Findings
- OBSERVED: "By default, the board is at 100% zoom." — [XDA Developers](https://www.xda-developers.com/apple-freeform-app-guide/)
- OBSERVED: the Settings option lets Apple Pencil "select and scroll". — [XDA Developers](https://www.xda-developers.com/apple-freeform-app-guide/); also in the [earlier report](file:///Users/azzam-dev/CAOCAP/reports/How%20Apple%20built%20Freeform%20for%20iPad.md) ("Select and Scroll")
- OBSERVED (binary): `_initialViewScale`, and a `SpatialFreeform.loctable` resource on Mac, which suggests shared code with the visionOS edition. — strings command above; `find /System/Applications/Freeform.app/Contents/Resources -maxdepth 2 -name "*.loctable"`

### Inferences
- INFERRED: Because the scroll area is content plus padding, an empty board likely has only a viewport-sized area plus padding. You can probably pan a little but not far. That would match Muse's "no white void" choice. This is the single most useful thing to test by hand.
- INFERRED: The Mac and iPad share the CRL canvas controller, so the growth rules are likely the same. The input differs: Space-drag and the trackpad on Mac, finger and Pencil on iPad.

### Gaps
- No source on how far an empty board scrolls.
- No source on iPhone-specific or visionOS-specific canvas limits.

---

## Hands-on test to close the gaps (suggested, not done)

On the user's iPad, then the Mac:
1. Open a new empty board and pan hard in all four directions. Does it stop, and does it bounce?
2. Place one sticky note. Pan away. How far past the note can you go?
3. Drag the note past the top-left edge. Does the view auto-scroll, and does the board grow up and left?
4. Delete the note, close the board and reopen it. Did the area shrink?
5. Pinch to the zoom limits and read the percentage at each end. That gives the iPad zoom range.
