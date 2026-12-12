# iWork's iPad-Born Canvas Still Powers Freeform

Apple did not build Freeform from scratch, and it did not build it on PaperKit. Freeform's canvas shows strong signs of being a renamed fork of the graphics engine iWork created for the first iPad in 2010. Its Objective-C "Info → Layout → Rep" engine was re-prefixed from TSD/TSWP/TSK to CRL. Underneath it, Apple added a new Swift data layer: Coherence, its private CRDT library, plus CloudKit's CKSyncEngine and a GroupActivities "fast sync" channel. PencilKit supplies the ink. The team that maintains this belongs to the same Productivity Apps ("Visual Productivity Apps") organization as Keynote, Pages and Numbers, with hubs in Pittsburgh and Vancouver. A separate Vision Products team owns the visionOS version, and the Pencil & Paper team, which makes PaperKit, ships only framework pieces to Freeform, judging by the symbols Freeform imports (an inference; Apple has not said which parts are PaperKit). On macOS that is the markup toolbar; on iOS 27 it is Writing Tools for handwriting. Apple's engineers have never told the build story in their own words. The evidence comes from a 2014 iWork talk, WWDC sessions that use Freeform as an example, job listings, two board patents, and binary forensics. For CAOCAP the lesson is concrete. Apple keeps its own model as the source of truth for nodes, connectors and sync, and borrows Apple's ink frameworks around the edges. CAOCAP has chosen PaperKit as its foundation, so it should copy that split: CAOCAP's graph is the source of truth, PaperKit is the surface you see and draw on, and every input type gets an explicit mode.

## A 2010 iPad engine, renamed CRL, runs Freeform's board

### The engine was born on the first iPad

