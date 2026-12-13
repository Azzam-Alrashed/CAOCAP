# What the iOS 27.2 SDK says about the PencilKit tool palette (PKToolPicker) on iPad

Labels used on every fact: **TESTED** (I ran it on the simulator, 2026-12-13), **FROM APPLE** (SDK header, Swift interface, doc comment or Apple documentation), **FROM COMMUNITY** (none used in these notes; no community source was consulted).

Sources, abbreviated below:

- `SDK` = `/Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk` (Xcode 27.2, build 27B52)
- [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- [PKResponderState.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKResponderState.h)
- [PKToolPickerItem.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerItem.h)
- [PKToolPickerCustomItem.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerCustomItem.h)
- [PKToolPickerCustomItemConfiguration.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerCustomItemConfiguration.h)
- [PencilKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Modules/PencilKit.swiftmodule/arm64e-apple-ios.swiftinterface)
- [PaperKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface) (and the `.swiftdoc` beside it for doc comments)
- [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h)
- [UIHoverGestureRecognizer.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIHoverGestureRecognizer.h)
- [SwiftUI.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/SwiftUI.framework/Modules/SwiftUI.swiftmodule/arm64e-apple-ios.swiftinterface)
- [Apple docs: PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- Probe app source and raw log (throwaway, in the session scratchpad): [main.swift](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/main.swift), [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)

Probe setup (applies to every TESTED line): `PaperMarkupViewController` with a `PKToolPicker` attached through `pencilKitResponderState.activeToolPicker` + `toolPickerVisibility = .visible`, same as CAOCAP. Simulator "iPad Pro 11-inch (M5)", iOS 27.2, portrait, 834x1210 pt. Drags were simulated finger touches. A 10 Hz timer logged `frameObscured(in:)`, `isVisible`, and the real palette view frame found by walking the scene's windows. No Apple Pencil, hover or squeeze can be produced in the simulator, so none of that is TESTED.

## Position: what APIs report where the palette is, and when it changes?

### Takeaway
On iPad at regular width, the public API tells you nothing about where the palette is: `frameObscured(in:)` returns `CGRect.null` at every edge, in the corner, and while dragging, and no observer callback fires when the user moves it. The API only gives a real rectangle (and a change callback) when the window is compact width, where the palette is fixed at the bottom.

### Cited Findings

**The whole position API surface (there is nothing else):**

- FROM APPLE: `- (CGRect)frameObscuredInView:(UIView *)view;` (Swift `frameObscured(in:)`), iOS 13.0. Doc comment: "The frame within a specific view that the tool picker covers." Return: "The rect in `view` that the tool picker obscures. Will return `CGRectNull` if no rect is obscured, or the tool picker is movable." — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: `@property (nonatomic, readonly) BOOL isVisible;` iOS 13.0. "Is the tool picker visible." — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: `PKToolPickerObserver` (iOS 13.0, all methods optional, main actor) has exactly five callbacks — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h):
  - `toolPickerFramesObscuredDidChange(_:)` iOS 13.0: "Tells the delegate that the frames the tool picker obscures changed. Note, the obscured frames for a view can also change when that view changes, not just when this delegate method is called."
  - `toolPickerVisibilityDidChange(_:)` iOS 13.0: "Tells the delegate that the tool picker UI changed visibility."
  - `toolPickerSelectedToolItemDidChange(_:)` iOS 18.0
  - `toolPickerIsRulerActiveDidChange(_:)` iOS 13.0
  - `toolPickerSelectedToolDidChange(_:)` iOS 13.0, deprecated 18.0
- FROM APPLE: `addObserver(_:)` / `removeObserver(_:)`, iOS 13.0. "Adding a `PKCanvasView` as an observer, will also set its initial state. Observers are held weakly." — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: Nothing about position was added in iOS 18, 26 or 27. The additions to `PKToolPicker` are: iOS 18.0 `delegate`, `selectedToolItem`, `selectedToolItemIdentifier`, `toolItems`, `accessoryItem`, `init(toolItems:)`; iOS 26.0 `defaultToolItems` (class property), `colorMaximumLinearExposure`. No iOS 27 additions in the header. — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: `PKToolPickerDelegate` (iOS 18.0) has one method, `toolPickerWillDismiss(_:)`, marked `API_AVAILABLE(visionos(2.0)) API_UNAVAILABLE(ios)`. On iOS the delegate protocol is effectively empty. — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: `PKResponderState` (iOS 26.0) has only two properties, `toolPickerVisibility` and `activeToolPicker`. `UIResponder.pencilKitResponderState` is read-only, non-null, iOS 26.0. Nothing about frame or position. — [PKResponderState.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKResponderState.h)
- FROM APPLE: `PKToolPickerVisibility` (iOS 26.0): `.inherited` ("Inherit the tool picker visibility from the next responder"), `.inactive` ("No active tool picker"), `.hidden` ("Tool picker is active but offscreen, and can appear temporarily in response to user actions"), `.visible` ("Tool picker is active and onscreen"). In Swift, `PKResponderState.toolPickerVisibility` is `PKToolPickerVisibility?` and the enum has `mutating func toggle()`. — [PKResponderState.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKResponderState.h); [PencilKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Modules/PencilKit.swiftmodule/arm64e-apple-ios.swiftinterface)
- FROM APPLE: The headers never use the words docked, floating, minimized, compact, regular, edge or position. The only wording is "movable" in the `frameObscuredInView:` return comment (grep over all PencilKit headers). — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: The documentation overview says the picker "manages a draggable palette" and that "a person may reposition it anywhere within the current window." The page does not mention docking, size classes or a minimized state. — [Apple docs: PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- FROM APPLE: `PaperMarkupViewController` (iOS 26.0) conforms to `PKToolPickerObserver` and publicly implements only `toolPickerSelectedToolItemDidChange(_:)` and `toolPickerIsRulerActiveDidChange(_:)`. PaperKit adds no palette-frame API. — [PaperKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface)

**What the probe measured (window coordinates, points):**

| State | Window size, width class | `frameObscured(in:)` | Real palette view frame | Callback fired on arriving here |
|---|---|---|---|---|
| Bottom edge (default) | 834x1210, regular | NULL | (88, 1082, 658x108) | none |
| Left edge | 834x1210, regular | NULL | (20, 288, 108x635) | none |
| Top edge | 834x1210, regular | NULL | (88, 20, 658x108) | none |
| Top edge | 714x1044, regular | NULL | (40, 20, 634x104) | none |
| Right edge | 714x1044, regular | NULL | (590, 216, 104x612) | none |
| Bottom-right corner (small circle) | 714x1044, regular | NULL | (626, 956, 68x68) | none |
| While being dragged | regular | NULL | about 103 to 107 pt square, follows the finger | none |
| Right edge, with custom item + accessory item | 714x1044, regular | NULL | (597, 208, 97x626) | none |
| Bottom (fixed) | 375x1043, compact | (20, 923, 335x100) | (20, 923, 335x100) | `toolPickerFramesObscuredDidChange` |

- TESTED: At regular width `frameObscured(in:)` was `CGRect.null` in every state, including the minimized corner circle. This matches the header's "or the tool picker is movable". — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: Dragging the palette between edges and into a corner at regular width fired zero observer callbacks. The callback counter stayed at 2 through four drags and a tap. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: Shrinking the window to 375 pt wide (compact) fired `toolPickerFramesObscuredDidChange` once, and `frameObscured(in:)` then returned (20, 923, 335x100), identical to the real palette view frame. In compact the palette is a fixed bottom bar with a different layout ("…" and one colour well on the leading side). — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: Callbacks at launch, in order: `toolPickerSelectedToolItemDidChange` (identifier `com.apple.ink.pen`, `isVisible` false) during setup, then `toolPickerVisibilityDidChange` (`isVisible` true). — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: Setting `toolPickerVisibility` to `.hidden`, `.visible`, `.inactive`, `.visible` fired `toolPickerVisibilityDidChange` each time, with `isVisible` false, true, false, true. On hide the palette view slid off the nearest edge (x 597 to 714 in a 714-wide window) rather than being removed. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: Docked margins are 20 pt from the window edge on every edge and in the corner. The palette ignores the safe area: with top safe-area inset 32 it sat at y = 20. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: Tapping the minimized corner circle expanded the palette back to the edge it was last docked on (right edge), not to the nearest edge of the corner. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: The palette can be dragged from its body (a blank area between buttons), not only from the small grab handle. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: The palette is an in-process view. It lives in a second window of the same scene: `UITextEffectsWindow` > `PKPaletteHostView` (fills the window) > `PKDrawingPaletteView`. An app can find it by walking `UIWindowScene.windows` and matching the class name, and `convert(_:to: nil)` gives the frames in the table above, live during a drag. These are private class names, not API. — [main.swift](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/main.swift); [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: In a windowed app, a palette docked at the top edge overlaps the system window controls (the three-dot traffic lights at the top-leading corner). A finger drag starting on the palette's top grab handle (y about 27) moved the whole app window instead of the palette. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)

### Inferences
- For CAOCAP (iPad, regular width) the two public position hooks are dead: `frameObscured(in:)` always says NULL and `toolPickerFramesObscuredDidChange` never fires for a user drag. They only matter if the window is made narrow (compact), which iPadOS windowing allows.
- The only way found to know the palette's position at regular width is reading the private view hierarchy (`PKDrawingPaletteView` frame), polled or key-value observed. It worked on 27.2 but can break in any OS update and is not something Apple documents.
- A creation bar that avoids the palette without private views would have to be designed so that any palette position is acceptable (for example its own draggable or edge-aware placement), since the palette gives no signal.
- The top edge is a poor place to expect the palette in a windowed app, since the system window controls already live there.

### Gaps
- Apple's documentation page for `frameObscured(in:)` could not be fetched (two connection resets), so its Discussion text is not cross-checked. The header comment is the source.
- Not tested with `PKCanvasView` instead of PaperKit, on a real iPad, in landscape, or with a real Apple Pencil. The probe app has a `-canvas` flag for this but it was not run.
- Not tested whether the private palette view's frame can be observed with KVO or needs polling.
- Only one compact width was reached (375 pt, the window's minimum). The exact width at which the palette switches from movable to fixed is unknown.

## Control: can an app set, limit or lock where the palette goes?

### Takeaway
No. There is no public API in the iOS 27.2 SDK to set the palette's position, choose its edge, restrict where it docks, stop it being dragged, or minimize it. The app controls only visibility, appearance, contents and whether state is saved.

### Cited Findings
- FROM APPLE: The full list of settable things on `PKToolPicker`, with what the header says — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h):

| API | Since | What it does (header wording, shortened) |
|---|---|---|
| `init()` | iOS 14.0 | New instance. "If two tool pickers are visible for the same first responder, or the same tool picker is visible in two windows the result is deterministic, but undefined." |
| `init(toolItems: [PKToolPickerItem])` | iOS 18.0 | "the items in desired order that are used to set up the picker. At least one item is required." Duplicate identifiers: only the first is used. |
| `class var defaultToolItems: [PKToolPickerItem]` | iOS 26.0 | "The default tool items for new tool pickers." |
| `toolItems` (read-only) | iOS 18.0 | "All tool items within the picker." Fixed after init. |
| `selectedToolItem`, `selectedToolItemIdentifier` | iOS 18.0 | Get or set the selection. Unknown identifier "has no effect". |
| `isRulerActive` | iOS 13.0 | Ruler toggle. |
| `setVisible(_:forFirstResponder:)` | iOS 13.0 | Visibility per first responder (the older route; `pencilKitResponderState` is the iOS 26 route). |
| `stateAutosaveName: String?` | iOS 14.0 | "The name used to automatically save the tool picker's state in the defaults system. As of iOS 18.0 and visionOS 2.0, setting the value to nil disables auto-save." |
| `overrideUserInterfaceStyle` | iOS 13.0 | Forces light or dark for the palette UI. Default unspecified. |
| `colorUserInterfaceStyle` | iOS 13.0 | Makes the picker "create colors for a canvas view of the specified user interface style". |
| `showsDrawingPolicyControls: Bool` | iOS 14.0 | "the tool picker will show UI that allows the default drawing policy to be changed." Default true. |
| `accessoryItem: UIBarButtonItem?` | iOS 18.0 | "the tool picker will display this item when the tool picker is displayed in supported expanded configurations." |
| `maximumSupportedContentVersion` | iOS 17.0 | Limits selectable tools to a content version. |
| `colorMaximumLinearExposure: CGFloat` | iOS 26.0 | HDR colour picking. Default 1.0. |
| `delegate` | iOS 18.0 | Only method is visionOS-only. |
| `prefersDismissControlVisible` | visionOS 2.0 only | Unavailable on iOS. |
| `class func shared(for:)` | iOS 13.0, deprecated 14.0 | "Create individual instances instead." |

- FROM APPLE: Apple's documentation topic list for `PKToolPicker` contains the same members and no position, docking or dragging API. — [Apple docs: PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- TESTED: The default `stateAutosaveName` of a fresh `PKToolPicker()` is the string `PKPaletteNamedDefaults`. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: Position persisted across launches with the default autosave name: left at the top edge, relaunched, came back at the top edge; left at the right edge, relaunched, came back at the right edge. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: `accessoryItem = UIBarButtonItem(systemItem: .add)` showed a round "+" button directly before the "…" button in the expanded palette (vertical layout on the right edge). It made the palette slightly narrower and taller: 104x612 became 97x626. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)

### Inferences
- `stateAutosaveName` is the nearest thing to a position lever, and it is indirect: it decides whether the user's last position is remembered, not what the position is. Setting it to nil should make the palette start from its default place each launch, but that was not run.
- `accessoryItem` is the one sanctioned way to put an app control inside the palette itself. It is a single `UIBarButtonItem`, shown only in "supported expanded configurations", so it will not appear when the palette is minimized, and whether it shows in compact was not checked.
- Hiding the system palette (`.hidden` or `.inactive`) and drawing an own tool UI that sets `PaperMarkupViewController.drawingTool` is the only route to full control of placement. That gives up Apple's palette.

### Gaps
- Not tested: what `stateAutosaveName = nil` does to the starting position (the probe has a `-noautosave` flag, not run).
- Not tested: whether `accessoryItem` appears in the compact bar or the minimized circle.
- No private API was explored for setting position; none is claimed to exist or not exist.

## Custom items: can `PKToolPickerCustomItem` carry our own image and work alongside PaperKit?

### Takeaway
Yes on both counts, as far as construction goes: a custom item takes an app-drawn image through `imageProvider`, and a picker built with `defaultToolItems + [custom]` attached to `PaperMarkupViewController` ran without problems. A custom item is a selectable "tool" in the tool row, not a button, so the app must react to its selection itself.

### Cited Findings
- FROM APPLE: `PKToolPickerCustomItem : PKToolPickerItem`, iOS 18.0. Members: `init(configuration:)`, `configuration` (read-only), `color: UIColor`, `allowsColorSelection: Bool`, `width: CGFloat`, `reloadImage()`. — [PKToolPickerCustomItem.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerCustomItem.h)
- FROM APPLE: `reloadImage()`: "Causes a new image for this tool item to be requested from `configuration`'s `imageProvider` block." Not needed when `color` or `width` change; "the block will be called automatically when those are mutated." — [PKToolPickerCustomItem.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerCustomItem.h)
- FROM APPLE: Swift `PKToolPickerCustomItem.Configuration` (struct, iOS 18.0) — [PencilKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Modules/PencilKit.swiftmodule/arm64e-apple-ios.swiftinterface); comments from [PKToolPickerCustomItemConfiguration.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerCustomItemConfiguration.h):

| Field | Type | Header comment (shortened) |
|---|---|---|
| `init(identifier:name:)` | | |
| `identifier` | `String` | "For example, com.example.myapp.toolpicker.pencil." |
| `name` | `String` | "A short string suitable for presentation to users as the name of the tool." |
| `imageProvider` | `((PKToolPickerCustomItem) -> UIImage)?` | "Return an image at least 150 points tall to avoid the bottom of the item showing during animations." Accessibility label defaults to `name`; override by setting the image's `accessibilityLabel`. |
| `viewControllerProvider` | `((PKToolPickerCustomItem) -> UIViewController)?` | "A block to provide a view controller above the system controls in the tool attributes popover." |
| `defaultWidth` | `CGFloat` | Default 0. |
| `widthVariants` | `[CGFloat: UIImage]` | Fewer than 2 entries: no width UI. "Provide square images with a size of at least 32pts by 32pts." |
| `defaultColor` | `UIColor` | Default black. |
| `allowsColorSelection` | `Bool` | Default NO. Initial value for the item's mutable property. |
| `toolAttributeControls` | `PKToolPickerCustomItem.ControlOptions` | `.width`, `.opacity`, or none. Controls shown "in UI such as the tool attributes popover, or inline in the picker presented from a pencil squeeze." Defaults to all. |

- FROM APPLE: `PKToolPickerItem` (iOS 18.0) base: `identifier: String` and, from iOS 26.0, `tool: (any PKTool)?` (nullable). `init` unavailable. — [PKToolPickerItem.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerItem.h)
- FROM APPLE: The other item classes: `PKToolPickerInkingItem` (iOS 18.0; `init(type:color:width:identifier:)`, plus `azimuth:` variant iOS 26.0; `inkingTool`; `allowsColorSelection`), `PKToolPickerEraserItem` (iOS 18.0; `init(type:)`, `init(type:width:)`), `PKToolPickerLassoItem` (iOS 18.0), `PKToolPickerRulerItem` (iOS 18.0), `PKToolPickerScribbleItem` (iOS 18.0). — [PencilKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Modules/PencilKit.swiftmodule/arm64e-apple-ios.swiftinterface)
- FROM APPLE: `PaperMarkupViewController.drawingTool: any PKTool` is the tool PaperKit draws with, and the controller observes `toolPickerSelectedToolItemDidChange`. — [PaperKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface)
- TESTED: `PKToolPicker(toolItems: PKToolPicker.defaultToolItems + [custom])` attached to `PaperMarkupViewController` launched and ran. `toolItems` reported 12 identifiers: `com.apple.ink.pen`, `com.apple.ink.monoline`, `com.apple.ink.marker`, `com.apple.tool.eraser`, `com.apple.tool.lasso`, `com.apple.tool.ruler`, `com.apple.ink.pencil`, `com.apple.ink.crayon`, `com.apple.ink.fountainpen`, `com.apple.ink.reedcalligraphy`, `com.apple.ink.watercolor`, then the custom `dev.probe.node`. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)

