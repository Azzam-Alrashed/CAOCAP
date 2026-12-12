# Verification ledger

These are independent fact-checks of the load-bearing claims in the research notes in this folder. One or two checkers examined each claim against primary sources: the local Mac Freeform 5.1 binary (build 656.40.9.0.2, macOS 27.2), Apple's own pages, transcripts and documentation, patent PDFs, job listings, and community repositories (read, never run). Where two checkers disagreed, a tie-breaker gave the final verdict. **Where this ledger conflicts with any other note, the ledger's final verdict and corrected wording win.** Claims marked unverifiable or unchecked must be presented as unconfirmed. Quotes are kept under 15 words.

## Verdict counts

| Final verdict | Count | Claims |
|---|---|---|
| Confirmed | 12 | c01, c09, c10, c11, c14, c16, c19, c20, c22, c26, c27, c28 |
| Partly confirmed | 15 | c02, c03, c04, c05, c06, c07, c08, c12, c13, c15, c17, c21, c23, c24, c25 |
| Refuted | 0 | none |
| Unverifiable / no check result | 1 | c18 (no checker result was returned) |
| **Total** | **28** | |

## Ledger

| id | claim (short) | final verdict | corrected wording to use | key sources |
|---|---|---|---|---|
| c01 | Mac Freeform imports only PaperKit's toolbar API | confirmed | Freeform 5.1 imports exactly 33 distinct PaperKit symbols (same in both slices), all from MarkupToolbarViewController (+Delegate), FeatureSet and PaperMarkupViewController.TouchMode. It imports no PaperMarkupViewController initializer and no PaperMarkup symbol; no PKCanvasView or PKToolPicker class. "66" is a double count of the two slices. The toolbar-only reading of WWDC26 372 is the notes' inference, which the binary supports. | dyld_info -imports per slice; nm -um; -swift_protocols; WWDC26 session 372 (0:49) |
| c02 | 818 leaked source-file strings in the binary | partly_confirmed | 693 distinct XBS build-root paths (356 .swift, 283 .m, 44 .mm, 10 .h) under 19 top-level folders, matching iwork_lineage's counts exactly. 818 only by adding 121 #fileID strings plus 4 non-Freeform strings. No iOS/ folder, no _i suffix; Simulator Freeform.app copies are localization-only. | strings on both slices; simctl runtimes |
| c03 | ObjC canvas engine, Swift data/sync layers; AppKit | partly_confirmed | 1,667 ObjC classes (808 Swift-flagged, 859 not; about 851-856 truly ObjC). 2,121 Swift type descriptors (109 are __C imports). Named canvas classes are ObjC; model/sync classes Swift. Subsystem ratios came from unrecorded rules but the pattern holds. 36 SwiftUI.View types; AppKit, not Catalyst. | otool -ov; own __swift5_types parser; Info.plist |
| c04 | CRL engine is a renamed iWork TSD/TSWP/TSK fork | partly_confirmed | Strong signs of a renamed fork. About 141-142 exact name matches (not 145) to the 2018 iWorkImport dump; about 200 with extended rules. Five TSD/TSK leftover names; only one is in the 2018 dump. TSPData survives only as an ivar type. The rename looks mechanical for the ObjC canvas/layout/rep engine; the model layer was rewritten in Swift. | TS* framework Info.plists; strings; nst/iOS-Runtime-Headers |
| c05 | WWDC14 session 233 by Elizabeth Reid, iWork | partly_confirmed | Co-presented: Reid (iWork engineer) plus a co-worker, Chris. Single code base, over a million lines, over 10,000 classes, over 75% of classes shared. Shared Canvas Controller sits beside iOS and OS X Canvas View Controllers; the gesture/mouse handlers feed a shared rotation controller in a separate example. | Apple CDN subtitles for session 233; ASCIIwwdc |
| c06 | WWDC22 keynote "Elizabeth" demoed Freeform | partly_confirmed | Her surname is in the keynote itself (on-screen caption and Apple transcript: Elizabeth Reid, Senior Engineer, Applications), not only in press. Link to the 2014 iWork speaker rests on the shared name only; unconfirmed. | WWDC22 keynote transcript and video frame at 1:35:08; apfelpatient.de; Computerworld |
| c07 | Coherence version cases 1-5 vs "crdt" header 6/7 | partly_confirmed | Coherence writes an 8-byte header: 4-byte signature, version byte = case number + 3, zero byte, Int16 app format. So 6 and 7 are CRCodableVersion .version3 and .version4 (the only cases Freeform imports), not an app format. "Schema v16" is a different layer. | Coherence disassembly; Freeform imports; libfreeform FORMAT.md |
| c08 | Which binaries link Coherence and the CloudKit bridge | partly_confirmed | List holds; Assignables is a public framework, not private. Only Freeform's executable links _Coherence_CloudKit_Private. PencilKit links Coherence on no platform checked. The public interface declares no merge API, but binaries and .tbd export an undeclared PaperMarkup.merge(_:). | dyld_info -linked_dylibs over shared cache and disk; iOS 27.2 SDK swiftinterface and .tbd |
| c09 | CKSyncEngine used by Freeform (WWDC23 10188) | confirmed | As claimed. Precision: the quote spans 3:53-3:57; CRLSyncEngine, CRLSyncEngineDelegate and CRLSyncEngineState are Swift protocols that CloudKit's types conform to. | WWDC23 10188 transcript; dyld_info -swift_protocols; strings |
| c10 | Real-time "fast sync" layer over GroupActivities | confirmed | As claimed. "Own devices" for MeToMe is inferred from names, not stated by Apple. | strings; dyld_info -imports; Apple Newsroom Dec 13, 2022 |
| c11 | Freeform E2E under ADP; iWork collaboration lacks ADP | confirmed | As claimed. "Only if" paraphrases Apple's conditional wording. One quote in the notes is not verbatim. | support.apple.com/en-us/102651; Apple Platform Security ADP page |
| c12 | Patent US 2025/0291469 A1 (Scenes) | partly_confirmed | Bibliographic data correct; still pending (non-final rejection Dec 3, 2026). Claim 4 ties aspect ratio to the app's user interface. FIG. 6G is a phone, not iPad; zoom readout only in some figures (100% and 75%). Area of interactivity and magnetic points are in the description and abstract, not the claims. | USPTO PDF; Google Patents; MacRumors Mar 11, 2024 |
| c13 | Patent US 12,271,573 B2 (Auto-flowchart) | partly_confirmed | Claims also require carrying formatting between objects. Duplicate-and-release details are in the description only. Best match is iPadOS 17's connectors (WWDC23), not iOS 18 "diagram mode". Filed 26 days before WWDC23. | USPTO B2 and A1 PDFs; iPadOS 17 iPad guide; iPadOS 17 press release |
| c14 | Patent US 12,468,682 B2 (conflict-free graphs) | confirmed | As claimed. Priority date is 2021-06-04 (provisional). Full text names no board, canvas or framework; examples are Notes and Contacts. | USPTO full-text PDF; Google Patents; mtec-sc.org |
| c15 | boards.db schema and item_type codes | partly_confirmed | Column list confirmed by repos and binary SQL strings. Sources disagree on three points: three different item_type maps (freeform-to-drawio, swift-apple-freeform, freeform-knowledge-base), and the store path. libfreeform's table describes pasteboard types, not boards.db. The group.com.apple.freeform entitlement fits the Group Containers path but does not settle it. | repo files via gh api; strings; codesign |
| c16 | Core Animation tiling, Metal brush strokes, USD extension | confirmed | As claimed, with: CRLBrushStrokeMetalShaderQueue is a queue label, not a class. CRLBrushStroke is iWork's artistic line style (CRLSmartStroke subclass), not PencilKit ink; only a legacy freehand flag ties it to drawing. Main app also links RealityKit and USD. | otool -oV; strings; appex Info.plist |
| c17 | Crayon and fill tool at launch; hover/tilt in iPadOS 17 | partly_confirmed | Launch press release names both tools; the iPadOS 16 guide names only the Fill tool. PencilKit crayon public from PKContentVersion.version2 (iOS 17). zOffset public since 16.1. | Apple Newsroom Dec 2022 and Jun 2023; iPadOS 16 guide; Apple docs JSON |
| c18 | WWDC26 203: handwriting search in Freeform; PKStrokeRecognizer | unconfirmed (no result) | Present as unconfirmed; see "Unconfirmed" below. | none returned |
| c19 | Freeform 27 feature list and timing | confirmed | As claimed. Both notes are right: shape generation and Pixelmator Pro editing were announced June 30, 2026 for the 27 releases but did not ship in 27.0; they arrive in 27.3 (beta Nov 19, 2026). | MacRumors Jun 10, 2026; Apple Newsroom Jun 30 and Sep 29, 2026; 9to5Mac Nov 19, 2026 |
| c20 | Apple Creator Studio and Freeform premium features | confirmed | As claimed; 26.4 released Mar 24, 2026. | Apple Newsroom Jan 13, 2026; support.apple.com/en-us/100100; App Store listing |
| c21 | Apple job listings: Freeform teams and CRDTs | partly_confirmed | 200645690 and its repost list Pittsburgh and Vancouver, Washington. Collaboration Team listings spell out the CRDT term, so a "CRDT" search returns 0. The sync note's "no Apple posting naming CRDTs" is wrong. | jobs.apple.com listings and archives; search results |
| c22 | WWDC23/24 sessions on Freeform, SwiftUI and ornaments | confirmed | Quotes and times correct. pencil_input_rendering is right: four WWDC24 sessions mention Freeform. product_timeline's "3D only in visionOS 27" is wrong: visionOS 1.0 already had 3D objects on boards. | Apple session transcripts; visionOS 1.0 Vision Pro guide |
| c23 | Zoom range 10%-400% | partly_confirmed | No Apple guide or review gives a range. The Mac 5.1 binary hard-codes recommended view scale 0.1 to 4.0, so 10%-400% holds on Mac. iPad is unchecked. | llvm-objdump of CRLInteractiveCanvasController methods |
| c24 | Tables in 26.2; shared Numbers engine? | partly_confirmed | Tables shipped in 26.2 (Dec 12, 2025). The Numbers listing's wording does not prove a shared TST engine; the Mac binary has its own mostly Swift CRL table code and no TST classes or framework. The 54-type count was not re-derived. | 9to5Mac; Apple release notes; strings and otool on binary |
| c25 | Scenes in 18; Image Playground in 18.2; Pencil Pro support | partly_confirmed | 9to5Mac's Jul 11, 2024 piece never says "beta". The MacRumors guide names Freeform for squeeze and barrel roll but no iPadOS version; the 17.5 date comes from Apple's API docs and an iMore snippet. | MacRumors; 9to5Mac; Apple Newsroom; WWDC24 10214 |
| c26 | 58 entitlements on Mac Freeform 5.1 | confirmed | As claimed; "cloudkit.spi" and "CloudSharing.SPI" are short for com.apple.private.* keys. | codesign -d --entitlements |
| c27 | Pencil Select and Scroll setting | confirmed | As claimed. The setting answers Snell's Dec 2022 complaint, so product_timeline's "still unresolved" is wrong (default is still drawing). When in 16.x it arrived is unknown. | Apple iPad guide (current and 16.0); Simulator FreeformSettings.bundle; Six Colors |
| c28 | Symbol counts differ by about 2x between notes | confirmed | Import gap comes from the two-slice binary: 33 / 142 / 650 (PaperKit / PencilKit / Coherence) are correct. Export gap comes from 3 header lines: Coherence 6,225 and _Coherence_CloudKit_Private 26 are correct. | lipo; dyld_info -imports per slice; nm -um; dyld_info -exports |