Freeform's history begins twelve years before Freeform did. When Apple launched the iPad on January 27, 2010, it called iWork for iPad "the first desktop-class productivity suite designed specifically for Multi-Touch" ([Apple Newsroom](https://www.apple.com/newsroom/2010/01/27Apple-Launches-iPad/)). A former iWork senior engineer later described his part in his résumé. He **designed and built a Core Animation-based graphics and interaction framework for iWork on iPad**, led **a team of three engineers** on it, and shipped all three apps with the first iPad. Before that, iWork's Mac graphics framework ran on OpenGL and Quartz ([archived résumé, 2024 capture](https://web.archive.org/web/20240716064951/http://www.snoize.com/resume/revis-resume.pdf)).

In 2013, Apple redesigned iWork for Mavericks and iOS 7 with "a new, unified file format" ([Apple Newsroom](https://www.apple.com/newsroom/2013/10/23Apple-Introduces-Next-Generation-iWork-and-iLife-Apps-for-OS-X-and-iOS/)). That move carried the iPad-born engine onto the Mac. A year later, at WWDC14 Session 233, iWork engineers Elizabeth Reid and Chris Cowdery-Corvan explained how it worked. iWork had **more than a million lines of code and more than 10,000 classes, and over 75% of the classes were shared** between iOS and OS X ([Apple CDN slides](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1); [ASCIIwwdc transcript](https://asciiwwdc.com/2014/sessions/233)).

The key refactor in that talk is the one Freeform still uses. iWork's iOS canvas view controller had grown to hold state, rendering, scrolling and zooming. The team split it into a **shared Canvas Controller** plus thin iOS and OS X view controllers. Input then reached the shared code through small adapters. In a separate worked example, an iOS two-finger gesture recognizer, Mac mouse and keyboard handlers, a Mac inspector field and a test all drive one shared rotation controller ([nonstrict.eu transcript](https://nonstrict.eu/wwdcindex/wwdc2014/233/)). Real-time collaboration arrived in 2016. The class names suggest it used operational transformation: `TSKCOOperationTransformer` and its relatives ([nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)).

```
2003-2010  iWork Mac graphics framework (OpenGL + Quartz)
    |
2010       iWork for iPad: new Core Animation graphics + interaction framework (team of 3)
    |
2013       Unified rewrite: iPad-born engine moves to the Mac; one protobuf file format
    |
2014       WWDC14 #233: one code base, 75%+ of classes shared, shared Canvas Controller
    |
2016       Real-time collaboration (operational-transform-style TSKCO* classes)
    |
2022       Freeform: TSD/TSWP/TSK renamed CRL*; persistence and collaboration
    |      replaced by Coherence CRDTs + CloudKit
    |
2026       Apple hires for iWork AND Freeform using the 2010 graphics team's wording
```

### The binary still carries iWork's fingerprints

The Mac Freeform 5.1 app (build 656.40.9.0.2) ships iWork-lineage frameworks: TSUtility, TSGeometry, TSFundamentals and TSAccessibility. One of them still carries an iWork bundle ID, **`com.apple.iwork.TSFeatureFlags`**. Its accessibility framework still has classes for iWork objects Freeform doesn't have, such as `TSATSWPRepAccessibility` and gallery classes ([local inspection of Freeform.app](file:///System/Applications/Freeform.app/Contents/Frameworks)).

Fact-checkers compared Freeform's class names with a 2018 dump of iWork's import framework, swapping the prefixes. About **141–142 names match exactly**, and about 200 match with extra rename rules ([nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)). Examples:

| iWork (2018) | Freeform (2026) | Role |
|---|---|---|
| `TSDCanvas`, `TSDLayout`, `TSDRep` | `CRLCanvas`, `CRLCanvasLayout`, `CRLCanvasRep` | Canvas core |
| `TSDDrawableInfo` | `CRLBoardItem` | Persistent object |
| `TSDConnectionLineInfo/Layout/Rep` | `CRLConnectionLineItem/Layout/Rep` | Connectors |
| `TSDFreehandDrawingInfo/Layout/Rep` | `CRLFreehandDrawingItem/Layout/Rep` | Ink container |
| `TSWPStorage`, `TSWPRep` | `CRLWPStorage`, `CRLWPRep` | Text |
| `TSKChangeRecord` | `CRLChangeRecord` | Change notification |

The renaming looks mechanical for the Objective-C canvas, layout and rep engine. The model layer was rewritten in Swift but kept iWork-derived names. iWork's persistence layer (TSP) survives only as the ivar type `TSPData`. Its operational-transform collaboration classes are gone entirely ([verification ledger, c04](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/verification_ledger.md)).

### The team: iWork's organization, with Pittsburgh at its root

No Apple source names the team that built Freeform, and no engineer has written a first-person account of it. Job listings fill that gap.

**Core app.** A "Software Engineer, Freeform Application" role (May and November 2026, Pittsburgh and Vancouver, Washington) sits "on the Productivity Apps team" and works across "our infinite canvas" in **Swift and Objective-C**, preferring Metal or Core Graphics experience ([Apple Jobs 200693159](https://jobs.apple.com/en-us/details/200693159-2926/software-engineer-freeform-application)).

**Shared teams.** A **Productivity Apps Collaboration Team** builds "collaboration, persistence, and syncing APIs" for Keynote, Pages, Numbers and Freeform. It asks for experience with "Conflict-Free Replicated Data Types (state and operation-based)", CloudKit and SQLite ([Apple Jobs 200694166](https://jobs.apple.com/en-us/details/200694166-2926/swift-software-engineer-productivity-apps)).

**visionOS.** A separate **"Vision Pro Freeform Team"** in the Vision Products Group (Sunnyvale and Seattle) hired for collaboration in 2024 and for rendering performance in 2026 ([archived listing 200536360](https://web.archive.org/web/20240425074249/https://jobs.apple.com/en-us/details/200536360/senior-software-engineer-freeform-collaboration-apple-vision-pro?team=SFTWR); [archived listing 200640422](https://web.archive.org/web/20260217031029/https://jobs.apple.com/en-us/details/200640422-3337/software-engineer-systems-rendering-performance-freeform-vision-products-software?team=SFTWR)).

**The 2010 wording link.** The strongest link to iWork comes from a 2010 gist by GitHub user "benstiglitz". It advertises a **Productivity Graphics team** job building iWork in Pittsburgh, working on "the graphical and interaction underpinnings of the iWork suite" ([gist](https://gist.github.com/benstiglitz/69d154b38f0a9bd1c8a9)). Apple's live November 2026 listing for "iWork, Freeform, and other apps for visual creation" reuses that wording almost exactly ([Apple Jobs 200693162](https://jobs.apple.com/en-us/details/200693162-2926/application-software-engineer-productivity-apps)). A Benjamin Stiglitz is also a co-inventor on Freeform's Scenes patent application. Two other name matches line up the same way:

- The WWDC22 keynote demo of Freeform on iPad was presented by "Elizabeth Reid, Senior Engineer, Applications" ([WWDC22 keynote](https://developer.apple.com/videos/play/wwdc2022/101/)). That is the same name as the 2014 iWork speaker.
- A William J. Thimbleby is the inventor on Apple's CRDT-graph patent ([Justia, US 12,468,682](https://patents.justia.com/patent/12468682)). A Will Thimbleby presented PencilKit at WWDC19 and WWDC20 ([WWDC20 10148](https://developer.apple.com/videos/play/wwdc2020/10148/)).

Apple confirms none of these as the same people. Taken together, they suggest (an inference, not a confirmed fact) that Freeform's board canvas came from iWork's Pittsburgh-rooted graphics team, and its ink came from the Pencil & Paper team.

## Objective-C draws the board; Swift owns the data

### Four roles, kept strictly apart

Freeform keeps iWork's pipeline. Each object is split into four roles that never mix:

- An **Info** (now a Swift `CRLBoardItem`) is the persistent model. It also names its layout, rep and editor classes.
- A **LayoutController** turns Infos into **Layouts**. It computes geometry and tracks dependencies; connector layouts, for example, follow the layouts they connect.
- The **Canvas** creates one **Rep** per layout. A rep draws with Core Graphics into Core Animation layers.
- A **CRLInteractiveCanvasController** sits on top. Its trackers, editors and commands turn input into undoable changes.

iWork's own headers declare the same method names Freeform's binary contains, such as `layoutClass`, `repClass`, `repForLayout:`, `layoutForInfo:` and `validateLayouts` ([TSDDrawableInfo.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDDrawableInfo.h); [TSDLayoutController.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDLayoutController.h)). The 2014 talk's "rotation controller" became a family of about 26 shared interaction trackers, among them `CRLCanvasRepRotateTracker`, `CRLCanvasRepDragTracker` and `CRLResizeKnobTracker`. Hit-testing happens in the controller (`hitRep:withPrecision:isForHover:`), not in views, because layers cannot receive gestures ([local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)).

```
 INPUT (thin, per platform)
   iPad: UIKit gesture recognizers, PKCanvasView live ink, PKToolPicker, squeeze palette
   Mac:  CRLMac* mouse/trackpad handlers, PaperKit MarkupToolbarViewController
        |   CRLTouch: point, force, altitude, azimuth, roll, isPredicted
        v
 CONTROLLER (ObjC)   CRLInteractiveCanvasController
        |            trackers: drag / resize / rotate / zoom / marquee / knob
        |            editors: shape / text / sticky / connector -> commands + undo groups
        v
 MODEL (Swift)       CRLBoardItem + *CRDTData structs  <-- Coherence CRDTs
        v
 LAYOUT (ObjC)       geometry + dependencies (connectors follow their endpoints)
        v
 REP (ObjC)          Core Graphics into CALayers; tiling layers; PencilKit renderer for ink
        v
 STORAGE / SYNC      SQLite row per item -> CKSyncEngine + mergeable deltas -> GroupActivities fast sync
```

### Measured from the binary

The Mac binary leaks **693 distinct source-file paths**: 356 Swift, 283 Objective-C, 44 Objective-C++ and 10 headers, in 19 top-level folders. The biggest are CRLCanvas (149 files), BoardItems (139), CRLKit (88) and CRLWP (57). Persistence and Sync are pure Swift.

The binary has **1,667 Objective-C classes**. About 851–856 are true Objective-C; the rest are Swift classes visible to Objective-C. It also has 2,121 Swift type descriptors. The canvas classes (`CRLInteractiveCanvasController`, `CRLCanvasLayout`, `CRLCanvasRep`, `CRLTouch`) are Objective-C. The board model, commands, CloudKit sync and SharePlay layers are Swift ([verification ledger, c02–c03](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/verification_ledger.md)).

**SwiftUI** appears only in about 36 leaf views, such as participant lists, avatars, the scenes list and popovers. On the Mac the app is native AppKit, not Catalyst, launched from a main-menu nib ([local inspection](file:///System/Applications/Freeform.app/Contents/Info.plist)). Apple's statement that Freeform on visionOS is written in SwiftUI ([WWDC23 10110](https://developer.apple.com/videos/play/wwdc2023/10110/)) most likely describes the window chrome, not the canvas. That is an inference from the shared CRL code, not something Apple has said.

**Text** is a self-built engine on Core Text (`CRLWPCoreTextTypesetter`, with 158 Core Text imports), not TextKit. That is exactly the trade-off Apple's 2010 text session warned about: drawing text yourself means losing the system's editing, spell-checking and VoiceOver, and rebuilding them ([ASCIIwwdc 2010/110](https://asciiwwdc.com/2010/sessions/110)).

### The iPad build is the same code with a UIKit skin

No iPad executable was available locally; Simulator runtimes ship only localization stubs. Public firmware diffs of the iOS binary (from iPhone IPSWs) fill the gap. They show a `CRLiOSCanvasViewController`, a `CRLSceneDelegate` and a `CRLUISplitViewController`, and an `iOS/Views` source folder with `_i`-suffixed files. These sit alongside the Mac's `_m` files and the shared `_mi` files; the suffix meanings (iOS, Mac, Mac+iOS) are inferred, not documented ([ipsw-diffs 18.5→26.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_5_22F76__vs_26_0_23A5260n/MACHOS/Freeform.md)).

Freeform adopted iPadOS 26's windowing, menu-bar and Liquid Glass APIs in iOS 26.0 beta 1, through symbols such as `preferredWindowingControlStyleForScene:`, `isEnhancedMainMenuEnabled` and `crl_setGlassBackground` (same source). iOS 27.2 beta 1 reports version 656.40.5, the same build train as the Mac's 656.40.9 ([ipsw-diffs 27.0→27.2b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/27_0_24A437_vs_27_2_24B5084k/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)). The iOS and Mac string tables match key for key ([local inspection of the iOS 27.2 Simulator stub](file:///System/Applications/Freeform.app/Contents/Resources/)).

### Rendering: layers and tiles, not one big Metal canvas

Freeform draws a Core Animation layer tree. Large content is cut into visible-rect tiles by Freeform's own `CRLTilingLayer`, and a `viewScale` zoom model saves the zoom level per board. On the Mac, `CRLInteractiveCanvasController` hard-codes a recommended zoom range of **10% to 400%** (view scale 0.1–4.0). The iPad range was not checked ([verification ledger, c23](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/verification_ledger.md)).

Ink is drawn per drawing into layers, concurrently where safe, by a `CRLPencilKitRenderer`. PencilKit on iPadOS 27 even has a Freeform-specific switch, `PKSixChannelDisableSnapshottingInFreeform`, for its "six-channel" tile renderer ([local inspection of iPadOS 27.0.1 PencilKit](file:///Users/azzam-dev/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/Frameworks/PencilKit.framework/PencilKit)). Metal is used for specific effects, such as `CRLBrushStroke`, which is iWork's artistic line style for shapes, not ink. 3D/USDZ content renders out of process in a `USDRendererExtension` that links RealityKit ([local inspection](file:///System/Applications/Freeform.app/Contents/Extensions/USDRendererExtension.appex/)). The only public performance evidence is anecdotal: users report Pencil lag on handwriting-heavy boards ([Apple Community 254620888](https://discussions.apple.com/thread/254620888)).

## PencilKit inks every stroke; PaperKit only trims the edges

### Freeform shipped Pencil features before third-party developers could

Freeform's Pencil features have followed Apple's Pencil hardware and PencilKit's roadmap, often arriving in Freeform first:

| When | What Freeform gained on iPad | Public API for everyone else |
|---|---|---|
| Dec 2022 (16.2) | Pen/pencil/marker, **crayon and Fill tool**, Scribble pen, Draw with Finger | Crayon only in iOS 17; no public fill tool |
| 2023 (17) | **Hover, tilt, snap to shape**, fountain pen, watercolour, ruler, connectors, Follow Along | Snap to shape is not public |
| May 2024 (17.5 era) | Pencil Pro squeeze palette, barrel roll (secondary sources) | `UIPencilInteraction.Squeeze`, `rollAngle` in 17.5 |
| 2024 (18) | Searchable handwriting, copy as text, Scenes | `PKStrokeRecognizer` in iOS 27 (unconfirmed) |
| 2025 (26) | Reed pen | Public in PencilKit |
| 2026 (27) | Refine/Auto-refine, Straighten, scratch-out erase, Writing Tools on handwriting, Math Results | Mostly not public |

Sources: [Apple Newsroom Dec 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/); [Apple Newsroom Jun 2023](https://www.apple.com/newsroom/2023/06/ipados-17-brings-new-levels-of-personalization-and-versatility-to-ipad/); [PKContentVersion docs](https://developer.apple.com/documentation/pencilkit/pkcontentversion); [MacRumors Pencil Pro guide](https://www.macrumors.com/guide/apple-pencil-pro-tips-tricks-ipad); [Apple iPad guide: Draw or handwrite](https://support.apple.com/guide/ipad/draw-or-handwrite-ipadf825a0bd/ipados). Note that no Apple page found names Freeform for Pencil Pro. The MacRumors guide names Freeform for squeeze and barrel roll but gives no iPadOS version; the 17.5 date comes from Apple's API docs and an iMore snippet.

Two details show Freeform's privileged position:

- Snap to shape is gated by a **private entitlement, `com.apple.PencilKit.allowsSnapToShape`**. It is absent in iOS 16.2 and present in iOS 17.0.3, the earliest iOS 17 build checked, in the release cycle that introduced the feature ([entdb iOS 17.0.3](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/17.0.3_21A360/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)).
- Shipping crayon and Fill nine months before the public crayon ink suggests (an inference) a custom stroke pipeline at launch. A surviving `CRLFreehandDrawingToolFillAndLegacyStroke` class fits that reading.

Apple has reportedly said, in its WWDC26 PencilKit session, that its handwriting recognition powers handwriting search in Freeform and Notes, and that this technology is now public as `PKStrokeRecognizer` ([WWDC26 203](https://developer.apple.com/videos/play/wwdc2026/203/)). The fact-check did not confirm that transcript line.

### How a stroke actually travels

The evidence describes a hybrid. Freeform's own `CRLFreehandDrawingGestureRecognizer` captures input into a platform-neutral `CRLTouch`. That object carries altitude, azimuth, **roll**, force and a predicted-touch flag. It becomes PencilKit `InputPoint`s, so the strokes are PencilKit inks. On iPad, iOS 27 imports the `PKCanvasView.tool` setter and `setPencilKitCanvasViewController(_:)`. This points to a **PencilKit live-ink surface during the stroke, handed off at stroke end to Freeform's own model** ([ipsw-diffs 26.5→27.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)).

Strokes are then stored as PencilKit stroke data inside Freeform's board items. Freeform renders them itself, and recognition (snap, straighten, refine, search) goes through PencilKit's `RecognitionController` family. This matches what Will Thimbleby taught publicly. A PencilKit stroke is a **uniform cubic B-spline of control points** with per-point attributes, partial erasure is a mask rather than a destructive cut, and live ink should render in Metal with predicted touches ([WWDC20 10148](https://developer.apple.com/videos/play/wwdc2020/10148/); [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)).

### PaperKit's real role is narrow

Apple said at WWDC26 that "when you're ideating in Freeform on macOS, that's also PaperKit" ([WWDC26 372](https://developer.apple.com/videos/play/wwdc2026/372/)). The binary shows what that means in practice. Mac Freeform 5.1 imports **exactly 33 PaperKit symbols**, all from `MarkupToolbarViewController`, its delegate, `FeatureSet` and the `TouchMode` enum. It imports **no `PaperMarkupViewController` initializer and no `PaperMarkup` model symbol** ([verification ledger, c01](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/verification_ledger.md)). The toolbar's "insert shape / text box / line" callbacks are translated into Freeform's own CRL objects.

On iOS, PaperKit symbols first appear in 27.0 beta 1. The only one is **`FreehandWritingToolsController`**, which brings Writing Tools to handwritten strokes ([ipsw-diffs 26.5→27.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)). The iPadOS PaperKit binary contains no Freeform-specific strings at all. In short, Apple uses PaperKit **as a supplier of toolbars and handwriting features**, never as Freeform's canvas. This is an inference from symbols; Apple has not said which parts of Freeform are PaperKit.

### Input ambiguity was the launch's biggest flaw, and modes fixed it

At launch, Jason Snell found that Freeform "doesn't seem to want to differentiate" Pencil from finger. The Pencil could not select objects, and a finger tap after drawing became a stroke ([Six Colors](https://sixcolors.com/post/2022/12/blank-canvas-hands-on-with-apples-new-freeform-app/)). MacStories, by contrast, judged the iPad with Pencil to be Freeform's best platform ([MacStories](https://www.macstories.net/reviews/freeform-leverages-the-freedom-and-flexibility-of-a-blank-canvas/)).

Apple's fix was **explicit modes, not intent-guessing**:

- A Settings toggle, **Select and Scroll**, lets the Pencil select and pan, and a toolbar button switches it back.
- **Draw with Finger** is a separate switch.
- A twin **Spatial Accessory** setting gives a visionOS stylus the same choice ([Apple iPad guide: Position items](https://support.apple.com/guide/ipad/position-items-on-a-board-ipad0b4f22b0/ipados)).
- PaperKit models pointers the same way, with separate `directTouchMode` and `indirectPointerTouchMode` settings ([PaperKit docs](https://developer.apple.com/documentation/paperkit/papermarkupviewcontroller/indirectpointertouchmode)).

Keyboard support on iPad stays thin. Apple documents five example shortcuts, and Freeform's iPad strings never mention Stage Manager, pointer or menu bar ([Apple iPad guide: keyboard shortcuts](https://support.apple.com/guide/ipad/use-keyboard-shortcuts-ipad6ff38700/ipados)).

## Per-item CRDTs let a hundred people edit without conflicts

### Coherence: Apple's private, Swift-native CRDT library

Freeform's biggest break with iWork is underneath the canvas. Coherence is a private framework with about 6,225 exports. It provides typed CRDT building blocks:

- registers (`CRRegister`, `CRMaxRegister`) and counters;
- sets, dictionaries, ordered sets and trees;
- sequences and attributed strings (`CRAttributedString`);
- references (`Ref`, `WeakRef`) and content-addressed assets.

These compose into a **`Capsule`**: a versioned document that can be merged whole or by delta, undone, and serialized ([local inspection of Coherence](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)). Every tagged union has an `Unknown` case, so older clients round-trip fields they don't understand. The serialized form starts with an 8-byte header: a `crdt` signature, a version byte equal to the encoding case number plus 3, and an app-format number. That explains why community decoders see "versions 6 and 7" ([verification ledger, c07](file:///Users/azzam-dev/CAOCAP/research_notes/How%20Apple%20built%20Freeform%20for%20iPad/verification_ledger.md)). Freeform imports 650 Coherence symbols, and 35 of its structs conform to Coherence's CRDT protocols, such as `CRLConnectionLineCRDTData` and `CRLWPStorageCRDTData`.

Apple's patent "Conflict-free graphs of distributed data structures" describes the idea without naming any board, canvas or framework; its examples are Notes and Contacts. Each node of an object graph is a CRDT with an ID and references, and merges combine nodes by ID ([Justia, US 12,468,682](https://patents.justia.com/patent/12468682)).

Freeform is the third generation of Apple CRDTs:

1. Notes and Reminders since about 2016 used Objective-C `ICCR*`/`TT*` classes ([dunhamsteve/notesutils](https://github.com/dunhamsteve/notesutils/blob/master/notes.md)).
2. PencilKit drawings carry version vectors.
3. Coherence now underlies Freeform, PaperKit, Journal and more. Notably, **PaperKit links Coherence and imports its live-sync manager (`CRMulticastSyncManager`). PencilKit does not link Coherence on any platform checked (macOS 27.2, iPadOS 27.0.1).**

### Two sync paths: durable CloudKit and a fast peer channel

Locally, boards live in SQLite: one `board_items` row per item, holding `common_data`, `specific_data` and `capsule_data` CRDT blobs plus a tombstone flag ([freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio); [local inspection of Freeform's SQL strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)). Community decoders disagree on the `item_type` codes and on whether the store lives in the app's container or a group container. Treat those specifics as unsettled.

**The durable path.** Apple said at WWDC23 that CKSyncEngine is "being used by... the Freeform app" ([WWDC23 10188](https://developer.apple.com/videos/play/wwdc2023/10188/)). Freeform's binary shows each board in its own CloudKit zone, shared with a zone-wide `CKShare`. CRDT fields are saved through a private CloudKit "mergeable delta" interface. Freeform is the only app that links `_Coherence_CloudKit_Private`, the bridge to it ([local inspection](file:///System/Library/PrivateFrameworks/_Coherence_CloudKit_Private.framework/_Coherence_CloudKit_Private)). The server stores deltas rather than doing read-modify-write, so two offline editors both converge. That last point is inferred from names, not documented.

**The fast path.** Apple's launch release promised "fast-sync capabilities" ([Apple Newsroom](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)). The binary shows how: opportunistic GroupActivities sessions. One kind is labelled "MeToMe"; that it links one user's own devices is inferred. Over these sessions Freeform sends **encrypted, chunked CKRecord payloads, in-progress stroke and drag commands, cursors and follow-along viewports**. Messages from newer app versions are dropped. Participants are always checked against the CKShare's write permissions.

### Encryption and versioning

Under Advanced Data Protection, Freeform collaboration stays end-to-end encrypted "as long as all participants" have ADP on. Keynote, Pages and Numbers cannot do this, because their collaboration uploads document keys to Apple ([Apple Support 102651](https://support.apple.com/en-us/102651); [Apple Platform Security](https://support.apple.com/guide/security/advanced-data-protection-for-icloud-sec973254c5f/web)). That difference is the clearest sign of why Freeform switched from iWork's server-mediated collaboration to CRDTs.

Mixed-version collaboration works through iWork's 2014 "version by feature" rule, now applied **per object**. Each record carries a `MinRequiredVersionForGoodEnoughFidelity` and a `MinRequiredVersionForFullFidelity`. Older clients show "This board uses features from a newer version" instead of corrupting the board ([local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)).

None of this protected early users from sync pain. In 2023, users reported one-way Mac→iOS sync, shared boards stuck syncing for weeks, and drawings that didn't sync ([Apple Community 254466312](https://discussions.apple.com/thread/254466312); [Apple Community 254545902](https://discussions.apple.com/thread/254545902?page=2)).

## Four years of slow releases, and almost no first-hand testimony

### The product moved one theme per year

Apple announced Freeform on June 6, 2022, inside the **iPadOS 16** section of the keynote, with "full support for Apple Pencil" ([Apple Newsroom](https://www.apple.com/newsroom/2022/06/ipados-16-takes-the-versatility-of-ipad-even-further/)). It shipped December 13, 2022, with iOS/iPadOS 16.2 and macOS 13.1. At launch it had over 700 shapes and up to 100 collaborators per board. Its first patch, in 16.3, fixed Pencil and finger strokes not appearing on shared boards ([Apple: About iOS 16 Updates](https://support.apple.com/en-us/HT213407)).

| Release | Theme |
|---|---|
| 17 (2023) | Drawing tools, hover/tilt/snap, connectors, Follow Along |
| 18 (2024) | Scenes for navigation; Image Playground in 18.2 |
| 26 (2025) | Reed pen; tables in 26.2 (Dec 12, 2025) |
| 26.4 (Mar 2026) | Apple Creator Studio paid features (OpenAI-model image generation, upscaling, Content Hub) |
| 27 (Sep 14, 2026) | Dark Mode canvas, collaborative folders, **"More reliable right-to-left text editing"**, smoother performance, first native drawing on Mac |
| 27.3 (beta, Nov 2026) | Subscriber Pixelmator Pro round-trip and text-to-shape |

Sources: [MacRumors, Jun 10, 2026](https://www.macrumors.com/2026/06/10/apple-lists-250-changes-ios-27-and-more/); [Apple Newsroom, Jan 13, 2026](https://www.apple.com/newsroom/2026/01/introducing-apple-creator-studio-an-inspiring-collection-of-creative-apps/); [9to5Mac, Nov 19, 2026](https://9to5mac.com/2026/11/19/ipados-27-3-three-new-features-coming-to-your-ipad/).

Most launch complaints became the roadmap: ruler, handwriting search, Pencil select mode, dark canvas, folders and Mac drawing. That took four years. Freeform also has no web editor ([TechCrunch](https://techcrunch.com/2022/11/09/apples-freeform-aims-to-be-a-collaborative-whiteboard-for-everyone/)). The visionOS version had 3D objects from visionOS 1.0, but pulling items into space waited for visionOS 27 ([Apple Newsroom, Sep 29, 2026](https://www.apple.com/newsroom/2026/09/new-updates-coming-to-apple-creator-studio/)).

### What Apple's own people have said

The first-hand record is thin.

**WWDC sessions.** Engineers use Freeform as a reference app and let slip real facts:

- CKSyncEngine ([WWDC23 10188](https://developer.apple.com/videos/play/wwdc2023/10188/)).
- SharePlay scroll sync "when panning in a Freeform document" ([WWDC23 10087](https://developer.apple.com/videos/play/wwdc2023/10087/)).
- An ornament toolbar on visionOS ([WWDC23 111215](https://developer.apple.com/videos/play/wwdc2023/111215/)).
- Liquid Glass inline controls on the Mac ([WWDC25 310](https://developer.apple.com/videos/play/wwdc2025/310/)).
- PaperKit on the Mac ([WWDC26 372](https://developer.apple.com/videos/play/wwdc2026/372/)).

No WWDC22 session mentions Freeform, and four WWDC24 sessions do, only in passing.

**Hacker News.** Sweeps found **no comment by any self-identified Freeform, PencilKit or PaperKit engineer**. Only former iWork staff reminisce about iWork ([HN 31848082](https://news.ycombinator.com/item?id=31848082)).

**Patents.** Two filings are clearly Freeform's:

- **US 2025/0291469 A1**, "content board applications", covers Scenes. A scene is a saved board region plus its zoom level, with thumbnails and export. The application also describes "magnetic points" and an "area of interactivity" for attaching lines. FIGS. 6A–6O show a Freeform-like board titled "Aquatic Friends" on a landscape tablet, except FIG. 6G, a phone; the 100% or 75% zoom readout appears only in some figures. It is still pending, with a non-final rejection mailed Dec 3, 2026 ([USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469)).
- **US 12,271,573 B2**, "Auto-flowchart generator", was filed 26 days before WWDC23. Its three independent claims require carrying formatting from one object to the other. It best matches iPadOS 17's connectors, though not one-to-one: the description (not the claims) covers dragging off an object, seeing a ghost duplicate and committing it on release, all without picking a connector tool ([USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/12271573)).

**Open source.** None of Freeform, Coherence, PencilKit or PaperKit is open source. The only Apple open-source component visible is Swift Protobuf. Several 2026 community projects reverse-engineer Freeform's storage and clipboard formats ([can1357/libfreeform](https://github.com/can1357/libfreeform); [apendix123/freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)).

## What CAOCAP should borrow, and what it can skip

CAOCAP has made its foundation decision: PaperKit, for an Apple-native feel and to ride Apple's ongoing work. Freeform's history doesn't overturn that choice. It does show where Apple itself draws the line between borrowing frameworks and owning code.

| Freeform pattern | Evidence | What it means for CAOCAP on PaperKit |
|---|---|---|
| The app's own model is the source of truth; ink frameworks supply strokes, toolbars and recognition | Mac imports 33 toolbar-only PaperKit symbols; iOS imports only Writing Tools for handwriting | Keep CAOCAP's node/edge graph (stable IDs, connectors as data) in its own Swift model, and project it into `PaperMarkup`. This answers the "branch lags until drag ends" problem structurally: during a drag, draw the connector from CAOCAP's model, and write back to PaperKit on release |
| Four roles: model, layout, rep, controller | iWork headers; WWDC14 #233 | Even small, keep "where is the node" (layout) apart from "what is the node" (model) and "who moved it" (controller). It makes a growing code base easier to understand, which matters given the no-vibe-coding rule |
| Shared trackers that a test can drive | WWDC14 rotate-by-10-degrees example | Route every drag, connect and zoom through one small object you can call from a test or a preview, not from a gesture handler |
| Explicit modes per input class | Snell's critique, then Select and Scroll, Draw with Finger, Spatial Accessory | Use PaperKit's `directTouchMode` and `indirectPointerTouchMode` deliberately: Pencil draws, finger selects and pans, the pointer has its own mode. Put a visible, mirrored toggle in the RTL toolbar |
| Connectors by direct manipulation | Auto-flowchart patent; Scenes patent's magnet points | Offer a node-edge handle that drags out a ghost child and commits on release, with no connector tool. In Arabic the default direction is leftward, which suits the Miro-style "blue dot" idea already in CAOCAP's look-and-feel draft |
| RTL is hard in a custom text engine | Apple still listed "more reliable right-to-left text editing" as a feature in 2026 | PaperKit text boxes take an `attributedText` and are most likely laid out by Apple's system text stack, which would spare CAOCAP Freeform's hardest RTL problem (verify this in the first build). Test Arabic editing, mixed Arabic/English runs and connector direction from the first build, because Apple's own canvas took four years to get RTL reliable |
| Feature-versioned objects | Per-item `MinRequiredVersion` | Add a version field to every stored node now. It costs one property and saves a migration crisis later. PaperKit's `FeatureSet` is the same idea for ink |
| CRDT sync is a multi-team, multi-year effort | Coherence is private; Apple has a dedicated Collaboration Team | Skip collaboration for now. When it comes, CKSyncEngine is public, and per-item records with deltas are the pattern to copy. PaperKit binaries export an undeclared `PaperMarkup.merge(_:)`, a hint worth rechecking each WWDC |
| Layers plus tiles, not one big Metal canvas | `CRLTilingLayer`; Mac zoom 10–400% | The current pattern-image dot grid is in the same spirit. Use 0.1–4.0 as a sensible zoom reference |
| Scenes as saved views | Patent: region + zoom + aspect ratio | A cheap, high-value feature for presenting a CAOCAP "behind the bounce" tour later |

For a designer who learns from diagrams, three Apple sources are worth studying directly. The **WWDC14 Session 233 slide deck** (229 pages of architecture diagrams, [Apple CDN](https://devstreaming-cdn.apple.com/videos/wwdc/2014/233xxwktnowwj0u/233/233_sharing_code_between_ios_and_os_x.pdf?dl=1)) shows the canvas-controller split visually. **Will Thimbleby's WWDC20 PencilKit session** ([WWDC20 10148](https://developer.apple.com/videos/play/wwdc2020/10148/)) draws the stroke model. The **Scenes patent drawings** ([USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469)) are effectively Apple's own wireframes of an iPad board UI.

## Conclusion

Freeform is less a new canvas than **a new data layer under an old canvas**. Apple spent its 2020–2022 effort on CRDTs, encrypted fast sync and CloudKit plumbing. It kept, almost untouched, a layer-based engine that has been tuned for touch since 2010. That changes how to read Apple's frameworks. Features first appear in Freeform with private entitlements and SPIs, such as snap to shape, handwriting search, Writing Tools for ink and CKSyncEngine. Then, one to four years later, they surface as public APIs: CKSyncEngine in 2023, an opened PaperKit data model in 2026, and reportedly `PKStrokeRecognizer` in 2026 (unconfirmed). This pattern is our inference from the timeline, not something Apple has stated. CAOCAP's PaperKit bet rides that conveyor belt, so it inherits Freeform's ink features as they become public, with some delay.

The belt does not carry custom elements, connectors or graph semantics. Even inside Apple, those stay app-owned code. CAOCAP's competitive surface is therefore exactly the layer Apple will never hand over: its own node graph, its Arabic-first interaction model, and the AI pointer. That layer deserves the careful, explained, model-first engineering; the ink can be left to Apple.
