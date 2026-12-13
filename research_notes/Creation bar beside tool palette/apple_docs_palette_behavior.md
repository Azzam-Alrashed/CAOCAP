# Apple's documented behavior of the PencilKit tool palette (PKToolPicker) on iPad, and how apps should lay out controls around it

Research date: 2026-12-13. Target: iPadOS 27.2.

How to read the labels:
- **FROM APPLE** = Apple developer docs, WWDC transcripts, HIG, Apple Support user guides. Quotes were read directly from the page or transcript on 2026-12-13.
- **FROM COMMUNITY** = developer forum posts by non-Apple people, Stack Overflow, press. Less certain.
- HIG pages carry no OS version; they were read in their current (December 2026) state, so they describe iPadOS 26/27 design.
- Apple doc pages give "introduced in" versions; these are noted per fact.
- WWDC timestamps are approximate (minute:second of the transcript line).

Source URLs used repeatedly:
- PKToolPicker: https://developer.apple.com/documentation/pencilkit/pktoolpicker
- WWDC19 session 221 "Introducing PencilKit": https://developer.apple.com/videos/play/wwdc2019/221/
- WWDC20 session 10107 "What's new in PencilKit": https://developer.apple.com/videos/play/wwdc2020/10107/
- WWDC24 session 10214 "Squeeze the most out of Apple Pencil": https://developer.apple.com/videos/play/wwdc2024/10214/
- WWDC25 session 285 "Meet PaperKit": https://developer.apple.com/videos/play/wwdc2025/285/
- WWDC25 session 208 "Elevate the design of your iPad app": https://developer.apple.com/videos/play/wwdc2025/208/
- WWDC25 session 282 "Make your UIKit app more flexible": https://developer.apple.com/videos/play/wwdc2025/282/
- WWDC26 session 372 "Unwrap PaperKit": https://developer.apple.com/videos/play/wwdc2026/372/
- WWDC26 session 203 "Read between the strokes with PencilKit": https://developer.apple.com/videos/play/wwdc2026/203/
- HIG Apple Pencil and Scribble: https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble
- iPad User Guide, Markup page, iPadOS 27: https://support.apple.com/guide/ipad/draw-and-handwrite-with-markup-ipad6350b8dc/27/ipados/27
- iPad User Guide, Markup page, iPadOS 26: https://support.apple.com/guide/ipad/write-and-draw-in-documents-ipad6350b8dc/26/ipados/26

## 1. Palette behavior as documented: docking, minimizing, the menu options, remembered position, compact vs regular, changes by OS version

### Takeaway
Apple documents only the broad strokes: on iPad (regular width) the palette floats, can be dragged "to any edge", and can auto-minimize; in compact width it is fixed at the bottom. Corner-minimize, snapping to four edges, vertical layout on side edges and remembered position are NOT described in any Apple source found; they are observed behavior only, and the one API that sounds related (`stateAutosaveName`) has a one-line description that does not say what "state" includes.

### Cited Findings