## Corrections the report must apply

### c02: leaked source-file count
- **Use:** "The arm64e slice holds 693 distinct XBS build-root source paths: 356 .swift, 283 .m, 44 .mm, 10 .h, under 19 top-level folders (CRLCanvas 149, BoardItems 139, CRLKit 88, CRLWP 57, ...). These sum to exactly 693, matching iwork_lineage. A further 121 #fileID strings ('Freeform/<File>.swift') exist; 49 repeat files that already have a full path, so about 765 distinct files are named."
- **Why:** "818 from the XBS root" mixes in the 121 #fileID strings plus 3 Pixar USD SDK headers and Swift/NativeDictionary.swift. "818 - 121 = 697" is not the XBS count. CRLScenesListUI_m is a Swift type name, not a leaked file; use CRLScenesViewController_m.swift as the _m example. That _m means Mac-only and _mi means Mac+iOS is an inference.

### c03: ObjC/Swift split
- **Use:** "Of 1,667 ObjC classes, 808 carry the Swift flag and 859 do not; at least 3 (possibly 8) of those 859 are Swift @objc @implementation classes, so about 851-856 are pure Objective-C. The 2,121 Swift type descriptors include 109 Clang-imported __C types."
- **Why:** "859 pure Objective-C" overstates. CRLCommandController and others lack the flag but are Swift-compiled. The per-subsystem ratios (6/140 etc.) came from keyword rules that were not saved. Present them as approximate; the "mostly Swift" pattern is independently supported (e.g. Persistence 0/32, Sync 0/26 ObjC/Swift files).

