# What Apple's own talks (WWDC 2010–2019 and other Apple material) say about how iWork was engineered for iPad, and which of those designs Freeform inherited

*Method and conventions (2026-12-12).*
- *This note builds on `iwork_lineage_and_object_model.md` and `local_build_forensics.md` (same folder), cited below as "prior notes". It does not repeat their class-dump and protobuf evidence.*
- *Sources used:*
  - *Two community-hosted WWDC transcripts: ASCIIwwdc, and the nonstrict.eu "WWDC Index", which warns its transcripts may contain errors.*
  - *Apple's own pages, plus Apple's video CDN (`devstreaming-cdn.apple.com`).*
  - *One Apple-hosted slide deck: WWDC14 Session 233, downloaded from Apple's CDN to the session scratchpad. Its text was pulled out with a small PDFKit script written for this task. Nothing downloaded was executed.*
- *"Local inspection" means read-only `strings` and `dyld_info -imports` on `/System/Applications/Freeform.app` (Freeform 5.1, macOS 27.2).*
- *iWork class-name comparisons use the 2018 `iWorkImport.framework` dump in nst/iOS-Runtime-Headers. Its 2,403 header names were listed through the GitHub git-trees API (not truncated). That dump is a read-only import and preview subset of iWork, so editing classes are missing from it.*
- *Quotations are avoided. Statements marked "wording checked" were matched against the transcript text but are paraphrased here.*

## 1. What exactly did WWDC 2014 Session 233 present (title, presenters, architecture, code-sharing numbers, input handling, rendering, versioning), verified against Apple's own material?

### Takeaway
WWDC14 Session 233, "Sharing Code Between iOS and OS X", was subtitled "Lessons learned from iWork". It was given by two iWork software engineers, Elizabeth Reid and Chris Cowdery-Corvan.

They gave three figures for iWork: more than a million lines of code, more than 10,000 classes, and over 75% of those classes shared between iOS and OS X.

The architecture they described:
- **Shared:** the document model, and a shared **Canvas Controller**. The Canvas Controller was split out of what had been an iOS-only canvas view controller that handled state, rendering, scrolling and zooming.
- **Per platform:** thin view controllers and input handlers. A gesture recognizer on iOS, and mouse/keyboard handlers, inspector fields or NSGestureRecognizer on OS X, all feed shared interaction controllers. Rotation was the worked example.
- **Rendering:** one shared layer tree, Core Animation layers with Core Graphics drawing, made to match across platforms with `isFlipped`.
- **Other rules:** a class-cluster image wrapper; sRGB conversion when content is inserted; lazy, parallel loading of self-contained model sections (Keynote slides); file versions keyed to the features a document uses.

Apple's video page for the session is gone. Apple's CDN still serves the slides (which confirm all of the above) and, per the nonstrict index, the video files.

### Cited Findings
**Identity and how it was verified**
- **Slides.** Slide 1 reads "Sharing Code Between iOS and OS X / Lessons learned from iWork", Session 233, Frameworks track. It lists Elizabeth Reid and Chris Cowdery-Corvan, each as "iWork Software Engineer", and slide 103 repeats the second presenter's title. The deck has 229 pages; the PDF is 14,008,274 bytes, fetched 2026-12-12 — [Apple CDN: WWDC14 233 slides (PDF)](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)
- **nonstrict.eu index.** It gives the same title, number and speakers, with duration 44:58. It notes the session is unlisted on the Apple Developer site, and lists HD and SD video files and the PDF on Apple's CDN — [nonstrict.eu WWDC Index 2014/233](https://nonstrict.eu/wwdcindex/wwdc2014/233/)
- **Apple's own video page.** On 2026-12-12, `developer.apple.com/videos/play/wwdc2014/233/` showed only a generic WWDC14 video listing, not the session — [Apple Developer (fetched URL)](https://developer.apple.com/videos/play/wwdc2014/233/)
- **Transcript.** A full transcript exists on ASCIIwwdc — [ASCIIwwdc 2014/233](https://asciiwwdc.com/2014/sessions/233). I checked specific statements against the nonstrict transcript — [nonstrict 2014/233](https://nonstrict.eu/wwdcindex/wwdc2014/233/)
- **Agenda (slide 2):** what code can be shared, using frameworks to share more, shared rendering, file formats, and cross-platform Xcode projects — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)

**Code-sharing numbers**
- Slides 5–7 say 1,000,000+ lines of code in iWork, 10,000+ unique classes, and more than 75% of classes shared — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)
- The spoken version (wording checked) is well over a million lines, over 10,000 unique classes, and over 75% shared between iOS and OS X. The speakers stressed they did not aim for anything near 100% — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/); [ASCIIwwdc](https://asciiwwdc.com/2014/sessions/233)

**Model and views**
- **Model:** share it. Documents should open the same way everywhere, with no conversion and no data loss (slide 11). Documents should also look the same everywhere (slide 13) — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)
- **Views:** mostly per platform. Slide 23 tabulates the UIView/NSView differences:
  - UIView is always backed by a Core Animation layer; layer backing is optional for NSView.
  - The origin is top-left on iOS and bottom-left on OS X.
  - UIView subviews can draw outside their bounds; NSView subviews are clipped.
  - iOS uses gesture recognizers; OS X uses mouse event handling.

  "Shimming" (swapping the superclass with `#if TARGET_OS_IPHONE` / `#if os(iOS)`) was rejected as a general approach. It breaks builds, makes fixes hard to target, is hard to read and maintain, and leaves the UI looking like the original platform. It was kept only for contained cases (slides 20–38) — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)
