# Fact-check: other_canvases.md

I tried to prove each claim wrong, by downloading the source again, re-running the measurement, or reading the Freeform binary and PaperKit's swiftinterface myself. Re-downloaded files are in `/private/tmp/claude-501/s/462396032985/scratchpad/verify/` (scratch, may be cleared).

Score: 20 claims checked. 16 confirmed, 3 corrected or sharpened, 1 could not be checked.

---

## Corrections (read these first)

### 1. "Freeform looks like Approach A, built on a UIScrollView"
- **Verdict: CORRECTED for the Mac binary.** The Mac Freeform links **AppKit, not UIKit**. Its scroll class is `CRLScrollView`, and the binary imports `_OBJC_CLASS_$_NSScrollView` from AppKit. The binary has **no** "UIScrollView" string at all.
- Evidence (OBSERVED):
  - `otool -L /System/Applications/Freeform.app/Contents/MacOS/Freeform | grep -i "uikit\|appkit"` lists AppKit.framework only. The single "UIKit" hit is AppleMediaServicesUIKitInternal, which is not UIKit.
  - `nm -m <binary> | grep -i ScrollView` shows `_OBJC_CLASS_$_NSScrollView (from AppKit)`.
  - `strings -a <binary> | grep -c UIScrollView` gives 0. `CRLScrollView` appears 13 times, along with strings like `CRLScrollView -reflectScrolledClipView workaround`.
- What still holds: the three growth strings are really there (`-[CRLInteractiveCanvasController growCanvasAsNeededToRestoreContentOffset:]`, "You shouldn't ask to grow the canvas if the canvas doesn't grow in general", "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect."). `strings -a <binary> | grep -i recenter` finds nothing. So "grows, not re-centers" stays a fair INFERRED reading.
- INFERRED: on iPad, `CRLScrollView` is probably a UIScrollView subclass, but this Mac binary cannot show that. Say "a platform scroll view (NSScrollView on Mac)", not "UIScrollView".

### 2. "PencilKit sample: contentSize = (lowest stroke + 500) × zoom … also called on layout"
- **Verdict: CONFIRMED, with a missing caveat that matters.** The formula is correct. But line 115 sits inside `viewDidLayoutSubviews`, which also sets `minimumZoomScale = maximumZoomScale = zoomScale = canvasView.bounds.width / DataModel.canvasWidth` (lines 106–112). So **the sample blocks pinch-zoom completely.** The "× zoomScale" is only the fit-to-width scale. It does not handle a user zooming.
- Evidence (OBSERVED): `sed -n 104,116p dvc.swift` on the re-downloaded mirror file.
- Why it matters for CAOCAP (INFERRED): the sample shows nothing about growing the canvas while the user is pinching, or about growing up or left. CAOCAP has zoomRange 0.25…4, so the sample is a weaker model than the note suggests.

### 3. Gap: "I did not verify whether PaperMarkup.bounds can be changed after creation"
- **Verdict: PARTLY CLOSED.** In the API, `bounds` **can** be set. `PaperMarkup` is a `struct`, and its `bounds` property has both `get` and `set`. The controller's `markup` is a settable `PaperMarkup?`. Also new to the note: `PaperMarkup` has a read-only `contentsRenderFrame`, and the controller has a settable `contentVisibleFrame`, `setContentVisibleFrame(_:animated:)`, and `scrollConfiguration`.
- Evidence (OBSERVED): `.../iPhoneOS.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface`, lines 23 (`public struct PaperMarkup`), 31–34 (`public var bounds … get set`), 345 (`public var markup: PaperKit::PaperMarkup?`), 400, 419–424.
- Still open (INFERRED): `PaperMarkup` is a struct (a value, not a shared object). So changing bounds probably means: copy the markup, change its bounds, then assign it back to `controller.markup`. Whether that keeps the view's position and avoids a visible jump, or resets undo, has to be tested on the device.

---

## Confirmed