### c04: iWork lineage
- **Use:** "Freeform's CRL engine shows strong signs of being a renamed fork of iWork's TSD/TSWP/TSK code. About 141-142 CRL strings match 2018 iWorkImport class names after a prefix swap, and about 200 with extra rules. 167 of the 199 matched names are Objective-C classes; the 26 Swift ones cluster in the model layer."
- **Why:** 145 needs an unlisted TSDGL prefix rule. Of the five leftover TSD/TSK names, only TSDSizedImageDescription is in the 2018 dump, and TSDTestDrawableInfo is a plain string, not a class. On TSP, both notes are right: no TSP* class exists, but "TSPData" survives as the ivar type of CRLSVGItemImporter._originalData. "Mostly mechanical renaming" applies to the ObjC canvas/layout/rep engine; the model layer was rewritten in Swift but kept iWork-derived names.

### c05: WWDC14 session 233
- **Use:** "The session was co-presented: Elizabeth Reid, an iWork engineer, gave most of it, and a co-worker named Chris covered Xcode setup. iWork splits the old iOS Canvas View Controller into iOS and OS X Canvas View Controllers plus a shared Canvas Controller. In a separate rotation example, an iOS gesture recognizer and OS X mouse/keyboard and inspector handlers feed a shared rotation controller."
- **Why:** The original said the input handlers feed the Canvas Controller; they feed a rotation controller in a different example. The notes (iwork_lineage line 225) repeat this mix-up. "Over 75 percent" refers to classes shared.