### Inferences
- The default set has 11 items and the tool row scrolls, so a custom item appended at the end is off-screen at first. Placing it first in the array, or shortening the list, would be needed for it to be seen.
- Since a custom item's `tool` can be nil, what PaperKit does with `drawingTool` when a custom item is selected is not defined in the interface. The app would watch `toolPickerSelectedToolItemDidChange` and switch its own mode.

### Gaps
- Not tested: the custom item was never scrolled into view, tapped or selected, so its on-screen look and PaperKit's behaviour when it is selected are unverified.
- Not tested: `viewControllerProvider` popover, width variants, colour selection.

## Input hooks: Pencil hover, Pencil Pro squeeze, and how the palette uses squeeze

### Takeaway
UIKit and SwiftUI both expose hover (position, height above screen, tilt, roll) and squeeze (with phase and hover pose) as public APIs, and the user's squeeze preference is readable. The palette's own squeeze behaviour is not controllable by API; the SDK only names it: `showContextualPalette`, "a contextual palette of markup tools". PaperKit adds no Pencil input API of its own.

### Cited Findings

**Hover**

- FROM APPLE: `UIHoverGestureRecognizer` (iOS 13.0) — [UIHoverGestureRecognizer.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIHoverGestureRecognizer.h):
  - `var zOffset: CGFloat`, iOS 16.1: "The normalized distance from the screen of the hovering device. This value will be 1 at the maximum distance from the screen and will approach 0 as the device gets closer to the screen. Will always return 0 for devices that don't support z offset."
  - `func azimuthAngle(in: UIView?) -> CGFloat` and `func azimuthUnitVector(in: UIView?) -> CGVector`, iOS 16.4
  - `var altitudeAngle: CGFloat`, iOS 16.4
  - `var rollAngle: CGFloat`, iOS 17.5: "The roll angle for the Pencil Pro is relative to the angle it has when the pencil becomes active/wakes up."