| # | Claim | Verdict | Evidence (command or source) |
|---|---|---|---|
| 4 | Sample declares `static let canvasOverscrollHeight: CGFloat = 500`; file has Apple's "See LICENSE folder…" header | CONFIRMED | `grep -n canvasOverscrollHeight dvc.swift` gives line 48; line 2 is the header. Mirror: artemnovichkov/wwdc20-samplecode |
| 5 | `updateContentSizeForDrawing()` at lines 187–199: `max(bounds.height, (drawing.bounds.maxY + 500) * zoomScale)`, width `canvasWidth * zoomScale`; empty drawing gives view height | CONFIRMED | `sed -n 187,199p dvc.swift` |
| 6 | Called from `canvasViewDrawingDidChange` (181–184) and on layout (115) | CONFIRMED (see caveat in #2) | `grep -n updateContentSizeForDrawing dvc.swift` gives 115, 183, 187 |
| 7 | `DataModel.canvasWidth = 768` at line 29 | CONFIRMED | `grep -n canvasWidth dm.swift` |
| 8 | Pattern is copied in at least 5 repos | CONFIRMED (16 found) | `gh search code "canvasOverscrollHeight"` returns 16 repos, including ByteSizeCode/PencilKitDraw-Simple and ivanmah/GroupDraw. Some are just sample mirrors. |
| 9 | PKCanvasView docs: make the canvas bigger with the inherited `contentSize` | CONFIRMED (now read directly, not just a summary) | `curl https://developer.apple.com/tutorials/data/documentation/pencilkit/pkcanvasview.json`. The text says PKCanvasView "is a scroll view, so you can make the drawable area bigger…", then tells you to set `contentSize` |
| 10 | Sample resets the scroll position to `CGPoint(x: 0, y: -adjustedContentInset.top)`, with no RTL branch | CONFIRMED | `dvc.swift` line 116 |
| 11 | tldraw `TLCamera` = `x`, `y`, `z`; x doc says "Negative values move the viewport right"; z doc says "1 = 100%" | CONFIRMED | `sed -n 30,50p TLCamera.ts` (main branch) |
| 12 | tldraw `screenToPage` = `(p - screenBounds)/cz - cx`; `pageToScreen` = `(p + cx)*cz + screenBounds`; `getViewportPageBounds` = `Box(-cx, -cy, w/cz, h/cz)` | CONFIRMED | `Editor.ts` lines 4475–4523 |
| 13 | tldraw `DEFAULT_CAMERA_OPTIONS` has no `constraints`; `zoomSteps [0.05 … 8]`; constraint behaviours free/fixed/inside/outside/contain; "free" = "The bounds are ignored" | CONFIRMED | `constants.ts` lines 5–11; `misc-types.ts` lines 158–222 |
| 14 | tldraw never culls shapes that are selected or being edited | CONFIRMED | `Editor.ts` 5971–5984 (`getCulledShapes` removes `editingId` and `selectedShapeIds`) |
| 15 | Excalidraw: scene = `(client - offset)/zoom - scroll`; viewport = `(scene + scroll)*zoom + offset` | CONFIRMED | `packages/common/src/utils.ts` lines 306–347 |
| 16 | Excalidraw `RS_RTL_CHARS` / `RE_RTL_CHECK` used for text direction; tldraw Editor has no "rtl" | CONFIRMED | `utils.ts` 355–363; `grep -n -i rtl Editor.ts` finds nothing |
| 17 | Figma support (djv, Nov 16 2023): FigJam needs bounds to reserve memory; "2GB per browser tab"; "one infinite board" wording removed | CONFIRMED (read directly, not just a summary) | `curl -A "Mozilla/5.0" https://forum.figma.com/t/make-the-canvas-infinitive/3159`, then a text search for "2GB" |
| 18 | StreetScroller: `contentSize = CGSizeMake(5000, …)`; re-centers when `distanceFromCenter > contentWidth / 4.0`; moves labels by `centerOffsetX - currentOffset.x`; `layoutSubviews` → recenter → tile; quoted comments | CONFIRMED | `curl` of Apple's StreetScroller `InfiniteScrollView_m.html` listing. Small note: the listing says Version 1.2, © 2013, while the session is 2011 |
| 19 | Float precision table (CGFloat is 8 bytes; Float32 step 0.000244 / 0.0078125 / 0.0625 / 2.0; Double 4.5e-13 / 1.5e-11 / 1.2e-10 / 3.7e-9) | CONFIRMED (re-measured) | Wrote my own `ulp2.swift` (`Float(v).ulp`, `v.ulp`) and got the same numbers. 0.0078125 = 1/128 and 0.0625 = 1/16, so the "1/128" and "1/16 point" statements are right. |

---

## Could not check

| # | Claim | Why |
|---|---|---|
| 20 | Apple Developer Forums 720746: `contentSize = .max` made the canvas scroll sideways, and the user could not write with infinite height; 0 replies | `curl` returned Apple's "Security Verification" bot page, not the thread. I did not get around it. |

Not attempted (lower priority, summary-only in the note): the Miro board-center docs, the Godot "few million pixels" line, the Mozilla bug 1544413, the Unity floating-origin thread, and the Figma ordering blog.

---

## What this changes for CAOCAP (INFERRED)

- PaperKit's API allows growing: `PaperMarkup.bounds` can be set. The real unknown is whether assigning the changed markup back to the controller keeps the user's view in place. That is the first thing to test.
- Do not rely on Apple's PencilKit sample as the full model. It grows only downward, and only while zoom is locked.
- Freeform does grow its canvas instead of re-centering, but on Mac it sits on top of NSScrollView, so don't assume it uses UIScrollView there.