### c06: WWDC22 keynote presenter
- **Use:** "Federighi handed over with 'here's Elizabeth.' Apple's on-screen caption and transcript name her Elizabeth Reid, Senior Engineer, Applications."
- **Why:** The claim said her surname came only from press (Computerworld). It is in the keynote itself, and the press used it the same day (apfelpatient.de, June 6, 2022). Whether she is the same person as the 2014 iWork speaker stays unconfirmed: the only link is the shared name.

### c07: Coherence header version
- **Use:** "Coherence writes an 8-byte header: a 4-byte signature ('crdt' by default), one version byte equal to the CRCodableVersion case number + 3, a zero byte, and an Int16 app format. So the 6 and 7 community decoders see are .version3 and .version4, the only two cases Freeform 5.1 imports. A uint32 read gives 6 or 7 only because the app-format bytes are zero."
- **Why:** The notes' "6/7 vs 1-5" conflict is a numbering offset, not a contradiction, and the suggestion that the number is an app format is wrong. "Schema v16" (freeform-knowledge-base) cannot be this byte. It most likely refers to the boards.db SQLite schema version, a different layer (one checker's inference). freeform-to-drawio adapts libfreeform 2.1.0, so it is not an independent source.

### c08: who links Coherence
- **Use:** the list as claimed, but call Assignables a public (Catalyst) framework. "Freeform's main executable is the only binary that links _Coherence_CloudKit_Private. PencilKit does not link Coherence on macOS or iPadOS 27.0.1. PaperKit's public interface declares no merge API, though its binaries and .tbd export an undeclared PaperMarkup.merge(_:)."
- **Why:** Assignables was listed as private; it sits in the public SDK Frameworks folder. macOS PencilKit was unstated in the original and is now checked. The hidden merge export is new and relevant to any "no merge API" statement.

