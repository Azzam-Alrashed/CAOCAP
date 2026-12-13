# Time-share the screen with Apple's palette

On a full-size iPad window, Apple's pen palette (the `PKToolPicker`, the floating strip of pens that PencilKit and PaperKit show) will not tell an app where it is, and an app cannot tell it where to go. In a simulator test on iOS 27.2 the one public position call, `frameObscured(in:)`, returned "nothing" at every edge, in the corner and during a drag, and no callback fired when the palette moved; the SDK has no call to set, limit or lock its position. What an app does control is whether the palette is on screen, and that part worked reliably in the test. So the recommended collision rule for CAOCAP is **time-sharing: only one full bar on screen at a time**. The creation bar (Note, Shape, Text, Line) is the permanent host; the pen palette is a guest that appears when asked and leaves on Done, as Freeform does; while the guest is out, our bar shrinks to its small round form, and any leftover overlap is tolerated. The second recommendation is that **our bar should move like the palette, but on a shorter list of places**: bottom, left and right edges, shrinking in a corner, with the top edge left out. Building that bar is mostly well-trodden work; the one high-risk piece is stopping touches on the bar from leaking through to the canvas underneath. Nothing here has been run on a real iPad or with an Apple Pencil yet, so the report ends with the tests that need both.

**How to read the labels.** Every fact carries one of these. **[Tested]** means the researcher ran it on 2026-12-13 in a throwaway probe app: a PaperKit canvas with a tool picker attached the same way CAOCAP does it, on the "iPad Pro 11-inch (M5)" simulator, iOS 27.2, portrait, finger touches only. It is not a real-iPad result. **[Apple]** means Apple's SDK files, documentation, design guidelines (the HIG), WWDC talks or user guides. **[Community]** means forums, blogs, press and open-source code; other app makers' own help pages are also filed here and marked "(vendor)". **[Inference]** means a researcher's or this report's own reasoning, not a sourced fact.

## The palette is silent while it floats and only speaks in a narrow window

A few terms first. *Regular width* and *compact width* are the system's two names for "wide window" and "narrow window" (the *size class*). An *observer callback* is a function the system calls to tell the app that something changed. `CGRect.null` is the system's way of saying "no rectangle".

