# Gap fill: public and local evidence about the iPadOS/iOS Freeform binary itself

Researched 2026-12-12 (current releases: iOS/iPadOS/macOS 27.2). This note only covers evidence that is new beyond `local_build_forensics.md` and `pencil_input_rendering.md`.

**Sources used:**
- Published per-release Mach-O diffs in [blacktop/ipsw-diffs](https://github.com/blacktop/ipsw-diffs). They are generated from **iPhone** IPSWs: the index names iPhone17,1, then iPhone18,1 from 26.0. I read them with a summarizing fetch tool, so long diff pages were read only in part.
- Entitlement dumps in [ChiChou/entdb-data](https://github.com/ChiChou/entdb-data) and the [newosxbook.com database](https://newosxbook.com/ent.php).
- Apple Support pages and Apple Community threads.
- Read-only local inspection of:
  - the Freeform stubs in the iOS 26.5 (23F77) and iOS 27.2 (24B8117) Simulator runtimes;
  - the iPadOS 27.0.1 (24A446, iPad16,8) device-support symbol files.
  Tools: `plutil`, `strings`, `grep`, `find`.

**Labels:**
- **Observed** = stated in, or directly visible in, the cited source.
- **Inferred** = my interpretation.
- Every item carries its OS build.

Nothing downloaded was executed. No files were changed except this note and scratch files under the session scratchpad.

## 1. What do public firmware diffs and entitlement databases show about the iOS Freeform binary: linked libraries (PaperKit, PencilKit, Coherence), entitlements, and symbols per release?

### Takeaway
Both kinds of source cover it.

- **Location.** The iOS Freeform executable sits at `/private/var/staged_system_apps/Freeform.app/Freeform` in every build checked (iOS 16.2 → 27.3). It is a staged system app, like Notes and Journal.
- **What ipsw-diffs shows.** The per-binary diffs name iOS-only classes (`CRLiOSCanvasViewController`, `CRLSceneDelegate`, `CRLUISplitViewController`, `CRLiOSDocumentModeFreehandDrawing` …) and an `iOS/Views` source folder with `_i`-suffixed files. They also show adoption of the iPadOS 26 windowing, menu-bar and Liquid Glass APIs.
- **PaperKit.** iOS 27.0 beta 1 newly imports PaperKit symbols (`FreehandWritingToolsController`, which brings Writing Tools to handwriting), so iOS Freeform uses PaperKit by 27. Which release first linked PaperKit remains unresolved.
- **Entitlements** grew from 34 keys (16.2) to 66 (27.3). `com.apple.PencilKit.allowsSnapToShape` first appears in 17.0.3.

### Cited Findings

**Where the binary lives (observed)**
- **iOS 27.3 (24C65):** entdb's path list has:
  - `/private/var/staged_system_apps/Freeform.app/Freeform`;
  - `…/Extensions/USDRendererExtension.appex`, `…/PlugIns/FreeformSharingExtension.appex` and `…/PlugIns/FreeformWidgetKitExtension.appex`.
  - Notes (`MobileNotes.app`) and Journal sit in the same `staged_system_apps` folder. — [entdb-data iOS 27.3 paths.txt](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/27.3_24C65/paths.txt)
- **Same staged path in every entitlement file read:**
  - iOS 16.2 (20C65) — [entdb 16.2](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/16.2_20C65/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
  - iOS 17.0.3 (21A360) — [entdb 17.0.3](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/17.0.3_21A360/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
  - iOS 18.0.1 (22A3370) — [entdb 18.0.1](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/18.0.1_22A3370/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
  - iOS 27.3 — [entdb 27.3](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/27.3_24C65/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
- **ipsw-diffs uses the same path** in the 17.5.1→18.0b1, 18.5→26.0b1, 26.5→27.0b1 and 27.0→27.2b1 diffs (links below).
- **newosxbook (iOS 18):** its executable list includes "Freeform" and "FreeformWidgetKitExtension". The loaded set is iOS 18 (1,836 executables). On fetch, the page showed a "temporarily down… for renovations" notice dated 02/16/25. — [newosxbook ent.php](https://newosxbook.com/ent.php)
- **entdb-data coverage:** iOS 2.0.2 through 27.3 (99 version folders, including 16.2_20C65, 17.0.3_21A360, 18.0.1_22A3370, 26.0.1_23A355, 27.0.1_24A446 and 27.3_24C65). Each folder has `paths.txt`, `meta.json` and `bin/` XML files mirroring the filesystem. — [entdb-data iOS folder](https://github.com/ChiChou/entdb-data/tree/main/iOS)

**ipsw-diffs coverage and layout (observed)**
- **Which diffs exist:** iOS pairs from 12.5.7 to 27.3 beta. There is no 16.1→16.2 diff and no 16.x→17.x diff.
- **Major-version crossings:**
  - `17_5_1_21F90__vs_18_0_22A5282m`
  - `18_5_22F76__vs_26_0_23A5260n`
  - `26_5_23F77_vs_27_0_24A5355q`
  - — [ipsw-diffs README](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/README.md)
- **Layout of each folder:**
  - Older folders keep one `MACHOS/<basename>.md` per binary.
  - Newer folders mirror the filesystem: `MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md`.
  - Newer folders also add `Entitlements.md` (1.47 MB), `Sandbox.md` (7 MB), `LOCALIZATIONS/` and `FILES/`.
  - — [API listing 26.5→27.0b1](https://api.github.com/repos/blacktop/ipsw-diffs/contents/iOS/26_5_23F77_vs_27_0_24A5355q); [API listing 18.5→26.0b1](https://api.github.com/repos/blacktop/ipsw-diffs/contents/iOS/18_5_22F76__vs_26_0_23A5260n)
- **Linked-library display:** the linked-dylib block is a unified diff. Unchanged dylibs appear only as context lines near a change, so an absent line means "unchanged", not "not linked". — [26.5→27.0b1 Freeform diff](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Size and version of the iOS binary per release (observed, ipsw-diffs; version = Mach-O version string as printed)**

| iOS build | Version string | Functions | Symbols | CStrings | `__TEXT.__text` |
|---|---|---|---|---|---|
| 17.5.1 (21F90) | 367.22.0.0.0 | 87,125 | 5,540 | n/a | 0x1095994 (≈17.4 MB) |
| 18.0 b1 (22A5282m) | 408.1.2.0.0 | 73,486 | 5,895 | n/a | 0x104d14c (≈17.1 MB) |
| 18.5 (22F76) | 419.122.1.0.0 | 85,254 | 6,326 | 51,615 | 0x110a748 (≈17.9 MB) |
| 26.0 b1 (23A5260n) | 620.0.0.502.1 | 89,221 | 6,704 | 53,187 | 0x1328b60 (≈20.1 MB) |
| 26.5 (23F77) | 630.120.3.0.0 | 98,454 | 7,542 | 52,331 | — |
| 27.0 b1 (24A5355q) | 646.0.0.202.4 | 90,718 | 7,812 | 52,314 | — |
| 27.0 (24A437) | 656.2.1.0.0 | 91,618 | 7,834 | 48,751 | — |
| 27.2 b1 (24B5084k) | 656.40.5.0.0 | 91,633 | 7,833 | 48,755 | — |

Sources: [17.5.1→18.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/17_5_1_21F90__vs_18_0_22A5282m/MACHOS/Freeform.md); [18.5→26.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_5_22F76__vs_26_0_23A5260n/MACHOS/Freeform.md); [26.5→27.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md); [27.0→27.2b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/27_0_24A437_vs_27_2_24B5084k/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Linked-library changes per release (observed, ipsw-diffs)**
- **17.5.1 → 18.0 b1:**
  - Added (17): CoreTransferable, TipKit, `_AppIntents_UIKit`, Calculate, CalculateUI, CoreHandwriting, FeedbackCore, ImageGenerationUI, ManagedConfiguration, PrintKitUI, ShareSheet, UIFoundation, plus the Swift overlays MetalKit, Observation, RegexBuilder, Spatial and VideoToolbox.
  - Removed: TipsNext, `UIKit.framework` (`UIKitCore` remained), BiomePubSub, and the Swift overlays CoreGraphics, CoreML, HomeKit and Vision.
  - Coherence is listed in both versions, unchanged.
  - — [diff](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/17_5_1_21F90__vs_18_0_22A5282m/MACHOS/Freeform.md)
- **18.5 → 26.0 b1:**
  - Added: `/System/Library/Frameworks/UIKit.framework/UIKit`, `/usr/lib/usd/libusd_ms.dylib`, Swift AppleArchive/CallKit/MLCompute/MapKit and `_DarwinFoundation1–3`.
  - Removed: `PrivateFrameworks/UIKitCore.framework/UIKitCore` and several small Swift overlays.
  - No PaperKit, PencilKit or Coherence line changed. `_Coherence_CloudKit_Private` is still linked.
  - — [diff](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_5_22F76__vs_26_0_23A5260n/MACHOS/Freeform.md)
- **26.5 → 27.0 b1:**
  - Added: AppRemoteAssets, CoreUI, Swift Synchronization, and embedded `@rpath` frameworks AppContentHub, AppImageGenerationModel, AppImageGenerationUI, AppsGenUI, TSContentLanguage, TSFeatureFlags, TSFundamentals, TSGeometry.
  - Removed: Swift CoreMedia, MapKit and VideoToolbox, and `@rpath` TSImageGeneration and TSMediaLibrary.
  - Context lines show still-linked: Coherence, CoreRE, DocumentCamera, FeatureFlags, GraphicsServices, AppSubscriptions, AppAnalytics, AppleAccount, AppleMediaServices, AXRuntime, `_AppIntents_UIKit`, AppsGen, TSAccessibility, TSUtility, `libusd_ms`.
  - No PaperKit or PencilKit dylib line appears in any hunk.
  - — [diff](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **27.0 → 27.2 b1:** CoreUI was removed again. Coherence, CoreRE, DocumentCamera and the TS* frameworks are unchanged. — [diff](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/27_0_24A437_vs_27_2_24B5084k/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**PaperKit, PencilKit and Coherence symbols on iOS (observed, ipsw-diffs)**
- **iOS 27.0 b1, new PaperKit imports:** `PaperKit.FreehandWritingToolsController` (metadata, `show()`, `selectedStrokeIds`) and its `Delegate` protocol requirements `setStrokesHidden(_:strokeIds:)` and `replaceStrokes(with: [PKStroke] …)`. — [26.5→27.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **iOS 27.0 b1, new PencilKit Swift imports:**
  - The setter for `PKCanvasView.tool`. PKCanvasView is an iOS-only class.
  - `PKLassoTool()`, plus `PKLassoTool`/`PKEraserTool`/`PKInkingTool` conformances to `PKTool`.
  - `PKInkingTool(_:color:width:azimuth:)`.
  - `PKStroke.id`, `PKToolPickerCustomItem.Configuration` and `RecognitionStrokeProvider.indexableContent`.
  - — [same diff](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **iOS 26.0 b1, new PencilKit/UIKit imports:**
  - `PKInkTypeReed`.
  - `PKPencilSqueezeInteractionWillShowPaletteViewNotification`.
  - `PKResponderState.toolPickerVisibility`.
  - `PKToolPickerInkingItem(type:color:width:…)`.
  - The `_PKDataDetectorInteraction` class.
  - PencilKit Swift types `RecognitionController`, `StrokeAnimationController`, `CanvasDataDetectorInteraction`, `RecognitionStrokeProvider` and `RecognitionSearchController`.
  - UIKit classes `UICanvasFeedbackGenerator` and `UIWritingToolsCoordinator`.
  - Coherence types `CROrderedDictionary` and `CapsuleMergeableDelta`.
  - — [18.5→26.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_5_22F76__vs_26_0_23A5260n/MACHOS/Freeform.md)

**iOS-only class, method and file names (observed, ipsw-diffs)**
- **Present in iOS 18.5, removed in 26.0 b1:**
  - Source paths `/Library/Caches/com.apple.xbs/Sources/Freeform/Source/iOS/Views/CRLScenesListUI_i.swift` and `…/Source/iOS/Views/CRLScenesViewController_i.swift`.
  - Classes and protocols: `CRLScenesViewController_i`, `CRLiOSShapeLibraryViewControllerDelegate`, `CRLiOSFreehandDrawingItemsSearchTarget` (an ObjC `.m` file), `CRLFreehandDrawingSnapToShapeHelper`, `CRLFreehandDrawingStraightenHelper`.
  - Methods: `-[CRLiOSDocumentModeFreehandDrawing p_windowScene]`, `-[CRLFreehandDrawingPKSelectionManager p_windowScene]`, `-[CRLFreehandDrawingPKSelectionManager p_dismissEditMenuIfNecessary]`, `-[CRLiOSFreehandDrawingSearchReference compare:]`, `-[CRLFreehandDrawingToolFillAndLegacyStroke shapeGestureDetectedOnShapeDrawingTimerHelper:]`, `-[CRLFreehandDrawingRep p_setupMathPaperAndDataRecognition]`.
  - Source file `CRLMathCalculationController.swift`.
  - — [18.5→26.0b1, part 2](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_5_22F76__vs_26_0_23A5260n/MACHOS/Freeform.md)
- **Added in iOS 26.0 b1:**
  - **Swift classes:** `CRLSceneDelegate`, `CRLUISplitViewController` (UISplitViewController metaclass newly referenced), `CRLScenesViewController_iv`, `CRLOBWelcomeController` (OnBoardingKit `OBWelcomeController`), `CRLiOSShapeLibraryCanvasPopoverController`, `CRLiOSFreehandDrawingStrokeAnimator`, `CRLiOSFreehandDrawingItemsSearchTarget` (now Swift), `CRLFreehandDrawingIntelligenceProvider`, `CRLWPSystemWritingToolsCoordinator`, `CRLTouchTransparentUIView`, `HUDView`, `CRLFolderViewControllerDiffableDataSource`, `CRLSurfaceEditor`.
  - **iOS canvas VC:** `-[CRLiOSCanvasViewController feedbackGenerator]`.
  - **Windowing and scenes:** `windowScene:didUpdateEffectiveGeometry:`, `preferredWindowingControlStyleForScene:`, `configureWindowScene(_:hidingSplitViewController:)`, `didAppearInWindowScene:`, `p_sceneDidActivate:`/`p_sceneWillDeactivate:`, `setUpMetalLayerForNewScene()`, `UISceneDidActivateNotification`/`UISceneWillDeactivateNotification`, `UISceneWindowingControlStyle`.
  - **Menu and design:** `isEnhancedMainMenuEnabled` and `_UIEnhancedMainMenuEnabled`, `_UISolariumEnabled`, `UIKit._Glass`, `crl_setGlassBackground`, `UIMenuHelp`/`UIMenuText`.
  - **Shortcut-style action selectors:** `freeformHelpShortcut:`, `whatsNewShortcut:`.
  - **Pencil:** `p_handleSqueezePaletteViewWillShowNotification:`, `_reedToolAzimuth`, `reedInkType`, `setAzimuth:forToolType:`, `pencilKitResponderState`, `setPencilKitCanvasViewController(_:)`, `_setShouldAlwaysShowAutoRefineControls:`, `crlaxShouldOfferSnapToShapeFromShapeItem:`.
  - **Rendering:** `provideImageRendererOfMinimumSize:sixChannelBlending:transparentBlending:inBlock:`.
  - **Hover and drag:** `p_updateRepsBeingHoveredAtCurrentDragPoint`, `SwiftUI.AutomaticHoverEffect`.
  - — [18.5→26.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/18_5_22F76__vs_26_0_23A5260n/MACHOS/Freeform.md)
- **Added in iOS 27.0 b1:**
  - `_CKFreeformFolderShareType` (folders).
  - Swift UIKit initializers `UIMenu`/`UIKeyCommand`/`UICommand`/`UIAction` with `title:subtitle:image:…`.
  - AppContentHub `TSCOKeyboardMonitor`, which replaces the removed `TSMediaLibraryUI.TSMLKeyboardMonitor`.
  - AppsGenUI `RemoteLLMUsageQAMenuProvider` (UIMenu-based).
  - — [26.5→27.0b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/26_5_23F77_vs_27_0_24A5355q/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)
- **Changed in iOS 27.2 b1:**
  - Added: `setWantsVisibleKeyboardForWritingTools:`, `p_dismissMiniFormatterForLassoSelection`.
  - Removed: `p_dismissMiniFormatterForLassoSelectionForRep:`.
  - — [27.0→27.2b1](https://raw.githubusercontent.com/blacktop/ipsw-diffs/main/iOS/27_0_24A437_vs_27_2_24B5084k/MACHOS/filesystem/private/var/staged_system_apps/Freeform.app/Freeform.md)

**Entitlements timeline (observed, entdb-data)**
- **iOS 16.2 (20C65), 34 keys:**
  - Sandbox and platform keys.
  - CloudKit with containers `com.apple.freeform` and `iCloud.com.apple.freeform`, plus KVS.
  - `com.apple.private.cloudkit.realTimeOperations` and `com.apple.private.copresence`.
  - TCC allow for Camera, Microphone and Liverpool.
  - Mach lookups `com.apple.SharePlay.GroupSessionService`, `com.apple.CloudSharing.SPIHelper-iOS` and LinkPresentation.
  - `com.apple.private.hid.client.event-dispatch.internal`.
  - `com.apple.frontboard.launchapplications`/`debugapplications` and `com.apple.springboard.opensensitiveurl`.
  - No app group and no PencilKit key.
  - — [entdb 16.2](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/16.2_20C65/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
- **iOS 17.0.3 (21A360), 47 keys.** New since 16.2:
  - **`com.apple.PencilKit.allowsSnapToShape`**.
  - `com.apple.freeform.USD-renderer-remote-UI-entitlement` and `com.apple.runningboard.freeform.USD-renderer-remote-UI`.
  - App group `group.com.apple.freeform`.
  - `com.apple.private.appshortcuts-allow-omit-appname` and `com.apple.private.shortcuts.IntentsAvailableDuringBuddy`.
  - `com.apple.excludes-extensions` and `com.apple.security.octagon`.
  - — [entdb 17.0.3](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/17.0.3_21A360/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
- **iOS 18.0.1 (22A3370), 50 keys.**
  - Adds `com.apple.private.biome.read-write` (Discoverability.Signals/Usage), `com.apple.PerfPowerServices.data-donation`, `com.apple.private.cloudkit.setEnvironment`, `com.apple.private.swc.system-app` and an empty `associated-domains`.
  - Still no `handwritingd` key and no keychain groups.
  - — [entdb 18.0.1](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/18.0.1_22A3370/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
- **iOS 27.3 (24C65), 66 keys.** New by 27.3:
  - **`com.apple.handwritingd.allowBackgroundRecognition`**.
  - `com.apple.developer.declared-age-range`.
  - iCloud container `com.apple.creator-studio.app-data`, plus `icloud-extended-share-access` (InProcessShareOwnerParticipantInfo).
  - App group `group.com.apple.creatorstudio`.
  - `keychain-access-groups`, including `…com.apple.appsubscriptions.shared`.
  - TCC Photos.
  - `com.apple.linkd.registry`.
  - `com.apple.telephonyutilities.callservicesd` (access-call-capabilities/providers).
  - Feedback, CDP, `os_eligibility` and `fairplay-client` keys.
  - 14 global Mach lookups, including `com.apple.synapse.DocumentWorkflowsService`.
  - — [entdb 27.3](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/27.3_24C65/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)

### Inferences
- **PaperKit on iOS: when it arrived (inferred).**
  - iOS 27.0 b1 imports PaperKit Swift symbols. A two-level-namespace import requires a PaperKit load command, so PaperKit is linked in 27.0 b1.
  - No PaperKit add line appears in the 26.5→27.0b1 hunks, and the 18.5→26.0b1 diff's complete "added" list has none either.
  - So PaperKit was most likely first linked during 26.x (after 26.0 b1, by 26.5). This rests on reading the diff hunks and is not confirmed.
- **What PaperKit is used for on iOS (inferred).** The only PaperKit API visible is `FreehandWritingToolsController`, which applies Writing Tools to handwritten strokes. Nothing suggests `PaperMarkupViewController` as the canvas. On iPad, as on Mac, Freeform uses PaperKit for narrow features, not as its canvas.
- **PencilKit on iOS (inferred from imports).** iOS Freeform drives PencilKit's own iOS UI pieces:
  - a `PKCanvasView` (live ink surface; `setPencilKitCanvasViewController(_:)`);
  - `PKToolPicker` (through `PKResponderState.toolPickerVisibility` and `PKToolPickerInkingItem`);
  - the squeeze palette (reacting to PencilKit's palette notification rather than owning a `UIPencilInteraction`);
  - recognition (snap, straighten and math moved from Freeform's own helpers to PencilKit's `RecognitionController` in 26.0).
  This supports the earlier hypothesis: a PencilKit-backed live surface, handed off to Freeform's own CRL model.
- **Pencil Pro and haptics (inferred).** `UICanvasFeedbackGenerator` plus a `feedbackGenerator` accessor on `CRLiOSCanvasViewController` (26.0 b1) means the iOS canvas controller owns a canvas haptics generator. That is the API for Pencil Pro alignment and snap haptics. Exactly which events fire haptics is not visible.
- **iPadOS 26 windowing and menu bar (inferred).** These are the iPadOS 26 window and menu-bar adoption APIs:
  - `preferredWindowingControlStyleForScene:`, `windowScene:didUpdateEffectiveGeometry:` and `UISceneWindowingControlStyle`;
  - `isEnhancedMainMenuEnabled`;
  - help-menu-style selectors (`freeformHelpShortcut:`, `whatsNewShortcut:`).
  Freeform adopted them in 26.0 b1. Combined with `CRLSceneDelegate`, `CRLUISplitViewController` and "Open in New Window", the iPad app is a multi-scene UIKit app with a split-view sidebar. `_UISolariumEnabled`/`_Glass`/`crl_setGlassBackground` are Liquid Glass switches; "Solarium" is the widely reported codename.
- **Platform suffixes (inferred).** `_i` = iOS-only (18.5: `CRLScenesViewController_i`), joining `_m` (Mac) and `_mi` (Mac+iOS). `_iv` (26.0 b1: `CRLScenesViewController_iv`) probably means iOS+visionOS.
- **Repository layout changed (inferred).** The 18.5 build path is `Sources/Freeform/Source/iOS/Views/…`. The macOS 27.2 path is `Sources/Freeform/src/freeform/Source/…` (prior note). The repo was reorganized, apparently when the `app-content-hub`/`app-gen` submodules arrived (iOS 27 added those embedded frameworks).
- **One build train (inferred).** iOS 27.2 b1 Freeform is version 656.40.5; macOS Freeform 5.1 is CFBundleVersion 656.40.9.0.2 (prior note). iOS 26.0 b1 `__text` is ≈20.1 MB; the Mac 27.2 arm64e slice is ≈20.7 MB (prior note).
- **UIKit line churn is a linking artifact (inferred).** `UIKit.framework` was dropped in 18.0 b1 and re-added in 26.0 b1 as `UIKitCore` was dropped. UIKit is an umbrella that re-exports UIKitCore, so this has no behavioural meaning.
- **Entitlements that matter for iPad.**
  - Snap-to-shape is gated by a private PencilKit entitlement that Freeform gained with iPadOS 17 (when Apple announced snap to shape).
  - Background handwriting recognition (handwriting search) needs `com.apple.handwritingd.allowBackgroundRecognition`, added after 18.0.1.
  - No entitlement relates to multi-window or PaperKit.

### Gaps
- **No iOS Info.plist** (UIApplicationSceneManifest, `UIApplicationSupportsMultipleScenes`, document types, `UIRequiresFullScreen`, minimum OS) was found in any public source read. ipsw-diffs' `FILES/` and `LOCALIZATIONS/` folders and `Sandbox.md`/`Entitlements.md` (1.3–7 MB) were not read for size reasons.
- **Partial reads.** Each per-binary diff was read only in part (the first 100k characters; plus a second chunk for 18.5→26.0b1). Symbol lists here are samples, not complete inventories.
- **Missing releases.** No 16.x→17.x diff exists, so iOS 17-era changes (hover, snap to shape) can't be traced symbol by symbol. The diffs between 26.0 b1 and 26.5 that could pin PaperKit's first link were not read.
- **iPhone IPSWs only.** All diffs come from iPhone IPSWs, and entdb's device per version was not checked (`meta.json` not read). That the iPad IPSW carries the identical binary is inferred, not verified.
- **Not observed:** `UIPencilInteraction`, `UIPointerInteraction`, `UIHoverGestureRecognizer` and `UIScribbleInteraction` did not appear in the parts read. Their use on iOS remains unverified.

## 2. Are there publicly posted, symbolicated iPadOS/iOS Freeform crash logs that name iOS-only classes?

### Takeaway
None were found. Apple Community has many Freeform-on-iPad crash threads (iPadOS 16.5 through 26.2), but no fetchable page exposed a backtrace. Searches for `CRLiOS` and for Freeform crash reports with `CRL` frames returned nothing relevant.

### Cited Findings
- **iPadOS 26 crash threads** (titles via search):
  - "Freeform app crashes frequently after iPadOS 26 update" — [thread 256137215](https://discussions.apple.com/thread/256137215)
  - "Freeform is crashing very frequently in iPadOS 26" — [thread 256219264](https://discussions.apple.com/thread/256219264). The search summary says it was an iPad (10th gen) on iPadOS 26.2, crashing every 2–5 minutes with slow reloads.
  - "iPad Freeform app crashing, overheating, and battery drain" — [thread 256164331](https://discussions.apple.com/thread/256164331)
  - "Freeform closes and loses data after iPadOS update" — [thread 256256683](https://discussions.apple.com/thread/256256683)
- **Older threads:**
  - "Freeform crashes every 2-3 minutes" — [thread 254926450](https://discussions-jp-prz.apple.com/thread/254926450)
  - "Why is Freeform crashing on my iPad every time?" — [thread 254774729](https://discussions-jp-prz.apple.com/thread/254774729)
  - A thread where a user mentions a Freeform entry in Analytics Data (via search summary) — [thread 255209436](https://discussions-jp-prz.apple.com/thread/255209436)
- **Fetch failures:** `discussions.apple.com/thread/256137215` returned a 301 redirect to support.apple.com, and its `-cn-prz` mirror returned HTTP 502. — [thread 256137215](https://discussions.apple.com/thread/256137215)
- **Empty searches:** a search for `"CRLiOS" Freeform` returned only unrelated "Freeform" products (Craft CMS, Oracle). — [search result example](https://docs.solspace.com/craft/freeform/)
- **Apple's guidance on crash reports:** Apple's developer forums ask for `.ips` files and recommend symbolicating crash reports before posting them. — [Posting a Crash Report](https://developer.apple.com/forums/thread/688669)

### Inferences
- Users rarely post full `.ips` files for Apple's own apps on Apple Community. When they do, app frames in Apple's stripped app binaries usually appear as `Freeform + offset` unless symbolicated with symbols the public lacks. This explains why public crash text is unlikely to reveal iOS class names. ObjC exception reasons (for example "unrecognized selector") would be the exception.
- The 26.x crash and "loses data" reports line up in time with the large 18.5→26.0 rewrite seen in Q1: scene and windowing changes, recognition moved to PencilKit, functions +4.7% (85,254 → 89,221) and `__text` +12% (≈17.9 → ≈20.1 MB). A causal link is not established.

### Gaps
- No backtrace text could be read. Threads redirect when fetched; Reddit and GitHub searches turned up no Freeform crash logs.

## 3. What do the iOS Simulator runtimes' Freeform localization stubs reveal about iPad-only UI (Pencil, Stage Manager and windows, keyboard shortcuts, pointer, menus)?

### Takeaway
Almost nothing is iPad-specific. Freeform's iOS string tables are platform-neutral:
- only 6 keys carry a platform suffix;
- there are no strings about Stage Manager, pointer, keyboard shortcuts, the menu bar, Split View/Slide Over or external displays;
- "Open in New Window" is the only window string.

The Pencil UI text lives in the Settings bundle (Apple Pencil → Select and Scroll, plus a Spatial Accessory twin). It is unchanged from iOS 26.5 to 27.2. The WidgetKit extension's strings are entirely about Freeform settings.

### Cited Findings
- **Platform-suffixed keys (iOS 27.2, 24B8117):** `ADD_LINK_INSERT_MENU_ITEM_IOS/_MACOS/_ROS` ("Add Link"), `FOLLOW_ALONG_TITLE_IOS/_MACOS` ("Follow Along") and `EXPORT_PDF_ROS_SHARE_SHEET`. These are the only six across all en_GB tables. — [Local: iOS 27.2 sim Freeform.app/en_GB.lproj](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/)
- **Keyword counts (iOS 27.2, all en_GB tables):**
  - 0 matches: "Stage Manager", "pointer", "shortcut", "Split View", "Slide Over", "external display", "menu bar", "Command-".
  - "Open in New Window" ×1.
  - "trackpad" ×1, only in a drawing intro that is new in 27.2 ("Add sketches and handwritten notes using a trackpad or mouse."). It most likely belongs to the Mac's new drawing feature (inferred).
  - "hover" ×1, only in a Mac Follow Along hint.
  - "squeeze", "barrel" and "keyboard" match only shape-library keywords.
  - Menu names: "More Menu", "Show Menu", "Pop-Up Menu", "Debug Menu".
  - — [same location](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/)
- **New keys 26.5 → 27.2:** Localizable gained 274 keys. Most are about Folders, including a requirement that boards in folders need OS 27 on iPhone, iPad, Mac or Apple Vision Pro. Others cover Dark Mode in per-device variants ("…on your iPad", "…on your iPhone", "…on your Mac"), "Add a drawing to this board", the Mac trackpad-drawing intro, and "Curved Windows" (visionOS). — [Local: iOS 26.5 sim](file:///Library/Developer/CoreSimulator/Volumes/iOS_23F77/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2026.5.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/); [Local: iOS 27.2 sim](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/)
- **Settings pane (iOS 27.2):** `FreeformSettings.bundle/SettingsStrings.strings` lists:
  - the "Apple Pencil" group with "Select and Scroll" and its description;
  - "Spatial Accessory" (the same select/scroll option for a spatial stylus);
  - Alignment Guides (Center/Edge/Spacing), Snap to Grid, and Math Results (Insert/Suggest/Off);
  - Share Analytics and Reset Identifier, both worded as covering "Freeform and the other apps in Apple Creator Studio";
  - Apple Creator Studio terms.
  - The key set is identical in 26.5 and 27.2 (no additions or removals).
  - — [Local: iOS 27.2 FreeformSettings.bundle](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/PreferenceBundles/FreeformSettings.bundle/en_GB.lproj/SettingsStrings.strings)
- **Settings search manifest:** `PreferenceManifests/FreeformSettingsSearch.bundle` holds only lproj folders in the iOS 27.2 sim. — [Local](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/PreferenceManifests/FreeformSettingsSearch.bundle/)
- **Sharing extension (iOS 27.2):** its strings include a VoiceOver-style hint to press Control-Option-Space to change the board selection. Control-Option is the Mac VoiceOver modifier, so this is Mac wording carried in the iOS bundle. — [Local: SharingExtension.strings](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/)

### Inferences
- iPad keyboard-shortcut titles, menu-bar items, pointer effects and Stage Manager behaviour do not come from Freeform-specific iPad strings. They most likely come from UIKit system strings (standard edit and window commands) plus Freeform's shared command and undo strings, used identically on Mac and iPad. The binary evidence (Q1: `UIKeyCommand`/`UIMenu` Swift initializers in 27.0 b1; `isEnhancedMainMenuEnabled` in 26.0 b1) supports a shared-command model where the same commands populate the Mac menu bar, the iPadOS menu bar and the Command-key overlay.
- Pencil behaviour on iPad is configured in Settings (Select and Scroll), not in the app's own tables. The parallel "Spatial Accessory" option shows Freeform treats each stylus-like input class with the same explicit mode switch.

### Gaps
- The stubs hold no Info.plist and no nib/storyboard, so scene configuration, `UIKeyCommand` sets and pointer-interaction setup can't be read from them.

## 4. What does Apple's current Freeform guide for iPad say about Stage Manager, multiple windows, keyboard shortcuts, pointer/trackpad, Pencil settings and zoom limits?

### Takeaway
The URL `support.apple.com/guide/freeform-ipad` does not exist (404 on 2026-12-12). Apple documents iPad Freeform as chapters of the iPad User Guide, and `support.apple.com/guide/freeform` is the Mac guide.

The iPadOS 27 keyboard page gives five example shortcuts plus "hold Globe or Command" to see more. It says nothing about the menu bar, trackpad, pointer, Stage Manager, multiple windows, external displays or zoom limits. Pencil settings are documented as Settings > Apps > Freeform > Select and Scroll. Zoom is pinch plus a percentage control, with no stated minimum or maximum.

### Cited Findings
- **The `freeform-ipad` guide URL is missing:** `https://support.apple.com/guide/freeform-ipad/welcome/ipados` returned HTTP 404. — [URL tried](https://support.apple.com/guide/freeform-ipad/welcome/ipados)
- **Search found no standalone iPad Freeform guide.** It found iPad User Guide Freeform chapters (create a board, change settings, draw or handwrite, position items) and the Mac Freeform guide at `/guide/freeform`. — [Freeform guide (Mac)](https://support.apple.com/guide/freeform); [iPad guide: Change Freeform settings](https://support.apple.com/guide/ipad/change-freeform-settings-ipadcb84e16e/ipados)
- **Keyboard shortcuts (iPad User Guide; links point to iPadOS 27):**
  - Command-N (new board), Shift-Command-D (duplicate board), Tab (move between items), Shift-Command-B (send to back), Option-Command-G (group).
  - Hold Globe or Command to see more.
  - The page does not mention the menu bar, trackpad, pointer, Stage Manager, windows, external displays or zoom.
  - — [iPad User Guide: Use keyboard shortcuts](https://support.apple.com/guide/ipad/use-keyboard-shortcuts-ipad6ff38700/ipados)
- **Zoom:** an iPad User Guide Freeform page says to pinch to zoom and to tap the current percentage at the lower left for precise zoom. No minimum or maximum is stated. This came via a search summary; the result set included the iPadOS 17 "Create a Freeform board" page, and the exact page was not verified. — [iPad User Guide (17.0) Create a Freeform board](https://support.apple.com/en-lk/guide/ipad/create-a-freeform-board-ipade453ddaa/17.0/ipados)
- **Zoom to Fit Content:** search confirms it only for the Mac guide (View > Zoom). — [Freeform Mac guide page](https://support.apple.com/guide/freeform/frfm000074a4e/mac)
- **Stage Manager:** no Freeform-specific Apple page was found. 2022 press only notes that iPadOS 16.2 shipped Freeform alongside Stage Manager's external-display support. — [Engadget 2022](https://www.engadget.com/ipad-os-16-2-freeform-stage-manager-updates-180721608.html); [9to5Mac 2022](https://9to5mac.com/2022/10/25/ipados-16-2-beta-freeform-stage-manager/)
- **Already documented in the earlier note (iPadOS 27 guide pages)**, from `pencil_input_rendering.md`:
  - Select and Scroll lives under Settings > Apps > Freeform. — [Position items](https://support.apple.com/guide/ipad/position-items-on-a-board-ipad0b4f22b0/ipados)
  - View Options moves into the More menu "in smaller windows". — [Change Freeform settings](https://support.apple.com/guide/ipad/change-freeform-settings-ipadcb84e16e/ipados)

### Inferences
- Apple's iPad documentation treats windowing, pointer and menu-bar behaviour as system features, not Freeform features. The only Freeform-specific windowing statement is the window-size-dependent toolbar (View Options moving into More). The binary (Q1) shows iPadOS 26 windowing adoption that the guide doesn't describe.

### Gaps
- Stage Manager, multiple-window workflow ("Open in New Window"), external displays, trackpad/pointer gestures, iPadOS 26/27 menu-bar contents and zoom limits are undocumented by Apple for iPad Freeform as far as I found. A hands-on check on an iPad would settle the zoom range and menu-bar contents.

## 5. Other public or local evidence of how the iPad app is built: App Intents, the WidgetKit extension, and iPadOS framework hooks

### Takeaway
- **App Intents.** The iOS bundle ships a large App Intents surface: board actions (19 distinct action titles appear in just the A–I part of the alphabetized table), App Shortcuts phrases, and an `nlu.appintents` table in 27.2.
- **WidgetKit extension.** Present since iOS 18. Its strings are entirely about Freeform **settings** (Select and Scroll, Snap to Grid, guides, Math Results), not board widgets.
- **New local finding: iPadOS frameworks special-case Freeform.** 40 iPadOS 27.0.1 shared-cache binaries contain `com.apple.freeform`:
  - PencilKit has a Freeform-specific switch for its six-channel ink renderer, next to "Snap to Shape".
  - UIKitCore names Freeform beside its keyboard-focus code.
  - PaperKit has no Freeform-specific strings at all.

### Cited Findings
- **App Shortcuts phrases (iOS 27.2 stub):** 18 phrase variants for creating a board (for example "Make new canvas", "Start a new board in ${applicationName}"), plus "Open ${target} in ${applicationName}". — [Local: iOS 27.2 sim AppShortcuts.strings](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/AppShortcuts.strings)
- **Intent titles (iOS 27.2 stub, `CRLAppIntents.strings`):**
  - Adding content: Add Files / Link / Photos / Shape / Sticky Note / Text to Board.
  - Layout and formatting: Align and Distribute Board Items, Change Fill Colour, Change Font Size, Change Font Style.
  - Board management: Create (New Freeform) Board, Favourite/Unfavourite Board, Get Board ID, Get Board Download Status, accept a shared board invitation, plus parameters for renaming boards and showing or hiding the dot grid.
  - Two developer-style intents ("Export a board to a local .freeform file", "Import a sideloaded board").
  - `nlu.appintents` is present in 27.2 (not in the 26.5 table set, per the earlier note).
  - — [Local: iOS 27.2 sim CRLAppIntents.strings](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/)
- **App Intents-related entitlements:**
  - `com.apple.private.appshortcuts-allow-omit-appname` and `com.apple.private.shortcuts.IntentsAvailableDuringBuddy` (since iOS 17.0.3).
  - `com.apple.linkd.registry` (by 27.3).
  - — [entdb 17.0.3](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/17.0.3_21A360/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml); [entdb 27.3](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/27.3_24C65/bin/private/var/staged_system_apps/Freeform.app/Freeform.xml)
- **WidgetKit extension:**
  - `FreeformWidgetKitExtension` is listed among iOS 18 executables — [newosxbook](https://newosxbook.com/ent.php) — and in the iOS 27.3 path list — [entdb 27.3 paths.txt](https://raw.githubusercontent.com/ChiChou/entdb-data/main/iOS/27.3_24C65/paths.txt).
  - Its iOS 26.5 and 27.2 Localizable tables both have 80 keys. All concern settings:
    - "Open Freeform Setting" and its description, which says it opens the specified Freeform setting in Settings;
    - on/off actions for Select and Scroll ("Turns Apple Pencil Select and Scroll on or off for all Freeform boards."), Snap to Grid, and Center/Edge/Spacing guides;
    - a Math Results insert/suggest/off action;
    - Share Analytics and Reset Identifier;
    - descriptions saying each setting is located in Settings > Apps > Freeform.
  - Its InfoPlist copyright line reads 2024.
  - — [Local: iOS 27.2 widget extension](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/PlugIns/FreeformWidgetKitExtension.appex/en_GB.lproj/); [Local: iOS 26.5 widget extension](file:///Library/Developer/CoreSimulator/Volumes/iOS_23F77/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2026.5.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/PlugIns/FreeformWidgetKitExtension.appex/en_GB.lproj/)
- **iPadOS 27.0.1 framework hooks (local, 24A446):**
  - **Method:** `find -L` plus a per-file `grep -aF`. A plain `grep -r` returned zero even for Notes' bundle ID, so it was discarded. As a sanity check, NotesShared contains `com.apple.mobilenotes`.
  - **40 binaries contain `com.apple.freeform`**, including: PencilKit, UIKitCore, SpringBoard, CloudKit, CoreFoundation, CoreSpotlight, LinkPresentation, CopresenceCore, ConversationKit, AppSubscriptions, PhotosUIPrivate, WorkflowKit, VoiceShortcutClient, MMCS, Preferences/SettingsHost, ScreenTime settings UIs, and iWorkImport's embedded `TSUtility` and `AppEditIn`.
  - **iPadOS 27.0.1 PaperKit** has zero case-insensitive "freeform" strings.
  - — [Local: iPadOS 27.0.1 device-support Symbols](file:///Users/azzam-dev/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/)
- **Neighbouring strings (local, iPadOS 27.0.1).** Neighbourhood in the cstring table is suggestive only.
  - **PencilKit:** `com.apple.freeform` sits next to "Snap to Shape" and PaperKit/Markup identifiers. PencilKit also holds:
    - a `PKSixChannelDisableSnapshottingInFreeform` key, alongside `PKSixChannelDisableSnapshotting` and `PKSixChannelRendersTransparent`;
    - a tile-renderer log format with sixChannel, EDR and transparent flags;
    - `SixChannelComposite`/`SixChannelCompositeFilter`, `_sixChannelInk` and `internalSettings.drawing.disableSixChannelBlendInPaper`.
    - — [Local: PencilKit](file:///Users/azzam-dev/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/Frameworks/PencilKit.framework/PencilKit)
  - **UIKitCore:** `com.apple.freeform` sits beside `_UIKeyboardStateManager` delegate-teardown strings. — [Local: UIKitCore](file:///Users/azzam-dev/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore)
  - **SpringBoard:** in a list of system app IDs (com.apple.compass, com.apple.measure, com.apple.Photo-Booth).
  - **CloudKit:** "freeform" and `com.apple.freeform.folder` next to other share-type names (`photos_sharing`).
  - **PhotosUIPrivate:** in a list with Pages, Music and Notes.
  - — [Local: device-support Symbols](file:///Users/azzam-dev/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/)
- **Earlier WWDC findings with an iPad angle** (from `pencil_input_rendering.md`):
  - WWDC23 10193 used a Freeform "New Board" Spotlight shortcut. — [WWDC23 10193](https://developer.apple.com/videos/play/wwdc2023/10193/?time=261)
  - WWDC24 10176 used "create a new Freeform board" as its App Intents example. — [WWDC24 10176](https://developer.apple.com/videos/play/wwdc2024/10176/?time=483)
  - WWDC26 259 demoed sketching in Freeform on an iPad. — [WWDC26 259](https://developer.apple.com/videos/play/wwdc2026/259/?time=947)

### Inferences
- **Six-channel rendering (inferred).** This resolves the earlier gap about `CRLSixChannelTilingLayer`. "Six channel" is PencilKit's ink-compositing render mode, used when PencilKit renders ink tiles (with EDR and transparent variants). Freeform's six-channel tiling layer and its 26.0 renderer-pool call (`…sixChannelBlending:transparentBlending:…`) consume PencilKit's tile renderer. PencilKit has a dedicated Freeform switch for snapshotting in that mode. Freeform's ink tiles are therefore drawn by PencilKit's renderer on iPad too.
- **Freeform is a privileged PencilKit client (inferred).** Snap-to-shape is gated per app: PencilKit holds a Freeform reference near "Snap to Shape", and the app has the private `com.apple.PencilKit.allowsSnapToShape` entitlement. PaperKit has no Freeform-specific code, which fits the Q1 finding that PaperKit plays a small role in Freeform on iPad.
- **UIKit keyboard special case (inferred).** UIKit's special case for Freeform sits beside keyboard state-management code, so it is probably a text-input or focus workaround for Freeform's custom canvas text editing (the CRLWP engine is not a UITextView). The exact behaviour is unknown.
- **WidgetKit extension role (inferred).** It seems to provide settings controls or App Intents (Control Center/Shortcuts/Siri toggles for Freeform's Settings options), not Home Screen board widgets. Controls arrived in iOS 18, matching the extension's appearance in iOS 18 and its 2024 copyright. On iPad, this means Select and Scroll (the Pencil mode) can be toggled system-wide without opening Freeform.

### Gaps
- **Caution on UIKitCore pointer strings:** UIKitCore's "Freeform Pointer"/`freeformPointerSettings` most likely name UIKit's free-moving pointer style, not the app. They are not counted as evidence.
- **Why each framework references Freeform is unknown.** Only neighbouring strings were read; no disassembly was done.
- **Widget gallery unverified:** whether the WidgetKit extension also offers board widgets was not checked against a running iPad's widget gallery.