### c12: Scenes patent
- **Use:** "Still pending (a third-party tracker shows a non-final rejection mailed Dec 3, 2026). Claim 3 ties the scene aspect ratio to the display; claim 4 to the app's user interface. FIGS. 6A-6O show 'Aquatic Friends' on a landscape tablet, except FIG. 6G, a phone-shaped receiving device. The zoom readout appears only in FIGS. 6B-6F and 6H (100%) and 6I-6K (75%). Area of interactivity and magnetic points are described in paras. [0272]-[0287] and the abstract, not in claims 1-19."
- **Why:** The original implied all figures show iPad with a 100% readout, and tied claim 4 to "window" (the text says user interface).

### c13: Auto-flowchart patent
- **Use:** "All three independent claims also require carrying formatting from one object to the other. Claims 4-6 cover a proposed target object confirmed or withdrawn; copying the source and treating release as confirmation are in the description only. The patent best matches the connectors announced at WWDC23 for iPadOS 17, though not one-to-one: Freeform holds the arrow, the patent's claim 10 holds a dragged object."
- **Why:** patents.md ties it to iOS 18 connectors and "diagram mode"; Apple's iPadOS 17 guide, the macOS Sonoma guide and the June 5, 2023 press release already have connectors, and the iPadOS 18 guide has no diagram mode. The abstract describes only collaborator follow.

### c15: boards.db format
- **Use:** "Community decoders disagree on item_type codes. freeform-to-drawio: 2 container, 3 shape, 4 connector, 5 image, 6 movie, 7 file, 8 url, 9 usdz, 10 drawing, 11 ink, 12 sticky. swift-apple-freeform: 2 shape, 3 text box, 5 picture or file, 8 link. freeform-knowledge-base: 2 group, 3 text box, 4 shape, 5 image, 7 link/file, 10 table, 12 sticky. The store path is also disputed (Containers vs Group Containers)."
- **Why:** The claim cited libfreeform for the boards.db map, but libfreeform's table describes pasteboard persistence types and never names boards.db. It omitted freeform-knowledge-base's third, conflicting map. The binary's group.com.apple.freeform entitlement fits the Group Containers path but does not prove it. The string "boards.db" is not in the binary.

### c17: launch tools
- **Use:** "Apple's launch press release names both the crayon and the fill tool. The iPadOS 16 iPad guide names only the Fill tool (paint tube)."
- **Why:** The claim said the guide named both.

### c21: Apple job listings
- **Use:** "200645690-2926 (May 13, 2026) and its repost 200693159-2926 (Nov 16, 2026) list Pittsburgh and Vancouver, Washington. The Collaboration Team listings (200694166, 200698818) spell out 'Conflict-Free Replicated Data Types (state and operation-based)'. Vision Pro listing 200536360 says 'CRDTs'. The 2026 Seattle roles are titled Vision Products Software."
- **Why:** The first listing was given as Pittsburgh only. The notes' disagreement is resolved: a search for "CRDT" returns 0 because the listings spell the term out, so the sync note's "no Apple posting naming CRDTs" is wrong. The sync note's Creativity Apps link now returns 404.

### c23: zoom range
- **Use:** "On Mac, Freeform 5.1 hard-codes a recommended zoom range of 10% to 400% (view scale 0.1 to 4.0, in CRLInteractiveCanvasController). Apple's guides and reviews give no range. The iPad range was not checked."
- **Why:** The notes call the figure unverified; for the Mac it is now verified from the binary. iPad likely shares the code but is unconfirmed; pinch limits are separate runtime values.

