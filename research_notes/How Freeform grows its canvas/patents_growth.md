# Apple patents on expanding canvases (and what they say about HOW the canvas grows)

*Labels: **OBSERVED** = I saw it directly (patent text, a symbol in the binary, a measured value). **INFERRED** = my own reading or connection. Quotes are kept under 15 words, with paragraph numbers [00xx] from the Google Patents HTML. Freeform is never named in any patent I read.*

*Method: I downloaded the Google Patents pages with `curl -sL -A "Mozilla/5.0" https://patents.google.com/patent/<NUMBER>/en`, split them into numbered paragraphs with a small Python regex on `num="00xx"`, and searched for keywords (infinite, encroach, expand, border, boundary, scroll, panning, zoomed out, fit, viewport, autoscroll). For patents only available as image PDFs (`https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/<NUMBER>`) I ran OCR with Apple Vision through a small Swift script. OCR text from two-column pages can interleave lines, so I quote only phrases I could read cleanly. After about 12 requests, Google Patents started returning HTTP 503 "Sorry" pages (rate limiting), which ended my searching early.*

## What do US 12,271,573 B2 (auto-flowchart) and US 2025/0291469 A1 (content board scenes) actually say about canvas expansion, bounds, autoscroll, zoom-to-fit and scenes?

### Takeaway
Very little. The flowchart patent has **one sentence** about growth. It says "infinite" collaborative canvases grow at their borders when content or users push against them. It gives no rule, threshold or animation. The scenes application says **nothing** about growth, autoscroll or zoom-to-fit. It does show, though, that the board has an "entirety" you can see when zoomed out far enough, so the board is finite at any moment. It also describes a camera-like pan-and-zoom animation between saved views.