- **Interaction:** embrace each platform (slides 14–19). Slide 16 lists input devices and the 44 × 44 touch-target size; later slides cover display size and multiple windows — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)

**Controllers: the shared canvas controller and per-platform input**
- Whether a controller can be shared depends on the controller (slides 40–45). View controllers and user interactions (hotkeys, mouse handling) are per platform. There is a lot of common controller logic, and model controllers can be shared — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)
- **The canvas refactor** (wording checked). The original iOS canvas view controller subclassed UIViewController and held a lot. It managed state, handled some rendering, and did scrolling and zooming. It was split into a **shared Canvas Controller** that controls the shared canvas object, plus separate iOS and OS X canvas view controllers. The diagrams are on slides 48–52 — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/); [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)
- **Rotation, the worked example** (slides 53–59; wording checked). UI conventions differ, but the model is the same and only the interaction idioms change. A **shared rotation controller** does the math and state management and updates the model. Several inputs feed it:

  ```
  iOS:  two-finger rotation gesture recognizer ─┐
  OS X: mouse + keyboard handler ───────────────┤
  OS X: inspector text field (type an angle) ───┼──► shared Rotation Controller ──► Model
  OS X: NSGestureRecognizer (new in Yosemite) ──┤
  test: rotate by 10 degrees ───────────────────┘
  ```

  A test can drive the same controller with a fixed angle, without any input device — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/); [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)

**Rendering**
- **One rendering path.** iWork's canvas uses a shared layer tree. Core Animation layers behave alike on both platforms, and Core Graphics does the drawing that goes into them, so one rendering path serves both — [ASCIIwwdc](https://asciiwwdc.com/2014/sessions/233)
- **Coordinates.** The origin mismatch is solved by overriding `isFlipped` on NSView to return YES (slides 67–68; wording checked) — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1); [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/)
- **The trade-off of layers** (wording checked). A gesture cannot target a layer directly, so the team had to add an extra layer of support to route input to the right object — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/)
- **Frameworks available on both platforms** (slides 60–64): Foundation/Core Foundation; Core Data and CloudKit (persistence); **Core Text** (text); Core Animation, Core Graphics, Core Image, Core Audio and AVFoundation (media, with QTKit only on the Mac). Only the UI layer differs (AppKit vs UIKit). This is a list of what exists on both platforms. It is not a statement that iWork used Core Data or CloudKit — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)

**Images and color**
- **The Image Wrapper** (slide 73; wording checked). It adapts a shared interface to the platform APIs. It is a class cluster inheriting from NSObject: a shared `MyImage` with private `MyUIImage` (iOS) and `MyNSImage` (OS X) subclasses wrapping UIImage and NSImage. It can hand back a CGImage or draw into a Core Graphics context. Per the talk, wrappers suit simple objects but are hard to apply to complex ones such as view controllers — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1); [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/); [ASCIIwwdc](https://asciiwwdc.com/2014/sessions/233)
- **Color** (slides 76–80; wording checked). A designer's deck looked wrong on iPad because an image carried a CMYK profile. The fix was to convert images to sRGB **when the user inserts them** into a document. The slides point to WWDC 2012 "Best Practices for Color Management" — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/); [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)

**Performance**
- Slides 82–84 cover document-opening performance, hardware differences between platforms, and a "Lazily Loaded Model". In that model, sections are self-contained, only what the user needs is loaded, and sections load in parallel so documents open faster — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)
- The Keynote example (wording checked): each slide is a self-contained unit. In a 300-slide deck, only the slides on screen (about the first 10) need loading. Slides can load in parallel, which mainly helps multicore Macs — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/)

