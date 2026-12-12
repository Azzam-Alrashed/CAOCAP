# Apple patents and applications behind Freeform-like features (2019–2026)

*Labels used below: **[Patent]** = described in a patent or application (it does not prove the product uses it). **[Product]** = confirmed in shipping Freeform through Apple documentation or press. **[Visual reading]** = my own reading of the patent drawings. Freeform is never named in any patent text I read.*

## Which Apple patents or applications cover Freeform's features (infinite boards, connectors, collaboration, scenes, sticky notes and shapes, ink-to-shape, large-canvas rendering, Pencil, previews, AI content)?

### Takeaway
Two Apple filings are clearly Freeform's own. **US 2025/0291469 A1, "content board applications"** covers scenes (saved board views), scene thumbnails, export, and magnet-style object connections. **US 12,271,573 B2, "Auto-flowchart generator"** covers the iOS 18 connectors and diagram mode, plus "collaborator follow" and an "infinite" canvas whose borders grow. Around them are supporting filings: a CRDT-graph sync patent, the Notes handwriting and shape family, AI sketch-to-image applications, a design patent with a dot-grid board UI, and several visionOS collaboration filings. I found no Apple patent for tiled or level-of-detail board rendering, sticky-note text fitting, or board-browser thumbnails.

### Cited Findings

#### Catalog at a glance

| # | Number | Title | Key dates | Freeform features covered | Figures look like Freeform? |
|---|---|---|---|---|---|
| 1 | US 2025/0291469 A1 (appl. 18/957,560) | Devices, systems, and methods for content board applications | Provisional 63/564,432 filed 2024-03-12; filed 2024-11-22; published 2025-09-18; pending | Scenes (claimed); scene thumbnails and navigator; export/print/PDF with aspect-ratio choice; "magnetic points" and an "area of interactivity" for attaching objects (described, not claimed) | **Yes** [Visual reading]: iPad board UI |
| 2 | US 12,271,573 B2 (published as US 2024/0377921 A1, 2024-11-14) | Auto-flowchart generator | Filed 2023-05-10 (no provisional listed); granted 2025-04-08 | Connector "flow nodes", drag to create a connected shape, duplicate-and-connect, format matching, auto decision diamond; abstract and background describe "collaborator follow" and an "infinite" expanding canvas | No: schematic boxes |
| 3 | US 12,468,682 B2 | Conflict-free graphs of distributed data structures | Filed 2021-10-01; granted 2025-11-11 | Collaborative merge: a graph of per-node CRDTs | Not checked |
| 4 | US 2021/0349627 A1, US 2021/0349606 A1; grants incl. US 11,656,758 B2, US 12,393,329 B2 | Interacting with handwritten content on an electronic device | Priority 2020-05-11; first publications 2021-11-11 | Hand-drawn input → normalized shapes, handwriting selection | Not checked (Notes-style) |
| 5 | US 2020/0005500 A1 (CN110673780A) | Electronic drawing with handwriting recognition | Filed 2018-07-02; published 2020-01-02 | Editable freehand drawings with handwriting recognition data per stroke | Not checked |
| 6 | US 2022/0392123 A1 | Image composition with multiple blend modes | Priority 2021-06-06; filed 2022-05-05; published 2022-12-08 | Compositing drawn content with blend modes | Not checked |
| 7 | EP 4651099 A1; US 2025/0349045 A1 / WO 2025/240012 A1 | Techniques for generating content; Generating a consistent style output from inputs with different styles | Priority 2024-05-13; EP filed 2025-05-13, published 2025-11-19; US filed 2024-11-22, published 2025-11-13 | Sketch → ML-generated image (sketch preprocessing, shape mask) | Not checked |
| 8 | US D1,061,573 S (design) | Display screen or portion thereof with graphical user interface | Filed 2023-02-21; granted 2025-02-11 | Selected freehand drawing on a dot-grid canvas with a floating toolbar | **Likely** [Visual reading] |
| 9 | US D1,157,005 S (design) | Display screen or portion thereof with graphical user interface | Chain starts at 29/841,290, filed 2022-06-04; this patent filed 2025-12-15, granted 2026-11-10 | Document view on iPhone | No: looks like a document editor |
| 10 | US 2024/0402869 A1; WO 2024/249046 A1 | Devices, methods, and GUIs for content collaboration and sharing | Priority 2023-06-02; US filed 2024-03-20; published 2024-12-05 | Collaboration-session modes in extended reality (visionOS) | Not checked |
| 11 | US 11,816,759 B1 | Split applications in a multi-user communication session | Priority 2020-09-24; filed 2021-09-22; granted 2023-11-14 | Duplicated whiteboard object edited in a shared XR session | Not checked |
| 12 | US 11,269,475 (and US 11,625,136) | Managing collaboration on a virtual work of art | Granted by March 2022 (US 11,269,475); other dates not verified | Devices share input commands, not pixels; each device renders its own canvas | Not checked |