### Cited Findings
- **OBSERVED. The only growth sentence in US 12,271,573 B2.** [0006] says the follow feature is "especially beneficial in “infinite” collaborative environments". It then explains those as environments "where borders ... are expanded as they are encroached upon". Next it says that in these "expansive" environments it is hard to see what collaborators are doing elsewhere. That is the whole passage. "Infinite" sits in quotation marks in the original. — [Google Patents US12271573B2](https://patents.google.com/patent/US12271573B2/en), command: `curl` + keyword search for `infinite|encroach|expand|border`
- **OBSERVED.** In US 12,271,573 B2, "expand" appears only in that sentence and in the phrase "flow nodes may be expanded" (flow lines). "Scroll" and "panning" appear only in the classification code G06F3/0485, "Scrolling or panning". The words boundary, viewport, visible and fit do not appear at all. — same source, keyword counts from the same script
- **OBSERVED.** The abstract [0000] is about a "collaborator follow function", in which one view of a collaborative environment can "mimic another collaborator's view". The claims cover only flowcharting on a "work canvas". — same source
- **OBSERVED. US 2025/0291469 A1 has no growth language.** These terms do not appear: "infinite", "encroach", "border", "autoscroll", "viewport", "zoom out", "unbounded". "Expand" appears only in classification G06T3/40, about scaling images. — [Google Patents US20250291469A1](https://patents.google.com/patent/US20250291469A1/en), same keyword script
- **OBSERVED. The board has a whole-board extent.** [0223] says that when the board is "sufficiently zoomed out, the entirety of the content board 602 is visible". At that point the visible area and the board "are the same". — same source
- **OBSERVED. Navigation is plain pinch, pan and scroll.** [0242] says part of the board "may not be visible", described as outside the "rendering area or field of view". The user can "scroll (e.g., pan)" in horizontal and/or vertical directions. — same source
- **OBSERVED. Scene-to-scene animation.** In [0255], moving between scenes pans "as if a physical camera were moving" from one region to the other. The zoom level "is gradually adjusted" from the first scene's zoom to the target's. The stated goal is to help the user "maintain spatial awareness". — same source
- **OBSERVED. A scene's frame follows the screen shape.** [0246]–[0250]: the scene's aspect ratio follows the display or the app window. On a wider screen, extra board area around the saved region is shown (portions 640a–b in FIG. 6G). — same source
- **OBSERVED.** Neither filing mentions autoscroll during a drag, zoom-to-fit-all-content, or a minimum or maximum canvas size. — keyword counts from the script above

### Inferences
- **INFERRED.** Freeform's own patents treat growth as a known background behavior, not an invention. The one sentence reads like a description of how Freeform already behaves ("borders expanded as encroached upon"), written in passing to motivate the follow feature.
- **INFERRED.** "Entirety ... visible when sufficiently zoomed out" [0223] fits a board with a real, current size that grows. It does not fit a truly endless plane. This matches the binary's `_shouldCanvasScrollingSizeGrowToFitBoardContent` (see the last section). The scroll size grows to fit the content.
- **INFERRED.** The camera-move animation in [0255] (pan and zoom together, smoothly) is the closest thing in these filings to a rule for how the viewport should move. It is useful for CAOCAP's "jump to" and "follow" motions, not for edge growth itself.

### Gaps
- There is no threshold (how close to the border counts as "encroaching"), no growth amount, no direction rule and no animation for growth in either filing.
- I still did not find the separate "collaborator follow" filing that the abstract of US 12,271,573 implies. My Google Patents search for "collaborator follow" was blocked by rate limiting (HTTP 503).
- I did not view the drawings of US 2025/0291469 for any inset showing board bounds growing. The earlier note says a whole-board inset is an explanatory drawing aid.

## What other Apple (and iWork-era) filings describe expanding or infinite canvases, borders that grow, or autoscroll while dragging?

### Takeaway
Three older Apple families fill the gap:
1. **"Infinite canvas"** (iWork Numbers, priority 2006). This is the key one. Its **granted claim** is exactly "when the initial boundary is approached, extend it to an expanded boundary".
2. **"Intelligent scrolling"** (Mac Finder era, priority 1990). This gives concrete autoscroll numbers: a 20-pixel edge zone, a dwell of at least one-sixth of a second, diagonal scrolling in corners, and faster scrolling nearer the outer edge.
3. **"Coordination of static backgrounds and rubberbanding"** (priority 2015). When you overscroll past a document's edge, the gap is filled with a procedurally generated background that matches the document's own background.

Several other "expandable drawing surface" patents turned up, but they are **not Apple's** (Adobe, Vizetto).

### Cited Findings

#### A. "Infinite canvas" family (iWork / Numbers): US 11,321,521 B2 and US 2022/0229976 A1
- **OBSERVED. Bibliographic data.**
  - Assignee: Apple Inc.
  - Inventors: Roger Rock Rosner, Jay Christopher Capela, Yaniv Gur, Christopher Douglas Weeldreyer, Matthew Ross Lehrian.
  - Priority: Dec 28, 2006 (appl. 11/647,944), continued through 16/436,896 (2019) to 16/908,211.
  - US 11,321,521 B2: filed Jun 22, 2020, issued May 3, 2022. Google Patents status: "Expired - Fee Related".
  - Continuation US 2022/0229976 A1: filed Apr 7, 2022, published Jul 21, 2022. Status: "Abandoned".
  - Sibling with the same description: US 2017/0039179 A1, "Multiple object types on a canvas".
  - — [Google Patents US11321521B2](https://patents.google.com/patent/US11321521B2/en); [Google Patents US20220229976A1](https://patents.google.com/patent/US20220229976A1/en); [Google Patents US20170039179A1](https://patents.google.com/patent/US20170039179A1/en)
- **OBSERVED. Granted claim 1 of US 11,321,521 B2.**
  - The canvas extends "in an x-direction or a y-direction".
  - The software must "identify that an initial boundary of the workspace is approached in the GUI".
  - It must then "extend the initial boundary to an expanded boundary beyond the initial boundary", "such that additional space is made available in the canvas".
  - Finally it must "add an object to the canvas".
  - Claim 14 of the continuation is the same rule as a system claim.
  - — same sources (claims sections)
- **OBSERVED. The description defines "infinite" in three ways ([0016]).**
  - A truly infinite canvas.
  - A "seemingly infinite" canvas, "many times" the visible part in x and y, which "an unused portion ... orders of magnitude greater" than the used part.
  - Infinite "in the sense that additional space is made available automatically if an initial outer boundary is approached". This one means growing on demand.
  - — [Google Patents US11321521B2](https://patents.google.com/patent/US11321521B2/en), para [0016]
- **OBSERVED. Content model.** Objects are "finite objects" placed freely on the canvas: tables, text, charts, shapes, images, controls. Each one "can be formatted, moved around ..., resized, scaled" as a single object ([0016]). The FIG. 2 example is a Numbers sheet named "Party Planner". — same source
- **OBSERVED. Paginated view.** [0017] describes a paginated view that shows how objects would split across printed pages. It updates "dynamically" while objects are being moved or resized. — same source
- **OBSERVED. What is missing.** The description gives **no** distance threshold for "approached", no growth increment and no animation. Growth is stated only as a rule. — same source, full text read (22 paragraphs)

#### B. "Intelligent scrolling" (autoscroll while dragging): US 6,331,863 B1 (and parents US 5,196,838, US 5,825,349)
- **OBSERVED. Bibliographic data.** Assignee: Apple Computer, Inc. Inventors: John R. Meier, John Sullivan, Paul Mercer. Earliest filing Dec 28, 1990 (appl. 07/635,228, which became US 5,196,838). US 6,331,863 B1 was filed Oct 19, 1998 and issued Dec 18, 2001. — [USPTO PDF 6331863](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6331863), Vision OCR of page 1
- **OBSERVED. The rule (abstract).** The user drags items "within a predetermined distance from an edge" of the window "for a predetermined period of time". The window then scrolls "in a corresponding direction". — same source, page 1
- **OBSERVED. Numbers from the preferred embodiment.**
  - **Edge zone:** "the distance "d" extends 20 pixels from the left edge". The distance stays "constant, independent of the size" of the visible area. Scaling it with window size is offered as an alternative.
  - **Dwell time:** the cursor must stay in the scroll area "for a minimum of one-sixth of a second".
  - **Corners:** where two scroll areas meet, scrolling is diagonal.
  - **Speed:** "the closer to an outside edge of the scroll area, the faster the scrolling".
  - **Steps:** scrolling moves line by line vertically and column by column horizontally. Scrolling "by the windowful" is an alternative.
  - — same source, OCR pages 17–20
- **OBSERVED. Direction rule.** Near the top edge, the hidden content above slides into view. The same holds for bottom, left and right: the view always reveals what lies beyond the edge being pushed. — same source, OCR page 17

#### C. "Coordination of static backgrounds and rubberbanding": US 12,164,761 B2
- **OBSERVED. Bibliographic data.** Assignee: Apple Inc. Inventors: Beth Dakin, Jonathan Lee, Simon M. Fraser. Provisional 62/101,346 filed Jan 8, 2015. This continuation was filed May 8, 2023 and granted Dec 10, 2024 (Google status "Active"). — [Google Patents US12164761B2](https://patents.google.com/patent/US12164761B2/en)
- **OBSERVED. How the document moves at its edge.**
  - The document moves in a "linear relationship" with the finger until its boundary reaches the window edge ([0264]).
  - After that the movement becomes "non-linear" and a gap opens ([0265]). This is the rubber band.
  - The gap grows as the boundary is pulled further inside the window ([0020], [0262]).
  - — same source
- **OBSERVED. What fills the gap.** The gap can be filled with an "additional background" generated "based at least on the one or more attributes of the original background". It is "procedurally generated ... as conditions arise" ([0017]). Claim 1 requires that the area outside the boundary includes this additional background. — same source
- **OBSERVED. Fixed objects.** Some object types stay fixed on screen while the document scrolls, and some only start moving once the boundary is reached (abstract, claim 1). — same source

#### D. Not Apple (excluded, listed so nobody re-checks them)
- **OBSERVED.** US 10,754,541 B2, "Expandable drawing surface", belongs to **Adobe Inc.** (inventors Banerjee, Chowdary, Garg; filed Sep 18, 2015). — [USPTO PDF 10754541](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10754541), OCR page 1
- **OBSERVED.** US 11,615,568 B2, "System and method for expanding a canvas", belongs to **Vizetto Inc.** — [USPTO PDF 11615568](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/11615568), OCR page 1
- **OBSERVED.** A web search surfaced US 5,611,060, "Auto-scrolling during a drag and drop operation". The search summary attributes it to Microsoft; I did not open it. — [WebSearch result](https://patents.google.com/patent/US5611060A)

#### E. Search log
- **OBSERVED.** A Google Patents query for Apple filings containing "infinite canvas", "unbounded canvas", "expandable canvas" or "canvas grows" returned 6 results, all from the 2006–2009 Numbers families. A wider query for Apple filings containing "seemingly infinite", "infinite canvas", "boundless canvas", "unbounded canvas" or "infinite board" returned 32 results. Its canvas hits were again Numbers spreadsheet patents (for example US 8,621,375 B2 and US 8,972,437 B2, which reuse the "infinite or seemingly infinite canvas" wording); the rest were unrelated. — [GP query 1](https://patents.google.com/xhr/query?url=q%3D(%22infinite%20canvas%22%20OR%20%22unbounded%20canvas%22%20OR%20%22expandable%20canvas%22%20OR%20%22canvas%20grows%22)%26assignee%3DApple%2BInc%26num%3D50&exp=); [GP query 2](https://patents.google.com/xhr/query?url=q%3D(%22seemingly%20infinite%22%20OR%20%22infinite%20canvas%22%20OR%20%22boundless%20canvas%22%20OR%20%22unbounded%20canvas%22%20OR%20%22infinite%20board%22)%26assignee%3DApple%2BInc%26num%3D40&exp=)
- **OBSERVED.** A broad Apple query (canvas + expand/grow + edge/border/boundary + drag) returned 129 results. It surfaced the rubberbanding patent and the Infinite Canvas continuation, but no Freeform-era growth patent. — [GP query 3](https://patents.google.com/xhr/query?url=q%3D(canvas)%26q%3D(expand*%20OR%20enlarg*%20OR%20grow*)%26q%3D(edge%20OR%20border%20OR%20boundary)%26q%3D(drag*)%26assignee%3DApple%2BInc%26num%3D50&exp=)

### Inferences
- **INFERRED.** Freeform's engine (renamed iWork, "CRL"; see the earlier report) inherits the **Numbers 2006 idea**: a canvas of free-floating finite objects whose boundary is pushed outward when approached. The inventor list (Rosner, Lehrian, Weeldreyer and others) is the iWork spreadsheet team. That is a reading of the names, not a stated fact.
- **INFERRED.** The 1990 autoscroll patent describes the same parameters that Freeform's `CRLCanvasAutoscroll` method takes: a distance past the visible edge, an inset (edge zone), directions and a repeat interval (stepped scrolling). The patent is long expired, so these are classic, free-to-use rules of thumb, not Freeform's actual values.
- **INFERRED.** The rubberbanding patent matters for CAOCAP's `DotGridView`. Apple's own pattern is to keep drawing the background past the content edge, generated from the same background style, so the edge never shows as blank. A dot grid that is drawn procedurally from the visible frame already does this.

### Gaps
- I found **no Apple filing** from 2015–2026 that claims or describes canvas growth rules for a drawing or board app (Freeform, Notes, PencilKit, PaperKit). My searches were cut short by Google Patents rate limiting (HTTP 503 on the later queries), so this is "not found", not "confirmed absent".
- I did not search Keynote- or Pages-era filings about growing the document or page area when objects are dragged off the page, or about a "scroll area that grows".
- The Infinite Canvas patent's legal status ("Expired - Fee Related") is Google's machine-generated status; I did not check it on USPTO.
- The OCR of US 6,331,863 interleaves its two text columns. The numbers 20 pixels and one-sixth of a second are clearly legible, but I did not check them against a clean text copy.

## Pulling it together: what do Apple's filings say about HOW a canvas grows, and how does that line up with Freeform?

### Takeaway
Put together, Apple's filings describe four parts:
1. **The boundary moves outward when approached**, in x and/or y, so there is always more space (Numbers 2006, claimed).
2. **While dragging near an edge, the view autoscrolls** after a short dwell, in the edge's direction (diagonal at corners), faster nearer the edge (1990).
3. **Past the real edge, the view rubber-bands** while the background keeps drawing (2015).
4. **Moving between views is a smooth pan-and-zoom camera move** (scenes, 2024).

None of the filings gives Freeform's actual thresholds. Freeform's binary contains matching building blocks: grow-as-needed, never-shrink, a grow-to-fit-content setting, and autoscroll with directions and a repeat interval.

### Cited Findings
- **OBSERVED. Symbols in the macOS Freeform binary.** Command: `strings -a /System/Applications/Freeform.app/Contents/MacOS/Freeform | grep -E "growCanvasAsNeeded|shouldn't ask to grow|not to shrink in -growUnscaledCanvasLayerRect|p_startAutoscroll|_shouldCanvasScrollingSizeGrowToFitBoardContent|isInfinite|unscaledDistancePastVisibleRect"`. It returned:
  - `-[CRLInteractiveCanvasController growCanvasAsNeededToRestoreContentOffset:]`
  - `growCanvasAsNeededToSetContentOffset:scrollOptions:` (this one is new; not in the earlier lead list)
  - `isInfinite` / `mIsInfinite` (from the property attribute string `TB,N,GisInfinite,VmIsInfinite`; the lead list says `mInfinite`)
  - `_shouldCanvasScrollingSizeGrowToFitBoardContent`
  - "You shouldn't ask to grow the canvas if the canvas doesn't grow in general"
  - "expected canvas layer not to shrink in -growUnscaledCanvasLayerRect:, but jumped from %@ to %@, ignoring provided rect."
  - `-[CRLCanvasAutoscroll p_startAutoscroll:unscaledPoint:unscaledDistancePastVisibleRect:unscaledInset:directions:repeatInterval:]`
  - `_unscaledDistancePastVisibleRect`
- **OBSERVED.** The Numbers claim says to extend the boundary when it "is approached". — [US11321521B2 claim 1](https://patents.google.com/patent/US11321521B2/en)
- **OBSERVED.** The Freeform flowchart patent describes borders "expanded as they are encroached upon". — [US12271573B2 [0006]](https://patents.google.com/patent/US12271573B2/en)
- **OBSERVED.** Autoscroll uses an edge zone, a dwell, directions, diagonal corners and distance-dependent speed. — [US 6,331,863 B1](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/6331863)
- **OBSERVED.** The rubber band is linear, then non-linear, with a procedurally generated background in the gap. — [US12164761B2 [0017], [0264]–[0265]](https://patents.google.com/patent/US12164761B2/en)
- **OBSERVED.** The scene transition is a camera-like pan with a gradual zoom change. — [US20250291469A1 [0255]](https://patents.google.com/patent/US20250291469A1/en)

### Inferences
- **INFERRED. How Freeform probably grows, step by step, for a designer.**
  - (a) The board has a current size, a rectangle that hugs the content plus some padding (`_shouldCanvasScrollingSizeGrowToFitBoardContent`, `contentPadding`).
  - (b) When you scroll, zoom or drag toward an edge, the engine first grows that rectangle ("grow as needed"), then moves the view (`growCanvasAsNeededToSetContentOffset:`).
  - (c) It only ever grows during a session. The assertion text warns when the layer would "shrink" and ignores that request.
  - (d) If you drag an object to the edge of the screen, an autoscroll timer keeps moving the view in that direction in repeated steps (`repeatInterval`). It may speed up the further you push past the visible edge (`unscaledDistancePastVisibleRect`), which matches the 1990 rule.
  - This is a reading of the symbol names together with the patents, not documented behavior.
- **INFERRED. For CAOCAP (PaperKit, fixed 3000×3000 bounds).** The patent pattern suggests:
  - Keep a finite rectangle.
  - Check in `paperMarkupViewControllerDidChangeContentVisibleFrame` (which fires every frame) whether the visible frame or a dragged item comes within a margin of the bounds.
  - If it does, enlarge the bounds outward in that direction only. Never shrink them while the board is open.
  - Let the dot grid keep drawing beyond the bounds, so growth is invisible.
  - Whether PaperKit allows changing a `PaperMarkup`'s bounds after creation is a separate question for the API thread.
- **INFERRED. Starting numbers.** The only concrete public numbers are from 1990 desktop mice (a 20 px zone and a 1/6 s dwell). They are a reasonable starting point to test on iPad with a finger or Pencil, but a touch target likely needs a larger zone. That is untested.

### Gaps
- No Apple filing gives Freeform's growth margin, growth step size, maximum size or growth animation. Those would need runtime measurement of Freeform (for example, watching the scroll indicator or content size while dragging toward an edge).
- No Apple filing says whether the board shrinks back when content is deleted or when the board is reopened. The "not to shrink" assertion only covers a running session (INFERRED from its wording).
- I did not find an Apple patent specifically for autoscroll on touch or Pencil drags on iPad. The only autoscroll patent found is the 1990 mouse-and-window one.
