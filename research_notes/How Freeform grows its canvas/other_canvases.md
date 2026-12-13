# How other endless canvases are built (iOS + open source)

Labels: **OBSERVED** = seen directly (source code line, doc text, or a number I measured with a command). **INFERRED** = my reading. Downloaded source files were saved to `/private/tmp/claude-501/s/462396032985/scratchpad/src/` (scratch, may be cleared) and read with `grep`/`sed`. Every source is linked.

There are three main ways to build an endless-feeling canvas:

- **A. Growing bounds.** The canvas is a real rectangle, and the app makes it bigger when content gets near an edge.
- **B. Camera.** There are no bounds at all. The world is unlimited numbers, and the "view" is just a camera position plus a zoom.
- **C. Scroll-view tricks.** A large but fixed scroll area that quietly jumps back to the middle, and only draws what is on screen (tiling).

Freeform's binary strings (`_shouldCanvasScrollingSizeGrowToFitBoardContent`, `growCanvasAsNeededToRestoreContentOffset:`, "expected canvas layer not to shrink") look like **A**, built on a UIScrollView. That reading is INFERRED and comes from the brief's leads, not from this thread.

---

## Approach A: growing bounds (PencilKit sample, Notes-style)

### Takeaway
Apple's own PencilKit sample code uses the simplest version of Approach A. After every change to the drawing, it sets the scroll view's `contentSize` to "lowest stroke + 500 points of spare room", multiplied by the zoom. It grows downward only. Width is fixed at 768 points.