- FROM APPLE: SwiftUI has `onContinuousHover(coordinateSpace:perform:)`. — [SwiftUI.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/SwiftUI.framework/Modules/SwiftUI.swiftmodule/arm64e-apple-ios.swiftinterface)
- FROM APPLE: `UIPencilInteraction.prefersHoverToolPreview: Bool` (class property, iOS 17.5): "The user's preference for if hovering with pencil should show a preview of the current drawing tool as set in Settings app". — [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h)

**Squeeze and double tap**

- FROM APPLE: `UIPencilInteraction` (iOS 12.1) is a `UIInteraction` added to a view. `init(delegate:)` iOS 17.5; `delegate`; `isEnabled`. — [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h)
- FROM APPLE: Delegate methods — [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h):
  - `pencilInteraction(_:didReceiveSqueeze: UIPencilInteraction.Squeeze)`, iOS 17.5: "Called when the user squeezes side of the pencil if the interaction's view is in a visible view hierarchy. The delegate may do anything in this method. To perform the user's preferred squeeze action (as set in Settings), consult the `preferredSqueezeAction` class property".
  - `pencilInteraction(_:didReceiveTap: UIPencilInteraction.Tap)`, iOS 17.5
  - `pencilInteractionDidTap(_:)`, iOS 12.1, deprecated 17.5
