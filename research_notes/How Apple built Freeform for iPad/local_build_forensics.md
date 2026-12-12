# Local build forensics: how Freeform (iPad/iOS and Mac) is built in code

Method note (applies to every "Local:" source below): read-only inspection on this Mac (host macOS 27.2.1, build 26B131; Xcode 27.2, build 27B52) with `otool`, `lipo`, `strings`, `nm`-free parsing of `otool -ov` output, `dyld_info` (`-imports`, `-exports`, `-linked_dylibs`, `-swift_protocols`, `-all_dyld_cache`), `xcrun swift-demangle`, `plutil`, `codesign`. Two small helper parsers were written to the session scratchpad (`/private/tmp/claude-501/s/462396032985/scratchpad/scripts/objc_parse.py` and `swift_types.py`; the second walks `__TEXT,__swift5_types` and resolves each Swift type descriptor's name and parent module). "Cited Findings" = directly observed; "Inferences" = my interpretation. Unless stated otherwise, "the Mac binary" means the arm64e slice of `/System/Applications/Freeform.app/Contents/MacOS/Freeform`.

## 1. Is an iOS/iPadOS Freeform.app binary available on this Mac, and how does the iOS build differ from the Mac build?

### Takeaway
No. Every iOS copy of Freeform.app on this Mac (three Simulator runtimes) is a localization-only stub: `.strings`/`.stringsdict` files in empty framework and extension folders, with no executable and no Info.plist. Device-support caches hold only shared-cache frameworks (Coherence, PaperKit, PencilKit), not apps. The stubs still show that the iOS 27.2 bundle embeds exactly the same 11 frameworks as macOS 27.2 Freeform, adds a WidgetKit extension, and uses byte-for-byte the same string tables as the Mac build.

### Cited Findings
- **Binaries and versions examined:**
  - **macOS Freeform 5.1**, CFBundleVersion 656.40.9.0.2. Info.plist reports DTPlatformBuild 26B109, DTSDKName `macosx27.2.internal`, DTXcode 2700 and LSMinimumSystemVersion 27.2. LC_BUILD_VERSION is platform macOS, minos 27.2, sdk 27.2. [Local: plutil/otool -l on Freeform.app](file:///System/Applications/Freeform.app/Contents/Info.plist)
  - **File size:** the executable is a universal Mach-O of 57,324,032 bytes with two slices: `arm64e` (28,916,208 B) and a second slice that `lipo` calls `arm64e.x1` and reports as "unknown arm64 cpusubtype" (28,389,888 B). The "24 MB" figure from earlier in the conversation does not match this file. [Local: lipo -detailed_info](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
  - **iOS Simulator runtimes:** iOS 26.5 (23F77), iOS 27.2 (24B8117) and iOS 27.2 (24B91016s, an iPhone19-4-specific runtime). The 27.2 runtimes are cryptex-mounted under `/private/var/run/com.apple.security.cryptexd/mnt/...`; the mount suffix is random per boot. [Local: xcrun simctl list runtimes -j](file:///Library/Developer/CoreSimulator/Volumes/iOS_23F77/)
  - **Device-support symbol caches:** `iPad16,8 27.0.1 (24A446)` and `iPhone13,2 27.2.1 (24B156)`. Each contains only `arm64e/Symbols/System` and `/usr`; there is no `Applications` folder. [Local: ~/Library/Developer/Xcode/iOS DeviceSupport](file:///~/Library/Developer/Xcode/iOS%20DeviceSupport/)
- **Simulator stubs have no code.** `Applications/Freeform.app` exists in all three runtimes, but non-lproj top-level contents are only `Extensions`, `Frameworks` and `PlugIns`.
  - iOS 27.2: 2,418 files (1,960 `.strings` + 458 `.stringsdict`), 35 MB, 56 lproj folders.
  - iOS 26.5: 1,839 files, 27 MB, 54 lproj folders.
  - Every embedded `.framework` and `.appex` folder holds only localizations. [Local: ls/find on iOS 27.2 sim Freeform.app](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/)
- **Embedded frameworks in iOS 27.2 match macOS 27.2.** Both list: AppContentHub, AppImageGenerationModel, AppImageGenerationUI, AppsGen, AppsGenUI, TSAccessibility, TSContentLanguage, TSFeatureFlags, TSFundamentals, TSGeometry, TSUtility. [Local: iOS 27.2 sim bundle](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/Frameworks/); [Local: macOS bundle](file:///System/Applications/Freeform.app/Contents/Frameworks/)
- **Embedded frameworks in iOS 26.5 were different:** AppsGen, TSAccessibility, TSImageGeneration, TSMediaLibrary, TSUtility. [Local: iOS 26.5 sim bundle](file:///Library/Developer/CoreSimulator/Volumes/iOS_23F77/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2026.5.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/)
- **Extensions:**
  - iOS (26.5 and 27.2): `PlugIns/FreeformSharingExtension.appex`, `PlugIns/FreeformWidgetKitExtension.appex` and `Extensions/USDRendererExtension.appex`.
  - macOS: the same minus the WidgetKit extension. [Local: iOS 27.2 sim bundle](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/PlugIns/); [Local: macOS bundle](file:///System/Applications/Freeform.app/Contents/PlugIns/)
  - macOS extension details: the sharing extension uses extension point `com.apple.share-services` and links TSUtility, Coherence and ImagePlayground. `USDRendererExtension` uses the ExtensionKit point `com.apple.freeform.USD-renderer-remote-UI` and links RealityKit, RealityFoundation, CoreRE, Metal, SwiftUI and Coherence, so 3D/USDZ rendering runs out of process. [Local: plutil/otool -L on appex](file:///System/Applications/Freeform.app/Contents/Extensions/USDRendererExtension.appex/)
- **Identical string tables across platforms.** iOS 27.2 en_GB `.strings` files compared with the en_GB locale of the Mac `.loctable` files:
  - UndoStrings: 139 keys on both.
  - CRLAppIntents: 259 keys on both.
  - TSUtility: 245 keys on both.
  - Localizable: iOS 2,164 vs Mac 2,244. The 80 extra Mac keys equal the 80 entries of iOS `Localizable.stringsdict`, which the Mac loctable merges in.
  - CRLAccessibility: 35 vs 64. The 29 extra equal iOS `CRLAccessibility.stringsdict`.
  - There are zero iOS-only keys. The Mac also ships `CRLMacMainMenu.loctable` (280 keys) and AppKit nibs such as `CRLMacSidebarViewController.nib`. [Local: plutil on sim .strings vs Mac .loctable](file:///System/Applications/Freeform.app/Contents/Resources/)
- **The shared tables mix every platform's phrasing:**
  - iOS: "Double tap to show drawing and handwriting tools.", "Entered Quick Select mode. Double tap an object to add to selection.", "To select or deselect an object, tap it…"
  - Mac: "Click to draw straight lines…", "hover over their name, then click…"
  - visionOS: "Tap with your right ring finger to select.", "Use Apple Vision Pro to create or edit Spatial Groups."
  - Features: "Handwritten math", "Math Results", "Straighten", "Scan Documents", "Open in New Window", "Image Playground". [Local: iOS 27.2 sim Localizable.strings](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/)
- **iOS-only Info.plist hints (from the iOS `InfoPlist.strings`):**
  - Usage strings for Camera, Microphone ("add recorded video with audio"), Photos and Contacts.
  - `NSRegulatoryPrivacyDisclosure*` texts.
  - `UIApplicationShortcutItemTitle` = "New Board", which means a Home Screen quick action.
  - The Mac Info.plist has no microphone usage key. [Local: iOS 27.2 sim InfoPlist.strings](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/InfoPlist.strings); [Local: macOS Info.plist](file:///System/Applications/Freeform.app/Contents/Info.plist)
- **iOS string tables grew from 26.5 to 27.2:**
  - Localizable: 2,015 → 2,164.
  - UndoStrings: 133 → 139.
  - CRLAppIntents: 192 → 259.
  - New 27.2 tables include `SpatialFreeform.strings` (Spatial Groups for Vision Pro), `AppContentHub.strings` and `nlu.appintents`. [Local: iOS 26.5 vs 27.2 sim lproj](file:///Library/Developer/CoreSimulator/Volumes/iOS_23F77/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2026.5.simruntime/Contents/Resources/RuntimeRoot/Applications/Freeform.app/en_GB.lproj/)
- **Freeform system files in the iOS 27.2 sim runtime:**
  - `PreferenceBundles/FreeformSettings.bundle` (localizations only in the sim).
  - `PreferenceManifests/FreeformSettingsSearch.bundle`.
  - `OnBoardingBundles/com.apple.onboarding.freeform.bundle/Freeform.plist`, with SupportedPlatforms iOS, macOS and xrOS.
  - A RunningBoard lifecycle policy for `com.apple.freeform.USD-renderer-remote-UI` that grants GPU access. [Local: iOS 27.2 sim System/Library](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/)
- **Freeform's first release and minimum version.** Freeform launched for iOS 16.2, iPadOS 16.2 and macOS Ventura 13.1 ([Apple Newsroom, Dec 2022](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)). A search summary of the App Store listing says it requires iOS 16.2 or later ([App Store](https://apps.apple.com/app/freeform/id6443742539)). The macOS 27.2 system copy, by contrast, declares minimum 27.2 ([Local: Info.plist](file:///System/Applications/Freeform.app/Contents/Info.plist)).

### Inferences
- Simulator runtimes appear to ship removable system apps like Freeform only as localization stubs, probably so system UI can find their strings (Settings search, App Intents/Siri phrases). The real iOS executable would have to come from a device or an IPSW, and neither is on this Mac.
- The iOS and Mac builds come from one source tree. Evidence: identical localization sources, the identical 27.2 embedded-framework set, and identical undo and intent tables. The differences are platform UI layers and extensions (WidgetKit on iOS; nibs and a main-menu loctable on Mac).
- iOS 26.5 → 27.2 shows framework refactoring: TSImageGeneration/TSMediaLibrary were replaced by AppImageGeneration*/AppContentHub, and TSGeometry/TSFundamentals/TSContentLanguage/TSFeatureFlags/AppsGenUI were added. Code is being split out into shared "app-content-hub" and "app-gen" modules (see question 6).

### Gaps
- No iOS/iPadOS Freeform executable, Info.plist (UIApplicationSceneManifest, UIRequiresFullScreen, document types, minimum iOS) or entitlements could be examined. iOS-only linkage (UIKit, WidgetKit, VisionKit and so on) is therefore unverified.
- The meaning of the `arm64e.x1` slice was not determined.

## 2. Which iPad-specific classes exist, and what is shared CRL core? (published class dumps included)

### Takeaway
No published iOS class dump of Freeform turned up. The Mac binary, though, contains remnants of an iOS layer named `CRLiOS*`/`CRLIos*` that mirrors its 200+ `CRLMac*` classes. Pencil input is abstracted in the shared core: `CRLTouch` carries altitude, azimuth, roll angle, force, input type and a predicted-touch flag, and there are shared Scribble and pencil-hover hooks. The iPad's Pencil Pro squeeze and barrel roll, the tool picker, and Scribble are implemented in iPadOS PencilKit and PaperKit, which Freeform builds on.

### Cited Findings
- **Searches found no dumps.** Five web searches covered limneos.net, GitHub header repositories (xybp888/iOS-Header and its forks) and class names such as `CRLiOS`, `CRLCanvasRep`, `CRLBoardItem` and `CRLInteractiveCanvasController`. None returned a Freeform header dump; results were unrelated pages or repo forks whose snippets showed no Freeform folder. This is a negative result, not proof that no dump exists. [Example result: a fork of xybp888/iOS-Header](https://github.com/yaoyue/iOS-Header)
- **iOS-named types compiled into the Mac binary** (from Swift metadata, the ObjC class list or strings):
  - `CRLiOSBoardEntity` (AppIntents AppEntity), `CRLiOSCreateBoardIntent`, `CRLiOSOpenBoardIntent`.
  - `CRLiOSPencilDecoratorStyle` (a Swift class).
  - `CRLIosDragFloatingInsertionContext`.
  - A `CRLiOSPresetCollectionItem` protocol and `CRLiOSPresetCollectionDataSource` (from ObjC method type encodings).
  - Strings: `iOSBoardViewControllerScrollViewIdentifier`, "iOS Board View Scroll View", `com.apple.freeform.iOSSceneDelegateStateRestoration`, `_CRLConvertImageCRLAssetMakeSafeForiOS`, `moveFileURLAfterRTFTypeComingFromRemoteiOSClipboardWithPasteboardTypes:`, and the assertion "Can't compare macOS to iOS GPUs.". [Local: strings/otool -ov/dyld_info -swift_protocols on Mac binary](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **The Mac UI layer is large and explicitly named.** About 215 type names contain "Mac" (`CRLMac*`, plus 15 ObjC `CRLNS*` and 11 `*_m` types). Examples:
  - Views and controllers: `CRLMacAppDelegate`, `CRLMacBoardViewController`, `CRLMacCanvasViewController` (both a `.m` and a `.swift` file exist), `CRLMacCanvasView`, `CRLMacWindowController`, `CRLMacSidebarViewController`, `CRLMacFolderGridViewController`.
  - Inspectors and formatters: `CRLMac*InspectorViewController` (about 20), `CRLMacMiniFormatterViewController`.
  - Input: `CRLMacFreehandDrawingGestureRecognizer`, `CRLMacFreehandHoverEventHandler`, `CRLMacCanvasZoomMagnificationGestureRecognizer`, `CRLMacEditMenuTapGestureRecognizer`, and many `CRLMac*DragEventHandler`/`*KnobDragEventHandler` (mouse event handlers).
  - Drawing and drag-and-drop: `CRLMacPencilKitCanvasViewController`, `CRLMacDragAndDropController`. [Local: Mac binary type inventory](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **File-suffix convention for platform variants:**
  - `_m`, Mac-only: `CRLScenesListUI_m`, `CRLSceneRowItemUI_m`, `CRLScenesViewController_m`, `CRLSelectionViewController_m`, `CRLWPTextSelectionManager_m`, `CRLBadgeView_m`.
  - `_mi`, shared Mac + iOS: `CRLLabelView_mi`, `CRLLobbySession_mi`, `CRLCollaboratorStatusHUDController_mi`, `CRLBaseHUDControllerProtocol_mi.swift`.
  - No `_i` types are present in the Mac build. [Local: Mac binary types and leaked file names](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Shared, platform-neutral input model.** `CRLTouch` (`CRLTouch.m`) has initializer `initWithUnscaledPoint:time:inputType:isPredicted:activeInputProperties:altitudeAngleInRadians:azimuthAngleInRadians:rollAngleInRadians:force…` and a `rollAngleInRadians` property. Shared gesture classes without a platform prefix include `CRLKnobDragGestureRecognizer`, `CRLRepDragGestureRecognizer` and `CRLBaseGesture`. Log categories include `CRLDragGRCat`, `CRLFreehandGRCat`, `CRLMultiSelectGRCat`, `CRLNudgeGRCat`, `CRLGesturePlusCat` and `CRLPencilHoverCat`. [Local: strings on Mac binary](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Scribble, hover and handwriting hooks in shared code:** `shouldQueueBeginScribbleMode`, `didFinishScribble`, `createTextLayoutForScribble:`, a table `cellToScribbleIdMap`, "Pencil Scribble Handwriting", "Scribble Mode Start", `isShowingPencilKitHoverPreview`, `CRLEraserHoverOutlineView`, and `containsPoint:withPrecision:isForHover:` (hover hit-testing on reps). [Local: strings on Mac binary](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **PencilKit APIs Freeform imports (Mac build, 142 symbols):**
  - `PKDrawing`, `PKStroke`, `PKInk`, `PKInkingTool`, `PKEraserTool`, `PKLassoTool`, `PKCustomTool`.
  - `PKToolPickerCustomItem`/`Configuration`, `PKImageRenderer`, `PKRecognitionController`, `PKShape`.
  - SPI-like Swift types: `InputPoint` (with `altitude`, `azimuth`, `force`, `rollAngle`, `isFromStylus`) and `LiveStrokeCanvas.init(frame:sixChannel:)`.
  - `RecognitionController.drawingByRefiningHandwriting(in:inputScale:)` and `drawingBySnapping(strokes:inputScale:)`.
  - Ink types imported: Pen, Pencil, Marker, Monoline, FountainPen, Watercolor, Crayon, Reed. [Local: dyld_info -imports + swift-demangle](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **iPadOS 27.0.1 PencilKit** (iPad16,8 device-support copy, 7.8 MB) implements:
  - Pencil squeeze: 27 related strings, such as "Handle pencil interaction did squeeze, preferredSqueezeAction…", `usePencilDoubleTapAsSqueeze`, `PKSqueezePalette…`.
  - Barrel roll: `barrelRollEnablement`, `barrelRollMaxDegrees`, `rollAngle`.
  - Hover pose during squeeze, `PKUIPencilInteractionObserver`, and `PKToolPicker` (27 strings). [Local: strings on iPadOS 27.0.1 PencilKit](file:///~/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/Frameworks/PencilKit.framework/PencilKit)
- **iPadOS 27.0.1 PaperKit** (18.4 MB) references `PKToolPickerItem` arrays, `PKToolPickerWillShowNotification`, `UIIndirectScribbleInteractionDelegate`/`UIScribbleInteraction`, `UIDropInteraction`, `UIEditMenuInteraction` and `UIContextMenuInteraction`. No UIPencilInteraction, hover, UIKeyCommand, pointer or UIScene strings were found in PaperKit itself. [Local: strings on iPadOS 27.0.1 PaperKit](file:///~/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/Frameworks/PaperKit.framework/PaperKit)
- **PencilAndPaper feature-flag domain** (Apple's Pencil/Paper team). It has 31 flags, identical on macOS 27.2 and the iOS 27.2 sim. Examples: `PencilSqueeze`, `CircularPalette`, `ToolPickerPuckInCompact`, `AutoRefine`, `MathPaper`, `PasteAsHandwriting`, `WritingToolsInHandwriting`, `SelectionRewrite`, `MiniFormatter`, `ReflowOnResize`, `CatalystDrawing`, `ScreenshotsVI_iPad`. Freeform reads this domain through `CRLPencilAndPaperFeatureFlags`, alongside `CRLUIKitFeatureFlags`, `CRLFeatureFlags` and others. [Local: /System/Library/FeatureFlags/Domain/PencilAndPaper.plist](file:///System/Library/FeatureFlags/Domain/PencilAndPaper.plist); [Local: dyld_info -swift_protocols](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Freeform's own feature-flag domain** (macOS) has 32 flags. Examples: `AdaptiveCanvas`, `MacDrawing`, `ReedCalligraphyPen`, `SnapToGrid`, `Spatial`, `Tables`, `Folders`, `FolderSharing`, `Follow`, `SmartCrop`, `SuperResolution`, `EasierConnectionLines`, `SaveBoardCapsuleToCloud`, `ContentLanguageCopyPaste`, `AppsImageGeneration`, `Voyager`, `BatteriesIncluded`. The iOS 27.2 sim runtime has no `Freeform.plist` domain file. [Local: /System/Library/FeatureFlags/Domain/Freeform.plist](file:///System/Library/FeatureFlags/Domain/Freeform.plist)
- **Shared multi-window and drag hooks:** strings "Open in New Window", NSUserActivity types `com.apple.freeform.viewModelItemHandoff`/`viewModelDrag`, the drag source `com.apple.freeform.drag-source.sidebar`, and shared drag types (`CRLDragAndDropController`, `CRLDragToInsertController`, `CRLDragInsertionContext`). [Local: Mac Info.plist + strings](file:///System/Applications/Freeform.app/Contents/Info.plist)

### Inferences
- The iPad build almost certainly has a UIKit layer prefixed `CRLiOS*`, parallel to `CRLMac*`. Likely members: an iOS board view controller with a UIScrollView (`iOSBoardViewControllerScrollViewIdentifier`), a UIScene delegate with state restoration, `_i`-suffixed variants of the `_m` SwiftUI views, and iOS intents and entities. On iPad, UIKit gesture recognizers would feed the same shared `CRLTouch` model (with Pencil altitude, azimuth and roll, plus predicted touches), the same gesture classes and the same Scribble hooks.
- Pencil Pro squeeze and barrel roll, the tool palette and Scribble most likely reach Freeform through PencilKit (PKToolPicker, UIPencilInteraction handling) and Freeform's own `CRLTouch.rollAngle`, not through Freeform-specific gesture code. This is inferred from where the strings live.
- For an iPad-first app, the lesson is this split: a platform-neutral input/touch model plus shared canvas and model code, with a thin per-platform layer (`CRLMac*` / `CRLiOS*`) for windows, controllers, menus and event translation.

### Gaps
- The exact iOS class list (UIKit view controllers, UIPencilInteraction delegate, UIHoverGestureRecognizer use, UIKeyCommand sets, pointer interactions, UIWindowScene and Stage Manager configuration) can't be listed without the iOS executable or a published dump. None was found for iOS 16 through 27.

## 3. Do the binaries leak source paths, module names or build paths? What do they reveal about the project's folders?

### Takeaway
Yes, heavily. The Mac binary contains 818 source-file strings from Apple's XBS build at `…/Library/Caches/com.apple.xbs/…/Sources/Freeform/src/freeform/Source/<Folder>/<File>`. They reveal 64 source folders: a shared core named by subsystem (`CRLCanvas`, `BoardItems`, `CRLKit`, `CRLWP`, `CRLCommands`, `Persistence`, `Sync`, `CrossPlatformUI`, `AppIntents`, `Compatibility`) plus platform folders `macOS/` and `rOS/` (rOS is the visionOS codename).

### Cited Findings
- **Build root** (from assertion and `#file` strings): `/AppleInternal/Library/BuildRoots/<id>/Library/Caches/com.apple.xbs/TemporaryDirectory.<id>/Sources/Freeform/src/freeform/Source/…`. Module name is `Freeform`, and 121 `#fileID`-style strings look like `Freeform/CRLBoardItem.swift`. The SDK path reveals an internal SDK, `MacOSX27.2.Internal.sdk`, with Pixar USD headers under `usr/local/include/usd/pxr`. [Local: strings on Mac binary](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Counts by extension:** 818 distinct source-file strings, made up of 478 `.swift` (including the 121 `#fileID` strings), 283 `.m`, 44 `.mm` and 13 `.h`. There are 1,274 assertion format strings of the form "Assertion failure: %s %s:%d …". [Local: strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Folder sizes (files leaked per folder; a lower bound):**
  - `Source/CRLCanvas`: 112 .m, 3 .mm, 3 .h, 29 .swift.
  - `Source/BoardItems`: 61 .m, 4 .mm, 42 .swift. Subfolders: `PencilKit` (Objective-C++ `CRLPKBSplineUtility.mm`, `CRLPKCGPathUtility.mm`, `CRLPKCalculusUtility.mm`, `CRLPKCompressionFilter.h`), `Tables` (14 Swift), `Tables/Chrome`, `Surface` (Swift).
  - `Source/CRLKit`: 65 .m, 3 .mm, 19 .swift.
  - `Source/CRLWP`: 13 .m, 20 .mm, 7 .swift. Subfolders: `Editor`, `Fonts`, `Spelling`, `Gestures`, `Style`, `Commands`.
  - `Source/CRLCommands`: 3 .m, 37 .swift.
  - Pure Swift folders: `Persistence` (28, plus `Folders` and `PersistableComponents`), `Sync` (18, plus `RealTime` with 6 and `SyncableComponents`).
  - `Source/CrossPlatformUI` (Swift) has subfolders `Animation/{Animations,Canvas,Property Transitions}`, `Scenes`, `Shims` (`CRLPlatformButton.swift`, `CRLPlatformHapticFeedbackManager.swift`), `SwiftUIProperties`, `Stencil Library`, `Tips`, `ViewModel`, `BoardItemPreview`, `Extensions`, and `USD Rendering/{CoreRE, App Extension, USDExporter (CRLUSDLib.mm)}`.
  - Other folders: `AppIntents/{Intents,Performers}`, `Compatibility/ContentLanguage/{Importers,Exporters}` (`CRLCL*`), `CRLApplication` (+`Mac`, `StatusHUDs`), `CRLUtility` (+`Zip`), `CRLTransactions`, `CRLAccessibility`, `CRLAppAnalyticsSupports`, `MediaLibrary/Providers`, `Spotlight`.
  - Platform folders: `macOS/{App, Controls, Formatters, Views, PPTests}` and `rOS/Surface` (`CRLBoardItemPositioner+Surface.swift`). [Local: strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Naming conventions** visible in file names:
  - Category-style files: `CRLBoardItem+CanvasPositioning.m`, `CRLWPEditor+Gestures.m`, `CRLWPEditor+CRLKeyInputReceiving.swift`, `CRLCloudSharingDelegate+Mac.swift`.
  - ObjC class extensions: `CALayer_CRLAdditions.m`, `AVAssetExportSession_CRLAdditions.m`.
  - Platform suffixes `_m`/`_mi`, and workaround shims (`CRLTextSelectionAdapter_Workaround.m`). [Local: strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **"rOS" was Apple's earlier name for its headset OS** (Reality Operating System, realityOS). [MacRumors](https://www.macrumors.com/2022/02/09/apple-realityos-ar-vr-headset-reference/); [9to5Mac](https://9to5mac.com/2022/02/09/realityos-apple-headset/)
- **Pasteboard and UTI identifiers** in the binary match a third-party reverse-engineering crate that names `com.apple.drawing` (PencilKit ink), `com.apple.freeform.CRLNativeData` and `com.apple.freeform.TSUDescription`. The binary also contains `com.apple.freeform.CRLNativeMetadata`, `com.apple.freeform.board`, `com.apple.freeform.folder` and many queue labels (`CRLBrushStrokeMetalShaderQueue`, `CRLSyncController`, `freehand-drawing.flood-fill`, `CRLPKImageRendererPool`). [docs.rs libfreeform](https://docs.rs/libfreeform); [Local: strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **56 os_log category names** follow `CRL<Area>Cat`, for example `CRLInteractiveCanvasLayerCat`, `CRLEditorStackCat`, `CRLZoomTrackerCat`, `CRLFloodFillCat`, `CRLPKDrawingProviderCat`, `CRLThreeDimensionalObjectsCat` and `CRLNSTextInputClientCat`. [Local: strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

### Inferences
- The repository layout is apparently `Freeform/src/freeform/Source/…` for the app, `Freeform/src/shared/…` for shared utility code (TSUtility), and `Freeform/src/submodules/{app-content-hub, app-gen}/…` for git submodules shared with other apps (see question 6).
- The source tree is organized by subsystem, not by platform. Platform code is isolated in a few folders (`macOS/`, `CRLApplication/Mac`, `rOS/`; presumably `iOS/` in the iPad build) and in suffixed files. Every platform target compiles the same core folders.

### Gaps
- Leaked paths only cover files that contain assertions or `#file`/`#fileID` uses, so file counts are lower bounds. An `iOS/` folder is inferred, not observed.

## 4. What is the Swift vs Objective-C balance, and where is SwiftUI used vs AppKit/UIKit?

### Takeaway
Freeform is a hybrid. The canvas engine (controller, layouts, reps, renderables, editors, knobs, text layout, touch) is Objective-C/Objective-C++ inherited from iWork. The document model (CRDT data), commands, persistence, CloudKit sync, collaboration, App Intents and analytics are Swift. The app entry point is Swift (`__swift5_entry`) but the lifecycle is AppKit (NSApplication plus a main-menu nib, with no SwiftUI `App`). SwiftUI appears only in about 36 leaf views: participant lists, avatars, the scenes list, popovers, empty states and the shapes grid.

### Cited Findings
- **Mac arm64e slice sections:**
  - `__text` is 20,717,260 B.
  - `__objc_classlist` holds 1,667 classes; `__objc_catlist` 56 categories; `__objc_protolist` 504 ObjC protocols.
  - `__swift5_types` holds 2,121 Swift type descriptors, `__swift5_protos` 309 Swift protocols and `__swift5_proto` 5,175 conformance records.
  - `__swift5_entry` is present. [Local: otool -l](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Of the 1,667 ObjC-visible classes, 859 are pure Objective-C and 808 are Swift.** otool flags Swift classes as "Swift class". 806 of those Swift classes have mangled `_TtC8Freeform…` names and only 2 use explicit `@objc` names. Plain-named ObjC classes by prefix: `CRL` 619, `CRLWP` 76, `CRLNS` 15, `CRLPK` 11, `CRLSVG` 5, `CRLAV` 4, `CRLUSD` 3, `TSD` 2. There are also 105 `__CRL…_super` accessibility helper classes. [Local: otool -ov](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **The 2,121 Swift types** are 890 classes, 645 structs and 586 enums. 1,811 are in module `Freeform`, 201 are nested in extensions of external types, and 107 are `__C` imported types. [Local: __swift5_types parser](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Language of key classes:**
  - Objective-C: `CRLInteractiveCanvasController`, `CRLCanvasLayout`, `CRLCanvasRep`, `CRLCanvasRenderable`, `CRLCanvasView`, `CRLCanvasLayer`, `CRLShapeLayout`, `CRLShapeRep`, `CRLConnectionLineLayout`, `CRLCanvasEditor`, `CRLEditorController`, `CRLSelectionModelTranslator`, `CRLTouch`, `CRLUndoManager`, `CRLMacCanvasViewController`.
  - Swift: `CRLBoard`, `CRLBoardItem`, `CRLFreehandDrawingItem`, `CRLWPStorage`, `CRLWPEditor`, `CRLTextSelectionAdapter`, `CRLCommand`, `CRLSyncController`, `CRLBoardGroupSession`. [Local: otool -ov + Swift metadata](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **AppKit superclasses** of Freeform classes: NSView 44, NSViewController 37, NSButton 12, CALayer 12, NSWindowController 6, NSGestureRecognizer 4 (plus NSClickGestureRecognizer 2 and NSPressGestureRecognizer 1), NSGlassView 3, NSPopover 3, CAMetalLayer 2, CAShapeLayer 2, NSCollectionView 2, NSUndoManager 2, NSWritingToolsCoordinator 1. The Mac binary links AppKit and not UIKit (platform macOS, not Catalyst). Info.plist sets `NSPrincipalClass` = NSApplication and `NSMainNibFile` = `CRLMacMainMenu`. [Local: otool -ov / otool -L / Info.plist](file:///System/Applications/Freeform.app/Contents/Info.plist)
- **SwiftUI usage:**
  - 36 types conform to `SwiftUI.View`. Examples: `CRLActiveParticipantList`, `CRLCollaborationParticipantRowView`, `CRLUserAvatar`, `CRLUserColorBar`, `CRLScenesListUI_m`, `CRLSceneRowItemUI_m`, `CRLScenesPopoverUI`, `CRLEmptyFolderView`, `CRLImageSmartCropOptionsPopover`, `CRLImageRepUpscaleProgressView`, `ShapeButtonGrid`, `SidebarListItem`, `ThumbnailView`, `PrivacyScreenView`, `CRLConnectorModeMessageView`.
  - Bridges: 3 `NSViewControllerRepresentable`, 3 `ViewModifier`, 2 `ButtonStyle`.
  - Observation: 7 `@Observable` types and 14 `ObservableObject` types (for example `CRLBoardGroupSession`, `CRLEditingCoordinator`).
  - There is no `SwiftUI.App` or `Scene` conformance. Freeform imports 687 SwiftUI symbols in total. [Local: dyld_info -swift_protocols / -imports](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Leaked file counts** show 283 `.m` + 44 `.mm` Objective-C(++) files against 478 `.swift` strings, which include 121 `#fileID` duplicates. Objective-C dominates `CRLCanvas`, `CRLKit` and `BoardItems`. Swift dominates `Persistence`, `Sync`, `CRLCommands` and `CrossPlatformUI` (see question 3). [Local: strings](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

### Inferences
- The engine is old iWork-lineage Objective-C, while all newer subsystems (CRDT model, sync, SharePlay, intents, AI) are Swift. Apple is clearly not rewriting the canvas in SwiftUI. SwiftUI is used for self-contained panels and lists, and the canvas stays a layer-backed AppKit/UIKit view with Core Animation and Metal.
- The iPad build probably mirrors this: a UIKit app with view controllers hosting the ObjC canvas, plus the same SwiftUI leaf views. A `CRLUIKitFeatureFlags` type and an iOS scene-delegate restoration key exist in shared code.

### Gaps
- Swift-vs-ObjC proportions by code size (bytes of `__text` per language) were not measured. The iOS build's split could not be measured.

## 5. Grouping CRL classes into subsystems (representative names, rough counts)

### Takeaway
Across 1,891 CRL-prefixed top-level types (859 ObjC classes plus 1,201 top-level Swift types, minus helpers) in the Mac build, the largest groups are text (about 158), media (about 148), persistence/CRDT data (about 146), accessibility (about 117, almost all ObjC), CloudKit sync (about 99, almost all Swift), collaboration (about 87, Swift) and freehand drawing (about 86, mostly ObjC). Counts come from my keyword rules applied in priority order, so treat them as approximate.

### Cited Findings
All rows below come from the same Mac-binary type inventory, built with otool -ov plus the `__swift5_types` parser ([source](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)).

| Subsystem (approx.) | Types | ObjC / Swift | Representative names |
|---|---|---|---|
| macOS UI layer | 232 | 103 / 129 | `CRLMacAppDelegate`, `CRLMacBoardViewController`, `CRLMacCanvasViewController`, `CRLMac*InspectorViewController`, `CRLNS*` |
| Text (CRLWP and editing) | 158 | 88 / 70 | `CRLWPStorage`, `CRLWPEditor`, `CRLCompletionController`, `CRLFastTypingDelegate`, `CRLWPFont`, `CRLWPMacStorageSpellChecker` |
| Media (image, movie, audio, PDF, USD, file, link) | 148 | 60 / 88 | `CRLAsset`, `CRLAssetManager`, `CRLAudioLayout`, `CRLAVPlayerController`, `CRLImageItemImporter`, `CRLUSDLib` |
| Persistence / CRDT data / protobuf | 146 | 6 / 140 | `CRLBoardCRDTData`, `CRLAssetDatabaseRow`, `CRLFreehandDrawingBucketDatabaseRow`, `CRLBezierPathSourceData`, `CRLProto_*` |
| Accessibility | 117 | 112 / 5 | `CRLAccessibility`, `CRLAccessibilityElement`, `CRLAccessibilitySafeCategory`, `CRLMacCanvasViewControllerAccessibility` |
| CloudKit sync and sharing | 99 | 2 / 97 | `CRLSyncController` (CKSyncEngineDelegate), `CRLBoardShareController`, `CRLAssetUploadTracker`, `CRLFreehandDrawingBucketSyncRecord` |
| SharePlay / real-time collaboration | 87 | 6 / 81 | `CRLBoardGroupSession`, `CRLBoardRealTimeChangeCoordinator`, `CRLFollowCoordinator`, `CRLCollaboratorCursor*`, `CRLActiveParticipantList` |
| Freehand drawing / PencilKit | 86 | 63 / 23 | `CRLFreehandDrawingItem`, `CRLBrushStroke`, `CRLBrushStrokeDirectMetalRenderingContext`, `CRLCalligraphyStroke`, `CRLPencilKitInkStroke`, `CRLPKImageRendererPool` |
| Interactive canvas / board / viewport | 86 | 21 / 65 | `CRLInteractiveCanvasController`, `CRLBoard`, `CRLAdaptiveCanvasMode`, `CRLCanvasDotGridBackgroundView` |
| Commands / undo / transactions / changes | 80 | 13 / 67 | `CRLCommand`, `CRLUndoManager`, `CRLBoardChangeSet`, `CRLAsyncCommandHelper`, `CRLTransactionContext` |
| Reps / renderables / rendering | 77 | 49 / 28 | `CRLCanvasRep`, `CRLCanvasRenderable`, `CRLCanvasLayer`, `CRLAnimatedGIFLayer`, `CRLLayerAnimationTransaction` |
| Selection / knobs / trackers / gestures | 59 | 46 / 13 | `CRLBoardSelection`, `CRLCanvasKnob`, `CRLCanvasButtonKnobTracker`, `CRLKnobDragGestureRecognizer`, `CRLTouch` |
| Shapes / paths / stencils | 56 | 38 / 18 | `CRLBezierPathSource`, `CRLCalloutPathSource`, `CRLBasicShapeLibrary`, `CRLCanvasShapeRenderable` |
| Tables | 54 | 2 / 52 | `CRLTableCellEditor`, `CRLTableChrome`, `CRLCommandTableCellSetValue`, `CRLTableAxisReorderDraggingState` |
| App Intents / Shortcuts / Spotlight | 48 | 0 / 48 | `CRLAddItemToBoardIntent`, `CRLShortcutsProvider`, `CRLBoardEntity`, `CRLSpotlightManager` |
| Layouts / geometry / guides | 43 | 30 / 13 | `CRLCanvasLayout`, `CRLCanvasAbstractLayout`, `CRLBoardItemLayout`, `CRLCanvasAlignmentGuide`, `CRL3DTransform` |
| Analytics | 28 | 1 / 27 | `CRLAASBoardTracker`, `CRLAnalyticsBoardOpened` |
| Connectors | 23 | 13 / 10 | `CRLConnectionLineAbstractLayout`, `CRLConnectionLineEditor`, `CRLConnectionLineControlKnob`, `CRLCanvasConnectionKnobConnectionActionTemplate` |
| AI generation / image tools | 21 | 6 / 15 | `CRLAppsGenContext`, `CRLImagePlaygroundHelper`, `CRLImageGenerationViewDelegate`, `CRLImageRepUpscaleProgressNSView` |
| Editors | 9 | 8 / 1 | `CRLCanvasEditor`, `CRLBoardEditor`, `CRLBoardItemEditor`, `CRLGroupEditor`, `CRLEditorController`, `CRLSurfaceEditor` |
| Scenes, folders, styles, spatial, tips | 6 / 12 / 14 / 3 / 27 | (mostly Swift) | `CRLScenesNavigatorViewController`, `CRLFolder`, `CRLGradientFill`, `CRLSurfaceItem`, Tips such as `CRLTipFollowParticipant` |
| Uncategorized | 172 | — | `CRLApplicationCoordinator`, `CRLCapabilities`, `CRLBidirectionalMap`, `CRLCLImport`/`CRLCLExport` |

- **Earlier names verified:**
  - `CRLFreehandDrawingBucket*` exists as DatabaseRow, SyncRecord, SyncLocalChangeRecord, SyncRemoteRecord, UnsyncedChanges and MinRequiredVersionCollection.
  - `CRLCommandSetFreehandDrawingShapeItemPKData` and `CRLBrushStrokeDirectMetalRenderingContext` exist.
  - `CRLCanvasConnectionKnob` is **not** a standalone type in this build. It appears only as the prefix of `CRLCanvasConnectionKnobConnectionActionTemplate`.
- Protobuf messages (35, through InternalSwiftProtobuf) cover real-time collaboration (`CRLProto_RealTimeMessage`, `ChunkedRealTimeMessage`, `EncryptedRealTimeMessage`, `RealTimeEnter`/`Leave`, `CollaboratorCursor`, `CopresenceViewportState`, `FollowViewportState`), geometry (`Point`, `Size`, `Rect`, `Path`), selections (`TextSelection`, `TableCellSelection`, `PersistableSelectionPath`), ink (`CRLProto_PKStrokePathData`, `StrokePoint`) and assets (`AssetInfo`, `AssetReference`). [Local: dyld_info -swift_protocols](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- Undoable actions: 139 undo strings, shared by iOS and Mac. Command protocols include `CRLCommandActionStringProviding` (38 conformers). [Local: UndoStrings + conformances](file:///System/Applications/Freeform.app/Contents/Resources/UndoStrings.loctable)

### Inferences
- The architecture follows iWork's model → layout → rep (renderable/layer) pipeline driven by an interactive canvas controller with an editor stack. On top sits a Swift data layer: `*CRDTData` structs conforming to Coherence protocols, mapped to `*DatabaseRow` records and synced with CKSyncEngine. Real-time collaboration sends encrypted, chunked protobuf messages over GroupActivities.

### Gaps
- Categories are heuristic: some types match several rules, and nested Swift types were excluded. A hand-curated taxonomy would shift counts by roughly ±10–20%.

## 6. The bundled TS* frameworks, and how they compare to iWork's "Tangier" prefixes

### Takeaway
Freeform's embedded frameworks are mostly iWork-lineage utilities and newer shared Swift modules:
- TSUtility (17.6 MB, mostly ObjC with `TSU`/`SFU` prefixes, built from `Freeform/src/shared/utility`).
- TSGeometry and TSFundamentals (ObjC `TSU`, from submodule `app-content-hub`).
- TSAccessibility (ObjC `TSNS`/`TS`).
- TSContentLanguage (Swift, `TSCL`).
- AppContentHub (`TSCO` ObjC plus Swift).
- AppsGen and AppImageGeneration (Swift-only AI layer from submodule `app-gen`).

Freeform kept iWork's TSU utility layer but renamed the drawables and word-processing layers to CRL/CRLWP. It replaced iWork's TSP protobuf archives with Coherence CRDTs.

### Cited Findings
Each framework was examined with otool, the parsers and strings ([source](file:///System/Applications/Freeform.app/Contents/Frameworks/)). All are macOS 27.2 arm64e builds embedded in Freeform 5.1.

- **TSUtility:**
  - 17,588,640 B. 336 ObjC-visible classes (266 ObjC, 70 Swift), 346 Swift types, 54 categories.
  - ObjC prefixes: `TSU` 185, `SFU` 30, `TS` 16, `TSUI` 3, plus `GSU…`.
  - Source strings `Freeform/src/shared/utility/…` (144), including `sf/SFUZipArchive.m`. File types: 114 `.m`, 18 `.mm`, 31 `.swift`.
  - Swift files cover subscriptions and the "Apple Creator Studio" link handler, a debug menu and app configuration.
  - Links TSFundamentals, TSGeometry, TSFeatureFlags, TSAccessibility, AppsGen, AppsGenUI, libxml2 and ICU.
- **TSGeometry:** 1.6 MB; 10 ObjC classes, all `TSU*`; 5 Swift structs; sources `Freeform/src/submodules/app-content-hub/geometry/TSGeometry` (9 `.m`, 5 `.mm`).
- **TSFundamentals:** 295 KB; 7 ObjC classes (`TSU*`, `TSF*`, `TSUUUID`, `TSUOS`); sources `…/submodules/app-content-hub/fundamentals/TSFundamentals`.
- **TSAccessibility:** 649 KB; 46 ObjC classes (`TSNS*`, `TS*`, and `__TSN…_super` helpers).
- **TSContentLanguage:** 6.0 MB; Swift-heavy (273 Swift types, 189 of them enums), with one ObjC `TSCL` class. Freeform's `Compatibility/ContentLanguage` importers and exporters (`CRLCLShapeImporter`, `CRLCLFillExporter`) use it, gated by the flag `ContentLanguageCopyPaste`.
- **TSFeatureFlags:** 169 KB; one ObjC class.
- **AppContentHub:** 9.6 MB; 22 ObjC `TSCO*` classes plus Swift (490 types). Links SceneKit, GameplayKit, WebKit, PDFKit, CloudKit, AppSubscriptions and AppsGenUI. Freeform conforms to its protocols: `TSCOProvider` (`CRLShapeMediaLibraryProvider`), `TSCOContentHubDelegate`, and `TSCOWatermarkRenderingProvider` (`CRLMacAppDelegate`).
- **AppsGen:** 10.8 MB, Swift-only (469 types); sources `Freeform/src/submodules/app-gen/AppsGen/{LLM,Utility,JSON}`; links StoreKit, AuthenticationServices, FeedbackService, NetworkServiceProxy, RemoteConfiguration. `TSUtility.AppConfiguration` conforms to `AppsGen.Configuration`, `PromptProviding` and `QuotaConfiguration`.
- **AppsGenUI:** 2.2 MB Swift; links ImagePlayground, DeclaredAgeRange and SwiftUI.
- **AppImageGenerationModel / AppImageGenerationUI:** 1.1 MB and 3.6 MB, Swift-only; Photos, PhotosUI and SwiftUI.
- **iWork's archive prefixes** (from its `.proto` files): KN, KNCommand, TN, TP, TSA, TSCE, TSCH (+3D), TSD (+Command), TSK, TSP (ArchiveMessages, DatabaseMessages, Messages), TSS, TST (+Command, StylePropertyArchiving), TSWP (+Command). iWork's IWA format is protobuf inside a Snappy stream, with types mapped through `TSPRegistry`. [obriensp/iWorkFileFormat proto listing](https://github.com/obriensp/iWorkFileFormat/tree/master/iWorkFileInspector/iWorkFileInspector/Messages/Proto); [obriensp IWA docs](https://github.com/obriensp/iWorkFileFormat/blob/master/Docs/index.md)
- **iWork-prefixed leftovers inside the Freeform main binary:** `TSDCachedGestureTargetHolder`, `TSDPopoverSizingModel`, `TSDSizedImageDescription`, `TSKChangeNotificationInfo`, `TSUColorData`, `TSUReadChannelHelper`. Strings: `TSDCreateBezierNodesByDefault`, `TSDSuppressImageInterpolation`, `TSDTargetPointSize`, `TSDTestDrawableInfo`. There are no `TSP*` classes, and the pasteboard manifest type is still named `com.apple.freeform.TSUDescription`. [Local: Mac binary](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)

### Inferences
- Name mapping by role (inferred): iWork TSD (drawables: layout/rep/info, path sources, knobs) → Freeform `CRLCanvas*`/`CRL*Rep`/`CRL*Layout`/`CRL*PathSource`; TSWP → `CRLWP`; TSK commands and undo → `CRLCommand*`/`CRLUndoManager`; TSU/SFU → kept as-is in TSUtility; TSP persistence → replaced by Coherence CRDTs, SQLite rows and CKSyncEngine. PaperKit's exported shape types (`BezierPathSource`, `CalloutBubblePathSource`, `StarPathSource`, `RegularPolygonPathSource`) follow the same "PathSource" naming, which suggests a shared lineage.
- The `app-content-hub` and `app-gen` submodules, the "Creator Studio" iCloud container and the subscription code all suggest Freeform shares infrastructure with other Apple "creator" apps (likely iWork). This was not verified here because iWork apps are not installed.

### Gaps
- iWork apps (Pages/Keynote/Numbers) are not installed on this Mac, so their embedded frameworks could not be diffed against Freeform's TS* frameworks. The obriensp listing has no utility layer, so it does not confirm that iWork's utility classes use the `TSU` prefix.

## 7. What do Info.plist and entitlements show?

### Takeaway
On macOS 27.2, Freeform is a sandboxed AppKit document-less app. It exports `com.apple.freeform.board` (`.board`) and `com.apple.freeform.folder` (`.folder`), registers the `freeform://` URL scheme, and supports CKShare. Its 58 entitlements include CloudKit (with private real-time operations SPI), copresence and SharePlay services, app groups, and "Creator Studio" containers. The iOS Info.plist and entitlements were not available.

### Cited Findings
- **Info.plist (macOS 27.2, Freeform 5.1):**
  - `CFBundleIdentifier` com.apple.freeform; `LSMinimumSystemVersion` 27.2; `NSPrincipalClass` NSApplication; `NSMainNibFile` CRLMacMainMenu; category productivity.
  - `CFBundleURLTypes`: `freeform` and `com.apple.apps.freeform-edit-in`.
  - `NSUserActivityTypes`: `com.apple.freeform.viewModelItemHandoff`, `com.apple.freeform.viewModelDrag`.
  - `CKSharingSupported` true; `NSGestureRecognizerSuppressesMainMenuActions` and `NSViewGestureRecognizerIsExclusive` are set.
  - `UTExportedTypeDeclarations`: `com.apple.freeform.board` (ext `board`) and `com.apple.freeform.folder` (ext `folder`), both conforming to public.data and public.composite-content.
  - There is no `CFBundleDocumentTypes`, so this is not an NSDocument app.
  - Usage strings exist for camera, contacts and photos. [Local: plutil -p](file:///System/Applications/Freeform.app/Contents/Info.plist)
- **Entitlements (58)** from `codesign -d --entitlements`:
  - iCloud containers `com.apple.freeform`, `iCloud.com.apple.freeform`, `com.apple.creator-studio.app-data`; services CloudKit; KVS id `com.apple.freeform`; `icloud-extended-share-access` = InProcessShareOwnerParticipantInfo.
  - App groups `group.com.apple.freeform` and `group.com.apple.creatorstudio`; restricted app group `group.com.apple.freeform`.
  - `com.apple.private.cloudkit.realTimeOperations`, `cloudkit.spi`, `com.apple.private.copresence`, `CloudSharing.SPI`, `com.apple.developer.declared-age-range`.
  - TCC allow: AddressBook, Liverpool, Photos.
  - Mach lookups include `com.apple.SharePlay.GroupSessionService`.
  - `com.apple.freeform.USD-renderer-remote-UI-entitlement`, `platform-application`, `app-sandbox`, `fairplay-client`. [Local: codesign](file:///System/Applications/Freeform.app)
- **iOS-side hints:** the "New Board" Home Screen quick action, a microphone usage string, and regulatory privacy disclosures (see question 1). The onboarding bundle lists iOS, macOS and xrOS. [Local: iOS 27.2 sim](file:///private/var/run/com.apple.security.cryptexd/mnt/com.apple.iPhoneOS.SimulatorRuntime-v24.2.8117.0.WGJn5C/Library/Developer/CoreSimulator/Profiles/Runtimes/iOS%2027.2.simruntime/Contents/Resources/RuntimeRoot/System/Library/OnBoardingBundles/com.apple.onboarding.freeform.bundle/Freeform.plist)

### Inferences
- Boards are database-backed (`*DatabaseRow`, sqlite) and synced with CloudKit, not file documents. `.board`/`.folder` UTIs serve export, sharing and drag. Multi-window is driven by NSUserActivity "view model item" handoff (on iPad presumably through UIScene activation).

### Gaps
- iOS `UIApplicationSceneManifest` (multi-scene/Stage Manager support), `UISupportsDocumentBrowser`, iOS minimum version, background modes and iOS entitlements remain unknown without the iOS binary.

## 8. What do Coherence and PaperKit look like from outside, how do they depend on each other, and who else links them?

### Takeaway
Coherence is a UI-free Swift CRDT library: registers, counters, sets, sequences/strings, attributed strings, ordered dictionaries/sets/trees, `Capsule` documents, `Ref` references, timestamps, multicast real-time sync and file/asset sync. PaperKit depends on both Coherence and PencilKit, and wraps PencilKit strokes as CRDTs (`PKStrokeCoherence`, `PKDrawingCoherence`). Freeform uses Coherence heavily (650 imported symbols) but PaperKit only for its markup toolbar (33 symbols). Notes, Journal, Preview, Shortcuts (WorkflowKit), Health, Books, Weather, Maps, Stickers and others link Coherence and/or PaperKit.

### Cited Findings
- **Coherence on macOS 27.2:**
  - Zippered (macOS and Catalyst). Links Foundation, Combine, CoreFoundation, CryptoKit, CollectionsInternal, InternalSwiftProtobuf and libsqlite3.
  - 6,228 exports and 246 exported types/protocols, including: `CRDT`, `CRValue`, `CRType`, `CRCodable`, `CRMergeable`, `PartialCRDT`, `CRRegister`, `CRMaxRegister`, `CRCounter`, `CRSet`, `CRArray`, `CRSequence`, `CRString`, `CRAttributedString`, `CRDictionary`, `CROrderedDictionary`, `CROrderedSet`, `CROrderedTree`, `CRUnorderedTree`, `Capsule`, `CapsuleMergeableDelta`, `CapsuleUndoAction`, `Ref`, `WeakRef`, `RefContainer`, `Timestamp`, `FinalizedTimestamp`, `CRMulticastSyncManager`, `CRMulticastLink`, `CRAsset`, `CRAssetManager`, `CRBinaryFileSync`, `CRCustomFileSync`, `CRDataStoreBundle`, `EncryptionDelegate`, `UnknownProperties`.
  - Generated arity helpers `CRStruct_0…10`, `CRStructMergeableDelta_1…10` and `Tagged_1…10`. [Local: dyld_info -platform -linked_dylibs -exports](file:///System/Library/PrivateFrameworks/Coherence.framework/Coherence)
- **_Coherence_CloudKit_Private:** zippered; links Coherence, Foundation, weak CloudKit and CloudKitCode; 29 exports. Freeform imports only `CRCKMergeable` from it (5 symbols). [Local](file:///System/Library/PrivateFrameworks/_Coherence_CloudKit_Private.framework/_Coherence_CloudKit_Private)
- **How Freeform uses Coherence (macOS):**
  - 650 imported symbols. Top types: CRDT 54, CRAttributedString 46, CROrderedSet 31, Capsule 31, CRDictionary 22, CROrderedDictionary 19, Ref 17, ObservableDifference 16, CRRegister/CRMaxRegister 10 each.
  - 609 conformances to Coherence protocols. 35 Freeform structs conform to `CRDT`/`CRMergeable`, for example `CRLBoardCRDTData`, `CRLBoardItemCommonAbstractCRDTData`, `CRLFreehandDrawingCRDTData`, `CRLConnectionLineCRDTData`, `CRLWPStorageCRDTData`, `CRLFolderCRDTData`, `CellCRDTData`, `CapsuleDatabase`.
  - 13 CRLWP text attributes are `CRAttributeStringKey`s.
  - `CRLSyncController` is a `CloudKit.CKSyncEngineDelegate`. [Local: dyld_info -imports / -swift_protocols](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **PaperKit on macOS 27.2:**
  - Plain macOS; a separate Catalyst copy exists under `/System/iOSSupport`.
  - Links MarkupUI, AnnotationKit, **PencilKit**, AppKit, ViewBridge, PDFKit, SwiftUI, Calculate, CalculateUI, **Coherence**, CollectionsInternal, DocumentCamera, FeatureFlags, InternalSwiftProtobuf, SoftLinking, Synapse, ExtensionKit and LinkPresentation.
  - 7,911 exports and 259 types, including `PaperMarkupViewController`, `PaperViewController`, `MarkupToolbarViewController`, `FeatureSet`, `PaperMarkup`, `Markup`, `CanvasElement`, `ShapeElement`, `ImageElement`, `LinkElement`, `SignatureElement`, `GraphElement`, `CanvasCalculateDocument`, `PKDrawingCoherence`, `PKStrokeCoherence`, `PKStrokeStruct`, `CRDataAsset`, `CRAssetOrData`, `TextBox`, `PaperDocument`, `PaperPage`, `SharedPaperPage`, `PaperKitLiveStreamMessenger`, `XPCUndoCoordinator` and `*PathSource` shapes. [Local: dyld_info](file:///System/Library/Frameworks/PaperKit.framework/PaperKit)
- **How Freeform uses PaperKit (macOS):** 33 imported symbols, covering:
  - `MarkupToolbarViewController.init(supportedFeatureSet:)`.
  - Setters for `additionalToolPickerItems`, `colorAppearance`, `delegate`, `selectedDrawingTool` and `selectedIndirectPointerTouchMode`.
  - `FeatureSet.latest`/`remove(_:)`/`shapes`.
  - `PaperMarkupViewController.TouchMode` `.drawing`/`.selection`.
  - Delegate callbacks `insertNewShape`, `insertNewTextbox`, `insertNewLineWithStartMarker:endMarker:`, `insertNewContents`, `selectedDrawingToolChanged` and `selectedIndirectPointerTouchModeChanged`. `CRLMacBoardViewController` conforms to `MarkupToolbarViewController.Delegate`.
  - Freeform does not instantiate `PaperMarkupViewController`. This explains why `strings` finds no literal "PaperKit": the usage is through mangled Swift symbols. [Local: dyld_info -imports](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **Apple says Freeform on macOS "is also PaperKit"** (WWDC26 session 372, as summarized in the conversation and search results). [WWDC26 "Unwrap PaperKit"](https://developer.apple.com/videos/play/wwdc2026/372/)
- **iPadOS 27.0.1 builds** (iPad16,8 device support):
  - Coherence: 5.4 MB, same UI-free dependencies.
  - PaperKit: 18.4 MB. Links UIKit, PencilKit, Coherence, CoreHandwriting, AutoFillUI/AutoFillCore, ImageHarmonizationKit, GenerativeModels, GenerativeExperiencesUI, UIIntelligenceSupport, VisionKitCore, TipKit, Photos, NaturalLanguage, Calculate/CalculateUI, DocumentCamera, Synapse, MarkupUI, AnnotationKit and PDFKit.
  - PencilKit: 7.8 MB. Links UIKit, Metal, MetalKit, MPS, CoreHandwriting, GenerativeModels, SpringBoardServices, BackBoardServices, IOMobileFramebuffer, MaterialKit, ModelIO, OnBoardingKit, BannerKit and Calculate. It does **not** link Coherence.
  - dyld_info rejects these symbol files as "malformed", so otool -L and strings were used instead. [Local: otool -L](file:///~/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/Frameworks/PaperKit.framework/PaperKit)
- **Other macOS 27.2 apps** (main executables): Journal links Coherence, PaperKit and PencilKit; Notes links PaperKit and PencilKit; Preview links PaperKit; Maps and Weather link Coherence; VoiceMemos links PencilKit. [Local: otool -L over /System/Applications](file:///System/Applications/)
- **Shared-cache frameworks on macOS 27.2:**
  - Linking PaperKit: NotesShared, NotesUI, NotesEditor, Assignables.
  - Linking Coherence: NotesShared, NotesUI, NotesEditor, JournalShared, JournalUI (Catalyst), WorkflowKit, HealthKit, BookDataStore, Stickers, WeatherCore, CookingKit (Catalyst), Assignables, PaperKit. [Local: dyld_info -all_dyld_cache -linked_dylibs](file:///System/Library/dyld/)
- **iPadOS 27.0.1 frameworks:**
  - Linking Coherence: Assignables, BookDataStore, CookingKit, HealthAppHealthDaemon, HealthKit, HealthMenstrualCyclesDaemon, HomePodSettings, JournalShared, JournalUI, NotesEditor, NotesShared, NotesUI, PaperKit, Stickers, UserProfilesCore, WeatherCore, WorkflowKit.
  - Linking PaperKit: Assignables, NotesEditor, NotesShared, NotesUI, PhotosUIPrivate.
  - App executables are not in device-support caches, so iOS Freeform, Journal and similar apps cannot appear in this list. [Local: grep over iPadOS 27.0.1 Symbols](file:///~/Library/Developer/Xcode/iOS%20DeviceSupport/iPad16,8%2027.0.1%20%2824A446%29/arm64e/Symbols/System/Library/)

### Inferences
- Freeform's canvas predates PaperKit and remains Freeform's own: the CRL ObjC engine plus Swift Coherence model. "Freeform on macOS is PaperKit" most concretely means the Mac drawing and markup tool palette is PaperKit's `MarkupToolbarViewController`. Its tool and touch-mode selections are translated into Freeform's own inserts (shapes, lines, text boxes) and PencilKit tools. On iPad the equivalent is probably PencilKit's `PKToolPicker`, which PaperKit also wraps.
- For an app building on PaperKit (such as CAOCAP), PaperKit already provides the same CRDT foundation Freeform builds by hand: `PKStrokeCoherence`, `Capsule`-style documents and `CRDataAsset`. The cost is a set of markup element types that apps cannot extend, which matches earlier findings that PaperKit has no custom elements.

### Gaps
- Coherence is private and undocumented, so semantics (merge rules, the Capsule file format, encryption) are known only from type names. Which iPad UI elements of Freeform are PaperKit-provided on iPadOS (as opposed to PencilKit's PKToolPicker) cannot be confirmed without the iOS binary.