#### 1. US 2025/0291469 A1: "Devices, systems, and methods for content board applications"
- Bibliographic data: applicant and assignee Apple Inc. Inventors are Evan S. Torchin, Faruk Yucel, Benjamin Stiglitz and Emily L. Pepke. Appl. 18/957,560 was filed Nov 22, 2024, claiming provisional 63/564,432 of Mar 12, 2024, and was published Sep 18, 2025. CPC codes include G06F 3/04845, G06T 3/40, G06T 11/60 and G06F 2203/04806 (zoom). The drawings run to 49 sheets. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469); [Google Patents](https://patents.google.com/patent/US20250291469A1/en)
- Google Patents lists it as pending, and a search for "content board" across all Apple filings returned only this application. — [GP search "content board"](https://patents.google.com/xhr/query?url=q%3D(%22content%20board%22%20OR%20%22content%20boards%22)%26assignee%3DApple%2BInc%26num%3D50&exp=)
- **[Patent] What a "content board" is:** visual and text content laid out on a digital canvas, so users can share, view and collaborate on projects (para. [0219]). The problem it addresses: returning to an exact view means manually panning and zooming again, which is cumbersome when presenting. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469)
- **[Patent] What a scene is:** a particular region of the board at a particular zoom level. Storing a scene means storing that location and zoom level, so recalling it shows the exact same portion at the same zoom (para. [0220], [0226]). — same source
- **[Patent] Claims (independent claims 1, 18, 19):** generating a scene yields a different scene depending on which region is on screen at which zoom. Claims 3–4 tie the scene's aspect ratio to the device display or to the app window's aspect ratio. — same source
- **[Patent] Scene UI (FIGS. 6B–6E):**
  - A bottom-left control shows the zoom level (for example "100%") and opens the scene tools.
  - A "Saved Scenes" popover lists numbered scenes and has a "Save Current Scene" button.
  - Each scene's menu offers: rename, update with the current view, print, export and delete (para. [0224]–[0227]).
  - — same source
- **[Patent] Export (FIGS. 6F–6G):**
  - A scene can be sent to another device, printed, or saved as PDF.
  - The user is asked whether to use this device's aspect ratio or the originating device's.
  - On a wider receiving screen, board content around the scene also becomes visible (para. [0228]–[0229]).
  - — same source
- **[Patent] Scene navigator (FIGS. 6L–6O):**
  - A strip of scene buttons, each showing a "miniaturized (e.g., thumbnail)" image of its scene, plus back and forward arrows.
  - A highlight ring marks whichever scene is currently visible, even when other content is on screen too.
  - Order follows the scenes' spatial proximity on the board, or alternatively creation order.
  - Free pinch and pan keep working while scenes are in use (para. [0233]–[0239]).
  - — same source
- **[Patent] Attaching objects (FIGS. 8A–8N, described but not in the published claims):**
  - When an object is shown, the device generates a continuous, optionally convex, boundary around it. The area inside is an "area of interactivity".
  - A second object, such as a line, that touches this area is connected to the first.
  - Later edits to the first object carry over to the connected object, keeping their relative position: scale, move, stretch, rotate, color, line weight, transparency (para. [0272]–[0287]).
  - The background says existing board apps need an extra grouping step to get this behavior (para. [0268]).
  - — same source
- **[Patent] Simplified hit-test boundaries:**
  - For concave shapes (horseshoe, crescent) the boundary bridges the concave part with a straight or convex segment instead of following the outline. The text says this uses less processing and gives a larger target (para. [0278]–[0279]).
  - Shapes with holes (a torus) get separate inner and outer interactivity areas (para. [0286]).
  - A boundary-offset control with a numeric value can widen or narrow the boundary for one object, a selection, or all objects (para. [0275]–[0277]).
  - — same source
- **[Patent] "Magnetic points" and magnetic outlines:**
  - A line whose end comes within a threshold distance of a magnetic point on a shape is connected to it. The line may be stretched to meet the point, or stay visually separate while still connected (para. [0280]–[0281]).
  - The shape's "perimetral outline" can itself be magnetic, so the line end snaps onto the outline (para. [0284]–[0285]).
  - Input may come from stylus, touch, keyboard or mouse. Multi-user collaboration on the board is mentioned (para. [0270]–[0271], [0290]–[0291]).
  - — same source
- **[Visual reading] Figures:**
  - FIGS. 6A–6O show an iPad in landscape with a board titled "Aquatic Friends".
  - Top left: a back chevron and the board title. Center toolbar: drawing, sticky note, shapes, text box and media icons. Top right: undo, collaborator, share and new-board icons. Bottom left: a "100%" zoom readout and the "< list >" scene controls.
  - FIGS. 8A–8N show a board titled "Project 1" with the same toolbar.
  - This layout matches Freeform on iPad closely. A small inset in some sheets (whole board with the visible rectangle) is an explanatory drawing aid, not on-screen UI.
  - — [USPTO PDF, sheets 19–33, 36](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469)
- **[Product] Scenes shipped in iOS 18 and macOS 15:**
  - Add Scene, a scenes list, arrows to move between scenes, rename, Replace Scene, delete, and reorder by dragging.
  - Scenes can be presented, and printed or exported as PDF. All collaborators can access a board's scenes.
  - — [Apple Support: Navigate and present scenes (Mac)](https://support.apple.com/guide/freeform/frfm7cc55b64/mac); [MacRumors, 2024-03-11](https://www.macrumors.com/2024/03/11/ios-18-macos-15-freeform-app-scenes/)
- **[Product] not confirmed:** the aspect-ratio prompt on export, proximity-based ordering, and the magnetic-point or area-of-interactivity attachment exactly as described. — (gap; see below)
- Timing: MacRumors reported the upcoming Scenes feature before Apple announced it, on Mar 11, 2024. The provisional was filed the next day, Mar 12, 2024. The dates are a fact; I make no causal claim. — [MacRumors](https://www.macrumors.com/2024/03/11/ios-18-macos-15-freeform-app-scenes/); [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469)

#### 2. US 12,271,573 B2: "Auto-flowchart generator"
- Bibliographic data: applicant and assignee Apple Inc. Inventors are Bicrumjit S Bhullar, Timothy M Oxenford and Emily L Pepke. Appl. 18/315,189 was filed May 10, 2023. The prior publication is US 2024/0377921 A1 (Nov 14, 2024), and the patent was granted Apr 8, 2025. Attorney: Fletcher Yoder PC. 20 claims, 10 drawing sheets. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12271573)
- **[Patent] An abstract that doesn't match the claims:**
  - The abstract describes a "collaborator follow" function, in which one collaborator's view of a collaborative environment mimics another's.
  - The background says this is especially useful in "infinite" environments, "where borders ... are expanded as they are encroached upon".
  - It names "a flexible collaboration canvas" as an example, alongside spreadsheet, word-processing and slide environments.
  - The claims cover only flowcharting. That suggests text shared with a separate follow filing, which I did not find.
  - — same source
- **[Patent] Claims:**
  - Claim 1: on a "work canvas", extend a flow connection from one object to another without picking a connector tool, then copy formatting between the two objects in either direction.
  - Claims 2–6: drag a "flow connection node" onto another object. Dragging into empty canvas shows a "proposed target object" that is created only on confirmation (release) or withdrawn.
  - Claims 7–9: a flowchart mode puts flow nodes on all objects or only selected ones.
  - Claim 10: drag-and-hold an object in empty space duplicates it and connects the copy.
  - Claims 11–12: edit menus for the line and the object.
  - Claims 13–17: format-matching rules, including auto-switching a shape to a decision diamond when it has two or more outgoing connections, and size-matching an image to a shape through a fitted shape perimeter.
  - Claim 19: the same logic in a "cloud-based productivity application".
  - — same source
- **[Patent] Description details:**
  - In flowchart mode, flow nodes replace the normal resize handles.
  - Tapping a node extends a line to a default length or to the next object.
  - The ghost target copies the source's shape, color, fill, font, alignment and size, but not its text. It may appear after a short pause in the drag, and shows as dashed or shaded until release.
  - A settings panel (FIG. 7) chooses the format source direction, justification and alignment matching, same-type or cross-type size matching, auto-align, a criterion "ONLY WHEN WITHIN 100 PIXEL DISTANCE", and "SWITCH TO DECISION UPON MULTIPLE CONNECTIONS".
  - — same source
- **[Visual reading]** The figures are abstract schematics (boxes labeled "STEP 1", "STEP 2", an apple image, a settings list), not recognizable Freeform screens. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12271573)
- **[Product] Connectors and diagram mode in iOS 18 Freeform:**
  - With Show Connectors on, a selected item shows arrows on its sides.
  - Dragging an arrow to empty space opens the shapes library. Dragging onto another item adds a connecting line.
  - Holding the arrow previews a duplicated shape and line, which are placed on release.
  - Lines attach at connection points (center, top, bottom, sides), and a filled circle means a connection is possible.
  - — [Apple Support: Add a diagram (Mac)](https://support.apple.com/guide/freeform/frfm1e6c3d3e/mac); [AppleInsider on iOS 18 Freeform](https://forums.appleinsider.com/discussion/236754)
- **[Product] Follow Along:** chosen from a participant's More menu. Editing or zooming automatically stops following, and Resume restarts it. The iPadOS 17 guide also describes seeing where others are working in real time. — [Apple Support: collaborate on a shared board](https://support.apple.com/guide/freeform/frfm4e6e2c9a6)
- **[Product] not confirmed:** the format-matching settings panel and the automatic decision-diamond switch.

#### 3. US 12,468,682 B2: "Conflict-free graphs of distributed data structures" (sync layer; touched lightly, another researcher covers sync)
- Inventor: William J. Thimbleby; assignee Apple Inc. Filed Oct 1, 2021; granted Nov 11, 2025. — [Justia](https://patents.justia.com/patent/12468682); [mtec-sc.org summary](https://mtec-sc.org/patents/US-12468682-B2)
- **[Patent]** How the merge works:
  - Each device builds a graph model of its own update. Each node is a CRDT with an identifier, a value and references to other nodes, under a root node that identifies the application.
  - Merging combines values for matching identifiers and keeps nodes that exist on only one side.
  - An object deleted and then reinserted is flagged, because the merge order is not associative, and globally synchronized timestamps resolve it. Offline use and undo/redo are referenced.
  - — [mtec-sc.org](https://mtec-sc.org/patents/US-12468682-B2)
- The summary I read does not mention canvases, boards, shapes or a named framework. — same source

#### 4–6. Ink, handwriting and shapes (Notes/PencilKit side)
- **[Patent]** "Interacting with handwritten content on an electronic device":
  - US 2021/0349627 A1 (Jae Woo Chang shown as inventor; priority 2020-05-11; filed 2020-09-24; published 2021-11-11) checks handwritten input against "shape insertion" criteria before showing content.
  - Inventors on the family include Lee S. Broughton and Jae Woo Chang.
  - US 12,393,329 B2 in the family is described as generating normalized shapes from handwritten input.
  - Other family members cover selecting handwriting and finding actionable text in it.
  - — [GP search: hand-drawn shapes](https://patents.google.com/xhr/query?url=q%3D(%22hand-drawn%22%20OR%20freehand%20OR%20%22hand%20drawn%22)%26q%3D(shape)%26q%3D(stroke)%26q%3D(recogni*%20OR%20snap*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=); [Google Patents US12393329](https://patents.google.com/patent/US12393329); [uspto.report 20210349606](https://uspto.report/patent/app/20210349606)
- **[Patent]** US 2020/0005500 A1, "Electronic drawing with handwriting recognition" (William J. Thimbleby; filed 2018-07-02; published 2020-01-02): each drawing stroke generates handwriting-recognition data, supporting character recognition inside editable freehand drawings. — [GP search: hand-drawn shapes](https://patents.google.com/xhr/query?url=q%3D(%22hand-drawn%22%20OR%20freehand%20OR%20%22hand%20drawn%22)%26q%3D(shape)%26q%3D(stroke)%26q%3D(recogni*%20OR%20snap*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=)
- **[Patent]** US 2022/0392123 A1, "Image composition with multiple blend modes" (William J. Thimbleby; priority 2021-06-06): composites drawn content using blend modes rather than flattening strokes onto an underlying image. — same source

#### 7. AI content generation (Image Wand / Image Playground era)
- **[Patent]** Thomas Deselaers is shown as inventor on all three:
  - EP 4651099 A1, "Techniques for generating content" (priority 2024-05-13): content generation from a machine-learning model with sketch preprocessing pipelines.
  - US 2025/0349045 A1 and WO 2025/240012 A1, "Generating a consistent style output from inputs with different styles" (priority 2024-05-13): a shape mask computed from the sketch part of an input guides sketch-to-image generation.
  - — [GP search: hand-drawn shapes](https://patents.google.com/xhr/query?url=q%3D(%22hand-drawn%22%20OR%20freehand%20OR%20%22hand%20drawn%22)%26q%3D(shape)%26q%3D(stroke)%26q%3D(recogni*%20OR%20snap*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=)
- **[Product]** iOS 18.2 (Dec 2024) integrated Image Playground into apps including Freeform and Keynote. Image Wand, which turns a circled rough sketch into an image, shipped in Notes. MacRumors said at the time that Image Wand was Notes-only. — [Apple Newsroom, Dec 2024](https://apple.com/newsroom/2024/12/apple-intelligence-now-features-image-playground-genmoji-and-more); [MacRumors Image Wand guide](https://www.macrumors.com/guide/image-wand/)

#### 8–9. Design patents with Evan Torchin as co-inventor
- US D1,061,573 S (Gary William Gehiere, Lorraine Sohee Shim, Evan Sean Torchin; filed Feb 21, 2023; granted Feb 11, 2025):
  - The two figures show a phone screen with a **dot-grid canvas**, a selected freehand scribble with selection handles, and a floating rounded toolbar with four small icons. These appear to be a pencil, an add or duplicate icon, one I could not identify, and a "more" icon.
  - It cites a 2019 article on drawing in the Notes app as prior art.
  - [Visual reading] This resembles a Freeform board on iPhone; the patent does not name the app.
  - — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/D1061573)
- US D1,157,005 S (Dominic Davies, Daniel Huy Mai, Parthiban Mohanraj, Evan Sean Torchin; granted Nov 10, 2026):
  - It continues 29/956,931 (D1,106,253), which in turn continues 29/841,290, filed Jun 4, 2022 (D1,042,494).
  - The figures show an iPhone document titled "Desert Dunes" with an image and a toolbar (back, collaborate, share, brush, +, more).
  - [Visual reading] This looks like a Pages-style document editor, not Freeform.
  - — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/D1157005)

#### 10–12. Collaboration and visionOS-adjacent filings (peripheral)
- US 2024/0402869 A1 and WO 2024/249046 A1 (Benjamin H. Boesel; priority 2023-06-02) cover modes of a "collaboration session" in extended reality. WO 2025/255394 A1 (Lorena S. Pazmino; priority 2024-06-07) adjusts the simulated resolution of a "virtual canvas associated with a content creation application". US 2025/0378653 A1 configures spatial templates in multi-user sessions. — [GP search: canvas + board + collaboration](https://patents.google.com/xhr/query?url=q%3D(canvas)%26q%3D(board)%26q%3D(collaborat*)%26q%3D(participant*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20210101%26num%3D25&exp=)
- From one Google Patents search on whiteboards and infinite canvases:
  - US 11,816,759 B1 (Connor A. Smith; priority 2020-09-24): a user modifies a duplicated whiteboard object in a shared session.
  - US 2023/0333644 A1: object placement depends on the type of target location, with a whiteboard app given as an example (search-snippet paraphrase).
  - US 12,407,662 B2, "Encrypted shared state for electronic conferencing" (Daniel B. Pollack; priority 2021-05-15): shared-experience sessions such as co-watching within group calls.
  - — [GP search: whiteboard / infinite canvas](https://patents.google.com/xhr/query?url=q%3D(whiteboard%20OR%20%22infinite%20canvas%22)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D50&exp=)
- US 11,269,475 and its sequel US 11,625,136, "managing collaboration on a virtual work of art" (for example, iPads with Apple Pencil): devices share input commands rather than pixel data, and each renders its own canvas, which reduces latency. — [MacTech 2022](https://www.mactech.com/2022/03/14/apple-patent-involves-collaboration-on-a-virtual-work-of-art/); [MacTech 2023](https://www.mactech.com/2023/04/12/apple-patent-involves-methods-for-collaborating-on-a-virtual-work-of-art/)

#### Searches that returned nothing Freeform-related
- Apple filings since 2018 containing "connection line", "connector line" or "connection knob" together with canvas or board: only hardware results (circuit boards, cables). Apple's software filings use other words: "flow connection", "flow node", "magnetic point", "area of interactivity". — [GP search: connection line](https://patents.google.com/xhr/query?url=q%3D(%22connection%20line%22%20OR%20%22connection%20lines%22%20OR%20%22connector%20line%22%20OR%20%22connection%20knob%22)%26q%3D(canvas%20OR%20board)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=)
- "Sticky note" with canvas, board or whiteboard (Apple, since 2018): one irrelevant battery patent. — [GP search: sticky note](https://patents.google.com/xhr/query?url=q%3D(%22sticky%20note%22%20OR%20%22sticky%20notes%22)%26q%3D(canvas%20OR%20board%20OR%20whiteboard)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=)

### Inferences
- Apple's own vocabulary for Freeform in patents is **"content board" / "content creation application"**, not "whiteboard". Searches for "whiteboard" mostly surface Vision Pro filings, so future Freeform filings are best found by searching "content board", "work canvas", "flow connection", "scene" with "zoom level", and by searching the inventor names.
- The scenes application was probably filed to cover the iOS 18 Scenes feature. The provisional came three months before WWDC 2024 and a day after the MacRumors report. The magnetic-point and area-of-interactivity material is described but not claimed, so it may be pursued in a continuation.
- The flowchart patent maps closely onto shipped Freeform behavior: arrows on item sides, a ghost duplicate on hold, and no connector tool needed. That makes it the best public description of how Freeform's connectors mode was designed. The "infinite" canvas whose borders grow when approached is the only patent statement I found about Freeform-style canvas extent. It suggests the board grows on demand rather than being truly unbounded, which fits the scenes patent showing the whole board when zoomed out.

### Gaps
- **Tiling, level of detail and large-canvas rendering:** I found no Apple patent. My targeted Google Patents query failed because the site started returning HTTP 503 (rate limiting), so this is unsearched, not confirmed absent.
- **Sticky-note text fitting and text adapting to shapes:** no Apple patent found in 2019–2026.
- **Board-browser thumbnails and previews:** no patent found. Only scene thumbnails appear (in item 1).
- **The sibling "collaborator follow" filing:** the abstract of US 12,271,573 implies one exists, but my searches did not find it, partly because Google Patents was rate-limited.
- **Apple Pencil-specific board interactions** (hover, squeeze, barrel roll on a board): none found. The scenes application mentions stylus input only in generic boilerplate.
- **Not read in full:** the CRDT patent (item 3), the handwriting family (item 4) and the AI applications (item 7). Their details come from search metadata and summaries, and I did not check whether their figures show a board.
- **US 2014/0137019 "Object connection"** (inventors Andrew Paulsen, Heather L. Winkle) came up in a search for connection lines, but I could not confirm Apple is the assignee, so I excluded it. — [uspto.report](https://uspto.report/patent/app/20140137019)
- **Unverified dates:** the filing and priority dates for US 11,269,475 and US 11,625,136.
- **Blog coverage:** I found no Patently Apple (or similar blog) post tying any patent to Freeform. A web search for "Patently Apple Freeform patent" only returned posts about "freeform" batteries and optics. Blogs seem not to have noticed the two filings above.
- **Scenes product details** (Replace Scene, reordering, PDF export, collaborator access) come from search-engine summaries of Apple Support pages, not from reading those pages directly.
- **Method:** I read the full texts of items 1, 2, 8 and 9 from USPTO page-image PDFs with local OCR (Apple Vision). OCR may garble a few words, so the paragraph numbers above are approximate. Justia, FreePatentsOnline and uspto.report blocked automated fetches.

## Which of these explicitly describe a whiteboard or "board" application, or show figures resembling Freeform?

### Takeaway
Only US 2025/0291469 A1 explicitly describes a board app ("content boards" laid out on a digital canvas for collaboration). Its drawings show an iPad screen that is effectively Freeform's iPad UI. US 12,271,573 B2 describes a "flexible collaboration canvas" with "infinite", expanding borders, but its figures are schematic. Design patent D1,061,573 shows a Freeform-like dot-grid board on a phone.

### Cited Findings
- US 2025/0291469 A1 defines content boards as visual and text content laid out on a digital canvas for sharing and collaborating (para. [0219]). FIG. 6 shows a board titled "Aquatic Friends" with scenes named Octopus, Sea Turtle, Dolphin, Seahorse and Fish; FIG. 8 shows a board titled "Project 1". [Visual reading] The toolbar matches Freeform's iPad layout: drawing, sticky note, shape, text and media in the center; undo, collaborate, share and new board at right; zoom percentage and scene controls bottom left. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469)
- US 12,271,573 B2 names a collaborative productivity application with a "flexible collaboration canvas" and describes "infinite" environments that expand at their borders. Its claims use the term "work canvas". The figures are generic shape and flowchart schematics. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12271573)
- US D1,061,573 S shows a dot-grid canvas with a selected freehand drawing and a floating toolbar, and cites a Notes drawing article. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/D1061573)
- The visionOS filings mention whiteboard objects or a virtual canvas for a content creation application, but from the search snippets I could not tell whether their figures show Freeform. — [GP search: canvas + board + collaboration](https://patents.google.com/xhr/query?url=q%3D(canvas)%26q%3D(board)%26q%3D(collaborat*)%26q%3D(participant*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20210101%26num%3D25&exp=); [GP search: whiteboard / infinite canvas](https://patents.google.com/xhr/query?url=q%3D(whiteboard%20OR%20%22infinite%20canvas%22)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D50&exp=)

### Inferences
- The scenes application's drawings are the closest thing to official engineering drawings of Freeform's iPad UI. They show the iPad, landscape, toolbar-at-top layout as the reference platform for the feature, which fits the user's iPad-first focus.

### Gaps
- I visually checked 6 of the 49 drawing sheets of US 2025/0291469 A1 (FIGS. 6C and 8B rendered, plus OCR labels of all FIG. 6 sheets). FIGS. 8C–8N were read from the description, not viewed.
- I found no design patent explicitly showing Freeform's iPad board UI. D1,061,573 is phone-sized, and its app identity is my visual reading.

## Do the inventors overlap with iWork (Keynote/Pages/Numbers), PencilKit or Notes patents?

### Takeaway
The board filings (scenes and flowchart) share inventors with **iWork-style patents**: Evan S. Torchin has slide-presentation (Keynote-style), annotation and activity-stream patents, and Benjamin Stiglitz has 2010 graphics-editor patents. Emily L. Pepke links the two board filings. The **sync and ink side** overlaps with the Notes and drawing inventors instead: William J. Thimbleby has the drawing and handwriting patents and also the CRDT-graph patent. I found no single inventor on both a board filing and a PencilKit or Notes filing.

### Cited Findings
- **Evan S. Torchin:** 17 Apple results on Google Patents:
  - Slide presentations: US 9,535,578 B2, "Automatic configuration of displays for slide presentation" (2013), and US 2015/0113412 A1, "Interactive build order interface" (2013; builds on a presentation slide).
  - Annotations: US 10,867,124 B2, "Manual annotations using clustering, anchoring, and transformation" (priority 2018-03-26).
  - Collaboration: US 2022/0391076 A1, "Activity Stream Foundations" (priority 2021-06-04; tracks contributions on shared files).
  - Earlier publishing work: "Annotation migration" and "Generating sample documents" (2012).
  - Object-manipulation patents (2012 priority) and several GUI design patents.
  - The scenes application (US 2025/0291469 A1).
  - — [GP search: inventor Torchin](https://patents.google.com/xhr/query?url=inventor%3DTorchin%26assignee%3DApple%2BInc%26num%3D50&exp=)
- **Benjamin Stiglitz:** five Apple results:
  - Three graphics-editing patents filed Aug 11, 2010: US 8,547,403 B1, "Smart Graphics objects" (edit a line's endpoints; a drawing canvas showing coordinates, width, height, rotation); US 8,504,914 B1, "Dynamic previewing of graphics objects" (preview operations using an undo stack); and US 8,659,621 B1, "Organizing and displaying drawing objects" (overlap analysis).
  - US 10,048,725 B2, "Video out interface for electronic device" (2010).
  - The scenes application.
  - — [GP search: inventor Stiglitz](https://patents.google.com/xhr/query?url=inventor%3DStiglitz%26assignee%3DApple%2BInc%26num%3D50&exp=); [Google Patents US8547403](https://patents.google.com/patent/US8547403); [Patent Leaderboard](https://www.patentleaderboard.com/apple/benjamin-stiglitz/1483245)
- **Emily L. Pepke:** the only two Apple results are the scenes application and the auto-flowchart patent. — [GP search: inventor Pepke](https://patents.google.com/xhr/query?url=inventor%3DPepke%26assignee%3DApple%2BInc%26num%3D50&exp=)
- **Faruk Yucel:** only the scenes application. — [GP search: inventor Yucel](https://patents.google.com/xhr/query?url=inventor%3DYucel%26assignee%3DApple%2BInc%26num%3D50&exp=)
- **Bicrumjit S Bhullar** and **Timothy M Oxenford:** co-inventors with Pepke on US 12,271,573 B2. I did not search their other patents. — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12271573)
- **Design patents:**
  - Torchin co-invented D1,157,005 with Dominic Davies, Daniel Huy Mai and Parthiban Mohanraj; [Visual reading] it shows a Pages-like document UI.
  - Torchin co-invented D1,061,573 with Gary William Gehiere and Lorraine Sohee Shim; [Visual reading] it shows a Freeform-like dot-grid board.
  - — [USPTO PDF D1157005](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/D1157005); [USPTO PDF D1061573](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/D1061573); [GP search: inventor Torchin](https://patents.google.com/xhr/query?url=inventor%3DTorchin%26assignee%3DApple%2BInc%26num%3D50&exp=)
- **William J. Thimbleby:** inventor on the drawing patents "Electronic drawing with handwriting recognition" (2018) and "Image composition with multiple blend modes" (2021), and the listed inventor on the CRDT patent "Conflict-free graphs of distributed data structures" (filed 2021). — [GP search: hand-drawn shapes](https://patents.google.com/xhr/query?url=q%3D(%22hand-drawn%22%20OR%20freehand%20OR%20%22hand%20drawn%22)%26q%3D(shape)%26q%3D(stroke)%26q%3D(recogni*%20OR%20snap*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=); [mtec-sc.org](https://mtec-sc.org/patents/US-12468682-B2)
- **Notes handwriting and shape family:** inventors include Jae Woo Chang and Lee S. Broughton. Neither appears on the board filings. — [GP search: hand-drawn shapes](https://patents.google.com/xhr/query?url=q%3D(%22hand-drawn%22%20OR%20freehand%20OR%20%22hand%20drawn%22)%26q%3D(shape)%26q%3D(stroke)%26q%3D(recogni*%20OR%20snap*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=); [Google Patents US12393329](https://patents.google.com/patent/US12393329)

### Inferences
- The patent record supports this picture: Freeform's board-level product features (scenes, connectors, follow) were designed by people with **iWork-style** backgrounds in presentations, documents, graphics editing and collaboration. This agrees with the TS-prefixed iWork frameworks found in the binary. Torchin's slide-presentation patents (presentation displays, slide builds) fit naturally with a scenes feature built for presenting a board.
- The **ink and sync layer** points to the Notes and drawing side: Thimbleby's drawing and CRDT patents. That would match a Coherence/CRDT data model, though the CRDT patent does not name Coherence or Freeform. This split is an inference from inventor lists, not proof of team structure.

### Gaps
- The patents don't name the product (Keynote, Pages, Notes, PencilKit), so the iWork and Notes attributions come from the patent subject matter, not from explicit statements.
- I did not check the co-inventor lists of Stiglitz's 2010 patents, or the other patents of Bhullar, Oxenford, Yucel, Gehiere or Shim.

## What implementation details in the descriptions matter for building a canvas app on iPad?

### Takeaway
The patents describe concrete, buildable mechanics:
- A scene is just a saved (region, zoom, aspect ratio) with thumbnails and proximity ordering.
- Connections use magnetic points, a distance threshold, magnetic outlines, and a simplified convex "interactivity" hull per object.
- Connected objects inherit their parent's transforms.
- A modeless connector flow: drag a node to create a ghost duplicate, commit on release.
- Rule-based format matching with distance thresholds.
- Follow mode mirrors another user's viewport.
- The canvas grows as content approaches its border.
- Sync is a graph of per-object CRDTs.

### Cited Findings
- **[Patent] Scenes:**
  - Store location plus zoom; recall reproduces the exact view.
  - The scene's aspect ratio follows the device or window.
  - Export asks which aspect ratio to use, and a wider screen reveals surrounding board content.
  - Navigator thumbnails, a highlight on the currently visible scene, and back/forward arrows.
  - Order by spatial proximity or by creation order; manual pinch and pan stay available.
  - — [USPTO PDF US 2025/0291469](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469)
- **[Patent] Attachments:**
  - A per-object convex boundary, where concave parts are bridged to simplify computation and enlarge the target.
  - Discrete magnetic points with a snap threshold, and optionally a magnetic outline.
  - A user-adjustable boundary offset.
  - Attached objects keep their relative position and inherit move, scale, rotate, color, line-weight and transparency changes.
  - — same source
- **[Patent] Connector flow:**
  - Flow nodes replace resize handles in a mode.
  - Tap to extend a line to a default length or the next object.
  - Drag to empty space shows a ghost copy (same style, no text) after a pause; release commits, retract cancels.
  - Drag-and-hold duplicates and connects.
  - Optional rules: match size, alignment and justification within a 100-pixel threshold, and switch to a decision diamond at two or more outgoing lines.
  - — [USPTO PDF US 12,271,573](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12271573)
- **[Product] Freeform's shipped connector UI:** arrows on four sides, a shapes library on drop into empty space, a preview of the duplicate on hold, and connection points at center, top, bottom and sides. — [Apple Support: Add a diagram (Mac)](https://support.apple.com/guide/freeform/frfm1e6c3d3e/mac)
- **[Patent] Follow:** the follower's view is adjusted to mimic the followed collaborator's view, aimed at large, expanding canvases. **[Product]** Any edit or zoom by the follower stops following, and Resume restarts it. — [USPTO PDF US 12,271,573](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12271573); [Apple Support: collaborate](https://support.apple.com/guide/freeform/frfm4e6e2c9a6)
- **[Patent] Sync:** a rooted graph in which each node is a CRDT (ID, value, references). Merge by ID, keep one-sided nodes, and handle delete-then-reinsert with globally synchronized timestamps. — [mtec-sc.org](https://mtec-sc.org/patents/US-12468682-B2)
- **[Patent] Collaborative drawing:** send input commands rather than pixels, and let each device render its own canvas, to cut latency. — [MacTech 2022](https://www.mactech.com/2022/03/14/apple-patent-involves-collaboration-on-a-virtual-work-of-art/)
- **[Patent] Ink-to-shape:** handwritten input is checked against shape-insertion criteria and normalized into shapes, and drawing strokes carry handwriting-recognition data. — [GP search: hand-drawn shapes](https://patents.google.com/xhr/query?url=q%3D(%22hand-drawn%22%20OR%20freehand%20OR%20%22hand%20drawn%22)%26q%3D(shape)%26q%3D(stroke)%26q%3D(recogni*%20OR%20snap*)%26assignee%3DApple%2BInc%26after%3Dpriority%3A20180101%26num%3D25&exp=); [Google Patents US12393329](https://patents.google.com/patent/US12393329)

### Inferences
- For an iPad canvas built on PaperKit, these map directly onto a model that keeps every element as its own synced node, rather than one flattened drawing:
  - **scenes:** a list of (rect, zoom, aspect ratio, thumbnail)
  - **attachments:** a parent–child transform link created by a hit test against a simplified hull, plus magnet points with a threshold
  - **connector mode:** modeless; a ghost preview committed on release
  - **follow:** viewport mirroring that any local edit or zoom cancels
- Apple's repeated phrase "independent of selection of a connection insertion tool", and its emphasis on fewer inputs, signal a design principle: connections should come from direct manipulation on the object, not from a tool palette. That suits Pencil and touch on iPad.

### Gaps
- None of these patents discusses tiled rendering, level of detail, caching of board previews, or PencilKit/PaperKit APIs, so the rendering design is not covered here.
- The patents give no numbers for magnet thresholds or boundary offsets, except the 100-pixel example in the format-matching settings, and no performance figures.