- FROM APPLE: `UIPencilInteraction.Squeeze` (iOS 17.5): `timestamp`, `phase: UIPencilInteraction.Phase` (`.began`, `.changed`, `.ended`, `.cancelled`), `hoverPose: UIPencilHoverPose?` ("Returns `nil` if the pencil was not in hover range or if hover is not supported on the device"). — [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h)
- FROM APPLE: `UIPencilHoverPose` (iOS 17.5): `location: CGPoint` (in the interaction's view; "If the pencil is removed from hover range during a continuous interaction, this will be the last reported location"), `zOffset`, `azimuthAngle`, `azimuthUnitVector`, `altitudeAngle`, `rollAngle`. — [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h)
- FROM APPLE: Class properties: `preferredTapAction` (iOS 12.1), `preferredSqueezeAction` (iOS 17.5, "The user's preferred squeeze action as set in Settings app"), `prefersPencilOnlyDrawing` ("as set in Settings app or the system tool picker"). — [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h)
- FROM APPLE: `UIPencilPreferredAction` cases: `.ignore`, `.switchEraser`, `.switchPrevious`, `.showColorPalette`, `.showInkAttributes` (iOS 16.0), `.showContextualPalette` (iOS 17.5: "Show a contextual palette of markup tools, or undo/redo options if tools are not available"), `.runSystemShortcut` (iOS 17.5). — [UIPencilInteraction.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/UIKit.framework/Headers/UIPencilInteraction.h)
- FROM APPLE: SwiftUI equivalents exist: `onPencilSqueeze(perform:)` with `PencilSqueezeGesturePhase` (`.active(value)`, `.ended(value)`, `.failed`), all iOS 17.5, `PencilSqueezeGestureValue.hoverPose: PencilHoverPose?`, `onPencilDoubleTap(perform:)` with `PencilDoubleTapGestureValue.hoverPose`, and `PencilPreferredAction` (`.switchEraser`, `.switchPrevious`, `.showColorPalette`, `.showInkAttributes`, `.showContextualPalette`, `.runSystemShortcut`, `.ignore`). — [SwiftUI.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/SwiftUI.framework/Modules/SwiftUI.swiftmodule/arm64e-apple-ios.swiftinterface)

**How the palette uses squeeze**

- FROM APPLE: The only PencilKit header text about it is on `toolAttributeControls`: controls are presented "in UI such as the tool attributes popover, or inline in the picker presented from a pencil squeeze." So PencilKit has a squeeze-presented picker, and custom items appear in it with their attribute controls. — [PKToolPickerCustomItemConfiguration.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPickerCustomItemConfiguration.h)
- FROM APPLE: `PKToolPickerVisibility.hidden`: "Tool picker is active but offscreen, and can appear temporarily in response to user actions." — [PKResponderState.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKResponderState.h)
- FROM APPLE: PaperKit's Pencil-related surface is touch routing only: `directTouchMode`, `indirectPointerTouchMode` (`TouchMode`, with a `.drawing` case, "Draw with the PencilKit tool"), `directTouchAutomaticallyDraws`, and the delegate's `paperMarkupViewControllerDidBeginDrawing`. No hover, squeeze or `UIPencilInteraction` symbols appear in the PaperKit interface (grep for hover, squeeze, UIPencil returned nothing). — [PaperKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface)
- FROM APPLE: `PKCanvasView` drawing policy comment: "When a tool picker is visible, this policy respects `UIPencilInteraction.prefersPencilOnlyDrawing`." — [PKCanvasView.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKCanvasView.h)

### Inferences
- `.hidden` visibility looks designed for exactly the squeeze case: the palette stays off-screen but "can appear temporarily in response to user actions", which most plausibly means the squeeze mini palette at the pencil tip. That would let a creation bar own the screen edge while Pencil Pro users still get Apple's tools on squeeze. This link between `.hidden` and squeeze is my reading, not stated in the header.
- An app's own `UIPencilInteraction` on the canvas could place its own UI at `squeeze.hoverPose.location`. Whether the app's delegate and the system's squeeze palette both fire, or one wins, is not stated in the headers.

### Gaps
- Nothing in this section is TESTED. The simulator cannot produce Pencil hover or squeeze; this needs the real iPad with Pencil Pro.
- The SDK does not say where the squeeze palette appears, what it contains, or how an app can turn it off or reposition it. No API for that was found.
- Unknown: whether adding an own `UIPencilInteraction` to a view hosting PaperKit suppresses PaperKit/PencilKit's built-in squeeze handling.

## RTL: what the headers say about layout direction for the tool picker

### Takeaway
The PencilKit headers say nothing at all about layout direction. `PKToolPicker` is an `NSObject`, not a view, so it has no `semanticContentAttribute`. In the probe run in Arabic, the palette kept its physical position (right edge stayed right edge) while its contents localized.

### Cited Findings
- FROM APPLE: A grep of every PencilKit header for `rightToLeft`, `semanticContent`, `layoutDirection`, `RTL` returns no matches. — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: `@interface PKToolPicker : NSObject`. It exposes no view, so there is no `semanticContentAttribute` or trait override to set on it. — [PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)
- FROM APPLE: The only RTL symbol near this area is in PaperKit rendering, unrelated to the palette: `RenderingOptions.rightToLeftLayoutDirection: Bool` and `init(darkUserInterfaceStyle:layoutRightToLeft:)`, iOS 26.0 ("Use a right to left layout direction for rendering"). — [PaperKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface)
- TESTED: Launched with `-AppleLanguages (ar)`; the view's `traitCollection.layoutDirection` was `.rightToLeft`. The palette, last left on the right edge in an English run, reappeared on the right edge (x = 590 to 597 in a 714-wide window). The saved position is physical and is not mirrored. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)
- TESTED: In Arabic the palette's contents did localize: the marker's label changed from "80" to what look like Arabic-Indic digits (read from a small screenshot, so treat the digit reading as likely, not certain) and the colour swatch grid order was mirrored compared with the English run. In the compact bottom bar under Arabic, the "…" button and colour well sat at the left end. — [probe.log](file:///private/tmp/claude-501/s/669293030521/scratchpad/palette-probe/probe.log)

### Inferences
- An Arabic-first layout cannot assume the palette sits on a "leading" side. Where it is depends only on where the user last dropped it.
- Because the palette is an in-process view tree, it follows the app's language for its contents with no extra work.

### Gaps
- Not tested: the default first-launch position under Arabic on a clean install (the probe's first Arabic run inherited a saved position from an English run). The default in English was the bottom edge, centred.
- Not tested: whether the horizontal (top/bottom) expanded layout orders undo/redo, tools and colours in mirror image under Arabic; only the vertical and compact layouts were seen in Arabic.
- Apple's documentation was not searched for any RTL statement about the tool picker.
