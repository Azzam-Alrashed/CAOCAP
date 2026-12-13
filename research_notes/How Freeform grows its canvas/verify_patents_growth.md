# Fact-check of `patents_growth.md`

*I tried to **disprove** each claim. Verdicts: **CONFIRMED** means I re-checked it myself and it holds. **CORRECTED** or **REFUTED** means I found it wrong or incomplete. **UNVERIFIABLE** means I could not check it this time.*

*Method:*
- **Google Patents** returned HTTP 503 (rate limited) on all four pages I asked for. I could not check its HTML paragraph numbers or its search counts.
- **USPTO PDFs.** Instead I downloaded the official PDFs from `https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/<NUMBER>`. I pulled out their text with a small Swift tool: PDFKit text when the PDF has a text layer, otherwise Apple Vision OCR. The tool is `pdftext.swift` in the session scratchpad.
- **Freeform binary.** I re-ran `strings -a` on `/System/Applications/Freeform.app/Contents/MacOS/Freeform` (read-only). I also dumped its Objective-C class metadata with `otool -oV`, so I could see **which class owns each symbol**. This is the step the original note did not do, and it changed two findings.

---

## Summary

The patent quotes and numbers hold up well. They match the official USPTO PDFs word for word. The weak spots are in the **binary half** and the **CAOCAP advice**:

1. **`contentPadding` is not the board's padding.** It belongs to a Mac toolbar or HUD button cell. The board-level setting is `mContentInset`.
2. **`mInfinite` does exist.** It belongs to alignment guides, not to the canvas. The canvas flag is `isInfinite` / `mIsInfinite` on `CRLCanvasLayer`.
3. **The visible-frame callback cannot detect an object being dragged.** `paperMarkupViewControllerDidChangeContentVisibleFrame` fires on scroll and zoom.
4. **New and useful:** PaperKit's `PaperMarkup.bounds` has a **setter** (`get set`). So the bounds can at least be changed after the markup is created.

---

## Claims

### 1. The Freeform binary contains the grow and autoscroll symbols. CONFIRMED (OBSERVED)
- **Claim:** `strings` returns `-[CRLInteractiveCanvasController growCanvasAsNeededToRestoreContentOffset:]`, `growCanvasAsNeededToSetContentOffset:scrollOptions:`, `_shouldCanvasScrollingSizeGrowToFitBoardContent`, both assertion texts, and `-[CRLCanvasAutoscroll p_startAutoscroll:unscaledPoint:unscaledDistancePastVisibleRect:unscaledInset:directions:repeatInterval:]`.
- **Evidence:** I re-ran the exact `strings -a ... | grep -E ...` command from the note. Every string came back. The shrink assertion ends "ignoring provided rect." The real method name is `growUnscaledCanvasLayerRect:withViewScale:`.
- **New from `otool -oV`:**
  - `_shouldCanvasScrollingSizeGrowToFitBoardContent` is a property of `CRLInteractiveCanvasController`.
  - The same class has an ivar `mUnscaledRectToGrowCanvasDuringDynamicOperation`. This hints that growth is tied to "dynamic operations" such as dragging or resizing. That reading is INFERRED.

### 2. "`isInfinite` / `mIsInfinite` ... the lead list says `mInfinite`". CORRECTED
- **Problem:** The note suggests the lead list got the name wrong. In fact **both** names exist, on different classes.
- **Evidence** (`otool -oV` property attributes):
  - `CRLCanvasLayer` has `TB,N,GisInfinite,VmIsInfinite`. This is the canvas flag.
  - `CRLCanvasAlignmentGuide` has `TB,N,VmInfinite`. This is a snapping guide line that runs on forever. It has nothing to do with canvas growth.
- **What to take away:** use `CRLCanvasLayer.isInfinite` as the canvas lead. Ignore `mInfinite`.

### 3. Inference (a): the board rectangle "hugs the content plus some padding (`contentPadding`)". REFUTED (for `contentPadding`)
- **Problem:** `contentPadding` is not a canvas or board property.
- **Evidence** (`otool -oV`):
  - `T{NSEdgeInsets=dddd},N,V_contentPadding` belongs to the class **`CRLMacImageHUDPaddedButtonCell`**, a Mac button cell. The selector `p_adjustRectByContentPaddingAndImageTitleSpacing:` sits beside it, which confirms it is about button image and title spacing.
  - The canvas-level edge inset is `mContentInset` (`T{NSEdgeInsets=dddd},N,VmContentInset`). It appears on both `CRLCanvasLayer` and `CRLCanvas`.