### c24: tables
- **Use:** "Freeform gained tables in iOS/iPadOS 26.2 (Dec 12, 2025). A Numbers job listing says its table and chart features are used across Freeform, Keynote, Numbers and Pages, but this does not show a shared engine. The Mac binary has its own mostly Swift CRL table subsystem (14 Swift files in Source/BoardItems/Tables plus 3 in Tables/Chrome), no TST classes and no TST framework."
- **Why:** The "2 ObjC" figure depends on grouping (about 11 ObjC CRLTable accessibility classes exist), and the 54-type count was not re-derived. libfreeform's "version 4.2" is from one captured example, not a rule. "Data canvases" is in a different sentence of the listing from the "used across Apple apps" line. Do not state that Freeform runs the Numbers engine.

### c25: Scenes, Image Playground, Pencil Pro
- **Use:** "On Jul 11, 2024, 9to5Mac showed Scenes in iPadOS 18 (then in beta). The MacRumors guide names Freeform for Pencil Pro squeeze and barrel roll but gives no iPadOS version; the 17.5 date comes from Apple's API docs and an iMore snippet."
- **Why:** The 9to5Mac article never says "beta". It is wrong to say the whole "from iPadOS 17.5" claim rests on MacRumors.

## Note disputes settled by confirmed claims

These claims were confirmed as written, but the checks also settled disagreements between notes. Use these resolutions:

- **c01, c28:** PaperKit imports are 33, PencilKit 142, Coherence 650 (66 / 284 / 1,300 double-count the two slices). Coherence exports are 6,225 and _Coherence_CloudKit_Private exports are 26 (6,228 / 29 include 3 header lines).
- **c16:** CRLBrushStroke is iWork's artistic line style for shapes and lines, not PencilKit ink. pencil_input_rendering's hypothesis holds; grouping it under "Ink" (local_build_forensics, iwork_lineage) is wrong, apart from a legacy freehand flag.
- **c19:** Shape generation and Pixelmator Pro editing were announced June 30, 2026 for the 27 releases and arrive in 27.3, not 27.0. Both notes are right.
- **c22:** Four WWDC24 sessions (10105, 10149, 10176, 10201) mention Freeform; no WWDC22 session does. 3D objects on visionOS boards existed in visionOS 1.0; visionOS 27 added pulling items into space and viewing 3D models as a group.
- **c27:** The opt-in Select and Scroll setting answers the Pencil-selection complaint; it is not "still unresolved". The 16.x point release is unknown.

## Unconfirmed

- **c18 (no check result returned).** Claim: in WWDC26 session 203, "Read between the strokes with PencilKit", Apple said its handwriting recognition powers searching handwriting in Freeform and Notes, and that PKStrokeRecognizer (on-device Swift actor, 29 languages) opens to developers in the 27 releases, including macOS. No checker result came back, so none of this is verified. Missing: the session transcript line and timestamp, the 29-language figure, and Apple's documentation availability for PKStrokeRecognizer. Present it as unconfirmed.
- **Unconfirmed parts inside checked claims** (present these as unconfirmed even though the claim's overall verdict is set):
  - c06: Whether the WWDC22 presenter and the WWDC14 iWork speaker are the same person. Only the shared name links them.
  - c07: That "schema v16" is the boards.db SQLite schema version. This is one checker's inference.
  - c10: That "MeToMe" sessions are between one user's own devices. This is inferred from symbol names; Apple never states it.
  - c15: Which store path is current (Containers vs Group Containers). Neither container was opened, by rule.
  - c23: The iPad zoom range. The Simulator Freeform.app has no executable to check.
  - c24: The 54-type table count and libfreeform's version 4.2 rule.
  - c27: Which iPadOS 16.x release added the Pencil Select and Scroll setting.
  - c01: That macOS Freeform uses PaperKit only for its toolbar. The binary supports it, but Apple does not say which part of Freeform is PaperKit.
