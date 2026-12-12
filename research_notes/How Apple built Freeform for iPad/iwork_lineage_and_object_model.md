# iWork ("Tangier") lineage of Freeform's canvas engine, the engine family's architecture, how iWork was built for iPad, and Freeform's stored object model

*Conventions. "Local inspection" means read-only `strings`/Info.plist checks of the installed Freeform 5.1 (build 656.40.9.0.2) on macOS 27.2, done 2026-12-12. Nothing from the internet was executed. Reverse-engineering repos were read, not run. "iWorkImport dump" means the RuntimeBrowser class dump of iOS's private `iWorkImport.framework` (the iWork code Apple ships inside iOS for importing and previewing iWork documents) in nst/iOS-Runtime-Headers. It has 2,403 headers, and the repo was last updated 2018-09-27 (iOS 11/12 era). Keynote, Pages and Numbers are not installed on this Mac, so iWork-side evidence comes from public class dumps and proto dumps. Facts carry links. Anything under "Inferences" is my reasoning, not a sourced fact.*

## 1. What is "Tangier", iWork's shared framework, and what do its class prefixes mean? What is the primary evidence?

### Takeaway
Pages, Keynote and Numbers sit on one shared set of layers, each with its own class prefix. TSP handles persistence. TSK is the document "kit": document root, commands, undo and collaboration. TSS handles styles, TSD drawables and the canvas, TSWP text, TST tables and TSCH charts. TSCE is the formula engine, TSU holds utilities and TSA application-level code. KN, TP and TN hold the Keynote-, Pages- and Numbers-specific code. This picture comes from protobuf descriptors and class dumps pulled out of the binaries, not from Apple. The only primary trace of the name "Tangier" I could find is one iWork persistence class, `TSPDocumentResourceLegacyTangierRegistry`. No public source says that Tangier is the name of the shared framework, or that "TS" stands for "Tangier Shared".