- **What to take away:** the idea "content plus a margin" may still be right. If so, the margin is `mContentInset`, not `contentPadding`. That is still INFERRED.

### 4. US 12,271,573 B2 contains the "infinite" borders sentence. CONFIRMED (OBSERVED)
- **Claim:** The follow feature is "especially beneficial in "infinite" collaborative environments, where borders ... are expanded as they are encroached upon".
- **Evidence:** The USPTO PDF text (column text, page 1 of the description) reads: "may be especially beneficial in "infinite" collaborative envi-ronments, where borders of the collaborative environment are expanded as they are encroached upon." The next sentence calls these "expansive collaboration environments". Assignee: Apple Inc.
- **Not checked:** the paragraph number [0006], because Google Patents returned 503.

### 5. "'Expand' appears only in that sentence and in 'flow nodes may be expanded'". CORRECTED (minor)
- **Evidence:**
  - `grep -i expand` on the PDF text also finds "expansive collaboration environments" and "selectable/expandable flow nodes".
  - The words "boundary", "viewport", "visible" and "fit" (as a whole word) each have 0 hits, as the note says.
  - "Scroll" has 0 hits in the PDF body.
- **What to take away:** the conclusion does not change. The patent has one growth sentence.

### 6. US 2025/0291469 A1 (content board scenes) has no growth language. CONFIRMED (OBSERVED)
- **Evidence:** I OCR'd all 98 pages of the USPTO PDF. Hits for infinite, encroach, border, autoscroll, viewport, "zoom out", unbounded and expand: all **0**.
- Applicant: Apple Inc. Inventors: Torchin, Yucel, Stiglitz, Pepke. Filed Nov 22, 2024.
- **Caveat:** absence in OCR text is a strong sign, not proof.

### 7. Scenes [0223], [0242] and [0255]: entirety visible, pan and scroll, camera move. CONFIRMED (OBSERVED)
- **Evidence:**
  - **[0223]:** "when the content board 602 is sufficiently zoomed out, the entirety of the content board 602 is visible". The board and the visible area "are the same".
  - **[0242]:** a portion of the board may be outside "the rendering area or field of view". The user can "scroll (e.g., pan)".
  - **[0255]:** panning "as if a physical camera were moving". The zoom level "is gradually adjusted". The goal is to "maintain spatial awareness".
  - I checked the paragraph numbers in the PDF OCR.

### 8. "Infinite canvas" US 11,321,521 B2: bibliographic data and claim 1. CONFIRMED (OBSERVED)
- **Evidence** (USPTO PDF):
  - Inventors: Rosner, Capela, Gur, Weeldreyer, Lehrian. Assignee: Apple Inc.
  - Appl. 16/908,211, filed Jun 22, 2020. Issued May 3, 2022.
  - It continues 16/436,896 (Jun 10, 2019, now US 10,691,883), which continues 11/647,944 (Dec 28, 2006, now US 10,318,624).
  - **Claim 1** reads "canvas extending in an x-direction or a y-direction", then "identify that an initial boundary of the workspace is approached", then "extend the initial boundary to an expanded boundary beyond the initial boundary, such that additional space is made available in the canvas", then "add an object to the canvas".
- **Extra detail:** the same family also has two earlier granted patents, US 10,318,624 and US 10,691,883. The note does not mention them.

### 9. The description's three meanings of "infinite". CONFIRMED (OBSERVED)
- **Evidence:** The PDF text has all three:
  - "infinite canvas"
  - "seemingly infinite", extending in amounts "many times the portion shown", with "an unused portion ... orders of magnitude greater than a used portion"
  - "additional space is made available automatically if an initial outer boundary is approached, e.g., by extending the boundary further out"
- **Not checked:** the paragraph number [0016].

### 10. Autoscroll patent US 6,331,863 B1: 20 pixels, one-sixth of a second, diagonal corners, faster near the edge. CONFIRMED, with a nuance
- **Evidence** (USPTO PDF OCR):
  - "the distance "d" extends 20 pixels from the left edge", which "remains constant, independent of the size of the visible display area".
  - The cursor stays in the scroll area "for a minimum of one-sixth of a second".
  - Corners "define scrolling in a diagonal direction".
  - Scrolling goes "line by line" and "column by column", or alternatively "by the windowful".
  - Inventors: Meier, Sullivan, Mercer. Assignee: Apple Computer, Inc. Filed Oct 19, 1998. Its chain goes back to 07/635,228, filed Dec 28, 1990 (US 5,196,838).