### Cited Findings
- OBSERVED: In Apple's "Drawing with PencilKit" sample, `DrawingViewController` declares `static let canvasOverscrollHeight: CGFloat = 500`. The file header says "See LICENSE folder for this sample's licensing information", which is Apple's sample header. Read from a public mirror of Apple's WWDC20 sample code, commit `8cceefd`: `curl -sL https://raw.githubusercontent.com/artemnovichkov/wwdc20-samplecode/master/DrawingWithPencilKit/PencilKitDraw/DrawingViewController.swift` — [mirror](https://github.com/artemnovichkov/wwdc20-samplecode/blob/master/DrawingWithPencilKit/PencilKitDraw/DrawingViewController.swift)
- OBSERVED: Same file, lines 187–199. `updateContentSizeForDrawing()` computes `contentHeight = max(canvasView.bounds.height, (drawing.bounds.maxY + DrawingViewController.canvasOverscrollHeight) * canvasView.zoomScale)`, then sets `canvasView.contentSize = CGSize(width: DataModel.canvasWidth * canvasView.zoomScale, height: contentHeight)`. When the drawing is empty, the height is just the view's height. — [mirror](https://github.com/artemnovichkov/wwdc20-samplecode/blob/master/DrawingWithPencilKit/PencilKitDraw/DrawingViewController.swift)
- OBSERVED: Same file, lines 181–184. The function is called from the `canvasViewDrawingDidChange(_:)` delegate method, so the size is recalculated after each stroke. It is also called on layout (line 115). — same source
- OBSERVED: `DataModel.swift` line 29: `static let canvasWidth: CGFloat = 768`. — [mirror](https://github.com/artemnovichkov/wwdc20-samplecode/blob/master/DrawingWithPencilKit/PencilKitDraw/DataModel.swift)
- OBSERVED: This pattern is copied widely. `gh search code "canvasOverscrollHeight"` returned at least 5 repos with the same formula (for example ByteSizeCode/PencilKitDraw-Simple and ivanmah/GroupDraw).
- OBSERVED: Apple's PKCanvasView docs say you change the canvas size through the inherited UIScrollView `contentSize`. This is per the search-result summary of the page; I did not open it directly. — [PKCanvasView docs](https://developer.apple.com/documentation/pencilkit/pkcanvasview)
- OBSERVED: A developer tried `contentSize = CGSize(width: .max, height: .max)` to get a Notes-style endless canvas. It then scrolled sideways, and with infinite height they could not write. The thread had 0 replies. — [Apple Developer Forums 720746](https://developer.apple.com/forums/thread/720746)

### Inferences
- INFERRED: Approach A is the natural fit for CAOCAP, because PaperKit's `PaperMarkupViewController` is a scroll-view-like controller with a fixed `bounds` and `zoomRange`. Freeform's own symbols suggest Freeform does Approach A too, in all directions, not just downward.
- INFERRED: The sample's formula is written in scroll-view (zoomed) units. Hence `* zoomScale`, and this is why Freeform's symbols talk about "unscaled" rects. Growing up or left (toward negative coordinates) is harder than growing down or right. The origin moves, so the content offset must be shifted by the same amount in the same frame, or the view visibly jumps. That is likely what `growCanvasAsNeededToRestoreContentOffset:` handles.
- INFERRED: The "never shrink while the user is looking" rule (Freeform's "expected canvas layer not to shrink" assertion) avoids the canvas snapping under the user's finger. The PencilKit sample has no such guard, because it uses `max(...)` only against the view's height.

### Gaps
- I found no public source code for GoodNotes, Notability, or iWork page growth. They are closed source.
- I did not verify whether PaperKit's `PaperMarkup.bounds` can be changed after creation without rebuilding the controller. That needs a test in CAOCAP.

---

## Approach B: camera model (tldraw, Excalidraw, Figma/FigJam, Miro)

### Takeaway
Web whiteboards don't use scroll views. They store a camera `{x, y, zoom}` and turn screen points into world points with one line of math: `world = screen / zoom − camera`. The world has no edges. Things that are off screen are simply not drawn ("culled"). Still, "infinite" has limits in practice: FigJam boards have fixed bounds because of memory.

### Cited Findings
- OBSERVED: tldraw's camera record is just three numbers plus metadata: `x: number` ("Negative values move the viewport right"), `y: number`, `z: number` ("Zoom level. 1 = 100%"). — [tldraw TLCamera.ts](https://github.com/tldraw/tldraw/blob/main/packages/tlschema/src/records/TLCamera.ts) (lines 36–45)
- OBSERVED: tldraw `Editor.screenToPage` returns `(point.x - screenBounds.x) / cz - cx`. `pageToScreen` returns `(point.x + cx) * cz + screenBounds.x`. The y axis works the same way. — [tldraw Editor.ts](https://github.com/tldraw/tldraw/blob/main/packages/editor/src/lib/editor/Editor.ts) (around lines 4493–4523)
- OBSERVED: tldraw's visible area in world units is `new Box(-cx, -cy, w / cz, h / cz)` (`getViewportPageBounds`). — same file, around line 4475
- OBSERVED: tldraw draws its shape layer by putting one CSS transform on a container: `scale(z) translate(x + offset px, y + offset px)`, with a small `offset` that corrects for a 1px layer at different zooms. — [getHtmlLayerTransform.ts](https://github.com/tldraw/tldraw/blob/main/packages/editor/src/lib/utils/getHtmlLayerTransform.ts)
- OBSERVED: tldraw's camera has optional `constraints`. These include `bounds` (page space), `padding` (screen space), `origin`, and `behavior` per axis: `free` ("The bounds are ignored"), `fixed`, `inside`, `outside`, and `contain`. By default there are no constraints. `DEFAULT_CAMERA_OPTIONS` has no `constraints` key, and `zoomSteps: [0.05, 0.1, 0.25, 0.5, 1, 2, 4, 8]`. — [misc-types.ts](https://github.com/tldraw/tldraw/blob/main/packages/editor/src/lib/editor/types/misc-types.ts), [constants.ts](https://github.com/tldraw/tldraw/blob/main/packages/editor/src/lib/constants.ts)
- OBSERVED: tldraw skips drawing shapes outside the viewport, through `getNotVisibleShapes()` and `getCulledShapes()`. Shapes that are selected or being edited are never culled. — tldraw Editor.ts, around lines 5958–5980
- OBSERVED: Excalidraw uses the same math with different names. `viewportCoordsToSceneCoords`: `x = (clientX - offsetLeft) / zoom.value - scrollX`. `sceneCoordsToViewportCoords`: `x = (sceneX + scrollX) * zoom.value + offsetLeft`. — [excalidraw packages/common/src/utils.ts](https://github.com/excalidraw/excalidraw/blob/master/packages/common/src/utils.ts) (around lines 306–350)
- OBSERVED: Figma Community Support (djv, Nov 16 2023): FigJam has fixed bounds because memory must be reserved for canvas coordinates. A "truly infinite board" would cause performance problems given a "2GB per browser tab" memory limit. The Help Center's "one infinite board" wording was removed. No bound size was given. This is per a WebFetch summary of the thread. — [Figma forum](https://forum.figma.com/t/make-the-canvas-infinitive/3159)
- OBSERVED: Figma's blog uses arbitrary-precision fractions instead of 64-bit doubles for ordering items, so it "can't run out of precision after lots of edits". This is about ordering, not canvas positions. — [Figma blog: realtime editing of ordered sequences](https://www.figma.com/blog/realtime-editing-of-ordered-sequences/) (per search summary)
- OBSERVED: Miro's developer docs say boards are infinite. Item x/y mark the item's center, "relative to the center of the board". This is per the search summary. — [Miro developer docs: boards](https://developers.miro.com/docs/boards)

### Inferences
- INFERRED: The camera model is what UIScrollView already does inside: `contentOffset` is the camera's x/y and `zoomScale` is z. The real difference is that a scroll view needs a finite `contentSize`, while a camera doesn't. On iOS, a camera model means giving up UIScrollView's built-in feel: bounce, deceleration, the scroll indicators, and PencilKit/PaperKit's own pan and zoom. That clashes with CAOCAP's decision to keep PaperKit's Apple-native feel.
- INFERRED: Both tldraw and Excalidraw set the "world origin" to the first place you draw and let numbers go negative. Nothing ever needs to be shifted when you grow up or left. That is the main thing Approach A struggles with.
- INFERRED: Even "infinite" products set limits (FigJam's fixed bounds, tldraw's optional constraints). So "endless feel" is a design goal, not a technical must-have.

### Gaps
- I found no Figma or Miro engineering post that explains their camera or coordinate internals for the canvas itself.
- I did not open the Excalidraw renderer to see its culling. Only the coordinate helpers were read.

---

## Approach C: UIScrollView tricks (re-centering, tiling)

### Takeaway
Apple's WWDC 2011 session "Advanced ScrollView Techniques" (session 104) and its StreetScroller sample show how to fake an endless scroll view. Use a fixed `contentSize` (5000 points wide). In `layoutSubviews`, when you drift more than a quarter of the width from the middle, jump `contentOffset` back to the center and move every visible item by the same amount, so nothing appears to move. Only the items in the visible strip exist (tiling).

### Cited Findings
- OBSERVED: StreetScroller `InfiniteScrollView.m`: `self.contentSize = CGSizeMake(5000, self.frame.size.height);`. — [Apple StreetScroller listing](https://developer.apple.com/library/archive/samplecode/StreetScroller/Listings/StreetScroller_InfiniteScrollView_m.html)
- OBSERVED: `recenterIfNecessary`, with the comment "recenter content periodically to achieve impression of infinite scrolling". It computes `centerOffsetX = (contentWidth - bounds.width) / 2`. If `fabs(currentOffset.x - centerOffsetX) > contentWidth / 4.0`, it sets `contentOffset` to the center and shifts each visible label by `(centerOffsetX - currentOffset.x)`, with the comment "move content by the same amount so it appears to stay still". — same source
- OBSERVED: `layoutSubviews` calls `[super layoutSubviews]`, then `recenterIfNecessary`, then works out the visible rect and calls `tileLabelsFromMinX:toMaxX:`. That adds labels missing on the right or left and removes labels that "have fallen off" either edge. — same source
- OBSERVED: A cocoa-dev mailing-list reply says StreetScroller is the code demonstrated in WWDC 2011 session 104. A third-party session summary says the technique is to subclass UIScrollView and override `layoutSubviews`, which runs whenever the bounds change during scroll or zoom. — [cocoa-dev 2013/Oct](https://lists.apple.com/archives/cocoa-dev/2013/Oct/msg00185.html), [WWDC Notes wwdc11/104](https://wwdcnotes.com/notes/wwdc11/104)
- OBSERVED: The same session also covers redrawing while zooming without CATiledLayer. This is per the session index, which also flags the session as no longer listed on Apple's site. — [nonstrict WWDC index 2011/104](https://nonstrict.eu/wwdcindex/wwdc2011/104/)
- OBSERVED: The README for Apple's StreetScroller sample exists. — [StreetScroller README](https://developer.apple.com/library/archive/samplecode/StreetScroller/Listings/README_txt.html)

### Inferences
- INFERRED: Re-centering is what keeps a finite scroll view feeling endless, and also what keeps numbers small. Freeform's assertion "You shouldn't ask to grow the canvas if the canvas doesn't grow in general" suggests Freeform grows rather than re-centers. Re-centering is still a known fallback if growing toward negative coordinates in PaperKit proves glitchy.
- INFERRED: Re-centering has to move all content, including ink, by the same delta in the same frame. With PaperKit, CAOCAP does not own the content views (PaperKit draws the markup), so moving "every label" the way StreetScroller does may be impossible without changing the PaperMarkup model itself. That is a strong reason to prefer growing bounds (A) over re-centering (C) on PaperKit.
- INFERRED: Tiling (drawing only visible pieces) is separate from growing. Freeform uses `CRLTilingLayer` (from the earlier deep dive), and CAOCAP's DotGridView already draws only for the visible frame.

### Gaps
- I did not obtain the WWDC 2011/104 transcript text, or the WWDC 2010 session on scroll views and CATiledLayer (PhotoScroller). Only indexes and summaries were found.

---

## Coordinate precision far from origin

### Takeaway
On iPhone and iPad, `CGFloat` is a 64-bit Double, so world coordinates themselves stay precise for any realistic canvas. Precision trouble only shows up where 32-bit floats are used (GPU, some renderers). There, at about 1,000,000 points, positions snap to 1/16-point steps.

### Cited Findings
- OBSERVED (measured): `swift ulp.swift` printed `MemoryLayout<CGFloat>.size = 8` on this Mac, which means Double. The smallest possible step (ulp) at each distance from the origin:
  - 3,000: Float32 0.000244, Double 4.5e-13
  - 100,000: Float32 0.0078125, Double 1.5e-11
  - 1,000,000: Float32 0.0625, Double 1.2e-10
  - 16,777,216: Float32 2.0, Double 3.7e-9

  Command: `swift /private/tmp/claude-501/s/462396032985/scratchpad/ulp.swift`.
- OBSERVED: Godot's docs blame jitter far from the origin on single-precision floats. For 2D they say snapping can appear "starting from a few million pixels at typical zoom levels" (per search summary). — [Godot: Large world coordinates](https://docs.godotengine.org/en/stable/tutorials/physics/large_world_coordinates.html)
- OBSERVED: An Obsidian Canvas user reported drawing misalignment far from the origin (cards near y≈36000). The thread names no cause. — [Obsidian forum](https://forum.obsidian.md/t/canvas-drawing-alignment-problems-when-far-from-origin/80251)
- OBSERVED: A Mozilla bug reports SVG paths with large coordinates breaking, with 32-bit floats suspected (per search summary). — [Bugzilla 1544413](https://bugzilla.mozilla.org/show_bug.cgi?id=1544413)
- OBSERVED: The common game-engine fix is a "floating origin": keep the camera near (0,0) and move the world instead (per search summary). This is the same idea as StreetScroller's re-centering. — [Unity discussions](https://discussions.unity.com/t/ways-to-fix-jittering-of-movable-ui-elements-on-large-coordinates/1588261)

### Inferences
- INFERRED: For CAOCAP, a canvas that grows from 3000×3000 to even 100,000 points is far below where Double has any problem. Float32 is still fine there too, at 1/128-point steps. Precision is not a real risk for the "edges that grow" step. Freeform-style growth, which keeps content near a moving origin, makes it even less of one.
- INFERRED: Re-centering and growing bounds both keep numbers small as a side effect. Pure camera models (tldraw, Excalidraw) rely on JavaScript numbers, which are Doubles.

### Gaps
- I did not confirm whether Core Animation or PencilKit stroke points use 32-bit floats internally. If they do, ink very far from the origin could jitter, and only a test would show it.
- I found no tldraw, Excalidraw, or Figma statement about far-from-origin bugs or fixes.

---

## Right-to-left (RTL) handling

### Takeaway
None of the canvases studied flip the canvas for RTL. Their coordinates are always left-to-right math. RTL appears only in text handling.

### Cited Findings
- OBSERVED: `grep -n -i "rtl" tldraw_Editor.ts` found no RTL handling in tldraw's Editor. "direction" hits were only about arrow-key navigation between shapes (`'left' | 'right' | 'up' | 'down'`). — [tldraw Editor.ts](https://github.com/tldraw/tldraw/blob/main/packages/editor/src/lib/editor/Editor.ts)
- OBSERVED: Excalidraw's utils contain `RS_RTL_CHARS` (Hebrew/Arabic Unicode ranges) and `RE_RTL_CHECK`, documented as "Checks whether first directional character is RTL". This is for text direction, not canvas layout. — [excalidraw utils.ts](https://github.com/excalidraw/excalidraw/blob/master/packages/common/src/utils.ts) (around lines 355–360)
- OBSERVED: Apple's PencilKit sample resets the scroll position to `CGPoint(x: 0, y: -adjustedContentInset.top)` (top-left) with no RTL branch. — DrawingViewController.swift line 116 ([mirror](https://github.com/artemnovichkov/wwdc20-samplecode/blob/master/DrawingWithPencilKit/PencilKitDraw/DrawingViewController.swift))

### Inferences
- INFERRED: For an Arabic-first canvas, the canvas coordinates should stay plain x-right/y-down, as in every app above. What can follow RTL is the starting position (open with the view near the right side or top-right) and which side gets more spare room when growing. These are design choices on top of the same math.

### Gaps
- I found no source that describes Freeform's, Figma's, or Miro's RTL behaviour on the canvas itself.