The whole public position surface is one call and one callback, both from 2019. `frameObscured(in:)` returns the rectangle the palette covers, and the SDK comment adds that it "will return `CGRectNull` if no rect is obscured, or the tool picker is movable" **[Apple]** ([PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h)). The callback `toolPickerFramesObscuredDidChange` reports that this rectangle changed **[Apple]** ([PKToolPickerObserver](https://developer.apple.com/documentation/pencilkit/pktoolpickerobserver)). **Nothing about position was added in iOS 18, 26 or 27**: iOS 18 added custom tools and an accessory button, iOS 26 added `PKResponderState` (a small object that holds which palette is active and whether it shows), and the iOS 27 update notes list no palette changes at all **[Apple]** ([PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h), [PencilKit updates](https://developer.apple.com/documentation/updates/pencilkit)). PaperKit adds no palette position call of its own **[Apple]** ([PaperKit.swiftinterface](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PaperKit.framework/Modules/PaperKit.swiftmodule/arm64e-apple-ios.swiftinterface)).

The probe measured what these two hooks really report **[Tested]** ([probe.log](../research_notes/Creation%20bar%20beside%20tool%20palette/probe.log)):

| Palette state | Window | `frameObscured(in:)` says | Where the palette really was (x, y, size in points) | Callback on arrival |
|---|---|---|---|---|
| Bottom edge (the default) | 834×1210, regular | nothing | (88, 1082), 658×108 | none |
| Left edge | 834×1210, regular | nothing | (20, 288), 108×635 | none |
| Top edge | 834×1210, regular | nothing | (88, 20), 658×108 | none |
| Right edge | 714×1044, regular | nothing | (590, 216), 104×612 | none |
| Small circle in bottom-right corner | 714×1044, regular | nothing | (626, 956), 68×68 | none |
| Being dragged | regular | nothing | about 105-pt square following the finger | none |
| Fixed bottom bar | 375×1043, compact | (20, 923), 335×100 | the same rectangle | fired once |

So **the reliability answer is: floating, docked at an edge and minimized are all invisible to the app at regular width; only the compact bottom bar is visible, and there the answer is exact** **[Tested]**. This matches Apple's 2019 description that the palette floats in regular width and is "fixed and docked to the bottom" in compact width, and that the callback arrives "whenever you move from floating to docked" **[Apple]** ([WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)). It also explains two developer reports of the call returning `(inf, inf, 0, 0)` and of the callback never arriving **[Community]** ([Stack Overflow mirror](https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/71481809/swift-get-pktoolpicker-position), [Apple forums 785194](https://developer.apple.com/forums/thread/785194)); `(inf, inf, 0, 0)` is how `CGRect.null` prints **[Inference]**.

**The notes disagree here, and the test wins.** One research note proposed working out the palette's edge from `frameObscured(in:)` and yielding when the callback fires. That note marked the floating case as an untested gap; the SDK probe then showed the rectangle is always empty and the callback never fires for a user drag at regular width. That design does not work on a full-size iPad window.

What does work is visibility. Setting the palette to `.hidden`, `.visible`, `.inactive` fired `toolPickerVisibilityDidChange` every time, with the right value **[Tested]** ([probe.log](../research_notes/Creation%20bar%20beside%20tool%20palette/probe.log)). Other measured behaviours worth knowing: the palette sits **20 pt from the window edge** on every edge and ignores the safe area (the margin the system reserves for its own things); it can be dragged from its body, not only from the grab handle; tapping the small circle sends it back to the edge it was last on; and its position survives a relaunch **[Tested]**. Apple documents only "drag to any edge" and "Auto-minimize"; the four-edge snap, the vertical layout on side edges, the corner circle and the remembered position appear in no Apple text found, so they can change without notice **[Apple]** ([iPad User Guide, iPadOS 27](https://support.apple.com/guide/ipad/draw-and-handwrite-with-markup-ipad6350b8dc/27/ipados/27)) **[Inference]**.

```
Where Apple's palette can be (regular width, measured in an 834 x 1210 window)

  +--------------------------------------------+
  | (o o o)  [======== top: 658 x 108 =======] |   (o o o) = window control buttons.
  |                                            |   A palette at the top overlaps them.
  | +--+                                  +--+ |
  | |  |                                  |  | |
  | |L |                                  | R| |   left / right: about 108 x 635,
  | |  |           c a n v a s            |  | |   tools stacked vertically
  | |  |                                  |  | |
  | +--+                                  +--+ |
  |                                            |
  |      [====== bottom: 658 x 108 ======] (o) |   (o) = small 68 x 68 circle,
  +--------------------------------------------+        shown here in a corner

  Every position is 20 pt from the window edge. The app is told none of this.

Compact width (375 wide): one fixed bar at the bottom, and the app IS told its frame.

  +----------------------+
  |       canvas         |
  | [== 335 x 100 ====]  |
  +----------------------+
```

## No app can pin the palette, so four ways of living with it remain

**An app cannot set, limit or lock the palette's position.** The full list of settable things on `PKToolPicker` covers visibility, light or dark look, which tools it holds, a ruler switch, an accessory button and a save name; there is no edge, position, docking or dragging control **[Apple]** ([PKToolPicker.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKToolPicker.h), [PKToolPicker docs](https://developer.apple.com/documentation/pencilkit/pktoolpicker)). The nearest lever is `stateAutosaveName`, the name under which the palette saves its state; setting it to nil turns saving off **[Apple]**. The default name is `PKPaletteNamedDefaults` and position did persist under it **[Tested]**; whether nil makes the palette start from its default place each launch was not run **[Inference]**. One user reports that Pages keeps pulling the palette back to the bottom while Notes lets it travel **[Community]** ([Apple Community 254440593](https://discussions.apple.com/thread/254440593)). A researcher read that as "the host app has some say"; the SDK shows no public way to do it, so it is either Apple-only or something else entirely, and **this report treats it as not available to us** **[Inference]**.

Other apps offer little direct precedent, because **only Apple's own apps pair the system palette with a second bar; every third-party app studied draws its own pen bar** **[Community]**. No source, Apple included, publishes a rule for the palette meeting an app bar. The rules that do exist fall into a few families:

| App | What it does | Label |
|---|---|---|
| Freeform | Own bar for sticky note, shape, text, media stays; the pen palette appears on a button and leaves on Done ([Apple guide](https://support.apple.com/guide/ipad/drawings-ipadf825a0bd/ipados)) | Apple |
| Notes | System palette may be dragged to sides or top beside Notes' own toolbar ([Apple Community](https://discussions.apple.com/thread/254440593)) | Community |
| Goodnotes | Fixed top bar plus small floating menus that snap to the centre of any edge, with a "restore layout" button; heavy complaints about bars covering the page in split screen ([Goodnotes admin posts](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50583833--toolbar-support-customization?page=3)) | Community (vendor) |
| Notability | Movable toolbox plus a favourites panel that snaps to an edge ([Notability help](https://support.gingerlabs.com/hc/en-us/articles/4867633230234-Getting-Started-with-Notability)) | Community (vendor) |
| Procreate | Fixed top bar; side bar flips left/right with one setting and slides only up and down ([Procreate Handbook](https://help.procreate.com/procreate/handbook/interface-gestures/interface), read as search excerpts only) | Community (vendor) |
| Concepts | Every menu moves; a map of allowed docking spots appears during the drag; menus may share one spot and stack; a corner means the compact form ([Concepts manual](https://concepts.app/en/ios/manual/yourworkspace)) | Community (vendor) |
| FigJam for iPad | One merged bottom bar for stickies, shapes, text and pens; retired January 2026, so historical ([Figma help](https://help.figma.com/hc/en-us/articles/4502073572247)) | Community (vendor) |
| Miro | Fixed left bar that cannot move or hide; an open complaint since 2020, mostly from left-handers whose palm hits it ([Miro idea 99](https://community.miro.com/ideas/move-the-toolbar-to-the-other-side-99)) | Community |

The loudest complaints are about bars under the palm or over the content, not about two bars touching **[Inference]**. Concepts and Apple's palette independently agree that a corner is the place for the small form **[Inference]**.

### Recommendation 1: one full bar at a time

**The rule.** The creation bar is always there. The pen palette is `.hidden` by default, which Apple describes as "active but offscreen, and can appear temporarily in response to user actions" **[Apple]** ([PKResponderState.h](file:///Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS27.2.sdk/System/Library/Frameworks/PencilKit.framework/Headers/PKResponderState.h)). When the person asks for pens, the palette becomes `.visible` and our bar shrinks to its small round form; on Done, or when the person taps our small form, the palette hides and our bar grows back. If our small form still ends up under the palette, we accept it: both can be dragged apart. In a compact window, where the palette is a fixed bottom bar and reports its frame, our bar simply stays above that frame.

```
Collision rule: one full bar at a time

  CREATE (default)                         DRAW (palette is a guest)
  +-----------------------------+          +-----------------------------+
  |                             |  "pens"  |                             |
  |           canvas            |  ----->  |           canvas            |
  |                             |          |                             |
  |  [ Note Shape Text Line ]   |  <-----  | (+)    [=== Apple pens ===] |
  +-----------------------------+   Done   +-----------------------------+
   our bar: full                   or tap   our bar: small circle (+)
   Apple palette: hidden           on (+)   Apple palette: visible, wherever
   (Pencil still draws;                     the person last left it
    Pencil Pro squeeze still
    opens the mini palette)

  Compact window (the palette is fixed at the bottom and reports its frame):
  our bar sits above that frame. Here real avoidance is possible.
```

**Why this rule.** First, it needs only what is public and proven: the visibility switch and its callback **[Tested]**. It never needs to know where the palette is. Second, hiding the palette does not stop drawing: Apple says the hidden picker stays "hidden yet fully functional — still responding to interactions like double-tap and squeeze gestures" **[Apple]** ([WWDC25 285](https://developer.apple.com/videos/play/wwdc2025/285/)), which respects the HIG rule to "let people make a mark the moment Apple Pencil touches the screen" **[Apple]** ([HIG Apple Pencil](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)). Third, it is Apple's own pattern in Freeform, the app closest to CAOCAP **[Apple]**. Fourth, it keeps two glass surfaces from sitting side by side; Apple warns that glass "can not sample other glass" and looks wrong when separate glass pieces nearly touch **[Apple]** ([WWDC25 323](https://developer.apple.com/videos/play/wwdc2025/323/)). The parts of this rule that go beyond Freeform (our bar shrinking, tapping the small form to swap back) are this report's design judgement **[Inference]**, and the exact Freeform behaviour on iPadOS 27 has not been checked by hand.

**Costs to know.** People without a Pencil Pro have no squeeze, so the app needs one visible "pens" entry point; where it lives is a design decision. Adding a note while the palette is out takes one extra tap. A small circle can still overlap a palette docked on the same edge: at 834 pt wide the palette leaves 88 pt free beside it, but at 714 pt only 40 pt **[Tested]**, so a circle with a 20-pt margin overlaps in narrower windows **[Inference]**.

**Alternatives considered.**

| Alternative | What is good | Why it is not the pick |
|---|---|---|
| Tolerate overlap all the time (both bars always out) | No code at all; Apple's own stance for the floating palette is "you can just move the Tool Picker out of the way" **[Apple]** ([WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)) | Two full glass bars can land on the same edge on first launch and after every relaunch, since the palette's saved spot is unknown to us; it stays as the fallback inside the chosen rule |
| Read Apple's private palette view | It works today: the palette is a view inside the app's own process (`UITextEffectsWindow` > `PKPaletteHostView` > `PKDrawingPaletteView`) and its frame can be read live, even mid-drag **[Tested]** | These are private class names, not a promise; any iPadOS update can rename them and silently break avoidance. No note checked App Review rules on this, so that risk is unmeasured but real **[Inference]**. Not worth a core behaviour depending on it |
| Put our tools inside Apple's palette as custom items | A picker built with the default tools plus one custom item ran fine with PaperKit **[Tested]**; custom items also show in the squeeze palette **[Apple]** ([WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)); Apple's intended home for "insert" actions is the single accessory button that opens a popover **[Apple]** ([accessoryItem](https://developer.apple.com/documentation/pencilkit/pktoolpicker/accessoryitem)) | The playful "Peek" bar is gone: items live in Apple's row with Apple's look. The default row already has 11 tools and scrolls, so an added one starts off screen **[Tested]**. A custom item is a selectable tool, not a button, and what PaperKit does when one is selected was never tried. The accessory button is hidden when the palette is minimized **[Apple]** |
| Make the pen palette temporary like Freeform | Chosen, with the shrink-and-swap addition above | |

### Recommendation 2: move like the palette, on a shorter list of places

**The recommendation.** The bar can be dragged and snaps to the **bottom, left or right edge**, turns to fit, and shrinks to a circle when dropped in a corner. The **top edge is left out**. A "reset position" command and accessible "Move to left edge" style actions come with it.

**Why not fixed.** Miro's unmovable side bar is the cautionary case: six years of complaints from people whose writing hand covers it **[Community]**. The HIG says: "If there's a chance controls may become obscured, consider letting people reposition them" **[Apple]** ([HIG Apple Pencil](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)). CAOCAP has two reasons a side can be wrong, handedness and reading direction, so one fixed home cannot suit everyone **[Inference]**. Movement is also what makes "tolerate leftover overlap" fair: the person can always fix it. And the small round form is needed by Recommendation 1 anyway, so the corner state is not extra work **[Inference]**.

**Why not everywhere.** The top edge already holds the window control buttons; a palette docked there overlapped them, and a drag that began on its top handle **moved the whole app window instead** **[Tested]**. Goodnotes' users complained about floating bars eating the page in small windows **[Community]**. Procreate shows that a short list of positions removes whole classes of problems **[Inference]**. One researcher also noted the opposite pull: the HIG's toolbar rules favour "one stable home", and copying the palette's motion closely risks a near-match that feels slightly off, because Apple documents none of it **[Inference]**. The answer to that is to borrow the palette's ideas (edges, corner means small) rather than try to clone its exact feel.

## Building the bar is ordinary work, except for touches leaking to the canvas

The pieces, in plain terms. No production code is proposed here; numbers are starting points to tune by hand.

**Drag and snap.** While the finger is down the bar follows it exactly. On release, Apple's own recipe from its picture-in-picture design talk is to choose the target from where the bar *would have coasted to*, not from where the finger let go, because a flick carries intent **[Apple]** ([WWDC18 803](https://developer.apple.com/videos/play/wwdc2018/803/)). The formula, as reproduced in an open-source copy of that talk, is: coast distance = (speed ÷ 1000) × rate ÷ (1 − rate) **[Community]** ([Pip.swift](https://github.com/nathangitter/fluid-interfaces/blob/master/FluidInterfaces/FluidInterfaces/Pip.swift)). With a rate of 0.998, a 1000 pt/s flick coasts about 499 pt; with 0.99, about 99 pt **[Inference]**. SwiftUI's drag gesture already supplies `velocity` and a ready-made `predictedEndLocation` **[Apple]** ([DragGesture.Value](https://developer.apple.com/documentation/swiftui/draggesture/value)). The snap rule is then: take the coasted point, keep it inside the allowed area, pick the nearest allowed edge; if the point is close to two edges at once (a corner zone, perhaps 120 pt), shrink instead. Two small helpers stop jitter: a bias of about 24 pt toward the current edge (*hysteresis*, a deliberate stickiness), and "a tiny slow drag returns home" **[Inference]**. Apple publishes none of the palette's own numbers.

**Spring animation.** A *spring* is an animation that moves like a weight on a spring, so it can start with the speed the finger had. Apple's advice: start with no bounce, add a little (around 15%) only at the end of a real flick, and avoid more than about 0.4 **[Apple]** ([WWDC23 10158](https://developer.apple.com/videos/play/wwdc2023/10158/)). SwiftUI springs carry the finger's speed over by themselves and keep it when re-aimed mid-flight **[Apple]**. A start point of 0.4 to 0.5 seconds is the researcher's suggestion **[Inference]**. One weak spot: SwiftUI is believed to test touches against where a view is *going*, not where it currently appears, so catching the bar mid-flight may miss; this is from the researcher's memory and was not checked **[Inference]**.

**Turning to fit.** `AnyLayout` lets one set of four tools switch between a row and a column while staying the same views, so the change animates as a move instead of a fade **[Apple]** ([AnyLayout](https://developer.apple.com/documentation/swiftui/anylayout)) **[Community]** ([Sarunw](https://sarunw.com/posts/swiftui-anylayout)). For tools that "point at the canvas", a full rotation turns the Text tool's letter sideways or upside down; the lower-risk design is for each tool to **slide and tilt slightly toward the canvas while staying upright** **[Inference]**. The HIG supports treating that lean as a physical direction: "Preserve the direction of a control that refers to an actual direction or points to an onscreen area" **[Apple]** ([HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)).

**Shrinking.** iOS 26 added real Liquid Glass tools for custom views (`glassEffect`, `GlassEffectContainer`), and Apple cites Maps' floating glass controls as a model, with the cautions to use glass sparingly and never stack glass on glass **[Apple]** ([Applying Liquid Glass to custom views](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views), [WWDC25 323](https://developer.apple.com/videos/play/wwdc2025/323/)). The simplest shrink is one glass capsule whose size animates down to a circle while the tools fade **[Inference]**. How glass performs over a canvas with live ink is unmeasured.

**Hit testing over the canvas: the high risk.** *Hit testing* is how the system decides which view receives a touch. One developer reports that a UIKit view placed under SwiftUI controls still received the touches made on those controls, and five SwiftUI-side fixes failed; the thread has no answer from Apple **[Community]** ([Apple forums 771213](https://developer.apple.com/forums/thread/771213)). For CAOCAP that would mean a Pencil drag on the bar also draws a stroke. The suggested safe structure is to give the bar its own UIKit view layered above the canvas, which says "not mine" for any touch outside the bar's shape, so the canvas and the bar never see the same touch **[Inference]**. Apple gives no written contract for this boundary; it must be settled by a small experiment before anything else, because the answer shapes every other piece.

| Piece | Effort | Risk | Note |
|---|---|---|---|
| Drag, coasted snap, spring | Low | Low | Standard picture-in-picture pattern |
| Catching the bar mid-flight | Medium | Medium | May need the UIKit route |
| Row to column turn | Low | Low to medium | Open question is the tools' lean per edge |
| Shrink to a glass circle | Low to medium | Medium | Glass cost over live ink unknown |
| Touches not leaking to the canvas | Medium | **High** | No documented behaviour |
| Window buttons, corners, keyboard | Medium | Medium | New iOS 26 calls that had beta bugs |
| Remembering position, Arabic | Low | Low | Store the edge by name, never as points |

All effort and risk ratings are the researcher's judgement **[Inference]**.

## Arabic, small windows and the Pencil each add one rule

**Right to left.** The palette does *not* mirror its position in Arabic. Launched in Arabic, a palette last left on the right edge came back on the right edge; its *contents* did localize (the colour grid order flipped, and number labels appeared to use Arabic-Indic digits, read from a small screenshot so only likely) **[Tested]** ([probe.log](../research_notes/Creation%20bar%20beside%20tool%20palette/probe.log)). The PencilKit headers say nothing about layout direction **[Apple]**. An earlier forum report of the palette ignoring the app's language was about iOS 18 betas inside Quick Look **[Community]** ([Apple forums 760271](https://developer.apple.com/forums/thread/760271)); the 27.2 probe set only the app language and the contents followed it. Not yet seen: the first-launch default spot on a clean Arabic install, and the horizontal layout in Arabic. For our bar the matching rule is: **the place the person dragged it to is physical (left stays left) and does not flip with language; the order of tools inside a horizontal bar follows reading direction; the artwork of real objects is not flipped; the Text tool shows an Arabic letter rather than a mirrored Latin one** **[Inference]**, built on the HIG's rules to flip ordered items but not real-world objects or things that point at a screen area **[Apple]** ([HIG Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)). Only the first-ever default may be chosen by reading direction.

**Windowing.** The palette's behaviour depends on window width, not on the device: at 375 pt (the narrowest the window went) it became the fixed bottom bar **[Tested]**; the exact switch-over width is unknown. Since iPadOS 26 every window has control buttons at the top leading corner and a resize handle at the bottom right **[Apple]** ([WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)). SwiftUI's `containerCornerInsets` reports how much of a corner the system is using **[Apple]** ([containerCornerInsets](https://developer.apple.com/documentation/swiftui/geometryproxy/containercornerinsets)); developers reported it returning zero in an iOS 26 beta **[Community]** ([Apple forums 790994](https://developer.apple.com/forums/thread/790994)), so it needs a check on 27.2. Which top corner holds the window buttons in an Arabic layout was not found in any source. The rules that follow: store the bar's place as a named edge and re-place it whenever the window changes, which satisfies Apple's request that resizing be non-destructive; refuse to shrink into a corner the system is using; and if the bar no longer fits its edge, fall back to the small form **[Inference]**.

**Input.** *Squeeze* (pressing the sides of a Pencil Pro) shows Apple's palette at the Pencil tip, and still does when the palette is hidden **[Apple]** ([WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/), [WWDC25 285](https://developer.apple.com/videos/play/wwdc2025/285/)). That squeeze palette will not contain Note, Shape, Text or Line unless they are custom items, a real trade-off of having a second bar **[Inference]**. An app can listen for squeeze itself, but doing so replaces the system's undo slider, and what happens to Apple's squeeze palette on a PaperKit canvas then is not stated anywhere, so the safe start is to leave squeeze to the system **[Apple]** **[Inference]**. For *hover* (Pencil held just above the glass), the HIG says to use it to preview, never to trigger an action, not to change the preview continuously with height, and to prefer it for Pencil over a trackpad pointer **[Apple]** ([HIG Apple Pencil](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)); so the "Peek" lean should be a simple on/off state. Whether SwiftUI's hover callbacks fire for a Pencil at all is only a community claim **[Community]** ([Speaker Deck](https://speakerdeck.com/usamik26/pencil-hover)). Bar controls must respond to Pencil taps, not only fingers **[Apple]**. For a trackpad, standard buttons get the iPadOS 26 glass highlight for free **[Apple]** ([WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)). For the keyboard, Apple lists no palette shortcuts; our bar's moves should exist as named accessibility actions and menu commands, since a drag-only control shuts out VoiceOver and keyboard users **[Apple]** ([accessibilityAction](https://developer.apple.com/documentation/swiftui/view/accessibilityaction(named:_:)-9ra29)) **[Inference]**. One trap: the palette's visibility follows which view currently has keyboard focus, so a text field inside our bar could make the palette vanish unless visibility is set through `PKResponderState` **[Apple]** ([PKResponderState](https://developer.apple.com/documentation/pencilkit/pkresponderstate)) **[Inference]**.

## Open risks and the tests to run on the real iPad with Pencil Pro

Nothing above was run on hardware. These are ordered by how much each answer could change the plan.

| # | Risk or unknown | Concrete test on the iPad | What a bad result means |
|---|---|---|---|
| 1 | Touches on the bar leak into the PaperKit canvas | Put a plain SwiftUI button over the canvas. Tap and drag on it with finger, Pencil and trackpad; rest one finger on it while the Pencil draws | Any stray ink means the bar needs its own UIKit layer from day one |
| 2 | Freeform's real two-bar behaviour is unknown (the most valuable unknown in the notes) | In Freeform on iPadOS 27: open the pens, drag the palette to each edge and into a corner, in both orientations and in a narrow window. Note what the insert bar does and whether the palette's travel is limited | If Freeform does something simpler or better, copy that instead of the shrink-and-swap |
| 3 | Simulator results may differ on device or in landscape | Re-run the probe on the iPad in both orientations: is `frameObscured(in:)` still empty at every edge, and does any callback fire on a drag? | If the device reports real frames, true avoidance becomes possible and the rule can be gentler |
| 4 | Hidden palette may not behave as Apple describes on PaperKit | Set visibility to `.hidden`. Draw with the Pencil. Squeeze. Double tap. Try each Squeeze choice in Settings | If drawing or squeeze stops, the guest pattern needs a different default |
| 5 | Our own squeeze handling may fight the system's | Only if wanted later: add a squeeze listener and see whether Apple's palette, ours, or both appear | Decide who owns squeeze |
| 6 | The width where the palette becomes a fixed bottom bar is unknown | Resize the window slowly and log the width at which the frame turns real; also try Split View halves and thirds | Sets where our bar switches to its compact layout |
| 7 | Arabic defaults not seen | Delete the app, set the device to Arabic, launch: where does the palette start? Also device English with app Arabic. Check the horizontal palette's order and which top corner holds the window buttons | Sets our own first-launch default side |
| 8 | Corner reports may be wrong | Log `containerCornerInsets` in full screen, windowed, and after returning to full screen; check whether the bottom-right resize handle is reported | If unreliable, keep fixed margins away from both system corners |
| 9 | Pencil hover may not reach SwiftUI | Hover the Pencil over a bar button: does the hover callback fire, and does the ink preview show under the bar? | If not, hover needs the UIKit recognizer |
| 10 | Glass over live ink may cost frames | Draw fast strokes passing under the bar and watch for stutter; repeat with the palette visible nearby | If slow, use a simpler material while drawing |
| 11 | Catching the bar mid-flight may miss | Flick the bar and grab it before it lands, many times | If it misses often, drive the motion from UIKit |
| 12 | Palette's saved spot and the nil save name | Set `stateAutosaveName` to nil and relaunch: does the palette return to bottom centre? | If yes, CAOCAP can at least make the guest arrive in a known place |
| 13 | The private view names can change | Not a test to pass: if the private read is ever used for a debug overlay, confirm it fails quietly when the class is missing | Confirms it must never carry a core behaviour |
| 14 | A custom item's look and PaperKit's reaction are unseen | Scroll to the custom item, select it, try to draw | Only matters if the "inside Apple's palette" option is revisited |

## Conclusion

The research started from "how do we steer around Apple's palette" and ends somewhere else: at regular width there is nothing to steer by, so the sound design is one that never needs the palette's position. Time-sharing does that using only the visibility switch, which is public and behaved correctly in the test, and it happens to be what Apple's own canvas app does. The one place real avoidance exists, the narrow window, is also the place it is most needed.

Two things could still change the picture. If the real-iPad run shows the palette reporting frames after all, or if the hands-on Freeform check reveals a quieter rule, the shrink-and-swap should give way to it. And the first experiment should not be about the palette at all: whether a touch on a SwiftUI bar leaks into the PaperKit canvas decides how the bar is built, whatever rule sits on top.

**Gist:** Apple's palette cannot be tracked or pinned on a full-size window, so do not chase it. Keep our bar as the host, let the pens visit, show one full bar at a time, let ours move between three edges, and test touch leaking first.