- **Nuance (CORRECTED reading):** "faster" in this patent does not come from a timer that speeds up. Near the outer edge, each step has to scroll more data to bring the area around the cursor fully into view. So each jump is bigger. The note's inference that it "matches" `unscaledDistancePastVisibleRect` is still only a guess.

### 11. Rubberbanding US 12,164,761 B2. CONFIRMED (OBSERVED)
- **Evidence** (USPTO PDF OCR):
  - Inventors: Dakin, Lee, Fraser. Assignee: Apple Inc.
  - Provisional 62/101,346, filed Jan 8, 2015. This patent was filed May 8, 2023 and dated Dec 10, 2024.
  - The text has both the "linear relationship" and the "non-linear relationship" movement.
  - The background is "procedurally generated by the device as conditions" arise.
  - Claim 1 requires an area "that includes an additional background" based on "one or more attributes of a background of the electronic document".
- **Not checked:** the paragraph numbers [0017] and [0264]–[0265].

### 12. The "expandable drawing surface" patents are not Apple's. CONFIRMED (OBSERVED)
- **Evidence** (OCR of page 1 of each PDF):
  - US 10,754,541 B2 belongs to Adobe Inc. (Banerjee, Chowdary, Garg), filed Sep 18, 2015.
  - US 11,615,568 B2 belongs to Vizetto Inc. (Utukuri).

### 13. Inference (c): "It only ever grows during a session ... ignores that request". PARTLY SUPPORTED
- **Evidence:** The assertion text does end "ignoring provided rect". So a shrinking rect passed to `growUnscaledCanvasLayerRect:withViewScale:` is ignored. That part is OBSERVED.
- **Not checked:** whether the board shrinks again when it is reopened, or when the "grow to fit content" path runs. That stays INFERRED and unverified.

### 14. Inference (d): autoscroll repeats in steps and may speed up with distance. PARTLY SUPPORTED
- **Evidence:** `CRLCanvasAutoscroll` has the ivars `_timer`, `_lastFired`, `_repeatInterval`, `_count`, `_directions`, `_unscaledInset`, `_lastAutoscrollDelta` and `_unscaledDistancePastVisibleRect` (`otool -oV`). A timer that repeats is well supported.
- **Not checked:** whether it speeds up with distance. `_count` could mean it speeds up over time instead. UNVERIFIABLE without running Freeform.

### 15. CAOCAP advice: check in `paperMarkupViewControllerDidChangeContentVisibleFrame` whether "a dragged item comes within a margin". CORRECTED
- **Problem:** That delegate method reports changes to the visible frame, which happen during scroll and zoom. It does not say anything about an object being dragged.
- **Evidence:** The other PaperKit delegate methods are `paperMarkupViewControllerDidChangeMarkup`, `...DidChangeSelection`, `...DidBeginDrawing` and the adornment callbacks. Source: the iOS SDK `PaperKit.swiftinterface`. None of them is a live "item is being dragged" callback. Whether `DidChangeMarkup` fires during a drag or only at the end is untested.
- **What to take away:** visible-frame growth (scroll or zoom toward an edge) can use this callback. Growth caused by dragging an object needs a different signal, which is still to be found.

### 16. Open question: can a `PaperMarkup`'s bounds change after creation? NEW EVIDENCE (OBSERVED)
- `PaperKit.swiftinterface` declares `public var bounds: CGRect { get set }` on `PaperMarkup`, next to `init(bounds:)`.
- So setting it is allowed by the API. Whether a live `PaperMarkupViewController` picks up the new bounds is **untested**.

### 17. "A dot grid drawn procedurally from the visible frame already does this" (never shows a blank edge). UNVERIFIABLE
- `DotGridView.follow(visibleFrame:zoom:)` sets the dot view's `frame = visibleFrame` and draws dots across it, so it does not depend on the 3000×3000 bounds.
- But it sits inside a `background` UIView whose frame is `markup.bounds`. Two things are untested: whether PaperKit clips `contentView`, and whether it shows any area past the bounds at all. This needs a run on the device.

### Not checked (UNVERIFIABLE this pass)
- The Google Patents search counts (6, 32 and 129 results). Google Patents returned 503.
- The "Expired - Fee Related" status of US 11,321,521 and the "Abandoned" status of US 2022/0229976.
- "Claim 14 of the continuation is the same rule". I did not download US 2022/0229976 A1.