### Cited Findings
**The "Tangier" trace**
- iOS's iWorkImport framework contains `@interface TSPDocumentResourceLegacyTangierRegistry : TSPDocumentResourceLegacyRegistry`. Its only declared method is `- (id)metadataDictionaryKeyForRelativePath:(id)arg1;` — [nst/iOS-Runtime-Headers, iWorkImport TSPDocumentResourceLegacyTangierRegistry.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSPDocumentResourceLegacyTangierRegistry.h)
- It is the only one of the 2,403 iWorkImport headers with "Tangier" in its name. I listed the folder through the GitHub API on 2026-12-12 — [nst/iOS-Runtime-Headers iWorkImport.framework](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)
- Freeform 5.1 has no "Tangier" string in its main executable or any of its bundled frameworks — [Local inspection of Freeform 5.1](file:///System/Applications/Freeform.app)

**How the shared iWork layers show up in primary evidence**
- Headers by prefix in the iWorkImport dump: TSCH 652, TSD 238, TST 232, TSP 220, TSWP 163, TSU 158, KN 114, TSK 100, TSCE 81, TP 70, TN 48, TSA 28, TSS 16. My count — [nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)
- The 2013-era proto dump has one file per layer: KNArchives, KNCommandArchives, TNArchives, TNCommandArchives, TPArchives, TPCommandArchives, TSAArchives, TSCEArchives, TSCH3DArchives, TSCHArchives (plus .Common and .GEN), TSCHCommandArchives, TSCHPreUFFArchives, TSDArchives, TSDCommandArchives, TSKArchives, TSPArchiveMessages, TSPDatabaseMessages, TSPMessages, TSSArchives, TSTArchives, TSTCommandArchives, TSTStylePropertyArchiving, TSWPArchives and TSWPCommandArchives — [obriensp/iWorkFileFormat](https://github.com/obriensp/iWorkFileFormat)
- A current dump adds `TSCKArchives`, `TSACommandArchives_sos` and many `*_sos` variants. It targets Keynote 14.4 ("current as of April 2025"), and its protos folder was last committed 2026-08-08 — [psobot/keynote-parser](https://github.com/psobot/keynote-parser)
- The iWork '13 format works like this. An `.iwa` file is a Protobuf stream inside Snappy framing, stored in an uncompressed `Index.zip`. Each object has an ArchiveInfo (`identifier`, `message_infos`) and a MessageInfo (`type`, `version` as packed repeated uint32 such as 1.0.5, `length`, `field_infos`, `object_references`, `data_references`). The `type` number maps to a protobuf class through `TSPRegistry`. obriensp found the mapping by attaching a debugger to Keynote and inspecting `[TSPRegistry sharedRegistry]`, with entries such as `148 -> KN.ChartInfoGeometryCommandArchive`. The mapping differs slightly between Keynote, Pages and Numbers. The message definitions were recovered from the binaries with `proto-dump` — [obriensp/iWorkFileFormat Docs](https://github.com/obriensp/iWorkFileFormat/blob/master/Docs/index.md)
- The engines are shared, so the archives are shared too. A paragraph in Pages and a paragraph on a Keynote slide are the same `TSWP.StorageArchive`, and a table in either is the same `TST.TableModelArchive` — [docling PR #4330 (search-result excerpt)](https://github.com/docling-project/docling/pull/4330)
- Layering in one Keynote shape: `TSWP::ShapeInfoArchive` has super `TSD::ShapeArchive`, which has super `TSD::DrawableArchive`, which holds the geometry. Styles chain `TSWP::ShapeStyleArchive` to `TSD::ShapeStyleArchive` to a `TSS::StyleArchive`. Colors are `TSP::Color` (rgb/cmyk/white model; srgb/p3 space) — [SVG2Keynote-lib format documentation (ETH SIPLAB; credits obriensp)](https://github.com/eth-siplab/SVG2Keynote-lib/blob/main/format_documentation/format_documentation.md)
- iWork's custom pasteboard types are `com.apple.iWork.TSPNativeData` (raw, uncompressed protobuf archives), `com.apple.iWork.TSPNativeMetadata` (a `TSP::PasteboardMetadata` with `version`, `app_name`, `read_version`) and `com.apple.iWork.pasteboardState.hasNativeDrawables` — [SVG2Keynote-lib](https://github.com/eth-siplab/SVG2Keynote-lib/blob/main/format_documentation/format_documentation.md). An iOS developer also observed iWork apps copying rich text as `com.apple.iWork.TSPNativeData` — [omz-software forum](https://omz-software.com/forum/archive/2521_rich-text-clipboard.html)

**What each prefix does, judged from its classes**
- **TSP (persistence).** `TSPObject` has a `context` (`TSPObjectContext`) and a `documentRoot` — [TSPObject.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSPObject.h). `TSPObjectContext` conforms to `TSPLazyReferenceDelegate`, `TSPFileCoordinatorDelegate` and `TSPDocumentResourceDownloader` — [TSPObjectContext.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSPObjectContext.h). `TSPArchiverBase` also exists — [TSPArchiverBase.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSPArchiverBase.h)
- **TSK (kit).** `TSDCanvas.documentRoot` is typed `TSKDocumentRoot` — [TSDCanvas.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDCanvas.h). `TSK.CommandArchive` holds `undoRedoState` and `undoCollection` — [obriensp protos](https://github.com/obriensp/iWorkFileFormat). The collaboration operation classes `TSKCO*` are covered in section 4.
- **TSD (drawables and canvas).** `TSDDrawableInfo`, `TSDCanvas`, `TSDLayout`, `TSDRep`; `DrawableArchive`, `GeometryArchive`, `GroupArchive`, `ConnectionLineArchive` — [nst headers](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework); [obriensp protos](https://github.com/obriensp/iWorkFileFormat)
- **TSWP (text).** `TSWPStorage : TSPObject <… TSSStyleClient, TSWPTextSource>` — [TSWPStorage.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSWPStorage.h)
- **TSCE (formula engine).** `TSCEFormulaMap` — [limneos iOS 8 headers](https://developer.limneos.net/?framework=iWorkImport.framework&header=TSCEFormulaMap.h&ios=8.0). `TSCEUndoTractList` — [xybp888/iOS-Header 13.0](https://github.com/xybp888/iOS-Header/blob/master/13.0/PrivateFrameworks/iWorkImport.framework/TSCEUndoTractList.h)
- **TSU (utility).** Freeform bundles a framework literally named `TSUtility.framework`. TSU classes such as `TSUColor`, `TSUImage`, `TSUBezierPath` and `TSULocale` appear across Freeform's binaries — [Local inspection](file:///System/Applications/Freeform.app/Contents/Frameworks)
- **TSA is overloaded.** In iWork's protos it names application-level archives (`TSAArchives.proto`) — [obriensp](https://github.com/obriensp/iWorkFileFormat). In Freeform's bundled `TSAccessibility.framework` the same prefix marks accessibility classes (`TSAObject`, `TSAInteractiveCanvasControllerAccessibility`) — [Local inspection](file:///System/Applications/Freeform.app/Contents/Frameworks)

### Inferences
- "LegacyTangierRegistry" sits inside the TSP persistence layer and maps relative paths to metadata keys. That fits "Tangier" being an internal name tied to an older generation of iWork's document or resource layout, perhaps the codename of the iPad-era shared codebase. It does not prove that Tangier is the shared framework's name. Treat "Tangier = iWork's shared framework" and "TS = Tangier Shared" as plausible lore, not established fact.
- Apple never documented the prefix expansions. P = Persistence, K = Kit, S = Styles, D = Drawables, WP = Word Processing, T = Tables, CH = Charts, CE = Calculation Engine, U = Utility and A = Application are inferred from each layer's class roles. Freeform's source folders back this up (section 2): `CRLKit`, `CRLWP`, `CRLUtility`, `CRLApplication`, `Persistence`, and the framework name `TSUtility`.

### Gaps
- I found no public primary source (Apple talk, document, interview or job listing) that names "Tangier" or expands "TS". Several searches on 2026-12-12 for Tangier with iWork, Keynote, TSD or TSWP returned nothing relevant.
- The full Keynote and Pages binaries could not be inspected here. Their embedded build paths, like Freeform's, might reveal internal project names such as "Tangier".
- I did not inspect what `TSCKArchives` contains or what "CK" means.

## 2. What links Freeform's CRL engine to iWork's engine? What might "CRL" mean, and which team built Freeform?

### Takeaway
Several independent lines of primary evidence show that Freeform's CRL engine is a renamed fork of iWork's TSD/TSWP/TSK canvas stack:
1. One framework bundled in Freeform still carries an iWork bundle ID, `com.apple.iwork.TSFeatureFlags`.
2. Freeform ships iWork's TS* utility, geometry and accessibility frameworks. The accessibility framework still contains classes for iWork objects such as `TSDGroupRep`, `TSWPRep` and galleries.
3. At least about 200 CRL identifiers have an exact iWork counterpart once the prefix is swapped. These include the whole Info/Layout/Rep families for shapes, groups, connection lines, freehand drawings and text.
4. The same architectural method names (`layoutClass`, `repClass`, `editorClass`, `layoutForInfo:`, `repForLayout:`, `validateLayouts`) appear in both.
5. The pasteboard and object-framing schemes mirror iWork's TSP schemes.

The collaboration and persistence layer was replaced: Coherence CRDTs instead of iWork's operational transformation. Nothing public expands "CRL" or names the team.

### Cited Findings
**Bundle-level evidence (local inspection, 2026-12-12)**
- `Freeform.app/Contents/Frameworks` contains TSAccessibility, TSContentLanguage, TSFeatureFlags, TSFundamentals, TSGeometry and TSUtility. It also contains AppContentHub, AppImageGenerationModel, AppImageGenerationUI, AppsGen and AppsGenUI — [Local inspection](file:///System/Applications/Freeform.app/Contents/Frameworks)
- Bundle IDs: TSFeatureFlags is **`com.apple.iwork.TSFeatureFlags`** (version 1). The other five are `com.apple.freeform.TS*`. TSFundamentals and TSGeometry carry Freeform's own build number, 656.40.9.0.2 — [Local inspection (Info.plists)](file:///System/Applications/Freeform.app/Contents/Frameworks)
- Build paths embedded in assertion strings show where the code came from. The app's own sources are under `…/com.apple.xbs/…/Sources/Freeform/src/freeform/Source/<folder>/…`. TSUtility was built from `Sources/Freeform/src/shared`, and TSFundamentals and TSGeometry from `Sources/Freeform/src/submodules` — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Source folders named in those paths, with the number of distinct files referenced: CRLCanvas 149, BoardItems 139, CRLKit 88, CRLWP 57, CrossPlatformUI 53, CRLCommands 40, macOS 34, Persistence 32, CRLApplication 30, Sync 26, CRLUtility 22, Compatibility 7, AppIntents 6, CRLAppAnalyticsSupports 3, MediaLibrary 2, CRLTransactions 2, rOS 1, Spotlight 1, CRLAccessibility 1 — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Example source files:
  - `CRLCanvas/`: `CRLTilingLayer.m`, `CRLGLDataBuffer.m`, `CRLCanvasInfoGeometry.m`, `CRLCanvasRepRotateTracker.m`, `CRLConnectionLineAdjustmentHelper.m`, `CRLPKStrokePathConverter.m`, `CRLMacCanvasView.m`
  - `CRLWP/`: `CRLWPTypesetterTextSource.mm`, `CRLWPSelection.mm`, `Spelling/CRLWPStorage+SpellCheck.m`
  - `BoardItems/`: `CRLShapeEditor.m`, `CRLFreehandDrawingRep.m`, `CRLPKDrawingProvider.m`, `CRLMacLineResizeKnobDragEventHandler.m`
  - `CRLCommands/`: `CRLCanvasCommandSelectionBehavior.m`
  - `CRLKit/`: `CRLPasteboardController.m`

  — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- TSAccessibility contains `TSAInteractiveCanvasControllerAccessibility`, `TSATSDGroupRepAccessibility`, `TSATSWPRepAccessibility`, `TSATSWPShapeRepAccessibility`, `TSAGalleryInfoAccessibility`, `TSAGalleryLayoutAccessibility`, `TSAGalleryRepAccessibility`, `TSAAnnotationControllerAccessibility` and `TSAFindReplaceControllerAccessibility` — [Local inspection](file:///System/Applications/Freeform.app/Contents/Frameworks). Freeform's persistence types include no gallery item — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)
- TSUtility contains both `CRLNativeData` and **`TSPNativeData`** strings, plus `TSDKVCKeyPathAdditions` and `TSUActivityStream*` log categories. TSGeometry contains `TSUBezierPath`, `TSUBezierHitTester`, `TSUBezierPathBooleanOperationHelper` and `TSDLogHelper`. TSFundamentals contains `TSUAssert*`, `TSUBacktrace` and `TSUCast` — [Local inspection](file:///System/Applications/Freeform.app/Contents/Frameworks)
- Old iWork names are still in Freeform's main binary: `TSDTestDrawableInfo`, `TSDWatermark`, `TSDHint`, `TSDSuppressImageInterpolation`, `TSDCreateBezierNodesByDefault`, `TSDPopoverSizingModel`, `TSDSizedImageDescription`, `TSDCachedGestureTargetHolder`, `TSKChangeNotificationInfo` and `TSPData`. There are also about 40 TSU class names, such as `TSUColor`, `TSUImage` and `TSULocale` — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Class-name parallels (method and result)**
- Method: I collected the 2,913 distinct full-line strings in Freeform's main binary that match `CRL[A-Z]…`. Most are class names, plus some constants. I then checked each against the 2018 iWorkImport class list after swapping CRL for each iWork prefix (TSD, TSWP, TSK, TSU, TSP, TSS, TSA, TST, TSCH, KN), and also `CRLCanvasX` for `TSDX`. That gave **145 exact matches**. Adding the rules CRLWP to TSWP, Item to Info, and BoardItem to Drawable(Info) gave **200**. A few hits are false positives, for example `CRLCanvasAnimation` matching `TSTAnimation`. The iWorkImport dump is a read-only subset of iWork without the editing classes, so 200 is a lower bound — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform) compared with [nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)
- Key exact pairs, Freeform 5.1 (2026) against iWorkImport (2018):
  - **Canvas core.** `CRLCanvas`=`TSDCanvas`; `CRLCanvasLayout`=`TSDLayout`; `CRLCanvasRep`=`TSDRep`; `CRLCanvasLayoutController`=`TSDLayoutController`; `CRLCanvasInfoGeometry`=`TSDInfoGeometry`; `CRLCanvasLayoutGeometry`=`TSDLayoutGeometry`; `CRLCanvasRootLayout`=`TSDRootLayout`; `CRLCanvasAbstractLayout`=`TSDAbstractLayout`; `CRLCanvasContainerRep`=`TSDContainerRep`; `CRLCanvasSelection`=`TSDCanvasSelection`; `CRLCanvasImager`=`TSDImager`
  - **Items.** `CRLBoardItem`=`TSDDrawableInfo`; `CRLBoardItemLayout`=`TSDDrawableLayout`; `CRLBoardItemSelection`=`TSDDrawableSelection`; `CRLShapeItem`, `CRLShapeLayout`, `CRLShapeRep` = `TSDShapeInfo`, `TSDShapeLayout`, `TSDShapeRep`; `CRLGroupItem`, `CRLGroupLayout`, `CRLGroupRep` = `TSDGroupInfo`, `TSDGroupLayout`, `TSDGroupRep`; `CRLImageItem`=`TSDImageInfo`; `CRLMovieItem`=`TSDMovieInfo`; `CRLAudioLayout`, `CRLAudioRep` = `TSDAudioLayout`, `TSDAudioRep`; `CRLContainerInfo`=`TSDContainerInfo`
  - **Connectors.** `CRLConnectionLineItem`, `Layout`, `Rep`, `AbstractLayout`, `OrthogonalLayout` and `PathSource` each match `TSDConnectionLine…` exactly.
  - **Ink.** `CRLFreehandDrawingItem`, `Layout`, `Rep` and `ToolkitUIState` match `TSDFreehandDrawingInfo`, `Layout`, `Rep` and `ToolkitUIState`; `CRLBrushStroke`=`TSDBrushStroke`; `CRLCalligraphyStroke`=`TSDCalligraphyStroke`
  - **Text.** `CRLWPStorage`=`TSWPStorage`; `CRLWPLayout`=`TSWPLayout`; `CRLWPRep`=`TSWPRep`; `CRLWPShapeItem`, `Layout`, `Rep` = `TSWPShapeInfo`, `Layout`, `Rep`; `CRLWPColumn`=`TSWPColumn`; `CRLWPTypesetterTextSource`=`TSWPTypesetterTextSource`; `CRLWPSelection`=`TSWPSelection`
  - **Paths and styles.** `CRLBezierPathSource`, `CRLEditableBezierPathSource`, `CRLCalloutPathSource`, `CRLBezierNode`, `CRLBezierSubpath`, `CRLBasicShapeLibrary`, `CRLFill`, `CRLColorFill`, `CRLDropShadow` and `CRLCurvedShadow` all have TSD equivalents.
  - **Kit.** `CRLChangeEntry`, `CRLChangeGroup` and `CRLChangeRecord` = `TSKChangeEntry`, `TSKChangeGroup`, `TSKChangeRecord`; `CRLDocumentModelEnumerator`=`TSKDocumentModelEnumerator`; `CRLAnimatedGIFController`=`TSKAnimatedGIFController`; `CRLAVPlayerController`=`TSKAVPlayerController`
  - **GPU.** `CRLGLDataArrayBuffer`=`TSDGLDataArrayBuffer`; `CRLGPUDataBuffer`=`TSDGPUDataBuffer`

  — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform); [nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)
- These Freeform classes have no header in the read-only iWorkImport dump: `CRLInteractiveCanvasController`, `CRLCanvasEditor`, `CRLEditorController`, `CRLCommand`, `CRLCommandController`. But iWork's `TSDRep.h` declares `@property (nonatomic, readonly) TSDInteractiveCanvasController *interactiveCanvasController;`, so the iWork original exists — [TSDRep.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDRep.h)
- Freeform's binary contains these exact method names (selectors): `layoutClass`, `repClass`, `editorClass`, `repForLayout:`, `layoutForInfo:`, `layoutsForInfo:`, `repsForInfo:`, `invalidateLayout`, `validateLayouts`, `interactiveCanvasController`, `layoutController`, `editorController`, `canvasEditor`, `commandController`, `enqueueCommand:` and `infoGeometry` — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform). iWork declares the same ones: `layoutClass`, `repClass` and `editorClass` in [TSDDrawableInfo.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDDrawableInfo.h); `repForLayout:` in [TSDCanvas.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDCanvas.h); `layoutForInfo:`, `layoutsForInfo:` and `validateLayouts` in [TSDLayoutController.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDLayoutController.h)

**Pasteboard and serialization parallels**
- Freeform's pasteboard flavors are `com.apple.freeform.CRLNativeData` (chunked), `com.apple.freeform.CRLNativeMetadata`, `com.apple.freeform.TSUDescription`, `com.apple.freeform.CRLAsset.<id>`, `com.apple.freeform.pasteboardState.*` and `com.apple.freeform.stylepasteboard`, plus PNG/TIFF/PDF/text/RTF fallbacks — [libfreeform docs/FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md). iWork's are `com.apple.iWork.TSPNativeData`, `com.apple.iWork.TSPNativeMetadata` and `com.apple.iWork.pasteboardState.hasNativeDrawables` — [SVG2Keynote-lib](https://github.com/eth-siplab/SVG2Keynote-lib/blob/main/format_documentation/format_documentation.md)
- Each Freeform object is framed by a `CRLProto.ObjectInfo` protobuf with these fields: 1 persistence type, 2 minimum required version (repeated uint32), 3 child references (UUIDs), 4 asset references, 5 data directory, 6 object-option flags, 7 version for "good-enough fidelity", 8 version for "full fidelity", 9 persistence subtype — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md). iWork's `TSP.MessageInfo` has 1 `type`, 2 `version` (repeated uint32), 3 `length`, 4 `field_infos`, 5 `object_references`, 6 `data_references` — [obriensp Docs](https://github.com/obriensp/iWorkFileFormat/blob/master/Docs/index.md). Newer iWork adds 7 `base_message_index`, 8 `diff_merge_version`, 9 `diff_field_path`, 10 `fields_to_remove`, 11 `diff_read_version` — [psobot/keynote-parser protos](https://github.com/psobot/keynote-parser)

**Where Freeform departs: collaboration and persistence**
- iWork's 2018 iWorkImport includes an operation-transform family: `TSKCOOperationTransformer`, `TSKCOOperationTransformHistory` (+`Entry`), `TSKCOAbstractOperation`, `TSKCOIdPlacementAdd/Remove/Rearrange/Placement/BaseOperation`, `TSKCOReplaceOperation`, `TSKCOReplaceRangeOperation`, `TSKCOUpdateOperation`, `TSKCOUpdateRangeOperation` and `TSKCOUpdateIdOperation` — [nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)
- Freeform's main binary has no `OperationTransform`, `TSKCO` or `IdPlacement` tokens, and 190 strings mention Coherence or CRDT — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform). Freeform item payloads are Coherence CRDT documents (`crdt` magic plus encoding version 6 or 7) — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md); [freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)

**"CRL" and the team**
- The source tree names folders `CRLCanvas`, `CRLKit`, `CRLWP`, `CRLCommands`, `CRLApplication` and `CRLUtility` but never spells out "CRL". A scan for codename-like words found only PencilKit crayon-tool settings (`crayonToolColor`, `crayonToolOpacity`) and the Carlito font — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Freeform's CRDT value types use a "CR" prefix (`CRRegister`, `CRValue`, `CRAttributedString`) — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)
- Commentary only, not attribution: 9to5Mac's hands-on (2022-11-01) said Freeform combined things Apple had been "mastering over the years", including live collaboration in Keynote — [9to5Mac (search snippet)](https://9to5mac.com/2022/11/01/freeform-hands-on-with-apples-new-secret-weapon-video/). Tutorials note that connection lines behave the same in Keynote and Freeform — [MacMost (search snippet)](https://macmost.com/creating-connection-lines-in-keynote-and-freeform.html). A MacRumors forum hope that "it is being made by iWork team" is reader speculation — [MacRumors forum (search snippet)](https://forums.macrumors.com/threads/apple-previews-new-freeform-app-to-work-collaboratively.2346887/)

### Inferences
- **High confidence:** Freeform's engine is a fork of iWork's shared code. CRL is TSD (canvas and drawables) + TSWP (text) + parts of TSK (commands and change notifications) + TSA (application) under a new prefix. The TSU, geometry and accessibility frameworks are still shared, some pulled in as "submodules", which suggests a shared iWork repository.
- The renaming looks mostly mechanical:
  - "Drawable…Info" became "BoardItem"/"…Item".
  - Core TSD canvas classes gained a "CRLCanvas" prefix.
  - TSWP became CRLWP, and TSK classes became CRL.

  Leftovers such as `CRLDrawableZOrderArranger` and `TSDTestDrawableInfo` still use the old vocabulary.
- Freeform replaced iWork's persistence and collaboration stack: TSP archives with an OT-based TSKCO collaboration layer gave way to SQLite, Coherence CRDTs and CloudKit (see section 5). It kept iWork's ideas of per-object type tags, version vectors, object/asset reference lists, and feature-based "minimum required version" compatibility.
- Freeform did not have to invent pencil ink. iWork already had `TSDFreehandDrawingInfo`/`Layout`/`Rep` (a freehand drawing being a group of shapes) by 2018, the year iWork added Apple Pencil drawing (section 4).
- **Team:** an iWork bundle ID inside Freeform plus shared submodules suggest that Freeform was built by iWork's engineering organization, or in close partnership with it. That is not confirmed.
- **CRL:** unknown. One speculative hypothesis is a link to Coherence's "CR" type prefix; another is a pre-launch codename. Neither is supported.
- The `rOS` source folder probably refers to realityOS, i.e. visionOS (inference).

### Gaps
- I found no public class dump of Keynote's or Pages' editing classes (`TSDInteractiveCanvasController`, `TSDCanvasEditor`, `TSKCommandController`). A search for "TSDInteractiveCanvasController" returned nothing, so those pairs rest on Freeform names plus references in iWork headers.
- No credible public statement says which Apple team built Freeform. No Hacker News or Reddit thread on the Keynote/Freeform engine link turned up.
- The iWork comparison set is a 2018 read-only subset. Against a current Keynote binary the overlap would almost certainly be larger, but I could not measure it here.

## 3. How does iWork's Info → Layout → Rep architecture work (interactive canvas controller, editors, commands and undo, persistence)?

### Takeaway
iWork's own headers show the pattern:
- An **Info** is the persistent model object (a `TSPObject`). It owns geometry and a parent, and it names the classes that present and edit it: `layoutClass`, `repClass` and `editorClass`.
- A per-canvas **LayoutController** maps Infos to **Layouts** and runs invalidate-then-validate passes. Layouts compute geometry and track dependencies; for example, connection-line layouts follow their connected layouts.
- The **Canvas** creates one **Rep** per Layout (`repForLayout:`). Reps draw with Core Graphics into Core Animation layers and own the selection knobs.
- An **InteractiveCanvasController** sits on top for editing, with editors and undoable commands.

WWDC 2014 confirms the shared canvas controller and the platform-specific input handlers. Apple has never published a write-up of this pattern. It is reconstructed here from class dumps, proto dumps and one WWDC talk.

### Cited Findings
- **Info (model).** `TSDDrawableInfo : TSPObject <TSDChangeableInfo, TSKDocumentObject, TSKSearchable, TSKTransformableObject, TSSPropertySource>` has `geometry` (`TSDInfoGeometry`), `parentInfo`, `- (Class)layoutClass`, `- (Class)repClass`, `editorClass`, `initWithContext:geometry:` and `willBeAddedToDocumentRoot:context:` — [TSDDrawableInfo.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDDrawableInfo.h)
- **Text info.** `TSWPStorage : TSPObject <TSDContainerInfo, TSKSearchable, TSSStyleClient, TSSThemedObject, TSWPStorageParent, TSWPTextSource>` also declares `layoutClass`, `repClass`, `geometry` and `parentInfo` — [TSWPStorage.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSWPStorage.h)
- **Persisted geometry.**
  - `TSD.GeometryArchive` is `{position (TSP.Point)=1, size (TSP.Size)=2, flags=3, angle (float)=4}`.
  - `TSD.DrawableArchive` is `{geometry=1, parent=2, exterior_text_wrap=3, hyperlink_url=4, locked=5, comment=6, aspect_ratio_locked=7, accessibility_description=8}` in the 2013-era dump — [obriensp protos](https://github.com/obriensp/iWorkFileFormat). Keynote 14.4 adds `pencil_annotations=9`, `title=10`, `caption=11`, `title_hidden`, `caption_hidden` — [psobot/keynote-parser](https://github.com/psobot/keynote-parser)
  - Shapes need `flags` = 3, otherwise Keynote treats the object as a text box. `TSD::PathSourceArchive` holds one of six path-source types (Bézier, connection line, …) — [SVG2Keynote-lib](https://github.com/eth-siplab/SVG2Keynote-lib/blob/main/format_documentation/format_documentation.md)
- **Layout (geometry).** `TSDLayout : TSDAbstractLayout <TSDAttachmentLayout, TSKSearchTarget>` has `info`, `invalidate`, `invalidateFrame`, `invalidatePosition`, `invalidateSize`, `invalidateChildren`, `validate`, `layoutController`, `repClassOverride` and `parentWillChangeTo:` — [TSDLayout.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDLayout.h)
- **LayoutController.** Declares `layoutForInfo:`, `layoutForInfo:childOfLayout:`, `layoutsForInfo:`, `layoutsForInfos:`, `validatedLayoutForInfo:`, `invalidateLayout:`, `invalidateChildrenOfLayout:`, `invalidateLayoutForRecreation:`, `validateLayouts`, `validateLayoutsWithDependencies:` and `validateOrderedLayouts:` — [TSDLayoutController.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDLayoutController.h)
- **Canvas.** `TSDCanvas` has `documentRoot` (`TSKDocumentRoot`), `layoutController`, `repForLayout:`, `invalidateReps`, `invalidateLayers` and `invalidateVisibleBounds` — [TSDCanvas.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDCanvas.h)
- **Rep (drawing).** `TSDRep : NSObject <TSDMagicMoveMatching>` has `initWithLayout:canvas:`, `layout`, `canvas`, `interactiveCanvasController` (`TSDInteractiveCanvasController`), `parentRep`, `drawInContext:` (a `CGContext`), `didDrawInLayer:context:` and `invalidateKnobPositions` — [TSDRep.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDRep.h)
- **Connection lines, a dependency example.**
  - `TSDConnectionLineInfo : TSDShapeInfo` has `connectedFrom` and `connectedTo`, typed `TSDDrawableInfo` — [TSDConnectionLineInfo.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDConnectionLineInfo.h)
  - `TSDConnectionLineAbstractLayout : TSDShapeLayout` has `connectedFrom` and `connectedTo` typed `TSDLayout`, plus `invalidateConnections` and `invalidatePath` — [TSDConnectionLineAbstractLayout.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDConnectionLineAbstractLayout.h)
  - Archived form: `ConnectionLineArchive {super ShapeArchive=1; connected_from=2; connected_to=3}` as `TSP.Reference` — [obriensp](https://github.com/obriensp/iWorkFileFormat). Keynote 14.4 adds `connected_to_uuid=4` and `connected_from_uuid=5` (`TSP.UUID`) — [psobot/keynote-parser](https://github.com/psobot/keynote-parser)
- **Groups and freehand drawings.**
  - `GroupArchive {super DrawableArchive=1; repeated children=2}` — [obriensp](https://github.com/obriensp/iWorkFileFormat)
  - `TSDFreehandDrawingInfo : TSDGroupInfo` — [TSDFreehandDrawingInfo.h](https://github.com/nst/iOS-Runtime-Headers/blob/master/PrivateFrameworks/iWorkImport.framework/TSDFreehandDrawingInfo.h)
  - `FreehandDrawingArchive` extends `GroupArchive` at field 100 with `spacer_shape`, `opacity`, `animation` and `last_clamped_scale` — [psobot/keynote-parser](https://github.com/psobot/keynote-parser)
- **Commands and undo.**
  - `TSK.CommandArchive {undoRedoState=1; undoCollection=2}`, and each module has its own command protos (`TSDCommandArchives`, `TSWPCommandArchives`, `TSTCommandArchives`, `KNCommandArchives`, …) — [obriensp](https://github.com/obriensp/iWorkFileFormat)
  - Keynote 14.4's `CommandArchive` adds `shadowed_by_transform`, `shadowed_by_commit`, `remote`, `should_hold_until_group_commit` and `server_originated` — [psobot/keynote-parser](https://github.com/psobot/keynote-parser)
- **WWDC 2014 Session 233**, "Sharing code between iOS and OS X", given by Elizabeth Reid, "an engineer on the iWork Team":
  - "we have a shared Canvas Controller whose job it is is to actually control our shared Canvas Object"
  - "a shared rotation controller that does all of the… real math and state management". A "platform-specific gesture recognizer on iOS" handles Multi-Touch, and a "platform-specific mouse and keyboard handler on OS X" handles hot keys and clicks.
  - "We use Core Animation and Core Graphics to have the same rendering code in both places". The coordinate mismatch between platforms is fixed by overriding `isFlipped` on NSView.

  — [ASCIIwwdc transcript, WWDC 2014 #233](https://asciiwwdc.com/2014/sessions/233)
- **Freeform keeps this structure.**
  - Shared trackers such as `CRLCanvasRepRotateTracker`, `CRLCanvasKnobTracker` and `CRLConnectionLineKnobTracker`.
  - Mac-only event handlers (`CRLMacCanvasKnobDragEventHandler`, `CRLMacConnectionLineEndKnobDragEventHandler`, `CRLMacConnectionLineControlKnobDragEventHandler`), against `CRLKnobDragGestureRecognizer` for touch.
  - Editors: `CRLBoardItemEditor`, `CRLShapeEditor`, `CRLWPEditor`, `CRLWPStickyNoteEditor`.
  - A `CRLCommands` source folder (40 files) and `CRLTilingLayer`.
  - The full sticky-note set: `CRLWPStickyNoteItem` (+`ItemData`, +`ItemCRDTData`), `CRLWPStickyNoteLayout`, `CRLWPStickyNoteRep` and `CRLWPStickyNoteEditor`.

  — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Freeform also has a "native command system" that an automation project drove in an isolated lab copy. That project notes direct database writes "would bypass app model and merge behavior" — [drewocarr/freeform-mcp](https://github.com/drewocarr/freeform-mcp)

### Inferences
- **The update loop:**
  1. A model change on an Info is announced through change notifications (`TSDChangeableInfo`, TSK change records; Freeform has `CRLChangeRecord` and `CRLChangeGroup`).
  2. The LayoutController invalidates the affected layouts and their dependents, e.g. `invalidateConnections` on connector layouts.
  3. A validate pass recomputes geometry.
  4. The Canvas creates or updates Reps with `repForLayout:`.
  5. Reps redraw into CALayers, with tiling for large content.
  6. The InteractiveCanvasController manages selection, knobs and editors and turns gestures into Commands. Commands are undoable, and in iWork's collaboration they can be transformed against remote edits.
- This split is what let iWork share more than 75% of about 10,000 classes between iOS and OS X. Infos, layouts, reps and commands carry no platform code; only views, view controllers and input handlers are written per platform.
- **Design lesson for an iPad canvas on PaperKit:** keep four roles separate.
  - A persistent, sync-friendly model with stable IDs.
  - A layout layer for geometry and dependencies, such as connectors following their endpoints.
  - A drawing layer (rep or view).
  - A controller layer that turns input into undoable commands.

### Gaps
- I found no Apple documentation, blog post or talk that explains Info/Layout/Rep by name. Everything above comes from class and proto dumps plus WWDC 2014.
- The headers for `TSDInteractiveCanvasController`, `TSDEditorController` and `TSKCommandController` are not in the public iWorkImport dump, so their APIs are unknown from public sources.

## 4. How did the iWork team build for iPad (2010 launch, 2013 unified rewrite and IWA format, 2016 real-time collaboration)? Did any iWork leads speak publicly about it?

### Takeaway
- **2010.** iWork for iPad was announced with the iPad on 2010-01-27 as "the first desktop-class productivity suite designed specifically for Multi-Touch", at $9.99 per app. Phil Schiller demoed it.
- **2013.** On 2013-10-22 Apple shipped iWork redesigned and 64-bit for Mavericks and iOS 7, with "a new, unified file format" across Mac, iOS and iCloud.
- **2014.** An iWork engineer told WWDC 2014 that all the apps now compile "from a single code base": over a million lines and over 10,000 classes, more than 75% shared.
- **2016.** Real-time collaboration reached the native apps in September 2016 (beta), after iWork for iCloud had it in 2013. Proto and class dumps point to an operational-transformation design.

No iWork lead has described the internals publicly beyond that WWDC talk.

### Cited Findings
**2010–2012**
- Apple's press release of 2010-01-27 calls iWork for iPad "the first desktop-class productivity suite designed specifically for Multi-Touch". The three apps were "available separately through the App Store for $9.99 each" — [Apple Newsroom, "Apple Launches iPad"](https://www.apple.com/newsroom/2010/01/27Apple-Launches-iPad/)
- Phil Schiller, Apple's SVP of Worldwide Product Marketing, gave the hands-on demo, dragging slides around in multi-touch Keynote — [AppleInsider 2010-01-27 (via search result; page returned 403 when fetched)](https://appleinsider.com/articles/10/01/27/apple_unveils_new_multi_touch_version_of_iwork_created_for_ipad)
- iWork came to iPhone and iPod touch on 2011-05-31 — [Wikipedia: iWork](https://en.wikipedia.org/wiki/IWork); [Apple Newsroom 2011](https://www.apple.com/hk/en/newsroom/2011/05/31Apple-iWork-Now-Available-For-iPhone-iPod-touch-Users/)
- As of January 2012, Roger Rosner was described as the VP overseeing Pages, Keynote and Numbers for Mac who had recently "been heading up the iOS variants" — [9to5Mac 2012-01-17 (search snippet)](https://9to5mac.com/2012/01/17/apples-iwork-vp-roger-rosner-leading-development-of-digital-textbook-creation-tools/)

**2013 unified rewrite**
- Apple's press release of 2013-10-22 says:
  - "iWork introduces a new, unified file format, delivering perfect document fidelity across Mac, iOS and iCloud"
  - "All apps have been updated to 64-bit"
  - the apps were "completely redesigned to take full advantage of OS X Mavericks and iOS 7"
  - "the iWork for iCloud beta now includes support for real-time collaboration"
  - iWork became free with new devices

  Eddy Cue is quoted on "a new unified file format for iWork documents across all your devices" — [Apple Newsroom 2013](https://www.apple.com/newsroom/2013/10/23Apple-Introduces-Next-Generation-iWork-and-iLife-Apps-for-OS-X-and-iOS/)
- The 2013 versions were Keynote 6.0, Pages 5.0 and Numbers 3.0. The new Mac versions were criticized for dropped features (linked text boxes, mail merge, AppleScript integration, among others), and a few had been reintroduced by 2014-04-01 — [Wikipedia: iWork](https://en.wikipedia.org/wiki/IWork)
- The Mac versions were rewritten to match their iOS counterparts and the iWork for iCloud beta — [TidBITS 2013-11-21 (search snippet)](https://tidbits.com/2013/11/21/pages-keynote-and-numbers-receive-minor-updates/)
- The 2013 format, IWA, is Snappy-framed protobuf in an uncompressed `Index.zip`, split into components such as `Document.iwa` and `DocumentStylesheet.iwa`. Media lives in `Data/`; `Metadata/` holds `BuildVersionHistory.plist`, `DocumentIdentifier` and `Properties.plist`. obriensp suspects the per-component split is meant to limit sync problems by locking only one archive during a save — [obriensp/iWorkFileFormat Docs](https://github.com/obriensp/iWorkFileFormat/blob/master/Docs/index.md)

**WWDC 2014 Session 233 ("Sharing code between iOS and OS X")**
- Speaker: "My name is Elizabeth Reid and I'm an engineer on the iWork Team." A co-worker named Chris covered the Xcode setup — [ASCIIwwdc #233](https://asciiwwdc.com/2014/sessions/233)
- "So now we have all of our applications for iOS and OS X compiling from a single code base." "We have well over a million lines of code and over 10,000 unique classes." "…over 75 percent of them are shared between iOS and OS X". The team describes that share as deliberately "not nearly 100 percent" — [ASCIIwwdc #233](https://asciiwwdc.com/2014/sessions/233)
- Design rules from the talk:
  - Share the model ("We really wanted our files to be the same everywhere").
  - Keep views mostly platform-specific; avoid UIView/NSView "shimming".
  - Share controllers through a shared canvas controller, with platform input handlers feeding it.
  - Share rendering through Core Animation and Core Graphics.
  - Hide NSImage/UIImage behind an abstract image wrapper.
  - Convert non-sRGB content to sRGB "when the user inserted it into our documents".
  - Version files "based on the features in the document" rather than only by app version.
  - Make loading lazy and parallel, aimed mainly at multicore Macs.
  - Build setup: shared frameworks, a shared document interface over NSDocument (Mac) and UIDocument (iOS), and `.xcconfig` inheritance.

  — [ASCIIwwdc #233](https://asciiwwdc.com/2014/sessions/233)

**2016 real-time collaboration**
- Shown at Apple's event on 2016-09-07. The iOS apps shipped as version 3.0 on 2016-09-13. The Mac apps shipped as Pages 6.0, Numbers 4.0 and Keynote 7.0 with macOS Sierra on 2016-09-20. The feature was labeled beta — [MacRumors 2016-09-13](https://www.macrumors.com/2016/09/13/apple-iwork-real-time-collaboration-update/); [9to5Mac 2016-09-20](https://9to5mac.com/2016/09/20/apple-pages-keynote-numbers-mac-real-time-collaboration/); [TechCrunch 2016-09-07](https://techcrunch.com/2016/09/07/apple-takes-on-google-microsoft-with-iworks-real-time-collaboration/amp/) (search results)
- iWork for iCloud had real-time collaboration from late 2013, but it could not sync with the native apps before 2016 — [Wikipedia: iWork](https://en.wikipedia.org/wiki/IWork)
- Evidence of the technique:
  - In 2018, iWorkImport contained `TSKCOOperationTransformer`, `TSKCOOperationTransformHistory`, the `TSKCOIdPlacement{Add,Remove,Rearrange}Operation` classes and the `TSKCOUpdate`/`Replace(Range)` operations — [nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)
  - Keynote 14.4's `TSKArchives` declares `Operation`, `OperationStorage`, `OperationTransformer`, `TransformerEntry`, `CollaborationCommandHistory…`, `IdPlacementOperationArgs`, `Add/Remove/RearrangeIdOperationArgs`, `SelectionPathTransformerArchive`, `DocumentSupportCollaborationState` and `CollaborationDocumentSessionState`.
  - In the same dump, `CommandArchive` gains `remote` and `server_originated`, and `MessageInfo` gains diff and merge fields.

  — [psobot/keynote-parser](https://github.com/psobot/keynote-parser)

**Apple Pencil**
- Wikipedia's version-history citations include "Apple Pencil Support on iPad" (2018-03-27, iWork 8.0) and "Improved Apple Pencil Integration" (2019-03-28, iWork 9.0) — [Wikipedia: iWork](https://en.wikipedia.org/wiki/IWork). `TSDFreehandDrawingInfo`, `Layout` and `Rep` already exist in the 2018 iWorkImport dump — [nst](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)

**2026 context (the product-timeline researcher covers this in depth)**
- In January 2026, Keynote, Numbers and Pages 15.1 shipped as a single version across all Apple operating systems — [soundmacguy 2026-01-28 (search snippet)](https://soundmacguy.wordpress.com/2026/01/28/keynote-numbers-and-pages-15-1-now-unified-across-all-apple-operating-systems/). The apps went freemium alongside Apple Creator Studio — [TidBITS 2026-02-06 (search snippet)](https://tidbits.com/2026/02/06/pages-keynote-and-numbers-15-go-freemium/)

### Inferences
- The iPad-born codebase from 2010 became the foundation of the whole suite. The 2013 rewrite brought the iOS-first TS* engine to the Mac, which explains the dropped Mac features. Unifying the file format and the code were one project, with the Mac and iCloud sharing the iPad-era model.
- iWork's live collaboration looks like operational transformation with a server-ordered log of operations. Commands are transformed against remote ones (`shadowed_by_transform`, `server_originated`), and ordered collections such as z-order are edited through ID-placement operations. Freeform, by contrast, uses Coherence CRDTs (section 5). That change may be why Freeform forked the engine rather than reusing iWork's document layer unchanged.
- The "version by features in the document" rule from 2014 survives in Freeform's per-object minimum-required versions (section 5).

### Gaps
- I found no interview with iWork leads (Rosner or others) about building for iPad or about the 2013 rewrite. One search snippet cited an iLounge transcript of the 2010 event saying the iWork team had worked "for a year" on the iPad versions. The iLounge URL now serves unrelated content, so this is unverified.
- Apple has never stated which collaboration algorithm iWork uses. The OT conclusion rests on class and message names only.
- I did not retrieve Apple's own Newsroom post on the 2016 collaboration release.

## 5. What do reverse-engineering and DFIR sources say about Freeform's on-device storage and object model (item types, geometry, styles, connectors, groups, z-order, text, drawings)?

### Takeaway
On the Mac, Freeform keeps boards in a SQLite file, `boards.db`, next to an `Assets/` folder. Each board item is a row in `board_items` holding:
- the item's UUID, its parent's UUID and the board ID
- `item_type` and `sub_item_type`
- `common_data`, `specific_data` and `capsule_data`
- a `tombstoned` flag

Each data blob is a Coherence CRDT document: the `crdt` magic, encoding version 6 or 7, then a `Proto_Document` protobuf. Item types:

| Type | Item |
|---|---|
| 2 | Container: subtype 0 group, 1 table, 2 surface |
| 3 | Text-capable (WP) shape or text box |
| 4 | Connector |
| 5 | Image |
| 6 | Movie |
| 7 | File |
| 8 | URL |
| 9 | USDZ |
| 10 | Drawing container |
| 11 | Ink stroke |
| 12 | Sticky note |

Connectors store from/to item UUIDs. Paint order (z-order) is a CRDT ordered set, text is a `CRAttributedString`, and ink is stroke data derived from PencilKit. These structures closely mirror iWork's archives. I found no DFIR tool or blog coverage of Freeform.

### Cited Findings
**Location and access**
- One reader uses the default store `~/Library/Containers/com.apple.freeform/Data/Library/Freeform/Boards` and requires `boards.db` and `Assets` inside it — [freeform-to-drawio source (`freeform_to_drawio` package)](https://github.com/apendix123/freeform-to-drawio)
- This conflicts with the other reader's `~/Library/Group Containers/group.com.apple.freeform/Boards/boards.db`, measured on macOS 27. That reader names assets `Assets/<asset id>.<extension>`. It says the store is unencrypted on the Mac but sits in a protected container, so the reading app needs Full Disk Access — [arraypress/swift-apple-freeform (README + FreeformStore.swift)](https://github.com/arraypress/swift-apple-freeform)
- On iOS, app group containers have UUID folder names. Tools identify the owning app from `.com.apple.mobile_container_manager.metadata.plist` — [Elcomsoft blog, 2026-11 (search snippet)](https://blog.elcomsoft.com/2026/11/ios-forensic-toolkit-10-13-app-data-extraction-for-the-full-ios-26-range/)

**Tables and columns (from readers' SQL and from Freeform's own SQL strings)**
- Queries in the readers:
  - `SELECT board_identifier,data FROM boards WHERE tombstoned=0 …`
  - `SELECT item_uuid,parent_uuid,item_type,common_data,specific_data FROM board_items WHERE board_identifier=? AND tombstoned=0 …`

  — [freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)
  - `SELECT hex(board_identifier), data, last_activity_time, tombstoned FROM boards …`
  - `SELECT hex(item_uuid), hex(board_identifier), item_type, sub_item_type, specific_data, capsule_data FROM board_items …`
  - `… FROM asset_references r JOIN assets a ON a.asset_uuid = r.asset_uuid WHERE COALESCE(a.tombstone_date, 0) = 0 …` (columns `referrer_identifier`, `referrer_asset_name`, where 'image' is preferred over 'thumbnail', and `extension`)

  — [swift-apple-freeform](https://github.com/arraypress/swift-apple-freeform)
- Index-creation strings in Freeform's binary:
  - `board_items (parent_uuid)`, `(board_identifier)` and `(parent_uuid, board_identifier)`
  - `asset_references (referrer_identifier)` and `(asset_uuid)`
  - `command_history_asset_references (asset_uuid)`
  - `freehand_drawing_buckets (board_indentifier)` [sic]
  - `ckrecord_cache (zone_id)` and `purged_ckrecord_cache (zone_id)`

  Other SQL-style names in the binary: `boards_metadata`, `item_assets`, `command_history_items`, `ckzone_cache`, `zone_sync_data`, `crl_records`, `board_load_marks`, `board_open_marks`, `capsule_data`, `min_required_version`, `min_required_version_for_items`, `min_required_version_for_bucket`, `last_cloudkit_fetch_version`, `tombstone_date`, `ck_mergeable_record_value` — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Record encoding (Coherence)**
- Each item is a sync record: `crdt`, a version, then a protobuf. The trailing string table holds only short keys (`a`, `b`, …). Table cells live in the larger `capsule_data` record — [swift-apple-freeform](https://github.com/arraypress/swift-apple-freeform)
- `crdt` plus a little-endian uint32 encoding version, supported for **versions 6 and 7**, then a `Proto_Document` protobuf:
  - field 1: inline CRDT root
  - field 3: capsule root reference
  - field 4: capsule reference records
  - field 6: document-local constant tables of packed UUIDs, strings and data

  Composites have string keys. A `CRRegister` holds a timestamp and a tagged `CRValue`. The document studied Freeform **5.1 (656.40.9.0.2)** and Coherence on **macOS 27.2**, the same build inspected locally — [libfreeform docs/FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)
- Pasteboard objects carry named data regions: `objectData`, `commonCRDTData`, `specificCRDTData`, `capsuleData`, `alternateCommonCRDTData` and `alternateSpecificCRDTData`. A pasteboard root has persistence type 99, and its `objectData` is a binary plist with `id`, `isSmartCopyPaste` and an ordered `boardItems` UUID list — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)

**Item types**
- libfreeform's list: 2 group (subtype 0 or absent), 2/1 table, 2/2 surface container, 3 word-processing shape or text box, 4 connector, 5–9 image, movie, file, URL, USDZ, 10 freehand-drawing container, 11 freehand-drawing shape or stroke, 12 sticky note — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)
- freeform-to-drawio's code agrees: `KINDS = {2:'container',3:'shape',4:'connector',5:'image',6:'movie',7:'file',8:'url',9:'usdz',10:'drawing',11:'ink',12:'sticky'}` — [freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)
- The Swift reader partly conflicts. Its measured list reads "2 shape, 2/1 table, 3 text box, 4 connector, 5 picture or file, 8 link, 12 sticky note" — [swift-apple-freeform](https://github.com/arraypress/swift-apple-freeform)
- Freeform's binary has `CRLBoardItemType`, `CRLCanvasItemType`, `CRLBoardItemFactory`, `CRLBoardItemParentAffinity`, `CRLShapeItemParentAffinity`, `CRLWPStickyNoteItem` and `CRLWPStickyNoteItemCRDTData` — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Geometry, paths and styles**
- Common CRDT data holds identity, parent affinity and shadow state. Geometry covers position, size, validity and flips. Rotation is archived in clockwise degrees, which the decoder turns into negative radians.
- Bézier paths are native command records with endpoint-relative Float16 cubic controls. Parametric and callout shapes keep their native controls.
- Fills are color fills. Colors keep their RGB, CMYK or monochrome model. Strokes keep cap, join, line end, and smart or PencilKit brush settings, with dashes stored as multiples of stroke width.

— [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)

**Connectors**
- freeform-to-drawio reads endpoints from a connector's specific CRDT data: `if typ==4:item['connection']={'from':get(sp,'b'),'to':get(sp,'c')}` — [freeform-to-drawio source](https://github.com/apendix123/freeform-to-drawio). Its own draw.io output does not attach connectors to IDs or reroute them — [freeform-to-drawio README](https://github.com/apendix123/freeform-to-drawio)
- "Attachments are UUID registers plus inherited shape geometry and path state". Free endpoints, routing, line ends and flips come from the same structures — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)
- Native connectors "stay attached" when shapes move, and objects are found by persistent UUID. This was tested on Freeform 5.0 (656.1.2), macOS 27.0 (26A428), and the page was inspected 2026-10-09 — [freeform-mcp](https://github.com/drewocarr/freeform-mcp)
- Freeform's binary has connector magnet and knob classes: `CRLConnectionLineMagnet`, `CRLConnectionLineMagnetData`, `CRLConnectionLineMagnetInfo`, `CRLConnectionLineKnob`, `CRLConnectionLineControlKnob`, `CRLCanvasConnectionKnobConnectionActionTemplate` and `CRLConnectionLineKnobTracker` — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform). The 2018 iWork dump has no "Magnet" classes; its only connection classes are `TSDConnectionLine{Info, Layout, AbstractLayout, OrthogonalLayout, PathSource, Rep}` — [nst iWorkImport dump](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)

**Groups and z-order**
- Groups expose ordered child references. Table children carry a `tableAnchor` — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md). Rows store `parent_uuid` — [freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)
- "Paint order comes from a native ordered set". freeform-to-drawio's decoder parses that ordered set (insertions, sequence, per-key timestamps, persistent tombstones) and keeps group traversal in native paint order — [freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)
- Freeform's binary includes `CRLDrawableZOrderArranger` — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform). The iWork dump has `TPDrawablesZOrder` and `TSKCOIdPlacementRearrangeOperation` — [nst](https://github.com/nst/iOS-Runtime-Headers/tree/master/PrivateFrameworks/iWorkImport.framework)

**Text, tables, media and ink**
- **Text** is `CRAttributedString`, with content and instructional (placeholder) text kept apart and UTF-16 attribute ranges. The text inset is a scalar — [libfreeform](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md). freeform-to-drawio handles per-run text colors and opacity — [freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)
- **Tables** use `capsuleData` with ordered row and column dictionaries and a sparse cell dictionary keyed `ROWUUID/COLUMNUUID` — [libfreeform](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)
- **Media** descriptors use asset identifiers, not item UUIDs. "Premium" assets may have no embedded bytes. USDZ items carry placement matrices and orientation quaternions — [libfreeform](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)
- **Ink.** A drawing container (10) holds stroke items (11). Each stroke combines a shape path with `CRLProto_PKStrokePathData` delta channels and a mask. On the pasteboard, `com.apple.drawing` carries flattened PencilKit data starting with the `wrd` marker. Its channels are position, time, size, pressure, opacity, azimuth, altitude and so on, and erased strokes keep substrokes with mask polygons — [libfreeform](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md). The database has a `freehand_drawing_buckets` table — [Local inspection](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

**Versioning**
- The minimum required version is 2.4 for the root, 4.2 for tables and 4.4 for premium images. `FreeformCompatibility` takes the maximum across the object tree — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform/blob/main/docs/FORMAT.md)

**Automation surface**
- AppleScript/JXA showed "No useful board object model discovered". The Shortcuts actions are Create, Delete, Open and Rename Board, plus Add Files to Board. Direct database writes are "Not recommended; would bypass app model and merge behavior" — [freeform-mcp](https://github.com/drewocarr/freeform-mcp)

**DFIR coverage**
- Searches turned up no iLEAPP, mac_apt or blog write-up of Freeform artifacts — [searches 2026-12-12; e.g., LEAPPs overview](https://leapps.org/)
- One examiner's guide lists Freeform among the iCloud categories that become end-to-end encrypted under Advanced Data Protection — [Elite Digital Forensics (search snippet; secondary)](https://elitedigitalforensics.com/icloud-forensics/)

### Inferences
- `boards.db` is a local store of per-item CRDT documents synced through CloudKit (`ckrecord_cache`, `ckzone_cache`, `zone_sync_data`). Because each item is its own CRDT document, concurrent edits merge per item.
- The database columns `common_data`, `specific_data` and `capsule_data` correspond to the pasteboard regions `commonCRDTData`, `specificCRDTData` and `capsuleData`. One object serialization serves both storage and copy/paste, the same idea as iWork's `TSPNativeData`.
- **Mapping to iWork** (strong structural parallels, inferred):
  - type 3 WP shape ↔ `TSWPShapeInfo`
  - type 4 connector with from/to UUIDs ↔ `ConnectionLineArchive` `connected_from`/`connected_to`, plus the `*_uuid` fields in Keynote 14.4
  - type 2 container with ordered children ↔ `GroupArchive.children`
  - types 10/11 drawing container and strokes ↔ `TSDFreehandDrawingInfo : TSDGroupInfo`
  - geometry (position, size, flips, angle) ↔ `GeometryArchive`
- **Z-order.** iWork orders children by their position in an array of references, edited by OT "IdPlacement" rearrange operations. Freeform uses a CRDT ordered set with timestamps and tombstones, which suits concurrent reordering without a server.
- **Magnets.** The `CRLConnectionLineMagnet*` classes suggest connector ends snap to named attachment points on a shape (magnets). Whether the stored attachment records a magnet in addition to the target UUID is not shown by the reverse-engineering sources.

### Gaps
- The two store paths (sandbox container vs. group container) were not resolved. I did not open the user's own containers, to avoid privacy prompts and personal data. Possibly the store moved between macOS versions.
- I found no DFIR documentation (iLEAPP, mac_apt, APOLLO or blogs) for Freeform on iOS 16+ or macOS 13+. I did not check the tools' module lists directly.
- What the CRDT keys mean, beyond connector `b`/`c` and the fields libfreeform names, is not public. Neither is how magnets are encoded or what `command_history_items` and `freehand_drawing_buckets` hold exactly.
- No source describes how Freeform maps `item_type` values to classes at runtime, beyond the class names found in the binary.