Class-level description (FROM APPLE, current docs, class available since iPadOS 13)
- "A `PKToolPicker` manages a draggable palette that displays drawing tools, colors, and additional options." — [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- "While the palette is onscreen, a person may reposition it anywhere within the current window." — [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- "Each window manages its own tool picker, and the window's first responder determines the visibility of that tool picker." When a registered object becomes first responder, the picker "automatically adds its palette view to the current window." — [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- "The tool picker doesn't display in Mac apps built with Mac Catalyst." — [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)

Floating and docking, iPadOS 13 (FROM APPLE; 2019, may be outdated in detail)
- "With a single finger, I can drag it around the screen to where it's comfortable." (about 12:38) — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- "It floats above everything. I can drag it from edge to edge or even dock it to the bottom to really let it get out of my way." (about 18:06) — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- The picker "is not a view. Rather, it's an object that shows or hides the view"; "it's very similar to the keyboard in that its visibility is based off of first responder." (about 21:43) — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)

Compact vs regular (FROM APPLE; iPadOS 13, 2019)
- "In the regular size class that it floats above everything, you can move it around. However, in the compact size class, it's actually fixed and docked to the bottom." (about 24:02) — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- "In the regular size class that undo/redo buttons are actually baked inside of the palette ... However, in the compact size class, they're not in the palette at all." (about 25:15) — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- HIG, current: "In a regular environment, the tool picker includes undo and redo buttons, but in a compact environment it doesn't." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)

Moving and minimizing, as told to users (FROM APPLE; Apple calls it the "Markup toolbar" in the user guide)
- iPadOS 27 guide: "Move the Markup toolbar: Drag the toolbar to any edge of the screen. (Drag from the edge of the toolbar closest to the center of the screen.)" — [iPad User Guide, iPadOS 27](https://support.apple.com/guide/ipad/draw-and-handwrite-with-markup-ipad6350b8dc/27/ipados/27)
- iPadOS 27 guide: "Collapse the toolbar automatically: Tap [menu icon], then turn on Auto-minimize. To show the full toolbar again, tap the minimized version." — [iPad User Guide, iPadOS 27](https://support.apple.com/guide/ipad/draw-and-handwrite-with-markup-ipad6350b8dc/27/ipados/27)
- iPadOS 27 guide: "If the toolbar is minimized, tap its minimized version." — [iPad User Guide, iPadOS 27](https://support.apple.com/guide/ipad/draw-and-handwrite-with-markup-ipad6350b8dc/27/ipados/27)
- iPadOS 26 guide words the same two things slightly differently: "(Drag from the middle edge of the toolbar closest to the center of the screen.)" and "Automatically minimize the toolbar when you're drawing or entering text: Tap [menu icon], then turn on Auto-minimize." — [iPad User Guide, iPadOS 26](https://support.apple.com/guide/ipad/write-and-draw-in-documents-ipad6350b8dc/26/ipados/26)
- Hide control differs by version: iPadOS 26 says "Hide the toolbar: Tap [icon] or Done"; iPadOS 27 says "Hide the toolbar: Tap [icon] or [icon]" (two icons, no "Done" word). The icons are images and could not be read as text. — [iPadOS 26 guide](https://support.apple.com/guide/ipad/write-and-draw-in-documents-ipad6350b8dc/26/ipados/26); [iPadOS 27 guide](https://support.apple.com/guide/ipad/draw-and-handwrite-with-markup-ipad6350b8dc/27/ipados/27)
- The same "drag to any edge" and "Auto-minimize" instructions appear in the iPadOS 16 edition of the guide (per search result summary of that edition), so this behavior has been stable since at least iPadOS 16. — [iPad User Guide, iPadOS 16](https://support.apple.com/en-kz/guide/ipad/draw-in-apps-ipad6350b8dc/16.0/ipados)
- The accessory button "will be hidden when the picker is minimized." (iPadOS 18, about 4:52) — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)

"Draw with Finger" switch (FROM APPLE; iPadOS 14 and later)
- The finger/Pencil preference is "surfaced in the tool picker. This toggles the global setting ... So when the Draw with Finger switch is toggled on in Notes, then that means it will also be turned on across the system." (about 4:40) — [WWDC20 10107](https://developer.apple.com/videos/play/wwdc2020/10107/)
- To hide it: "set PKToolPicker.showsDrawingPolicyControls to false. By default, it will always be true on iPads." (about 6:48) — [WWDC20 10107](https://developer.apple.com/videos/play/wwdc2020/10107/)
- Doc abstract: "A Boolean value that indicates whether the default drawing policy UI is visible." (iPadOS 14+) — [showsDrawingPolicyControls](https://developer.apple.com/documentation/pencilkit/pktoolpicker/showsdrawingpolicycontrols)

Remembering state (FROM APPLE)
- `stateAutosaveName` (iPadOS 14+), full text of the page: "The name used to automatically save the tool picker's state in the defaults system." No discussion section; it does not say whether position, minimized state or only tools/colors are saved. — [stateAutosaveName](https://developer.apple.com/documentation/pencilkit/pktoolpicker/stateautosavename)
- Since iPadOS 14 apps create their own picker instances: "you can now have independent PKToolPickers with their own state"; "you must always retain your own tool picker instance." The examples of "state" given are selected tool, drawing-policy controls and colour interface style; position is not mentioned. (about 6:48 to 9:00) — [WWDC20 10107](https://developer.apple.com/videos/play/wwdc2020/10107/)

What changed, by version (FROM APPLE)
- iPadOS 13 (2019): palette introduced, floating + dock to bottom, `shared(for:)` one picker per window (now deprecated). — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/); [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- iPadOS 14 (2020): own `PKToolPicker()` instances, Draw with Finger switch, `showsDrawingPolicyControls`, `stateAutosaveName`, new colour picker. — [WWDC20 10107](https://developer.apple.com/videos/play/wwdc2020/10107/)
- iPadOS 17.5 (2024, Apple Pencil Pro): squeeze shows the palette at the Pencil tip; `preferredSqueezeAction`, `prefersHoverToolPreview`, `UICanvasFeedbackGenerator` all introduced in 17.5. — [UIPencilInteraction](https://developer.apple.com/documentation/uikit/uipencilinteraction); [UICanvasFeedbackGenerator](https://developer.apple.com/documentation/uikit/uicanvasfeedbackgenerator)
- iPadOS 18 (2024): `init(toolItems:)` to choose and order tools, custom tool items, `accessoryItem` — "An optional button that appears at the trailing edge of the tool picker", shown "when enough space is available". — [accessoryItem](https://developer.apple.com/documentation/pencilkit/pktoolpicker/accessoryitem); [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- iPadOS 26 (2025): `PKResponderState` on any `UIResponder` with `activeToolPicker` and `toolPickerVisibility` (`.visible`, `.hidden`, `.inactive`). `.hidden` = "Tool picker is active but offscreen, and can appear temporarily in response to user actions." — [PKToolPickerVisibility](https://developer.apple.com/documentation/pencilkit/pktoolpickervisibility); [PKResponderState](https://developer.apple.com/documentation/pencilkit/pkresponderstate)
- iPadOS 26: the hidden state lets the picker stay "hidden yet fully functional — still responding to interactions like double-tap and squeeze gestures — and allows any app to support the mini tool picker experience." (about 4:12) — [WWDC25 285](https://developer.apple.com/videos/play/wwdc2025/285/)
- iPadOS 26: new reed pen "available in the tool palette". — [Apple Newsroom, iPadOS 26](https://www.apple.com/uk/newsroom/2025/06/ipados-26-introduces-powerful-new-features-that-push-ipad-even-further)
- iPadOS 27 (June 2026): the PencilKit update notes list only stroke identity, selection, erase-along-path, bezier conversion and handwriting recognition. No tool picker changes are listed. — [PencilKit updates](https://developer.apple.com/documentation/updates/pencilkit)
- iPadOS 27 PaperKit update notes list the data model, markup elements and adornments. No tool picker or palette changes. — [PaperKit updates](https://developer.apple.com/documentation/updates/paperkit)
- `prefersDismissControlVisible` (a dismiss button on the picker) exists on visionOS 2.0+ only, not iPadOS. — [prefersDismissControlVisible](https://developer.apple.com/documentation/pencilkit/pktoolpicker/prefersdismisscontrolvisible)

Position cannot be set by the app (FROM COMMUNITY, less certain)
- A 2019 Stack Overflow question reports the picker always starts at the bottom; a later comment says position cannot be changed on iPhone. No API for initial position was found in Apple's docs either. — [Stack Overflow mirror, question 58234161](https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/58234161/initial-position-for-pktoolpicker-pencilkit)

### Inferences
- The project's simulator observations (snap to nearest of four edges, vertical on left/right, small circle in a corner, position remembered across launches) go beyond what Apple documents. Apple's only written promises are "drag to any edge" and "Auto-minimize". Treat the rest as behavior that can change without notice between iPadOS versions.
- Since PKToolPicker has no public API to read or set dock edge, orientation or minimized state (the full topic list of the class was checked), the creation bar cannot ask the palette where it is, apart from `frameObscured(in:)` (see question 2).
- Whether remembered position is tied to `stateAutosaveName` is unknown. It can be tested cheaply: set two different autosave names and see whether position follows the name.
- The wording change between the iPadOS 26 and 27 user guides ("Done" replaced by an icon; "middle edge" becomes "edge") suggests small visual changes to the palette in iPadOS 27, but no Apple text describing a redesign was found.

### Gaps
- No Apple source found that describes minimizing by dragging to a corner, the four-edge snap, or the vertical layout on side edges.
- No Apple source found that says position is remembered, or whether it is per app, per picker instance, per window or system-wide.
- The full list of items in the palette's "…" menu on iPadOS 27 could not be confirmed from text (icons are images in the user guide). Confirmed by name: Auto-minimize (user guide) and Draw with Finger (WWDC20). Other items were not verified.
- No Apple text found describing a Liquid Glass redesign of the palette specifically in iPadOS 26, or any "new palette layout" in iPadOS 17, 18 or 27. The HIG only says standard system components pick up Liquid Glass automatically (see question 6).

## 2. What Apple tells developers to do about content and controls hidden by the palette

### Takeaway
Apple's guidance is aimed at the compact (docked at bottom) case: listen for `toolPickerFramesObscuredDidChange`, call `frameObscured(in:)`, adjust frame or insets, and show your own undo/redo. For the floating iPad case Apple's stated position is that people "can just move the Tool Picker out of the way"; no Apple source says what `frameObscured(in:)` returns while floating.

### Cited Findings
- `frameObscured(in:)` (iPadOS 13+): "Returns the portion of the specified view that the tool picker obscures." Return value: "The portion of `view` (in its own coordinate space) obscured by the palette." Discussion: "Because the palette is transparent in places, part of your view's content may continue to show through in the specified rectangle." FROM APPLE — [frameObscured(in:)](https://developer.apple.com/documentation/pencilkit/pktoolpicker/frameobscured(in:))
- `toolPickerFramesObscuredDidChange(_:)` (iPadOS 13+): "Tells the observer when the area that the tool picker obscures changes." FROM APPLE — [toolPickerFramesObscuredDidChange](https://developer.apple.com/documentation/pencilkit/pktoolpickerobserver/toolpickerframesobscureddidchange(_:))
- Other observer callbacks: `toolPickerVisibilityDidChange(_:)`, `toolPickerSelectedToolItemDidChange(_:)`, `toolPickerIsRulerActiveDidChange(_:)`. FROM APPLE — [PKToolPickerObserver](https://developer.apple.com/documentation/pencilkit/pktoolpickerobserver)
- Regular size class: "maybe it's obscuring some of the photo in the regular size class. But you can just move the Tool Picker out of the way, so it's fine." (about 24:28, iPadOS 13) FROM APPLE — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- Compact size class: "make sure to adjust your view's frame or your scroll view insets to account for the obscured frame from the Tool Picker." (about 24:45) FROM APPLE — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- When the callback fires: "You'll get this whenever you move from floating to docked. At that point, you can adjust your content accordingly by asking for the frame obscured in your view." (about 24:59) FROM APPLE — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- Undo/redo: "make sure in the compact size classes that you show your own undo and redo buttons." (about 25:31) FROM APPLE — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- HIG, current: "Consider displaying custom undo and redo buttons when your app runs in a compact environment ... You might also consider supporting the standard 3-finger undo/redo gesture." FROM APPLE — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- Accessory actions must exist elsewhere too: "The actions you provide here should also be available elsewhere in your app's UI, since this button will be hidden when the picker is minimized." (iPadOS 18, about 4:52) FROM APPLE — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- Apple's intended place for "insert" actions next to the pens is the accessory item: "Use this button to display canvas actions that aren't drawing tools, like inserting a text box or setting the background." FROM APPLE — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- Doc wording for the same: "such as showing a menu for adding different shapes to the canvas." FROM APPLE — [accessoryItem](https://developer.apple.com/documentation/pencilkit/pktoolpicker/accessoryitem)
- PaperKit follows that pattern on iPadOS 26: the accessory item is a button that presents `MarkupEditViewController` (the insertion menu) "as a popover", anchored "to the bar button item I added to the tool picker". (about 4:12) FROM APPLE — [WWDC25 285](https://developer.apple.com/videos/play/wwdc2025/285/)
- `MarkupEditViewController` (iPadOS 26+): "A view controller that manages the interface for inserting content into a canvas." Has `init(supportedFeatureSet:additionalActions:)`. FROM APPLE — [MarkupEditViewController](https://developer.apple.com/documentation/paperkit/markupeditviewcontroller)
- Reported problem: a developer says `toolPickerFramesObscuredDidChange` "never seems to get called" on iPhone although the visibility callback fires; the reply in the thread points to calling `frameObscured(in:)` directly. Read through a search summary only; the thread page could not be loaded. FROM COMMUNITY (forum), less certain — [Apple Developer Forums thread 785194](https://developer.apple.com/forums/thread/785194)
- Reported problem: a Stack Overflow asker got `(inf, inf, 0.0, 0.0)` from `frameObscured(in:)`; the single answer suggests waiting until the picker has finished animating. FROM COMMUNITY, less certain — [Stack Overflow mirror, question 71481809](https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/71481809/swift-get-pktoolpicker-position)
- A forum thread asks how to get the tool picker's height/position on iPad; per search summary the answer points to `updateLayout(for:)` in Apple's PencilKit sample and to `accessoryItem`, not to a way of reading the floating frame. Thread page could not be loaded. FROM COMMUNITY, less certain — [Apple Developer Forums thread 687052](https://developer.apple.com/forums/thread/687052)

### Inferences
- The `(inf, inf, 0, 0)` value in the community report is what `CGRect.null` prints as. Together with Apple's "you'll get this whenever you move from floating to docked", this suggests (not confirmed) that the palette reports a null rect while floating on iPad and a real rect only when docked/compact. This must be tested on iPadOS 27.2 before the creation bar relies on it.
- If `frameObscured(in:)` does return null while floating, there is no public way to know where the palette is, so "avoid the palette" logic is not possible; the creation bar would need a fixed home that the palette rarely covers, or be movable by the person (which the HIG recommends anyway, see question 6).
- Apple's own answer to "I want Note/Shape/Text/Line next to the pens" is the single trailing accessory button opening a popover. A separate second bar is a deliberate departure from that pattern, with the known cost that Apple gives no coordination API for it.

### Gaps
- No Apple statement found on whether `frameObscured(in:)` reports a frame while the palette floats on iPad, or what it reports when minimized to a corner.
- The two forum threads (785194, 687052) could not be opened directly (connection resets); only search summaries were read.

## 3. Right-to-left: does the palette mirror, its default dock edge, HIG rules for RTL toolbars and controls that should not mirror

### Takeaway
No Apple documentation says how the palette behaves in Arabic or other RTL languages, nor what its default edge is. The HIG says system components flip automatically and gives clear rules about what to flip and what not to flip; one forum bug report suggests the palette's contents do mirror when the device language is RTL.

### Cited Findings
- "System-provided UI frameworks support right-to-left (RTL) by default, allowing system-provided UI components to flip automatically in the RTL context." FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- "Flip controls that help people navigate or access items in a fixed order." (back, next/previous) FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- "Flip controls that show progress from one value to another." (sliders, progress indicators) FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Do not flip: "Preserve the direction of a control that refers to an actual direction or points to an onscreen area." FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Do not flip: "In general, avoid flipping interface icons that depict real-world objects." and "most people are right-handed, so flipping an icon that shows a right-handed tool isn't necessary and might be confusing." FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Do not flip: "Don't flip logos or universal signs and marks." (checkmark given as example) FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Tools with handedness: "If your custom interface icon includes a component that can imply handedness, like a tool, consider preserving the orientation of the tool while flipping the base image if necessary." FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Flip icons that show text direction or motion: "Flip interface icons that represent text or reading direction." and "Flip an interface icon that shows forward or backward motion." FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Ordered images: "Reverse the positions of images when their order is meaningful." FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Arabic text beside Latin capitals: "it often works well to increase the RTL font size by about 2 points." FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- SF Symbols give "variants for the RTL context and localized symbols for Arabic and Hebrew". FROM APPLE — [HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- Toolbar positions are defined as leading/center/trailing, not left/right: "pin them to the leading edge, center, or trailing edge". FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- The palette's accessory button is defined by "trailing edge", i.e. in layout-direction terms. FROM APPLE — [accessoryItem](https://developer.apple.com/documentation/pencilkit/pktoolpicker/accessoryitem)
- Default position: Apple's 2019 demo shows the palette starting "at the bottom" on iPad (LTR demo). FROM APPLE (iPadOS 13) — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- Bug report, iOS 18 betas 3 to 7 (July to August 2024): inside `QLPreviewController`, "The Pencil Kit element is not mirrored when app language is RTL Language" when the device is LTR and only the app language is set to RTL; the reporter adds that if the device language is RTL it works, and with device RTL + app LTR the PencilKit element renders RTL. Not reproducible on iOS 17.5.1. An Apple DTS engineer acknowledged the report (FB14452847) without a fix or workaround. FROM COMMUNITY (forum post; Apple reply is acknowledgement only), less certain, and about Quick Look's embedded palette, not a directly created PKToolPicker — [Apple Developer Forums thread 760271](https://developer.apple.com/forums/thread/760271)

### Inferences
- The forum report implies the palette's content normally does mirror in RTL (the bug was that it followed the device language instead of the per-app language). So in Arabic the tool order and the accessory button side are probably reversed. Status on iPadOS 27.2 is unknown and needs a direct test with (a) device in Arabic and (b) device in English + app in Arabic, because CAOCAP is Arabic first and many people run an English device.
- Mirroring of contents is a different thing from where the palette docks. Because position is chosen by the person (drag to any edge) and appears to be remembered, the dock edge is likely not mirrored; only a first-launch default could differ. Not verified.
- For the creation bar: the order Note, Shape, Text, Line has no inherent reading-order meaning, but HIG logic says a horizontal bar built with leading/trailing layout will flip automatically, and the icons for real-world objects (note, shapes) should not be flipped, while a text icon should use the Arabic-localized symbol variant.

### Gaps
- No Apple documentation found on PKToolPicker and RTL: no statement on mirroring, default dock edge in RTL, or vertical layout order.
- Whether the iOS 18 beta bug (per-app language ignored) was fixed in iOS 18 release, 26 or 27 is unknown.

## 4. Windowing on iPadOS 26/27: resized windows, tiling, Stage Manager, window controls, safe areas and layout guides

### Takeaway
Apple says nothing specific about the palette in resizable windows beyond "each window manages its own tool picker" and that it can be moved "anywhere within the current window"; the compact/regular rule from 2019 is the only documented size-dependent behavior. For custom controls, Apple's rule is firm: keep them clear of the window controls at the top leading corner, using the iPadOS 26 corner-adaptation layout guides, and stay inside the safe area.

### Cited Findings
- "Each window manages its own tool picker"; reposition "anywhere within the current window." FROM APPLE — [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- Size-class rule (2019): regular = floats, compact = "fixed and docked to the bottom." FROM APPLE (iPadOS 13) — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- Size classes on iPad depend on the window: "The system sets size classes based on the device type, Windows configuration, and Multitasking state"; people "can resize an iPad app when multitasking in iPadOS". FROM APPLE — [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
- iPadOS windowing modes: "Full screen" or "Windowed. People can freely resize app windows ... The system remembers window size and placement even when an app is closed." FROM APPLE — [HIG Windows](https://developer.apple.com/design/human-interface-guidelines/windows)
- "Make sure window controls don't overlap toolbar items. When windowed, app windows include window controls at the leading edge of the toolbar. If your app has toolbar buttons at the leading edge, they might be hidden by window controls when they appear. To prevent this, instead of placing buttons directly on the leading edge, move them inward when the window controls appear." FROM APPLE — [HIG Windows](https://developer.apple.com/design/human-interface-guidelines/windows)
- "Avoid creating custom window UI ... don't try to replicate the system-provided appearance." FROM APPLE — [HIG Windows](https://developer.apple.com/design/human-interface-guidelines/windows)
- iPadOS 26: "On the top left of every window, you'll find the new window controls. They become larger on tap ... If you press and hold, they expand even further, showing a set of shortcuts." (about 5:05) FROM APPLE — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)
- iPadOS 26: "Window controls will appear on the leading edge of your app toolbar. Any existing controls will shift to the right to make room and avoid occlusion." FROM APPLE — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)
- iPadOS 26, apps not updated: "the system will increase the safe area above the toolbar and place the window controls on its leading edge ... this placement above the toolbar only exists for compatibility." Advice: "Wrap your toolbar around window controls." FROM APPLE — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)
- iPadOS 26: "Every app that supports multitasking now shows a handle in the bottom right corner. Dragging this will start resizing the app into a window." FROM APPLE — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)
- iPadOS 26 UIKit: "Your UI should also adapt to the window control, regardless of its style. To ensure that your UI is not occluded, use a layout guide that accounts for the window control ... a layout margins guide with a horizontal corner adaptation. This layout guide is great for bar-like content at the top of a scene, which should be inset from the trailing edge of the window control." (about 12:21) FROM APPLE — [WWDC25 282](https://developer.apple.com/videos/play/wwdc2025/282/)
- The API behind that: `UIView.LayoutRegion` (iPadOS 26+) with `margins(cornerAdaptation:)`, `safeArea(cornerAdaptation:)`, `readableContent(cornerAdaptation:)`; the doc pages have declarations only, no prose. FROM APPLE — [UIView.LayoutRegion](https://developer.apple.com/documentation/uikit/uiview/layoutregion); [margins(cornerAdaptation:)](https://developer.apple.com/documentation/uikit/uiview/layoutregion/margins(corneradaptation:))
- A scene can state a window-control style preference with `preferredWindowingControlStyle(for:)` (iPadOS 26+). FROM APPLE — [preferredWindowingControlStyle(for:)](https://developer.apple.com/documentation/uikit/uiwindowscenedelegate/preferredwindowingcontrolstyle(for:))
- Safe area: "A crucial step in making your UI adaptable is to ensure that content remains within the safe area"; content outside "is vulnerable to getting covered". (about 10:49) FROM APPLE — [WWDC25 282](https://developer.apple.com/videos/play/wwdc2025/282/)
- HIG: "A safe area defines the area within a window that isn't covered on the edge by a hardware feature or another view within the window, like a toolbar, tab bar, or status bar." FROM APPLE — [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
- "When your UI is adaptive, the interface orientation should be redundant." FROM APPLE — [WWDC25 282](https://developer.apple.com/videos/play/wwdc2025/282/)

### Inferences
- In a narrow tiled or floating window the app becomes horizontally compact, so by the 2019 rule the palette should switch to its fixed bottom-docked form (no undo/redo, real `frameObscured` rect). The creation bar therefore needs two layouts: one for the floating-palette case and one for the bottom-docked case, switching on horizontal size class, not on device or orientation. Whether the 2019 rule still holds exactly on iPadOS 27.2 needs a test.
- "Leading edge" for window controls means top-right in Arabic if the scene is laid out RTL; Apple's talk says "top left" in an LTR demo. Which corner the controls use in an RTL app on iPadOS 27.2 was not confirmed by any source and should be checked in the simulator, since it decides which top corner the creation bar must avoid.
- The bottom-right corner hosts the system resize handle in iPadOS 26 (LTR wording); a floating bar or a minimized palette circle parked there may compete with it. Apple gives no guidance on this.
- The palette is system UI that draws above the app's views and is not part of the safe area (nothing in the safe-area docs mentions it), so safe-area layout alone will not keep the creation bar clear of it.

### Gaps
- No Apple source found describing palette behavior in Split View/tiled windows, Stage Manager, Slide Over or near the window controls, or whether the palette itself avoids the window controls and resize handle.
- No Apple source found on whether palette position is remembered per window size or re-clamped after a resize.
- No prose documentation exists yet on the `UIView.LayoutRegion` pages; behavior is described only in WWDC25 282.

## 5. Input: hover, squeeze, double tap, barrel roll, pointer, keyboard, and the APIs for custom tool UIs

### Takeaway
PKToolPicker gets hover preview, squeeze-at-the-tip, double tap and barrel roll "with no additional code"; a custom bar gets none of it automatically and should use `UIPencilInteraction` (respecting the person's Settings choices), `UIHoverGestureRecognizer` and `UICanvasFeedbackGenerator`. Nothing was found from Apple on keyboard shortcuts for the palette or on palette-specific pointer behavior.

### Cited Findings

Squeeze (Apple Pencil Pro, iPadOS 17.5+) FROM APPLE
- "With Apple Pencil Pro, the PencilKit tool picker is available wherever your hand is, with just a squeeze." (about 0:45) — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- "I can just squeeze my Apple Pencil Pro to show the tool picker, right where I'm hovering." (about 7:18) — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- Custom tool items appear in the squeeze palette too: "When I squeeze, my custom tool is displayed in the arc alongside the PencilKit tools." (about 1:43) — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- Undo slider: "the squeeze gesture can be used to access a slider for quickly working through undo/redo history. This is available in all apps; even if you don't use PKToolPicker." To suppress it, "install a UIPencilInteraction with a delegate that implements the method to respond to squeeze actions." — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- "There is a device global preference for what apps should do when Apple Pencil Pro is squeezed ... if the preference is set to run a shortcut, your app will not be sent the squeeze event." — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- Pose: `UIPencilInteraction` "now also sends pencil hover pose information ... PencilKit uses this pose information to position PKToolPicker when it presents from a squeeze. You can use this information as well in your own tool picker." — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- "Adopt these APIs in your tool picker to be consistent with what is selected in Settings. Or use PKToolPicker to get all these behaviors with no additional code." — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- Preferred actions enum: `.ignore`, `.switchEraser`, `.switchPrevious`, `.showColorPalette`, `.showInkAttributes`, `.showContextualPalette` ("shows a contextual palette of markup tools, or undo and redo options if tools aren't available"), `.runSystemShortcut`. — [UIPencilPreferredAction](https://developer.apple.com/documentation/uikit/uipencilpreferredaction)
- "When possible, perform the preferred action to provide a consistent user experience across apps that support squeezes." — [Handling squeezes from Apple Pencil](https://developer.apple.com/documentation/applepencil/handling-squeezes-from-apple-pencil)
- HIG: "If you use squeeze to reveal app UI, like a contextual menu, display it close to Apple Pencil Pro." and "Treat squeeze as a single, quick gesture that performs a discrete — not continuous — action." and "Define squeeze actions that are nondestructive and easy to undo." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- HIG note: squeeze works only when Pencil Pro "is not directly contacting" the screen, so "people might not always be visually aware of the gesture's onscreen result." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- User guide: "you can squeeze the barrel of the pencil to quickly perform an action such as undo or show the tool palette. To choose an action for the squeeze setting, go to Settings > Apple Pencil > Squeeze." — [iPad User Guide, Draw with Apple Pencil](https://support.apple.com/guide/ipad/draw-with-apple-pencil-ipadc55b6c7a/ipados)
- Conflict between Apple sources on the Settings path: the user guide says "Settings > Apple Pencil > Squeeze"; the developer article says "Settings > Apple Pencil > Actions > Squeeze". — [iPad User Guide](https://support.apple.com/guide/ipad/draw-with-apple-pencil-ipadc55b6c7a/ipados); contradicted by [Handling squeezes from Apple Pencil](https://developer.apple.com/documentation/applepencil/handling-squeezes-from-apple-pencil)
- With the iPadOS 26 hidden visibility state the picker can stay off screen and still answer double tap and squeeze ("mini tool picker experience"). — [WWDC25 285](https://developer.apple.com/videos/play/wwdc2025/285/)
- Squeeze options and default as listed by the press: Show Tool Palette (default), Switch Between Current Tool and Eraser, Switch Between Current Tool and Last Used, Show Color Palette, Show Ink Attributes, Shortcut, Off. FROM COMMUNITY (MacRumors, 2024), less certain — [MacRumors Apple Pencil Pro tips](https://www.macrumors.com/guide/apple-pencil-pro-tips-tricks-ipad)

Hover FROM APPLE
- "With all PencilKit tools, hovering with Apple Pencil Pro shows a beautiful shadow below the pencil representing the specific tool." (iPadOS 17.5+) — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- User guide: "Explore the tool palette: Hold Apple Pencil over the tool palette, then move over the tools such as the pencil, brush, eraser, and colors." Hover can be turned off in "Settings > Apple Pencil". — [iPad User Guide, Draw with Apple Pencil](https://support.apple.com/guide/ipad/draw-with-apple-pencil-ipadc55b6c7a/ipados)
- `prefersHoverToolPreview` (iPadOS 17.5+): the person's preference for "whether holding a supported model of Apple Pencil close to the screen shows a preview of the current drawing tool". — [prefersHoverToolPreview](https://developer.apple.com/documentation/uikit/uipencilinteraction/prefershovertoolpreview)
- HIG: "Use hover to help people predict what will happen when Apple Pencil touches the screen." and "Avoid using hover to initiate an action." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- HIG: "Prefer showing hover previews for Apple Pencil, not for a pointing device." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- HIG: "Consider using hover to support relevant interactions close to where people are marking ... displaying a contextual menu of tool sizes when people perform a gesture like Squeeze or press a modifier key on an attached keyboard." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- Apple's sample draws a custom-tool hover preview with `UIHoverGestureRecognizer`, checking `prefersHoverToolPreview` and using `rollAngle`. — [Configuring the PencilKit tool picker (sample)](https://developer.apple.com/documentation/pencilkit/configuring-the-pencilkit-tool-picker)

Double tap FROM APPLE
- HIG: "Respect people's settings for the double-tap gesture when they make sense in your app." Default toggles "between the current tool and the eraser"; other settings: current/previous tool, show/hide colour picker, nothing. — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- HIG: "Avoid using the double-tap gesture to perform an action that modifies content." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- `UIPencilInteraction` (iPadOS 12.1+): "An interaction that tells your app when a person double-taps or squeezes Apple Pencil." Properties: `preferredTapAction`, `preferredSqueezeAction`, `prefersPencilOnlyDrawing`, `prefersHoverToolPreview`. — [UIPencilInteraction](https://developer.apple.com/documentation/uikit/uipencilinteraction)

Barrel roll FROM APPLE
- "Use barrel roll only to modify marking behavior, not to enable navigation or display other controls." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- In PKCanvasView, barrel roll works "with the marker and fountain pen"; `rollAngle` is on `UITouch` and `UIHoverGestureRecognizer`. — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)

Haptics FROM APPLE
- `UICanvasFeedbackGenerator` (iPadOS 17.5+): "creates haptics to indicate events on a drawing canvas"; methods `alignmentOccurred(at:)` and `pathCompleted(at:)`; "When using Apple Pencil Pro with a compatible iPad, this type of feedback can provide a tactile response." — [UICanvasFeedbackGenerator](https://developer.apple.com/documentation/uikit/uicanvasfeedbackgenerator)
- Feedback generators now take "a view on initialization and a point in that view when generating feedback." — [WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)

Pencil must work on app controls FROM APPLE
- "ensure that your app's controls respond to Apple Pencil so people don't have to switch to using their finger to activate them." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- "Let people make a mark the moment Apple Pencil touches the screen ... avoid requiring people to tap a button or enter a special mode before they can make a mark." — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)

Pointer (trackpad/mouse), iPadOS 26 FROM APPLE
- New pointer shape; "The new highlight effect is a liquid glass platter that materializes directly on top of the buttons you're hovering over"; in a control with several buttons "the highlight effect will appear to indicate which button you're about to press"; the pointer "will no longer magnetize or rubber band to any target". (about 8:19) — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)

Keyboard FROM APPLE
- Visibility is tied to the responder chain: palette shows when a registered responder is first responder; with iPadOS 26 `PKResponderState`, "If no responder in the chain specifies a visibility, the tool picker defaults to visible." — [PKResponderState](https://developer.apple.com/documentation/pencilkit/pkresponderstate)
- iPadOS 26 has a menu bar; Apple's advice is to make app actions available there. — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)

### Inferences
- If the creation bar is a separate view, a squeeze will still bring up Apple's palette (or the undo slider) at the Pencil tip, without Note/Shape/Text/Line in it. The only documented way to put app tools into that squeeze arc is `PKToolPickerCustomItem` inside the same PKToolPicker (iPadOS 18+). This is a real trade-off between "second bar" and "custom items in Apple's palette".
- A custom bar should be built from standard controls so it inherits the iPadOS 26/27 Liquid Glass pointer highlight for multi-button clusters, instead of imitating it.
- Because the palette's presence depends on first responder, anything in the creation bar that takes first responder (for example a text field) can hide the palette unless visibility is managed through `PKResponderState` (iPadOS 26+).

### Gaps
- No Apple source found listing keyboard shortcuts for the tool palette (switching tools, showing/hiding it).
- No Apple source found on how the palette itself reacts to a trackpad pointer (dragging, minimizing by pointer) beyond the general iPadOS 26 pointer rules.
- `PKToolPickerDelegate` documentation could not be loaded; it is referenced only from the visionOS-only `prefersDismissControlVisible` text.
- No Apple statement found on whether double tap/squeeze behavior of the palette changed in iPadOS 27.

## 6. HIG guidance relevant to a second floating bar

### Takeaway
The HIG has no pattern called "floating palette" for iPadOS (Panels are "Not supported in iOS, iPadOS"). The applicable rules are: controls live in the Liquid Glass layer above content, use that material sparingly on custom controls, keep groups few and logical, do not let controls be hidden by hands or system UI, and let people reposition controls that may be obscured.

### Cited Findings
- Panels page: "In a macOS app, a panel typically floats above other open windows"; platform note: "Not supported in iOS, iPadOS, tvOS, visionOS, or watchOS." FROM APPLE — [HIG Panels](https://developer.apple.com/design/human-interface-guidelines/panels)
- "Liquid Glass forms a distinct functional layer for controls and navigation elements ... that floats above the content layer." FROM APPLE — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- "Don't use Liquid Glass in the content layer." FROM APPLE — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- "Use Liquid Glass effects sparingly. Standard components from system frameworks pick up the appearance and behavior of this material automatically. If you apply Liquid Glass effects to a custom control, do so sparingly ... Limit these effects to the most important functional elements in your app." FROM APPLE — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Variants: "regular" (blurs and adjusts luminosity; "Most system components use this variant") and "clear" ("Only use clear Liquid Glass for components that appear over visually rich backgrounds"). FROM APPLE — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- Appearance can change with "a preferred look for Liquid Glass in their device's settings" and with reduce-transparency / increase-contrast accessibility settings. FROM APPLE — [HIG Materials](https://developer.apple.com/design/human-interface-guidelines/materials)
- "Differentiate controls from content. Take advantage of the Liquid Glass material ... Instead of applying a solid or semi-opaque background color beneath controls, use a scroll edge effect." FROM APPLE — [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
- Toolbar definition: "one or more sets of controls arranged horizontally along the top or bottom edge of the view, grouped into logical sections." FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- "Group toolbar items logically by function and frequency of use. For example, Keynote includes several sections ... including ... one for object insertion." FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- "Minimize the number of groups ... In general, aim for a maximum of three." FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- "Choose items deliberately to avoid overcrowding." FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- "Reduce the use of toolbar backgrounds and tinted controls. Any custom backgrounds and appearances you use might overlay or interfere with background effects that the system provides." FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- "Prefer using standard components in a toolbar ... If you need to create a custom component, ensure that its corner radius is also concentric with the bar's corners." FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- "Keep consistent groupings and placement across platforms." FROM APPLE — [HIG Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars)
- Handedness and repositioning: "Design a great left- and right-handed experience. Avoid placing controls in locations that may be obscured by either hand. If there's a chance controls may become obscured, consider letting people reposition them." FROM APPLE — [HIG Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- Overlap with system UI: window controls rule (see question 4), and "Respecting the safe area is essential to make sure system UI and hardware features ... don't obstruct content and controls." FROM APPLE — [HIG Layout](https://developer.apple.com/design/human-interface-guidelines/layout)
- "Avoid creating custom window UI ... Doing so without perfectly matching the system's look and behavior can make your app feel broken." (about window frames and controls) FROM APPLE — [HIG Windows](https://developer.apple.com/design/human-interface-guidelines/windows)
- PaperKit's own overlay mechanism (iPadOS 27+): `MarkupAdornment` is "a visual overlay anchored to canvas coordinates", "ideal for buttons, annotations, and collaboration UI", "completely separate from the persisted markup"; adornments "automatically track zoom and scroll". These are canvas-anchored, image-based controls, not a screen-fixed bar. FROM APPLE — [WWDC26 372](https://developer.apple.com/videos/play/wwdc2026/372/); [MarkupAdornment](https://developer.apple.com/documentation/paperkit/markupadornment)
- macOS-only alternative: `MarkupToolbarViewController`, "a new toolbar ... complete with drawing tools and buttons for annotating". Not offered on iPadOS, where the insertion UI is `MarkupEditViewController`. FROM APPLE — [WWDC25 285](https://developer.apple.com/videos/play/wwdc2025/285/)

### Inferences
- A second floating bar is not forbidden by the HIG, but nothing in the HIG describes it for iPad either; the closest written rules are the toolbar grouping rules and the Pencil page's "let people reposition" advice. A draggable bar with a small number of items (four fits "avoid overcrowding") is consistent with these.
- "Use Liquid Glass sparingly on custom controls" plus "prefer standard components" argues for building the bar from system glass containers and standard buttons (which get material, pointer highlight and accessibility variants for free) rather than hand-drawing an imitation of the palette. The warning against replicating system-provided appearance is written about window UI, but the same risk (near-match feels broken) applies to imitating the palette's snap and minimize behavior, which Apple neither documents nor exposes.
- Apple's own apps and APIs lean toward ONE bar: pens plus one trailing accessory that opens an insertion popover (PaperKit sample, WWDC25 285). If the creation bar exists as a second bar, the HIG "maximum of three groups" and "consistent placement" rules suggest giving it one stable home that does not jump around when the palette moves.

### Gaps
- No HIG text found that addresses two floating bars on one canvas, a custom bar coexisting with the PencilKit palette, or minimum spacing from the palette.
- No HIG text found on floating/draggable toolbars on iPadOS at all (snap zones, minimize-to-corner, remembered position); the Panels page is macOS only.
- HIG "change log" sections were not read, so the dates when the quoted Liquid Glass and window-control guidance was added (2025 vs 2026) were not confirmed.