**File-format versioning**
- **Version by feature** (wording checked). Documents can be versioned by the features they use, not only by app version. A newly added chart model only matters to documents that contain the new chart feature. The talk compares this to Xcode letting you choose a xib format by the features you use — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/)
- **Disk vs memory.** Slides 86–91 contrast `OldDocument.key` with `NewDocument.key` (one more Chart model), and an on-disk `Document.key` with a differently shaped in-memory object graph. The advice was to keep the on-disk model stable unless a change is necessary — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1); [ASCIIwwdc](https://asciiwwdc.com/2014/sessions/233)
- **Closing message** (slides 99–102): there is no silver bullet. iWork's choices are offered as universal concepts, not universal solutions — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)

**Document layer and project layout (Chris Cowdery-Corvan's half)**
- **Targets.** "Keynote iOS" and "Keynote Mac" are separate targets (slides 106–107).
- **Shared libraries.** There are three: Canvas, Persistence, and Common/Shared Core Utilities (slides 120–123). Spoken, these are cross-platform frameworks (wording checked).
- **Per-platform shared targets.** `iWorkAppShared-iOS` and `iWorkAppShared-Mac` (slides 138–139).
- **Document protocol.** `<iWorkDocument>` is implemented by `iWorkiOSDocument` (built on UIDocument) and `iWorkMacDocument` (built on NSDocument) (slides 147–151).
- **Imports.** Shared headers are imported as `#import <iWorkShared/…>` (slide 160).
- **Project diagram (slide 188).** Top-level `Pages.xcodeproj`, `Numbers.xcodeproj` and `Keynote.xcodeproj` each hold iOS and Mac targets plus "iOS Shared" and "Mac Shared" platform libraries. These sit on common libraries: Canvas, Persistence and Shared Core Utilities.
- **Build settings** (slides 194–205). A `Common.xcconfig` is `#include`d by `iOS.xcconfig` and `OSX.xcconfig` and carries header search paths, warnings, architectures, SDK and deployment targets.

  — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1); [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/)

**What the talk did not cover** (checked against the transcript): undo and commands, the text engine, tiled rendering, iCloud and Apple Pencil — [nonstrict transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/)

### Inferences
- **The three common libraries map onto iWork's class-prefix families** in the prior notes:
  - "Canvas" ≈ TSD (plus TSWP text inside it)
  - "Persistence" ≈ TSP
  - "Shared Core Utilities" ≈ TSU

  The talk never shows real class names. `MyImage`, `iWorkDocument` and similar are presentation names.
- **iPad iWork started as an iOS-first, view-controller-centric canvas.** The 2014 refactor described in the talk pulled scrolling, zooming, state and rendering out of the iOS view controller into a platform-neutral Canvas Controller. The talk's shared Canvas Controller most likely corresponds to the `TSDInteractiveCanvasController` that iWork's `TSDRep` headers reference, and its shared canvas object to `TSDCanvas` (prior notes). It fits the 2013 rewrite that brought the iOS-born engine to the Mac.
- **Each object draws itself.** The canvas is a layer tree drawn with Core Graphics, not one view per object, and input reaches objects by controller-level hit-testing. This explains why iWork could share rendering code: views are only thin hosts.

### Gaps
- Apple's own video page and transcript for the session are no longer online. I did not download or watch the 44-minute video. Diagrams were read only as extracted slide text, without layout or arrows.
- The talk names no real iWork classes and gives no date or time for the session.
- No other iWork engineering talk from 2010–2019 covering undo, text, tiling or collaboration internals was found (see question 2).

## 2. Which other WWDC sessions or Apple-published talks (2010–2019) used Keynote, Pages or Numbers as case studies, and what did they reveal?

### Takeaway
Session 233 is the only iWork *engineering* talk from 2010–2019 that I could find. The other Apple appearances are of other kinds:
- **iPad interaction design:** WWDC10 Session 103, by iWork's design manager; WWDC11 Session 110, by a UX evangelist.
- **Web accessibility of iWork for iCloud:** WWDC14 Session 516, by a Productivity-team engineer.
- **The iWork design team's prototyping process:** WWDC16 Session 805.
- **A framework-adoption mention:** WWDC19 Session 221 says Pages uses PencilKit to mark up documents.
- **Product statements:** Apple Newsroom for the 2010 launch and the 2018 Pencil update.

None of the 2010 text sessions mention Pages. I found no Apple talk on iWork's gestures, Core Animation performance, CloudKit or the 2016 collaboration engine.

### Cited Findings
**WWDC talks, by year**
- **WWDC10 Session 103, "iPad and iPhone User Interface Design."** Jay Capela introduced himself as Design Manager for iWork and productivity apps and presented the iPad iWork design (details in question 3). Evangelist John Geleynse also used the textures of Pages' inspector button as an appearance example — [nonstrict 2010/103](https://nonstrict.eu/wwdcindex/wwdc2010/103/); [ASCIIwwdc 2010/103](https://asciiwwdc.com/2010/sessions/103)
- **WWDC10 Session 110, "Advanced Text Handling for iPhone OS."**
  - It taught Core Text on iPhone OS: framesetter, typesetter, lines and glyph runs, frames that flow text, and thread-safe layout run in the background (a 385-page demo).
  - It never mentions Pages, Keynote, Numbers or iWork.
  - Julio Gonzalez, manager of the Type team, warned that drawing text yourself with Core Text gives up the editing, spell-checking, VoiceOver and copy/paste that UIKit text views provide. Doug Davidson covered UITextChecker.
  - UITextInput and custom input views were not in this session's transcript.

  — [ASCIIwwdc 2010/110](https://asciiwwdc.com/2010/sessions/110)
- **WWDC11 Session 110, "Designing User Interfaces for iOS and Mac OS X Apps."** Mark Kawano, User Experience Evangelist:
  - Pages for iPad shows the document full-screen, with all commands in one top toolbar. The toolbar stays put when the keyboard appears and the content scrolls.
  - Numbers shows only options relevant to the current selection. For example, select a chart and tap the media button to get chart options in a popover anchored to that button.

  — [nonstrict 2011/110](https://nonstrict.eu/wwdcindex/wwdc2011/110/)
- **WWDC12 Session 221, "iOS User Interface Design."** A passing remark that iOS calls Numbers files spreadsheets; seen in a search-result summary only — [nonstrict 2012/221](https://nonstrict.eu/wwdcindex/wwdc2012/221/)
- **WWDC14 Session 233.** The engineering case study in question 1 — [ASCIIwwdc 2014/233](https://asciiwwdc.com/2014/sessions/233)
- **WWDC14 Session 516, "Improving the Accessibility and Usability of Complex Web Applications."**
  - Presenter: Jesse Bunch, an engineer on Apple's Productivity team who worked on accessibility for iWork for iCloud.
  - iWork examples: the Pages-for-iCloud zoom pop-up and the Keynote theme chooser.
  - Techniques: ARIA roles and states, keyboard paths that reuse mouse code, visible focus, a "roaming tabindex" for lists, and restoring focus when menus close.
  - Users can fall back to the native OS X or iOS apps if the web app blocks them.
  - No canvas rendering details were given.

  — [ASCIIwwdc 2014/516](https://asciiwwdc.com/2014/sessions/516)
- **WWDC16 Session 805, "Iterative UI Design."** Ryan Olshavsky and Jon Cho introduced themselves as designers on the iWork team (Numbers, Pages and Keynote for Mac, iOS and iCloud). They said the team designs its apps in Keynote, and they demonstrated an iteration process. There is no iPad, Pencil or collaboration content — [Apple Developer, WWDC16 805](https://developer.apple.com/videos/play/wwdc2016/805/)
- **WWDC17 Session 102, Platforms State of the Union.** A drag-and-drop demo grouped the iWork apps into a folder. This is a UI demo, not an iWork case study; seen in a search-result summary only — [ASCIIwwdc 2017/102](https://asciiwwdc.com/2017/sessions/102)
- **WWDC19 Session 221, "Introducing PencilKit."**
  - Will Thimbleby said Apple uses PencilKit in Notes, in Markup, and in **Pages for marking up documents**. Keynote appears only as an example for the screenshot service's current-page index.
  - Architecture: PKCanvasView is a scroll view that pans and zooms. PKDrawing is a value-type model. The tool picker is not a view. Pencil reports 240 times per second.
  - Advice: render in Metal and use predicted touches. A canvas callback fires once tiles have loaded after a scroll or zoom.

  — [ASCIIwwdc 2019/221](https://asciiwwdc.com/2019/sessions/221); [Apple Developer, WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)

**Apple Newsroom and other Apple material**
- **2010-01-27 iPad launch release.** It calls iWork for iPad the first desktop-class productivity suite designed for Multi-Touch, priced at $9.99 per app. It gives no gesture details. The same release announced the iPad SDK — [Apple Newsroom, "Apple Launches iPad"](https://www.apple.com/newsroom/2010/01/27Apple-Launches-iPad/)
- **2018-03-27 iWork update.**
  - Apple Pencil can draw, sketch and write in Pages, Numbers and Keynote.
  - **Smart Annotation** (beta, Pages) anchors comments and proof marks to text, and they stay with that text as the document is edited.
  - Real-time collaboration is described as working on iPad, iPhone, Mac and iCloud.com, with Box integration.

  — [Apple Newsroom 2018-03-27](https://www.apple.com/newsroom/2018/03/iwork-update-brings-drawing-book-creation-and-more-to-pages-numbers-and-keynote/)
- **2016 collaboration.** I found no Apple Newsroom post or Apple engineering talk about it. Third-party coverage dates it as follows:
  - Shown on 2016-09-07.
  - iOS apps updated in mid-September.
  - Mac apps followed with macOS Sierra.
  - Labeled beta.

  — [MacRumors 2016-09-13](https://www.macrumors.com/2016/09/13/apple-iwork-real-time-collaboration-update/); [9to5Mac 2016-09-20](https://9to5mac.com/2016/09/20/apple-pages-keynote-numbers-mac-real-time-collaboration/); [TechCrunch 2016-09-07](https://techcrunch.com/2016/09/07/apple-takes-on-google-microsoft-with-iworks-real-time-collaboration/amp/). Apple's current support article covers the feature as it works today, with a 2 GB document limit (4 GB for Creator Studio subscribers), per a search-result summary — [Apple Support 105052](https://support.apple.com/en-au/105052)

**Searches that came up empty**
- ASCIIwwdc's own search returned zero results for "iWork" — [ASCIIwwdc search](https://asciiwwdc.com/search?q=iWork).
- nonstrict's search page is script-driven and showed no results to a fetch — [nonstrict search](https://nonstrict.eu/wwdcindex/search?q=iWork).
- Domain-filtered web searches of both transcript sites surfaced only the sessions above, plus Mac-automation sessions (WWDC14 306, WWDC15 306) and WWDC keynotes, none of which I examined — [nonstrict 2014/306](https://nonstrict.eu/wwdcindex/wwdc2014/306/); [nonstrict 2015/306](https://nonstrict.eu/wwdcindex/wwdc2015/306/)

### Inferences
- **The iWork team rarely showed its engine.** In ten years of WWDC, the only internals talk was 2014's cross-platform refactor. iPad-era knowledge was shared as *design* (2010, 2011), and the Pencil work as *framework adoption* (2019).
- **PencilKit in Pages.** By 2019, Pages' Pencil markup ran on PencilKit, which had been private before 2019. The 2018 Smart Annotation feature (proof marks anchored to text) is the likely user of it; Apple does not say so. This matters for Freeform: its ink is also built on PencilKit, while it keeps iWork's own freehand-drawing classes (prior notes). The iWork-to-Freeform path therefore already included "iWork canvas + PencilKit ink" before Freeform existed.
- **Text.** WWDC10 Session 110's warning (custom Core Text rendering loses system editing, spell-checking, VoiceOver and copy/paste) describes exactly the work a Pages-class engine has to redo itself. Freeform's text stack shows the result (question 4). Apple did not link Session 110 to Pages.

### Gaps
- I found no Apple talk or document from 2010–2019 that explains iWork's text engine, undo/command system, tiled rendering, zooming internals, or 2016 collaboration protocol.
- I could not run a full-text search across all 2010–2019 transcripts: ASCIIwwdc search returned nothing and nonstrict search needs JavaScript. Sessions that mention iWork only in passing may have been missed.
- Apple's own Newsroom item (if any) for the September 2016 collaboration launch was not found, and the 2016-09-07 event video was not reviewed.
- Apple's "What's New in iPhone OS 3.2" developer document (the iPad SDK release that brought Core Text, gesture recognizers and custom input views) returned HTTP 404 at the archive URL tried — [Apple Developer archive (404)](https://developer.apple.com/library/archive/releasenotes/General/WhatsNewIniOS/Articles/iPhoneOS3_2.html). A third-party article says the iPad brought Core Text and UITextInput to iOS, with Pages as the showcase — [objc.io, "Getting to Know TextKit"](https://www.objc.io/issues/5-ios7/getting-to-know-textkit/) (search-result summary).

## 3. How did iWork for iPad (2010) handle multi-touch canvas editing (selection, handles, alignment guides, zooming), according to those talks and Apple's material?

### Takeaway
Apple's 2010 talks describe the *shell* around the canvas, not the canvas gestures themselves:
- A top toolbar with My Documents, a dedicated Undo button, the document name, and four tools: Formatting (inspector), Insert, Tools, and hide-all-UI.
- Inspectors that are popovers chosen by the current selection.
- One-tap style and theme thumbnails in place of many separate settings.
- Physics-driven slide reordering in Keynote's navigator.
- Custom keyboards in Numbers (date/time, numeric, formula).

On the canvas itself, Apple material from 2010 says only that you tap to add objects and drag, resize and rotate them with Multi-Touch. The 2014 talk adds that scrolling and zooming lived in the iOS canvas view controller, and that rotation was a two-finger gesture recognizer. Handles, alignment guides and the multi-finger selection method are documented only in Apple's current Keynote for iPad guide (touch-and-hold one object, then tap others; edge, center and spacing guides). No 2010 Apple source on those was found.

### Cited Findings
**WWDC10 Session 103: iWork's iPad design (wording checked)**
- **Goals:** carry each app's core character to iPad, make the three apps one consistent family, and keep the user's content central — [ASCIIwwdc 2010/103](https://asciiwwdc.com/2010/sessions/103)
- **Toolbar, left to right:** My Documents; then Undo, singled out as the one command promoted to its own button; then the document name. On the right are four buttons: Formatting (the inspector), Insertion (photos and native objects such as tables, charts and shapes), Tools (document settings), and one button that removes all UI — [nonstrict 2010/103](https://nonstrict.eu/wwdcindex/wwdc2010/103/)
- **Inspectors** are popovers, chosen by the selection: select an image and you get the image inspector. Desktop menus, toolbars and shortcuts were deliberately not carried over. Some features were cut, and advanced options moved deeper; changing a chart type takes three levels of drilling — [nonstrict 2010/103](https://nonstrict.eu/wwdcindex/wwdc2010/103/)
- **Styles:** attributes were packaged into collections of styles, applied by tapping a thumbnail instead of setting many attributes one by one — [nonstrict 2010/103](https://nonstrict.eu/wwdcindex/wwdc2010/103/)
- **Keynote's Slide Navigator** was kept from the desktop as a hallmark feature. Touching a slide lifts it so it hovers under the finger. Other slides move aside with physics and velocity, and they ripple when the slide is dropped. Adding a slide is briefly animated — [nonstrict 2010/103](https://nonstrict.eu/wwdcindex/wwdc2010/103/)
- **Pages** has an optional ruler and a loupe-like tool for moving through long documents. **Numbers** uses a tabs metaphor and context-specific keyboards for date/time, numbers (with currency and percentage controls) and formulas. The aim is to tap relevant options instead of hunting for keys — [nonstrict 2010/103](https://nonstrict.eu/wwdcindex/wwdc2010/103/); [ASCIIwwdc 2010/103](https://asciiwwdc.com/2010/sessions/103)
- **Not covered in the session:** object handles, alignment guides and canvas zoom. Pinch-to-zoom is mentioned only for Maps — [nonstrict 2010/103](https://nonstrict.eu/wwdcindex/wwdc2010/103/)

**WWDC11 and WWDC14 additions**
- **WWDC11 Session 110:** Pages for iPad's toolbar stays fixed while the keyboard scrolls the content. Numbers' options are selection-specific popovers anchored to their control — [nonstrict 2011/110](https://nonstrict.eu/wwdcindex/wwdc2011/110/)
- **WWDC14 Session 233** (wording checked):
  - The iOS canvas view controller originally did the scrolling and zooming.
  - iOS rotation was a two-finger gesture recognizer feeding a rotation controller.
  - Touch targets follow the 44 × 44 point size (slide 16).
  - Layers cannot receive gestures directly, so the canvas needed its own routing.

  — [nonstrict 2014/233](https://nonstrict.eu/wwdcindex/wwdc2014/233/); [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)

**Apple's 2010 product pages and launch demo (secondary reports)**
- **Apple's iWork-for-iPad feature pages, as summarized by MacRumors (2010-03-12):**
  - Keynote: tap to add photos, video, shapes, tables, charts and text, then drag, resize and rotate items with Multi-Touch.
  - Pages: a large landscape keyboard.
  - Numbers: intelligent keyboard layouts and 250+ functions.
  - All three: iWork and Office import/export, plus PDF export.
  - Nothing on selection handles, guides or zoom.

  — [MacRumors 2010-03-12](https://www.macrumors.com/2010/03/12/apple-features-iwork-applications-for-ipad/)
- **The 2010-01-27 event demo (Phil Schiller, per press live coverage).** Schiller dragged slides around in Keynote and moved and resized images. Pages showed automatic text wrap. In Numbers, columns were rearranged by tap-and-drag, with several data-entry keyboards. These details come from search-result summaries of press coverage; Apple's event video was not reviewed — [AppleInsider 2010-01-27](https://appleinsider.com/articles/10/01/27/apple_unveils_new_multi_touch_version_of_iwork_created_for_ipad); [MacRumors 2010-01-27](https://www.macrumors.com/2010/01/27/apple-releases-ipad-tablet-new-sdk-ibooks-and-iwork-apps); [Computerworld live blog](https://www.computerworld.com/article/2467401/apple-live-blog--january-27th--2010--1-p-m--eastern-time.html)

**Apple's current Keynote for iPad guide (not 2010)**
- To select several objects, or to align or space them, touch and hold one object, then tap the others. Alignment guides (Edge, Center, Spacing) are switched on in Keynote's settings. The oldest localized guide version found (1.0 for iPadOS) describes the same touch-and-hold method. Seen through search-result summaries — [Apple Support: Position and align objects](https://support.apple.com/guide/keynote-ipad/position-and-align-objects-tanb46504b79/ipados); [Apple Support: Use alignment guides](https://support.apple.com/guide/keynote-ipad/use-alignment-guides-tan738df74cb/ipados)

### Inferences
- **The 2010 iPad model.** Objects were manipulated directly on the canvas; the selection decided which popover inspector appeared; styles were one-tap presets; Undo was a toolbar button, since the iPad had no menu bar or keyboard shortcuts by default; and custom input views stood in for the system keyboard where data was structured. Freeform's iPad UI appears to follow the same pattern (selection-driven formatting controls, style presets, an Undo button), though this note did not check it.
- **The canvas itself.** Per the 2014 talk, the iOS canvas originally owned scroll and zoom in its view controller. That fits a UIScrollView-hosted canvas, which Freeform's iOS string `iOSBoardViewControllerScrollViewIdentifier` (prior notes) suggests is still the case on iPad.
- **Multi-selection.** The two-handed touch-and-hold-plus-tap gesture is still documented for Keynote today. Its presence in the 2010 version is plausible but unconfirmed.

### Gaps
- No Apple source from 2010 describes object handles, alignment guides, snapping, multi-selection or canvas zoom in iWork for iPad.
- Apple's 2010 Keynote for iPad user guide (PDF or iBooks) was not found. The Internet Archive (web.archive.org) could not be fetched from this environment, so Apple's archived 2010 iWork pages were not read directly.
- Apple's January 2010 event video was not watched.

## 4. Which of these designs still show up in Freeform's class names or structure?

### Takeaway
Almost every design in the 2014 talk has a direct, named counterpart in Freeform 5.1:
- a shared `CRLInteractiveCanvasController` that owns zooming operations, with Mac-only view controllers and event handlers around it
- a shared rotation "tracker" (`CRLCanvasRepRotateTracker`) in a family of about 26 canvas-interaction trackers, with NSGestureRecognizer subclasses on the Mac
- Core Animation layer classes carried over from iWork (`…NoDefaultImplicitActionLayer`, `…AnimatedGIFLayer`, `…WPSelectionHighlightLayer`) plus tiling layers
- hit-testing done in the controller (`hitRep:`), not by views
- an image wrapper (`CRLImage`/`TSUImage`) and conversion of images when they are inserted
- feature-gated `MinRequiredVersion…` versioning
- a self-built Core Text typesetter (`CRLWPCoreTextTypesetter`)
- a command controller with undo groups
- a guide controller with alignment, center, spacing and sizing guides

Two things changed. The `<iWorkDocument>` UIDocument/NSDocument layer is gone, because Freeform is database-backed. Collaboration moved from operational transformation to CRDTs (prior notes).

### Cited Findings
Local inspection of `/System/Applications/Freeform.app/Contents/MacOS/Freeform` (strings and `dyld_info -imports`, 2026-12-12) — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform). iWork-side names come from the nst 2018 iWorkImport dump — [nst iWorkImport.framework](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework) — and from the prior notes.

| iWork design (Apple source) | Freeform 5.1 counterpart (local inspection) | iWork-side class evidence |
|---|---|---|
| Shared Canvas Controller split from per-platform canvas view controllers (WWDC14 233, slides 48–52) | `CRLInteractiveCanvasController` (Objective-C); Mac `CRLMacCanvasViewController`, `CRLMacBoardViewController`; iOS string `iOSBoardViewControllerScrollViewIdentifier` (prior notes) | `TSDRep` declares `interactiveCanvasController` of type `TSDInteractiveCanvasController` (prior notes); the class itself is not in the read-only dump |
| Scroll/zoom moved out of the iOS view controller into shared code (233) | `CRLInteractiveCanvasControllerBeginZoomingOperation` / `…EndZoomingOperation`, `CRLCanvasZoomTracker` (+`Delegate`), `CRLCanvasZooming`, `CRLCanvasWillZoomNotification` / `DidZoom` / `UpdateZoom`, log category `CRLZoomTrackerCat`; Mac-only `CRLMacCanvasZoomMagnificationGestureRecognizer`, `CRLMacFloatingZoomControlViewController` | No zoom classes in the dump |
| Shared rotation controller fed by an iOS gesture recognizer and by OS X mouse/keyboard handlers, inspector fields and NSGestureRecognizer (233, slides 56–59) | `CRLCanvasRepRotateTracker`, `CRLMultiRepRotateTracker`, among about 26 canvas-interaction trackers (36 `…Tracker` names in all; the rest are analytics, upload and layer-animation trackers) (`CRLCanvasRepDragTracker`, `CRLResizeKnobTracker`, `CRLCanvasRepFreeTransformTracker`, `CRLRectangularMarqueeTracker`, `CRLConnectionLineKnobTracker`, `CRLPathKnobTracker`, `CRLWPTextKnobTracker`, `CRLFreehandDrawingTracker`, `CRLCanvasLayoutManipulatingTracker`, …). Mac input: `CRLMac…KnobDragEventHandler` classes and NSGestureRecognizer subclasses (4, plus 2 click and 1 press). Shared touch input: `CRLKnobDragGestureRecognizer`, `CRLRepDragGestureRecognizer`, `CRLTouch` (prior notes) | No tracker or gesture classes in the dump (editing code not included) |
| Shared layer tree: Core Animation layers with Core Graphics drawing; `isFlipped` on NSView (233) | `CRLCanvasLayer`; reps draw with `drawInContext:` (prior notes); the `isFlipped` selector is present | `TSDRep drawInContext:` (prior notes) |
| Layers cannot receive gestures, so routing is the canvas's job (233) | Controller and rep hit-testing selectors: `hitRep:`, `hitRep:withPrecision:`, `hitRep:withPrecision:isForHover:passingTest:`, `hitRepChrome:` (and variants) | — |
| Core Animation layer utilities | `CRLNoDefaultImplicitActionLayer` (+ `…MetalLayer`, `…ShapeLayer`, `…TransformLayer`), `CRLAnimatedGIFLayer`, `CRLWPSelectionHighlightLayer` | `TSDNoDefaultImplicitActionLayer`, `TSKAnimatedGIFLayer`, `TSWPSelectionHighlightLayer`, `TSDGLLayer` (dump). A user-posted Keynote crash log reportedly names `TSDMetalLayer` (search-result summary) — [Apple Community thread](https://discussions.apple.com/thread/8544889) |
| Tiled rendering (not covered in any Apple talk) | `CRLTilingLayer`, `CRLTilingTileLayer`, `CRLTilingLayerDelegate`, `CRLTilingRenderable`, `CRLSixChannelTilingLayer`, `CRLCGContextInfoDictionaryKeyTileOffset` | No TSD tiling layer in the dump; only chart texture tiling and `TSTTableTile` |
| Image Wrapper class cluster over UIImage/NSImage (233, slide 73) | `CRLImage`; `TSUImage` in Freeform's TSUtility (prior notes) | — |
| Convert non-sRGB images when they are inserted (233) | `_CRLConvertImageCRLAssetMakeSafeForiOS(…)` returns a `CRLPreinsertionAssetWrapper`; `CRLImageCompatibilityConverter`; an archiving assertion that colors should already be RGB, falling back to sRGB | — |
| Version files by the features a document uses (233) | `CRLMinRequiredVersionCollection`, `MinRequiredVersionForGoodEnoughFidelity`, `MinRequiredVersionForFullFidelity`, `MinRequiredVersionForSync`, `AllowMinRequiredVersionForGoodEnoughFidelityToSaveToCloudKit`, `CRLFreehandDrawingBucketMinRequiredVersionCollection`. Per-object minimum versions (root 2.4, tables 4.2, premium images 4.4) are reported in prior notes | `TSP.MessageInfo.version` (prior notes) |
| Lazily loaded, self-contained model sections, loaded in parallel (233) | Each board item is its own database row and CRDT document (prior notes); strings `board_load_marks`, `board_open_marks` (purpose unknown) | — |
| Common Canvas, Persistence and Shared Core Utilities libraries; per-platform targets (233, slides 120–123, 188) | Source folders `CRLCanvas`, `Persistence`, `CRLUtility`; `TSUtility.framework` built from `Freeform/src/shared`; `TSGeometry` and `TSFundamentals` from the `app-content-hub` submodule; platform code in `macOS/`, `CRLApplication/Mac`, `rOS/`, `CRLMac*` / `CRLiOS*`, with `_m` / `_mi` suffixes (prior notes) | — |
| `<iWorkDocument>` over UIDocument/NSDocument (233) | **No counterpart.** Freeform declares no document types and is database-backed (SQLite rows plus CKSyncEngine) (prior notes) | — |
| Text drawn with Core Text (233 slides list Core Text for text on both platforms) | 158 Core Text imports, including `CTTypesetterCreateLineWithOffset`, `CTTypesetterSuggestLineBreakWithOffset`, `CTLineDraw`, `CTRunGetGlyphs`, `CTFramesetterCreateFrame`. Classes: `CRLWPCoreTextTypesetter`, `CRLWPCTTypesetterCache`, `CRLWPParagraphTypesetter`, `CRLWPLineFragment`, `CRLWPLayoutManager`, `CRLWPMacStorageSpellChecker`, `CRLTextInputEditor`, `CRLTextInputReceiving`, `CRLMacTextInputClientStub`. CRLWP source subfolders: Editor, Spelling, Fonts, Style, Gestures, Commands | `TSWPStorage`, `TSWPTypesetterTextSource` (prior notes) |
| Undo as a first-class command on iPad (WWDC10 103) | `CRLCommandController` with `…DidOpenUndoGroup`, `…WillCloseUndoGroup`, `…DidCloseUndoGroup`; `CRLCommandGroup`; `CRLUndoManager`; a `CRLCommands` folder of about 40 files and 139 undo strings (prior notes) | `TSK.CommandArchive` (undo/redo state) (prior notes) |
| Selection-driven popover inspectors and style presets (WWDC10 103) | About 20 `CRLMac…InspectorViewController` classes and `CRLMacMiniFormatterViewController` on the Mac (prior notes); iPad classes unknown | — |
| Alignment guides (current Keynote guide: edge, center, spacing) | `CRLCanvasGuideController`, `CRLCanvasAbstractGuide`, `CRLCanvasAlignmentGuide`, `CRLCanvasCenterAlignmentGuide`, `CRLCanvasSpacingGuide`, `CRLCanvasSizingGuide` (+ `…UILayer`s), `CRLDisplayCenterGuides`, `CRLCanvasGuideControllerHorizontalSnapOffsetKey` | No guide classes in the dump |
| Pencil drawing (2018) and PencilKit in Pages (2019) | `CRLFreehandDrawing…` classes, PencilKit-based ink (`CRLPKDrawingProvider`, `CRLPKStrokePathConverter`) (prior notes) | `TSDFreehandDrawingInfo` / `Layout` / `Rep` (prior notes) |
| Real-time collaboration (2016) | Coherence CRDTs and CKSyncEngine (prior notes) | `TSKCO…` operational-transform classes (prior notes) |

- **The same presenter name appears at both ends of the lineage.** An "Elizabeth Reid", labeled iWork Software Engineer, co-presented WWDC14 Session 233 — [slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1). An Elizabeth Reid presented Freeform's first demo, on iPad, in the WWDC22 keynote — [sibling note: people_and_firsthand_sources.md](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/people_and_firsthand_sources.md)

### Inferences
- **The canvas architecture is inherited, not reinvented.** The 2014 split (shared canvas controller; per-platform view controllers and input handlers feeding shared interaction objects) survives in Freeform under the CRL prefix. iWork's "rotation controller" became a family of shared "trackers" (drag, resize, rotate, zoom, marquee, knob). The Mac event handlers and the touch gesture recognizers only turn raw input into tracker calls. This is the iPad-relevant core of what Freeform inherited.
- **Rendering is as iWork described it in 2014.** Reps draw with Core Graphics into Core Animation layers, the controller handles hit-testing, and a tiling layer splits large content into tiles. The tiling classes have no Apple talk behind them. They are probably iWork-derived, since the read-only dump would not need them, but this is unconfirmed.
- **Text is a self-built engine on Core Text, not TextKit.** This is the trade-off WWDC10 Session 110 described. Because a custom engine loses the system's editing services, Freeform carries its own editor, spelling, text-input bridging and accessibility layers.
- **The 2014 versioning rule now governs sync as well as files.** Freeform applies minimum-required versions per item and for "good-enough" versus "full" fidelity, including CloudKit saves. That extends iWork's per-document feature versioning to per-object records.
- **Freeform dropped iWork's document layer.** The `<iWorkDocument>` UIDocument/NSDocument abstraction and the OT collaboration layer were replaced by a database plus CRDTs. This is the clearest point where Freeform stops being "iWork's canvas" and becomes its own app.
- **Team continuity.** The same presenter name on iWork's 2014 engineering talk and Freeform's 2022 launch demo, plus the iWork bundle ID and shared submodules in the prior notes, point to Freeform coming out of the iWork engineering organization. Apple has not stated this, and the name match alone does not prove it is the same person.
- **For an iPad-first canvas (design lesson).**
  - Keep gestures thin and platform-specific.
  - Route every interaction through shared tracker or controller objects that a test can drive directly, like the talk's rotate-by-10-degrees test.
  - Render objects as layers, and hit-test in the controller.
  - Version stored objects by the features they use.

### Gaps
- The 2018 iWorkImport dump has no editing classes (no interactive canvas controller, trackers, guides, zoom, gesture recognizers or tiling layer). So iWork-side names for most rows rest on the 2014 talk's descriptions and on the naming pattern, not on matching TSD class names. A search for crash logs naming `TSDInteractiveCanvasController`, `TSDGuideController`, `TSDRepRotateTracker` or `TSDCanvasEditor` found nothing.
- Keynote, Pages and Numbers are not installed on this Mac, so a current iWork binary could not be diffed against Freeform.
- The iPad Freeform executable was unavailable (prior notes), so the iOS-side input classes (UIKit gesture recognizers, scroll view, Pencil interaction) are inferred from shared names and strings in the Mac build.
- What `board_load_marks` and `board_open_marks` do, and whether Freeform loads board items lazily or in parallel the way Keynote loads slides, is not shown by any source.
