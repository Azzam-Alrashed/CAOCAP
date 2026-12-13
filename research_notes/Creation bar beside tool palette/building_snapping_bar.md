# Building a snapping, turning, minimizing floating bar (PencilKit-palette style) in SwiftUI + UIKit, iPadOS 26/27

Notes written 2026-12-13. Labels: **[APPLE]** = Apple docs, WWDC, HIG, Apple staff on forums. **[COMMUNITY]** = blogs, open source, non-staff forum posts (less certain). Code fragments marked "illustrative" are written for these notes; they are not copied from a source and were not compiled.

Reading note on sources: Apple doc pages were read through their `.md` / JSON form, WWDC pages through their transcripts. Slides are not in transcripts, so code that only appeared on slides could not be confirmed from Apple directly.

---

## 1. Drag and snap: gesture choice, target dock math, corner zones, hysteresis

### Takeaway
Apple's own recipe (WWDC18 803, FaceTime PiP) is: follow the finger 1:1, and on release pick the dock from the *projected* end point (position + momentum), not from the release point; then spring there with the gesture's velocity. SwiftUI's `DragGesture.Value` already gives `velocity` and `predictedEndLocation`, so the snap math can live fully in SwiftUI; a UIKit pan recognizer is only needed if hit testing forces the bar into its own UIKit view (see section 5).

### Cited Findings
- [APPLE] WWDC18 "Designing Fluid Interfaces": choosing the nearest endpoint from the current position fails for flicks, because it ignores "the momentum of the PIP, and its velocity when it's thrown". The fix is a "projection": take the velocity and a deceleration rate, compute an imaginary resting position, and choose the nearest endpoint to *that*. The projected point is never shown. The speaker says the code uses `UIScrollView.DecelerationRate`. The transcript has no formula (it was on slides). — [WWDC18 803](https://developer.apple.com/videos/play/wwdc2018/803/)
- [COMMUNITY] The projection formula as reproduced in Nathan Gitter's open-source "fluid-interfaces" PiP demo (a re-implementation of the WWDC18 talk):
  `return (initialVelocity / 1000) * decelerationRate / (1 - decelerationRate)` (velocity in pt/s; result is distance in pt, applied per axis). The same file has `nearestCorner(to:)` (smallest distance from the projected point to each candidate) and `relativeVelocity(forVelocity:from:to:)` = `velocity / (targetValue - currentValue)`, guarded for zero distance. It then animates with `UISpringTimingParameters(damping: 1, response: 0.4, initialVelocity: relativeInitialVelocity)` (a convenience init the repo defines elsewhere). — [Pip.swift on GitHub](https://github.com/nathangitter/fluid-interfaces/blob/master/FluidInterfaces/FluidInterfaces/Pip.swift)
- [APPLE] `DragGesture.Value` (iOS/iPadOS 13.0+) properties: `startLocation`, `location`, `translation`, `velocity` ("The current drag velocity", `CGSize`), `predictedEndLocation` ("A prediction, based on the current drag velocity, of where the final location will be if dragging stopped now"), `predictedEndTranslation`, `time`. The page lists availability only at struct level. — [DragGesture.Value](https://developer.apple.com/documentation/swiftui/draggesture/value)
- [APPLE] WWDC23 "Animate with springs": "SwiftUI will now automatically track velocities any time a gesture is changing properties", and springs "pick up right where the gesture ends". — [WWDC23 10158](https://developer.apple.com/videos/play/wwdc2023/10158/)
- [COMMUNITY] `FluidGroup/swiftui-snap-dragging-modifier` (85 stars, Apache-2.0): a SwiftUI modifier whose `onEndDragging: { velocity, offset, contentSize in ... }` handler returns the destination; README says the view then moves there "with velocity-based animation". Example decides the target with a velocity threshold OR a distance threshold (`velocity.dx > 50 || offset.width > contentSize.width / 2`). Has rubber-band boundaries (`bandLength`). — [GitHub](https://github.com/FluidGroup/swiftui-snap-dragging-modifier)
- [COMMUNITY] Other precedents found by search but not read in depth: `iiaremenko/draggablepopover` (SwiftUI popover that sticks to parent corners), `getsidetrack/swiftui-dockable`, `gklka/GKPictureInPictureView` (UIKit), `jtrivedi/Wave` PiP example (UIKit spring animator; the docs page returned HTTP 410 when fetched), NSHipster on `UIFieldBehavior` (UIKit Dynamics spring fields that pull a view into corners). — [search results: draggablepopover](https://awesome.ecosyste.ms/projects/github.com%2Fiiaremenko%2Fdraggablepopover), [swiftui-dockable](https://github.com/getsidetrack/swiftui-dockable), [GKPictureInPictureView](https://www.github.com/gklka/GKPictureInPictureView), [NSHipster UIFieldBehavior](https://nshipster.com/uifieldbehavior/)

### Inferences
- **State model.** Keep one source of truth: `dock` (an enum: 4 edges + 4 corners, or edge + minimized flag) plus a transient `dragOffset`. While dragging, position = dock anchor + offset. On end, compute new dock, then inside one `withAnimation(spring)` set `dock = new` and `dragOffset = .zero`. `@GestureState` auto-resets the offset when the gesture ends or is *cancelled* (useful when the system steals the touch), but it resets outside your animation block, so most PiP-style code uses plain `@State` and resets in `onEnded`. Use a named/global coordinate space for the gesture; a `.local` space on a view that is itself moving gives feedback jitter. (Prior knowledge; not verified this session.)
- **Target dock math (illustrative, not from a source):**

```swift
// Illustrative. bounds = the allowed area (safe area minus insets, section 6).
enum Dock { case top, bottom, left, right, topLeft, topRight, bottomLeft, bottomRight }

func project(_ v: CGFloat, rate: CGFloat = 0.998) -> CGFloat {   // WWDC18 projection (community reproduction)
    (v / 1000) * rate / (1 - rate)
}

func targetDock(release p: CGPoint, velocity v: CGSize, in bounds: CGRect,
                cornerZone: CGFloat = 120, current: Dock) -> Dock {
    // 1. projected point, clamped to bounds so a hard flick can't "pass through" an edge
    var q = CGPoint(x: p.x + project(v.width), y: p.y + project(v.height))
    q.x = min(max(q.x, bounds.minX), bounds.maxX)
    q.y = min(max(q.y, bounds.minY), bounds.maxY)

    // 2. distances to the four edges
    let dl = q.x - bounds.minX, dr = bounds.maxX - q.x
    let dt = q.y - bounds.minY, db = bounds.maxY - q.y

    // 3. corner zone: near BOTH a vertical and a horizontal edge -> minimize
    let nearX = min(dl, dr) < cornerZone, nearY = min(dt, db) < cornerZone
    if nearX && nearY {
        return dl < dr ? (dt < db ? .topLeft : .bottomLeft) : (dt < db ? .topRight : .bottomRight)
    }
    // 4. nearest edge, with a bias toward the current edge (hysteresis)
    var d: [(Dock, CGFloat)] = [(.left, dl), (.right, dr), (.top, dt), (.bottom, db)]
    d = d.map { ($0.0, $0.0 == current ? $0.1 - 24 : $0.1) }      // 24 pt stickiness
    return d.min { $0.1 < $1.1 }!.0
}
```

- **Release point vs projected point.** Use the projected point (Apple's argument above). `predictedEndLocation` is SwiftUI's ready-made projection, but Apple does not document its deceleration constant, so its "throw distance" cannot be tuned; computing your own from `velocity` gives one knob (the rate). With 0.998 the factor is ~0.5 s of travel (a 1000 pt/s flick projects ~499 pt); with 0.99 it is ~0.1 s (~99 pt). On a 1366-pt-wide iPad a lower rate, or capping the projection, may feel more controllable; needs tuning by hand.
- **Edge distance is not symmetric on a non-square screen.** "Nearest edge" by raw distance favours the long edges in the middle of the screen. Apple's palette appears to behave this way; an alternative is to normalise distances by width/height (diagonal split). This is a design choice to test, not a documented rule.
- **Hysteresis.** Two cheap rules: (a) bias toward the current dock (above); (b) a minimum-movement threshold: if total translation < ~20 pt and speed is low, return to the current dock no matter what. Hysteresis only matters at release in a snap-on-release design; it matters much more if the bar *previews* its target (ghost outline or live turning) during the drag, where the preview would flicker at boundaries without it.
- **Corner zones.** Decide whether a corner is reached by position only or also by flick. Projecting into a corner by accident (a fast diagonal flick) would minimize the bar unexpectedly; a stricter rule is "projected point in the corner zone AND release point in the outer third of the screen". Untested; flag for prototyping.
- **Along-edge position.** Apple's palette centres on its edge. If CAOCAP's bar may also slide along the edge, the dock needs a second value (0...1 fraction along the edge) and the projection result supplies it for free.

### Gaps
- The exact slide code from WWDC18 803 could not be confirmed from Apple (transcript only). The formula is confirmed only via the community re-implementation.
- `UIScrollView.DecelerationRate.normal` = 0.998 and `.fast` = 0.99 are widely quoted values but were not re-verified against Apple's doc page in this session.
- Apple does not document how `PKToolPicker` chooses its edge, its corner zone size, or its hysteresis. No source found; must be measured by hand on device (screen recording, frame stepping).
- No Apple statement on the deceleration model behind `predictedEndLocation`.

---

## 2. Animation: springs with velocity, interruptibility, Apple's feel

### Takeaway
Use the iOS 17+ duration/bounce springs. In SwiftUI, velocity carries over automatically when a gesture-driven property is handed to a spring and when a running spring is retargeted, so "grab it mid-flight" mostly works if position is one animated value. Start at bounce 0 and add a little bounce only for flicks, as Apple advises.

### Cited Findings
- [APPLE] Spring parameters are `duration` and `bounce` (bounce range -1.0...1.0). "When you're not sure, use a spring with bounce 0". "A small bounce, like around 15%, doesn't feel very bouncy yet"; ~30% is noticeably bouncy; be "cautious about using values higher than around 0.4". "Bounce can also make sense when you want an animation to feel more physical, like if it's going to be used at the end of a gesture." — [WWDC23 10158](https://developer.apple.com/videos/play/wwdc2023/10158/)
- [APPLE] Retargeting: "a spring animation uses the velocity it had when it was retargeted as the initial velocity towards its new destination and this same velocity preservation makes these kind of interruptions feel smooth and natural." Springs are SwiftUI's default animation since iOS 17 (`withAnimation { }`). — [WWDC23 10158](https://developer.apple.com/videos/play/wwdc2023/10158/)
- [APPLE] API shown in the session: `withAnimation(.spring(duration: 0.6, bounce: 0.2))`, `.snappy`, `.snappy(duration:)`, `.snappy(extraBounce:)`; the `Spring` type: `Spring(duration: 0.5, bounce: 0.2)`, `Spring(mass:stiffness:damping:)`, `.spring(mySpring)`, `spring.value(target:time:)`, `spring.velocity(target:time:)`, `spring.value(target:initialVelocity:time:)` (inside a `CustomAnimation`). Core Animation: `CASpringAnimation(perceptualDuration:bounce:)`. — [WWDC23 10158](https://developer.apple.com/videos/play/wwdc2023/10158/)
- [APPLE] Conversion given in the session: mass = 1; stiffness = (2π ÷ duration)²; damping = 1 − 4π × bounce ÷ duration for bounce ≥ 0. (As transcribed by the fetch tool; check against the session before relying on the damping line.) — [WWDC23 10158](https://developer.apple.com/videos/play/wwdc2023/10158/)
- [APPLE] UIKit (iOS/iPadOS 17.0+): `UIView.animate(springDuration: TimeInterval = 0.5, bounce: CGFloat = 0.0, initialSpringVelocity: CGFloat = 0.0, delay:options:animations:completion:)`. The doc page has no parameter text (so the unit of `initialSpringVelocity` is not stated there). — [UIView.animate(springDuration:...)](https://developer.apple.com/documentation/uikit/uiview/animate(springduration:bounce:initialspringvelocity:delay:options:animations:completion:))
- [APPLE] SwiftUI (iOS 17.0+): `static func interpolatingSpring(_ spring: Spring, initialVelocity: Double = 0.0) -> Animation`; "Preserves velocity across overlapping animations by adding the effects of each animation." — [interpolatingSpring(_:initialVelocity:)](https://developer.apple.com/documentation/swiftui/animation/interpolatingspring(_:initialvelocity:))
- [APPLE] WWDC18 guidance on feel: think in damping ratio + response, not duration; "Start with 100% damping (no overshoot)"; add bounce only when the gesture has momentum (Music: tap = 100% damping, swipe = 80%); interfaces should "allow for constant redirection and interruption". — [WWDC18 803](https://developer.apple.com/videos/play/wwdc2018/803/)
- [COMMUNITY] Gitter's PiP uses damping 1, response 0.4, with initial velocity given as a *relative* value (velocity ÷ distance to target), which is what `UISpringTimingParameters`/UIKit spring APIs expect. — [Pip.swift](https://github.com/nathangitter/fluid-interfaces/blob/master/FluidInterfaces/FluidInterfaces/Pip.swift)
- [APPLE] Don't sequence follow-up changes on a spring's settling time; use SwiftUI's completion support, which uses perceptual duration. — [WWDC23 10158](https://developer.apple.com/videos/play/wwdc2023/10158/)

### Inferences
- A starting point to tune from: `.spring(duration: 0.4–0.5, bounce: 0)` for a slow release, bounce ~0.15–0.2 for a flick (scale bounce with release speed, capped). These are Apple's general recommendations applied to this case, not measured values of the palette.
- Illustrative release code:

```swift
// Illustrative.
.onEnded { value in
    let new = targetDock(release: value.location, velocity: value.velocity, in: bounds, current: dock)
    let speed = hypot(value.velocity.width, value.velocity.height)
    withAnimation(.spring(duration: 0.45, bounce: speed > 600 ? 0.18 : 0)) {
        dock = new            // anchor changes
        dragOffset = .zero    // finger offset goes away in the same transaction
    }
}
```

- **Interruptibility.** Two things must hold: (1) the bar must stay hit-testable while animating (SwiftUI hit-tests the *model* (final) frame, not the on-screen in-flight frame, so a grab mid-flight may miss if the finger is where the bar *appears* to be; this is a known SwiftUI weakness, prior knowledge, not verified this session); (2) on grab, the new drag must start from the presentation position, or the bar jumps. If mid-flight grabbing must feel exactly like PiP, a UIKit view driven by `UIViewPropertyAnimator`/`UIView.animate(springDuration:...)` with a pan recognizer (reading `layer.presentation()` on touch-down) is the proven route (it is what the WWDC18 demo and Gitter's code do). In SwiftUI a workable middle ground is to drive position with a single `CGPoint` state, and compute it per-frame yourself from a `Spring` value (`spring.value(target:initialVelocity:time:)`) in a `TimelineView`/display link, so model = presentation at all times.
- Layout turning (section 3) and minimizing (section 4) should run in the same `withAnimation` transaction as the move, or the shape will "pop" mid-flight.

### Gaps
- No Apple-published spring values for the PencilKit palette or system PiP.
- Unit of `initialSpringVelocity` in the iOS 17 UIKit API is not stated on its doc page; the older API's convention (relative: 1.0 = total distance per second) is assumed to carry over. Not verified.
- Whether SwiftUI on iPadOS 27 hit-tests in-flight views at their presentation position was not verified; test on device.
- The Wave library PiP write-up could not be read (HTTP 410).

---

## 3. Turning to fit: horizontal ↔ vertical, tools "pointing at the canvas"

### Takeaway
`AnyLayout(HStackLayout())` ↔ `AnyLayout(VStackLayout())` keeps child identity, so the four tools animate from row to column inside one `withAnimation`. Each tool's "lean" is then one rotation value per edge. This is simpler and more robust than rotating the whole container and counter-rotating content.

### Cited Findings
- [APPLE] `AnyLayout` (iOS 16.0+) with `HStackLayout`/`VStackLayout` (layout-protocol versions of the stacks) is the documented way to switch layout type. — [AnyLayout](https://developer.apple.com/documentation/swiftui/anylayout)
- [COMMUNITY] `AnyLayout` "makes it possible to transition between layouts while maintaining the identity of the views"; wrap the state change in `withAnimation`, or attach `.animation(_:value:)`. — [Sarunw](https://sarunw.com/posts/swiftui-anylayout)
- [COMMUNITY] Plain `if horizontal { HStack } else { VStack }` creates two different view trees (views are destroyed and recreated, state lost, transition is a fade rather than a move). — [Kodeco](https://www.kodeco.com/ios/programs/ios-ready/getting-started-swiftui/44430903-swiftui-views-layouts/03-building-views/02), [Swift with Majid](https://swiftwithmajid.com/2022/08/16/conditional-layouts-in-swiftui/)
- [COMMUNITY] Swift by Sundell noted an early-beta (iOS 16) regression where the switch did not animate; reported as expected to be fixed. — [Swift by Sundell](https://swiftbysundell.com/articles/switching-between-swiftui-hstack-vstack)
- [COMMUNITY] `ViewThatFits` switches do not animate, which is why `AnyLayout` is used instead. — [Apple forums thread 777996](https://developer.apple.com/forums/thread/777996)
- [APPLE] HIG, Right to left: "Preserve the direction of a control that refers to an actual direction or points to an onscreen area." (Relevant to tools that lean toward the canvas: the lean is a physical direction, not a reading direction.) — [HIG: Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- [APPLE] HIG, Right to left: "In general, avoid flipping interface icons that depict real-world objects" and, for tool-like art, "most people are right-handed, so flipping an icon that shows a right-handed tool isn't necessary and might be confusing." — [HIG: Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)

### Inferences
- Illustrative shape:

```swift
// Illustrative.
let layout = dock.isVertical ? AnyLayout(VStackLayout(spacing: 12))
                             : AnyLayout(HStackLayout(spacing: 12))
layout {
    ForEach(tools) { tool in
        ToolObject(tool)
            .rotationEffect(dock.leanAngle)      // see table
            .offset(dock.peekOffset(isHovered))  // lean further on hover
    }
}
.padding(8)
.glassEffect(.regular, in: .capsule)
```

- **"Pointing at the canvas" per edge.** If the art is drawn for the bottom dock (object stands up, leaning toward +y-up, i.e. toward the screen centre):

| Dock | Canvas is toward | Container | Per-tool rotation |
|---|---|---|---|
| bottom | up | HStack | 0° |
| top | down | HStack | 180°, **or** vertical mirror (`scaleEffect(y: -1)`) |
| left (physical) | right | VStack | +90° (clockwise) |
| right (physical) | left | VStack | −90° |

  Rotation by 180° turns the object upside down *and* swaps its left/right; a mirror keeps left/right. For asymmetric art (a pencil leaning right) these look different, and text or glyphs inside a tool (the "T" of Text) become unreadable under 180°. Options: rotate only the "body" and counter-rotate the glyph; or draw the tools so the peek direction is a translation + small tilt rather than a full rotation (object slides out toward the canvas but stays upright). The second avoids all readability problems and is likely the lowest-risk design. This is a design judgement, not a sourced rule.
- **Rotate container vs. change layout.** Rotating the whole bar by 90° is one animated value and looks like the object physically turns, but: `rotationEffect` does not change layout frame (the bar still occupies a horizontal frame for hit testing/safe-area math), every child needs counter-rotation, and shadows/glass highlights rotate with it. `AnyLayout` gives correct frames, hit areas and accessibility order for free. Apple's palette visibly re-flows (its tools change orientation), which matches the layout-switch approach; this is an observation, not documented.
- `matchedGeometryEffect` is only needed if the two orientations are *different view trees* (e.g. very different vertical design). With one tree + `AnyLayout` it is unnecessary.
- **Order of tools on side edges.** In a VStack the leading-most tool goes to the top. In RTL the HStack order flips automatically; decide whether top-of-column = first tool in reading order (yes, by default with `AnyLayout`, since VStack order is not affected by layout direction).
- The capsule's corner shape stays a capsule in both orientations; no shape animation needed until minimizing.

### Gaps
- No Apple documentation on how `PKToolPicker` implements its turn. Observation only.
- Whether `AnyLayout` switching animates smoothly *together with* a simultaneous position spring and glass on iPadOS 27 was not tested; flagged for the prototype.

---

## 4. Minimized state: bar ↔ circle, Liquid Glass APIs for custom floating bars

### Takeaway
iOS 26 gives SwiftUI a real toolkit for this: `glassEffect(_:in:)`, `GlassEffectContainer`, `glassEffectID(_:in:)`, `glassEffectUnion`, `glassEffectTransition`. Apple explicitly supports glass on custom controls that "float above" content, with warnings: use it sparingly, group glass in one container, never glass on glass. The simplest morph is one glass capsule whose size animates down to a circle while the tools fade/scale out.

### Cited Findings
- [APPLE] `glassEffect(_:in:)`: "By default, the modifier uses the regular variant of Glass and applies the given effect within a Capsule shape behind the view's content." Variants shown: `.glassEffect()`, `.glassEffect(in: .rect(cornerRadius: 16.0))`, `.glassEffect(.regular.tint(.orange).interactive())`. "Apply the `glassEffect(_:in:)` modifier after other modifiers that affect the appearance of the view." — [Applying Liquid Glass to custom views](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views)
- [APPLE] `GlassEffectContainer(spacing:)`: "Use GlassEffectContainer when applying Liquid Glass effects on multiple views to achieve the best rendering performance." "The larger the spacing value on the container, the sooner the Liquid Glass effects behind views blend together and merge the shapes during a transition." — [same](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views)
- [APPLE] Morphing: `glassEffectID(_:in:)` with a `@Namespace`; "The `glassEffectID(_:in:)` and `glassEffectTransition(_:)` modifiers only affect their content during view hierarchy transitions or animations." Transitions: `GlassEffectTransition.matchedGeometry` (default, for effects within the container's spacing) and `.materialize` ("for effects you want to add or remove that are farther from each other than the container's assigned spacing"). `glassEffectUnion(id:namespace:)` merges several views into one glass shape. — [same](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views)
- [APPLE] Performance: "Creating too many Liquid Glass effect containers and applying too many effects to views outside of containers can degrade performance." — [same](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views)
- [APPLE] WWDC25 323: "To add glass to your custom views, use the glassEffect modifier." Why containers matter: "glass can not sample other glass, so having nearby glass elements in different containers will result in inconsistent behavior." Interactive: "On iOS, for custom controls or for containers with interactive elements, add the interactive modifier to the glass effect. Glass reacts to user interaction by scaling, bouncing, and shimmering". Tint: "only use this to convey meaning and not just for visual effect." Maps is cited as using "custom glass controls that gracefully float above the map content." The session's morph example puts `.glassEffect().glassEffectID(badge.id, in: namespace)` on items inside a `GlassEffectContainer` and toggles them with `if isExpanded`. — [WWDC25 323](https://developer.apple.com/videos/play/wwdc2025/323/)
- [APPLE] Concentric corners: `.background(.tint, in: .rect(corner: .containerConcentric))` makes a shape match its container's corners "across different displays and window shapes". — [WWDC25 323](https://developer.apple.com/videos/play/wwdc2025/323/)
- [APPLE] UIKit equivalents (WWDC25 284): `UIGlassEffect` in a `UIVisualEffectView` (capsule by default); set inside `UIView.animate { effectView.effect = glassEffect }` for a materialize animation; `glassEffect.isInteractive = true`; `glassEffect.tintColor`; `effectView.cornerConfiguration = .fixed(8)` or `.containerRelative()`; `UIGlassContainerEffect` with `spacing` so nearby glass views merge "like small droplets of water"; merge by animating frames together. "Always prefer setting the effect property over the alpha". Guidance: use glass sparingly for the most important floating controls; "Where possible, use the system views and controls"; avoid glass on glass (Maps hides floating buttons when its sheet expands). — [WWDC25 284](https://developer.apple.com/videos/play/wwdc2025/284/)
- [APPLE] Button styles for glass: `.buttonStyle(.glass)` (shown in WWDC25 323), `GlassButtonStyle`, `GlassProminentButtonStyle` (listed on the docs page). — [WWDC25 323](https://developer.apple.com/videos/play/wwdc2025/323/), [Applying Liquid Glass to custom views](https://developer.apple.com/documentation/SwiftUI/Applying-Liquid-Glass-to-custom-views)

### Inferences
- **Two ways to morph.** (A) *One glass shape, animated size*: keep a single `.glassEffect(in: .capsule)` container; when minimized, its frame becomes e.g. 56×56 (a capsule with equal sides is a circle), tools get `opacity 0 / scale 0.5`, and a single glyph fades in. No IDs needed; one animated frame; cheapest and easiest to explain. (B) *Per-tool glass + `glassEffectID`*: each tool is its own glass blob in a `GlassEffectContainer`; minimizing removes three with `if`, and they flow into the remaining one, Apple's "badges" demo. Looks more "liquid" but the "Peek" design (colourful objects leaning out of one bar) reads as one bar, so (A) fits better.
- The colourful tool objects are *content on* glass; Apple's tint guidance ("convey meaning ... not just visual effect") is about tinting the glass itself, so colourful objects on neutral glass is consistent with it.
- **Glass on glass risk.** Apple's palette is itself glass. If the creation bar yields to the *same edge, offset* (section 7), keep a gap larger than visual merging distance; two separate glass surfaces in different containers that nearly touch will sample inconsistently (Apple's warning above). They cannot share a `GlassEffectContainer` because the palette is system UI.
- `.interactive()` on the whole bar would make the entire capsule scale/shimmer on touch; this may be pleasant feedback for "picked up" during drag, but could fight with per-tool press states. Try both.
- Minimized circle in a corner should respect the window's corner radius; `.containerConcentric` / `containerRelative()` exist for rectangles hugging a corner, but a circle inset by a fixed margin (larger than the corner radius) is simpler.
- Restore from minimized: tap expands toward the nearest edge of that corner (two candidates: remember which edge it came from).

### Gaps
- Availability versions for the glass APIs are not printed on the article page; they are iOS/iPadOS 26.0 APIs per the WWDC25 sessions, but per-symbol availability was not individually verified.
- No Apple statement found specific to "draggable/floating tool bars" with glass, beyond the general custom-control guidance and the Maps example.
- Not verified: how glass renders *above a PaperKit/PencilKit canvas while ink is being drawn* (sampling cost during live strokes). Performance must be measured on device.
- Whether WWDC26 added new glass APIs (iOS 27) was not researched in this pass.

---

## 5. Hit testing over the UIKit canvas (touch + Pencil pass-through; no drawing from the bar)

### Takeaway
This is the highest technical risk. Community reports say SwiftUI views layered over a `UIViewRepresentable` do **not** reliably block touches from reaching the UIKit view underneath, and `allowsHitTesting` does not fix it. The robust pattern is to give the bar its own UIKit view (a child `UIHostingController` or pass-through window above the canvas) whose `hitTest` returns `nil` outside the bar. Needs an early prototype with Pencil.

### Cited Findings
- [COMMUNITY] A full-screen `UIViewRepresentable` beneath SwiftUI controls still receives `touchesBegan()` when the user touches the SwiftUI controls on top; five SwiftUI-side attempts failed (opaque backing views, gestures on the overlay, gesture masks, converting to `Button`s, absorber views). The thread has zero replies and no Apple answer. — [Apple forums 771213](https://developer.apple.com/forums/thread/771213)
- [COMMUNITY] Related reports (from search summaries; threads not read in full): transparent regions of SwiftUI hosted in a `UIHostingController` "may not forward the touches" to UIKit below; `.disabled(true)` and `.allowsHitTesting(false)` did not resolve a pass-through case; suggested fixes are overriding `hitTest(_:with:)`/`point(inside:with:)` on the UIKit side to return `nil`/`false` conditionally. — [forums 713344](https://developer.apple.com/forums/thread/713344), [forums 650433](https://developer.apple.com/forums/thread/650433), [forums 679982](https://developer.apple.com/forums/thread/679982)
- [COMMUNITY] `PKToolPicker` needs its canvas (responder) to be first responder; SwiftUI wrappers that manage gestures must not steal first-responder status. — [forums 679982 (search summary)](https://developer.apple.com/forums/thread/679982)
- [APPLE] HIG: "if your app supports Apple Pencil for marking, also ensure that your app's controls respond to Apple Pencil so people don't have to switch to using their finger to activate them." So the bar must accept Pencil taps and drags, not only fingers. — [HIG: Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- [APPLE] HIG: "Let people make a mark the moment Apple Pencil touches the screen" (the canvas outside the bar must not be delayed by the overlay's gestures). — [HIG: Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)

### Inferences
- **Why the leak happens (reasoning, not sourced).** UIKit delivers a touch to the deepest `UIView` whose `hitTest` succeeds; pure SwiftUI views are mostly not backed by their own `UIView`s. When the overlay and the representable live in the *same* hosting view, UIKit may hit-test the representable's `UIView` under the SwiftUI bar, so the canvas's own gesture recognizers (drawing) see the touch at the same time as SwiftUI's gesture. Result: a Pencil drag that starts on the bar also draws a stroke.
- **Pattern A: separate UIKit layer for the bar (recommended to prototype first).** In the canvas view controller (or a container VC), add the bar as a child `UIHostingController` whose view is a sibling *above* the canvas view. Subclass the hosting view (or wrap it in a container) so that `hitTest` returns `nil` when the point is outside the bar's current frame:

```swift
// Illustrative.
final class PassthroughView: UIView {
    var barFrame: CGRect = .zero            // reported up from SwiftUI (onGeometryChange)
    override func hitTest(_ p: CGPoint, with e: UIEvent?) -> UIView? {
        barFrame.insetBy(dx: -8, dy: -8).contains(p) ? super.hitTest(p, with: e) : nil
    }
}
```

  Because the bar's view is then the hit-tested view, the canvas (a sibling, not an ancestor) and its recognizers never get that touch, so no stray ink. The hosting view must have a clear background and `sizingOptions`/safe-area behaviour checked.
- **Pattern B: pass-through `UIWindow`** above the main window in the same scene (same `hitTest → nil` trick on the window's root). Isolates the bar from everything, but complicates focus, keyboard, pointer, accessibility order, and z-order relative to Apple's palette (which lives in the canvas window). More moving parts than A.
- **Pattern C: stay pure SwiftUI overlay, and teach the canvas to ignore the bar's area.** Pass the bar's frame down and (i) add a `UIGestureRecognizerDelegate` on the drawing/pan recognizers that returns `false` from `gestureRecognizer(_:shouldReceive:)` when the touch starts inside the bar frame, or (ii) override `hitTest` on a wrapper around the canvas. Works only if PaperKit exposes or tolerates delegate changes on its internal recognizers, which is uncertain for a framework-owned view controller.
- For either pattern: the in-flight frame problem from section 2 applies (the pass-through rect must follow the bar while it animates, or use a generous union of old + new frame during the flight).
- A drag gesture on the bar should use a small `minimumDistance` so tool taps still work, and tools themselves are `Button`s so Pencil taps and pointer clicks behave like system controls.
- `contentShape(.capsule)` on the bar defines the SwiftUI hit shape; the parts of tools that "peek" outside the capsule need to be included (or deliberately excluded) by an explicit `contentShape`.
- Do not rely on `allowsHitTesting(false)` on big transparent SwiftUI containers as the pass-through mechanism across the SwiftUI/UIKit boundary; reports say it is unreliable there. It is still fine *within* SwiftUI.

### Gaps
- No Apple documentation or staff answer was found that defines the hit-testing contract between a SwiftUI overlay and a `UIViewControllerRepresentable` underneath on iPadOS 26/27. Behaviour must be established by experiment (finger, Pencil, pointer, and two-input cases: one finger on the bar while Pencil draws).
- Whether PaperKit's markup view controller exposes its gesture recognizers / allows a delegate, and how it treats Pencil touches that begin on a sibling view, was not researched here.
- Behaviour of Pencil *hover* events over the bar vs. the canvas's hover preview (does the ink preview show under the bar?) is untested.

---

## 6. Layout inputs: safe areas, keyboard, window controls, resize/rotation

### Takeaway
iPadOS 26 added corner-aware layout inputs for the window controls: `GeometryProxy.containerCornerInsets` in SwiftUI and `UIView.layoutGuide(for: .margins(cornerAdaptation:))` in UIKit. With the canvas ignoring safe areas, the bar must build its own "allowed rect" = container − safe area − corner insets − keyboard, and re-snap whenever that rect changes. Early betas had bugs in both APIs; verify on 27.2.

### Cited Findings
- [APPLE] `GeometryProxy.containerCornerInsets: RectangleCornerInsets` (iOS/iPadOS 26.0+): "Corner insets may include pieces of system UI as well as the corner radii for windows and presentations." Example: `.offset(x: geometry.containerCornerInsets.topLeading.width)`. "on iPadOS and macOS, when the window fills the entire screen without displaying window controls, the inset sizes will always be zero. When that window does display window controls, and the view overlaps the window control area, the corner inset size for the top leading corner will be the size of the overlapping area." — [containerCornerInsets](https://developer.apple.com/documentation/swiftui/geometryproxy/containercornerinsets)
- [APPLE] `UIView.layoutGuide(for region: UIView.LayoutRegion) -> UILayoutGuide` exists, iOS/iPadOS 26.0+ (doc page has declaration only, no discussion). — [layoutGuide(for:)](https://developer.apple.com/documentation/uikit/uiview/layoutguide(for:))
- [COMMUNITY] Usage: `view.layoutGuide(for: .margins(cornerAdaptation: .vertical))` pins content below the window controls; `.horizontal` places content beside them. Reading `layoutFrame.minX` / `.minY` gives the inset. Bridged to SwiftUI through an `@Observable` updated in `layoutSubviews`. Reported beta bug: after returning to full screen the guide did not reset to zero. — [Apple forums 790994](https://developer.apple.com/forums/thread/790994)
- [COMMUNITY] `UIWindowSceneDelegate.preferredWindowingControlStyle(for:) -> UIWindowScene.WindowingControlStyle` with `.automatic`, `.minimal` (controls move up and enlarge the safe area) or `.unified` (safe area unchanged; you lay out around the controls). — [Apple forums 790994](https://developer.apple.com/forums/thread/790994)
- [COMMUNITY] One poster reported `containerCornerInsets` "always zero" in iOS 26 beta 4; another later used it successfully (sample: a rectangle sized to `geo.containerCornerInsets.topLeading` with `.ignoresSafeArea()`). A SwiftUI modifier `containerCornerOffset(_:sizeToFit:)` also exists for shifting a view out of the corner. — [forums 790994](https://developer.apple.com/forums/thread/790994), [forums 789303](https://developer.apple.com/forums/thread/789303), [juniperphoton blog](https://juniperphoton.substack.com/p/adopting-the-new-window-controls), [containerCornerOffset docs](https://developer.apple.com/documentation/swiftui/view/containercorneroffset(_:sizetofit:))
- [APPLE staff] DTS reply in that thread recommends standard controls and points to `UIWindowScene.Geometry`; no API for the buttons' exact frame was offered. — [Apple forums 790994](https://developer.apple.com/forums/thread/790994)
- [APPLE] WWDC25 208: window controls sit "in the top-left of every window, on the leading edge of the app toolbar"; they grow on tap and on press-and-hold; apps not updated get an extra safe area above the toolbar; every multitasking app shows a resize handle in the **bottom-right** corner; layouts must adapt to any width and resize changes must be non-destructive ("revert to its starting state whenever possible"). — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)
- [COMMUNITY] A thread title suggests corner/system-cluster insets can be asymmetric and that issues were seen on iPadOS 27 betas ("Accommodating asymmetric safe area insets and system clusters ..."); not read in full. — [Apple forums 848019](https://developer.apple.com/forums/thread/848019)

### Inferences
- **Allowed rect (illustrative):**

```swift
// Illustrative. Place the overlay inside a GeometryReader that itself ignores safe area.
GeometryReader { geo in
    let full = geo.frame(in: .local)
    let safe = full.inset(by: UIEdgeInsets(top: geo.safeAreaInsets.top + m, left: geo.safeAreaInsets.leading + m,
                                           bottom: max(geo.safeAreaInsets.bottom, keyboardHeight) + m,
                                           right: geo.safeAreaInsets.trailing + m))
    let corners = geo.containerCornerInsets      // topLeading / topTrailing / bottomLeading / bottomTrailing sizes
    // per dock: shrink the available span of that edge by the two adjacent corner insets,
    // and forbid a minimized circle in a corner whose inset is non-zero (window controls corner).
}
```

- Docks are stored as *logical* positions (edge + fraction), never as points. Then resize, rotation, Stage Manager/windowed mode, keyboard, and corner-inset changes all reduce to "recompute the anchor for the same dock in the new allowed rect" inside an animation (`.animation(.spring, value: allowedRect)` or `onGeometryChange`). This satisfies Apple's "non-destructive resize" guidance: the dock does not change, only its coordinates.
- **Corners with system UI.** Top-leading corner = window controls (top-*left* in LTR per WWDC25 208; whether they move to the right in RTL was not verified, so read the insets rather than assuming). Bottom-right = resize handle. A minimized circle should be refused or nudged in a corner whose `containerCornerInsets` is non-zero; a top-docked horizontal bar should be centred or shortened so it never enters the top-leading inset.
- **Keyboard.** A bottom-docked bar should ride above the software keyboard (SwiftUI keyboard safe area if the overlay does *not* ignore `.keyboard`; UIKit `keyboardLayoutGuide` if the bar lives in UIKit). With a hardware keyboard only the small assistant bar appears. Side docks whose span is shortened by the keyboard should re-centre in the remaining height. (Prior knowledge; APIs not re-verified this session.)
- Since the canvas uses `ignoresSafeArea`, apply `ignoresSafeArea` only to the canvas, not to the overlay; or keep the overlay full-bleed and subtract `geo.safeAreaInsets` manually as above (gives one consistent coordinate space for the drag math).
- In narrow windows a horizontal bar may not fit a short edge, or a vertical bar may not fit a short height: add a rule "if the bar's length > available span on that edge, fall back to the nearest edge that fits, else minimize".

### Gaps
- The doc page for `layoutGuide(for:)`/`UIView.LayoutRegion` has no discussion; the meaning of `cornerAdaptation` cases is from community posts only.
- Whether the beta bugs (`containerCornerInsets` zero; guide not resetting on full screen) are fixed in iPadOS 26.x/27.2 is unknown; test.
- The WWDC26 iPad windowing sessions were not located/read in this pass; any iPadOS 27 changes to window-control APIs are unverified.
- Window controls position under RTL system language: not found in sources.

---

## 7. Avoiding the other bar (Apple's palette)

### Takeaway
PencilKit tells you *how much of a view the palette covers*, not "which edge it is on": `PKToolPicker.frameObscured(in:)` plus the observer callback `toolPickerFramesObscuredDidChange`. From that rect you can infer the palette's edge and apply a simple yield rule. Whether PaperKit's own toolbar exposes the same hooks needs checking against CAOCAP's existing PaperKit findings.

### Cited Findings
- [APPLE] `PKToolPicker.frameObscured(in: UIView) -> CGRect`: "Returns the portion of the specified view that the tool picker obscures." `isVisible: Bool`. Class availability iOS/iPadOS 13.0+. — [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- [APPLE] `PKToolPickerObserver` (iOS 13.0+): `toolPickerFramesObscuredDidChange(_:)` "Tells the observer when the area that the tool picker obscures changes."; `toolPickerVisibilityDidChange(_:)` "Tells the observer when a person shows or hides the tool picker."; register with `addObserver(_:)`. — [PKToolPickerObserver](https://developer.apple.com/documentation/pencilkit/pktoolpickerobserver)
- [APPLE] UIKit glass guidance: avoid glass overlapping glass; Maps removes its floating buttons when a sheet expands over them. — [WWDC25 284](https://developer.apple.com/videos/play/wwdc2025/284/)
- [APPLE] HIG (Pencil): "Avoid placing controls in locations that may be obscured by either hand. If there's a chance controls may become obscured, consider letting people reposition them." — [HIG: Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)

### Inferences
- **Inferring the palette's dock** from the obscured rect `r` in the canvas view of size `S`: if `r` is empty → hidden or floating/minimized (see gap); else compare `r`'s midpoint and aspect: wide rect touching `maxY` → bottom; touching `minY` → top; tall rect touching `minX`/`maxX` → left/right; small square near a corner → minimized there.
- **Rules, simplest first:**
  1. *Forbidden dock*: the palette's dock is removed from the candidate list in `targetDock`; the drop resolves to the next nearest. Simple, predictable, easy to explain; costs one edge.
  2. *Same edge, offset*: allow sharing an edge if both fit with a gap (e.g. ≥ 24 pt, more to avoid glass-on-glass visuals): our bar slides to the leading or trailing half. Requires along-edge position state.
  3. *Opposite edge default*: on first launch, start opposite the palette (palette bottom → ours top, or a side edge).
  4. *Yield when the palette moves onto us*: on `toolPickerFramesObscuredDidChange`, if `ourFrame.insetBy(-gap).intersects(obscured)`, move to the fallback order (same edge offset → adjacent edge nearest our current position → opposite edge), animated with the standard spring. The user's own bar moving "by itself" should be rare and should remember the *preferred* dock so it can return when the palette leaves (two fields: `preferredDock`, `effectiveDock`).
- Because the user drags Apple's palette live, only react to the *end* of its move (the callback fires when the obscured area changes; debounce ~0.2 s) to avoid our bar jittering during their drag.
- Priority suggestion: Apple's palette wins conflicts, since users already know its behaviour and we cannot move it.

### Gaps
- `frameObscured(in:)` semantics when the palette is floating/minimized in a corner (does it return a small rect or `.null`/empty?) are not documented on the page; must be tested. Historically the floating iPad palette was said to obscure nothing; unverified for iPadOS 26/27.
- No public API reports the palette's dock edge or lets an app set/forbid it (none found).
- CAOCAP's canvas is PaperKit: whether its toolbar is a `PKToolPicker` the app owns (so an observer can be added) or a PaperKit-owned view without these callbacks was not researched here; see the project's PaperKit findings. If no callback exists, fallback is observing layout of the palette's view frame (fragile) or the forbidden-edge rule based on user choice only.

---

## 8. Persistence

### Takeaway
Store the logical dock (edge/corner + optional fraction + minimized flag) as a small raw value in `@AppStorage` for an app-wide default, optionally mirrored in `@SceneStorage` per window. Never store points. Re-resolve to coordinates on every geometry change.

### Cited Findings
- [APPLE] `PKToolPicker.stateAutosaveName: String?`: "The name used to automatically save the tool picker's state in the defaults system." (So Apple's own palette persists app-wide in UserDefaults, keyed by name.) — [PKToolPicker](https://developer.apple.com/documentation/pencilkit/pktoolpicker)
- [APPLE] `@SceneStorage` (iOS 14.0+): "persisted, per-scene storage"; "Each Scene has its own notion of SceneStorage, so data is not shared between scenes"; keep it lightweight; "The system makes no guarantees as to when and how often the data will be persisted"; "If the Scene is explicitly destroyed (e.g. the switcher snapshot is destroyed on iPadOS ...), the data is also destroyed." — [SceneStorage](https://developer.apple.com/documentation/swiftui/scenestorage)
- [APPLE] WWDC25 208: resize-driven layout changes should be non-destructive and revert when the window returns to its earlier size. — [WWDC25 208](https://developer.apple.com/videos/play/wwdc2025/208/)

### Inferences
- Follow the palette's model: app-wide default in UserDefaults (`@AppStorage("creationBar.dock")`, a `String`/`Int` raw value). If CAOCAP supports multiple windows, each window can keep its own position in `@SceneStorage`, seeded from the `@AppStorage` value for new windows (SceneStorage alone is lost when the scene is destroyed).
- Persist `preferredDock` (the user's choice), not `effectiveDock` (after yielding to the palette or to a too-small window). On each layout pass: effective = first dock in fallback order that fits and does not collide.
- Orientation: an *edge* identity survives rotation (bottom stays bottom of the window). Do not try to keep the bar at the same *physical* device side.
- Write on drop only (not during drag).
- Illustrative:

```swift
// Illustrative.
enum DockEdge: String { case top, bottom, left, right }          // physical; see section 9
@AppStorage("creationBar.edge") private var edgeRaw = DockEdge.bottom.rawValue
@AppStorage("creationBar.minimizedCorner") private var cornerRaw = ""   // "" = not minimized
```

### Gaps
- `@AppStorage` doc page was not re-read this session (behaviour described from prior knowledge).
- What exactly `stateAutosaveName` saves (position, selected tool, minimized state) is not spelled out on the class page.

---

## 9. RTL: leading/trailing vs left/right; should a user-placed bar mirror?

### Takeaway
HIG mirrors things tied to reading order and progress, and says to preserve things that refer to an actual direction or an on-screen area. A bar the user physically dragged to the left side is a physical placement, so store **left/right** and do not mirror it on language change; only the *default* (before the user ever moves it) and the *order of tools inside* a horizontal bar should follow layout direction.

### Cited Findings
- [APPLE] "System-provided UI frameworks support right-to-left (RTL) by default, allowing system-provided UI components to flip automatically in the RTL context." — [HIG: Right to left](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- [APPLE] "Flip controls that show progress from one value to another." / "Flip controls that help people navigate or access items in a fixed order." — [same](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- [APPLE] "Preserve the direction of a control that refers to an actual direction or points to an onscreen area. For example, if you provide a control that means 'to the right,' it must always point right, regardless of the current context." — [same](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- [APPLE] "Reverse the positions of images when their order is meaningful." / "Avoid flipping images like photographs, illustrations, and general artwork." / "In general, avoid flipping interface icons that depict real-world objects." — [same](https://developer.apple.com/design/human-interface-guidelines/right-to-left)
- [APPLE] Handedness: "Design a great left- and right-handed experience. Avoid placing controls in locations that may be obscured by either hand. If there's a chance controls may become obscured, consider letting people reposition them." — [HIG: Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)

### Inferences
- The reason a user puts a bar on one side is usually handedness or what the hand covers, which is physical and independent of language. So: persisted value = physical `left`/`right`; language change does not move it.
- First-run default may be expressed as leading/trailing (e.g. "trailing edge" or simply bottom) and resolved once to a physical side using the current layout direction.
- Inside the bar: the four tools in a *horizontal* bar follow layout direction automatically (first tool at the right in Arabic), consistent with "reverse positions when order is meaningful". The tool artwork itself (note, shape, line objects) should not be flipped (real-world objects/illustrations); the Text tool's glyph should be localised (Arabic letter) rather than mirrored.
- Accessibility action names must say physical sides ("Move to left edge" / "انقل إلى الحافة اليسرى"), never leading/trailing.
- SwiftUI drag math: `DragGesture` locations are in physical coordinates (x grows to the right) even in RTL, while `.offset(x:)`/alignment with leading/trailing flip. Keep all snap math in physical coordinates and position with `.position(x:y:)` to avoid sign mistakes. (Prior knowledge; verify in the prototype with Arabic.)
- The SwiftUI `containerCornerInsets` type uses `topLeading`/`topTrailing` naming, so its values must be mapped to physical corners using the layout direction.

### Gaps
- HIG has no sentence specifically about *user-positioned* floating UI under RTL; the conclusion above is an inference from the "actual direction / onscreen area" rule.
- Not verified: whether Apple's own PencilKit palette keeps its physical side when the system language switches to Arabic (easy to check on device and worth matching).
- Not verified: `.offset`/`.position` behaviour under RTL on iPadOS 27.

---

## 10. Accessibility and hover (VoiceOver, keyboard, Switch Control, Reduce Motion, pointer, Pencil hover)

### Takeaway
A drag-only control is unusable for VoiceOver, Switch Control and keyboard users, so every dock must also be reachable through named accessibility actions (and ideally a context menu / keyboard shortcuts). Reduce Motion should replace the fly-and-morph with a short fade. For the "lean out on hover" effect, Apple's HIG says previews should prefer Apple Pencil hover, must not trigger actions, and should not vary continuously with height.

### Cited Findings
- [APPLE] `accessibilityAction(named:_:)`: "Adds an accessibility action to the view. Actions allow assistive technologies, such as the VoiceOver, to interact with the view by invoking the action." Example form: `.accessibilityAction(named: Text("New Message")) { ... }`. `accessibilityActions(_:)` groups several; actions with an equal category are combined. — [accessibilityAction(named:_:)](https://developer.apple.com/documentation/swiftui/view/accessibilityaction(named:_:)-9ra29), [accessibilityActions(_:)](https://developer.apple.com/documentation/swiftui/view/accessibilityactions(_:))
- [APPLE] WWDC19 250 "Making apps more accessible with custom actions": custom actions reduce the swipes and taps needed, and are the standard replacement for gesture-only interactions. — [WWDC19 250](https://developer.apple.com/videos/play/wwdc2019/250)
- [APPLE] `@Environment(\.accessibilityReduceMotion)` (iOS 13.0+): "If this property's value is true, UI should avoid large animations, especially those that simulate the third dimension." — [accessibilityReduceMotion](https://developer.apple.com/documentation/swiftui/environmentvalues/accessibilityreducemotion)
- [APPLE] `hoverEffect(_ effect: HoverEffect = .automatic)` (iPadOS 13.4+): "Applies a hover effect to this view"; default behaviour adjustable with `defaultHoverEffect(_:)`. — [hoverEffect(_:)](https://developer.apple.com/documentation/swiftui/view/hovereffect(_:))
- [APPLE] `onContinuousHover(coordinateSpace:perform:)` (iOS/iPadOS 17.0+ for this overload): action receives `HoverPhase.active(CGPoint)` / `.ended` as "the pointer enters, moves within, and exits the view's bounds". The page does not mention Apple Pencil. — [onContinuousHover](https://developer.apple.com/documentation/swiftui/view/oncontinuoushover(coordinatespace:perform:)-4ehfq)
- [APPLE] `UIHoverGestureRecognizer` (iPadOS 13.0+) has a "Supporting Apple Pencil hover" group: `zOffset` ("the normalized distance between the screen and a hovering pointing device, such as Apple Pencil"), `altitudeAngle`, `azimuthAngle(in:)`, `azimuthUnitVector(in:)`, `rollAngle` ("the current barrel-roll angle of Apple Pencil"). — [UIHoverGestureRecognizer](https://developer.apple.com/documentation/uikit/uihovergesturerecognizer)
- [APPLE] (via search summary of Apple docs) `zOffset` is 1 at maximum distance and approaches 0 near the screen; 0 for devices that don't support it. SwiftUI has `PencilHoverPose` (location, altitude, azimuth, normalized z distance), delivered with Pencil squeeze values (`PencilSqueezeGestureValue.hoverPose`); "In SwiftUI, use PencilHoverPose. In UIKit, use UIPencilHoverPose." — [zOffset](https://developer.apple.com/documentation/uikit/uihovergesturerecognizer/zoffset), [PencilHoverPose](https://developer.apple.com/documentation/swiftui/pencilhoverpose), [Apple Pencil updates](https://developer.apple.com/documentation/updates/applepencil)
- [APPLE] HIG hover rules: "Use hover to help people predict what will happen when Apple Pencil touches the screen." "As much as possible, avoid continuously modifying the preview as people move Apple Pencil closer or farther from the screen." "Avoid using hover to initiate an action." "Prefer showing hover previews for Apple Pencil, not for a pointing device ... you can restrict your hover preview to Apple Pencil only." — [HIG: Apple Pencil and Scribble](https://developer.apple.com/design/human-interface-guidelines/apple-pencil-and-scribble)
- [COMMUNITY] Apps that already use pointer interactions get Apple Pencil hover "for free"; Pencil hover + `zOffset` arrived in iPadOS 16.1 on hover-capable hardware (M2 iPad Pro at the time). — [Speaker Deck: Pencil hover](https://speakerdeck.com/usamik26/pencil-hover)

### Inferences
- **Actions (illustrative):**

```swift
// Illustrative.
bar
  .accessibilityElement(children: .contain)
  .accessibilityLabel("Creation bar")
  .accessibilityActions {
      Button("Move to top edge")    { move(.top) }
      Button("Move to bottom edge") { move(.bottom) }
      Button("Move to left edge")   { move(.left) }
      Button("Move to right edge")  { move(.right) }
      Button(isMinimized ? "Expand" : "Minimize") { toggleMinimized() }
  }
  .contextMenu { /* same commands: reachable by long-press, right-click, keyboard, Switch Control */ }
```

  `move()` must skip docks that are forbidden/colliding and should post an announcement of the result ("Creation bar, left edge"). Offering the same commands in a context menu (and optionally menu-bar commands with shortcuts, since iPadOS 26 has a menu bar) covers Full Keyboard Access and Switch Control without custom work; this is the standard pattern, but FKA behaviour on a custom glass bar was not verified.
- The four tools are plain `Button`s with labels; the drag gesture sits on the bar background/grab area so VoiceOver focus order stays tools-first. The minimized circle is one button "Expand creation bar".
- **Reduce Motion:** when true, skip the flight and morph: cross-fade the bar out at the old dock and in at the new one (or use a very short non-bouncy animation), and disable the hover lean's bounce. Keep the 1:1 finger tracking (direct manipulation is not "animation").
- **Hover lean.** Options: (a) `.hoverEffect(.lift)`/`.highlight` on each tool: zero code, system-standard, works for pointer and (reportedly) Pencil hover, but the system chooses the look; (b) custom: `onContinuousHover` per tool → `isHovered` state → spring the tool's peek offset/tilt. To follow the HIG: make the lean a *binary* state (hovered / not), not proportional to Pencil height; never select a tool on hover; consider Pencil-only if the pointer already gets the standard highlight. Telling Pencil hover from trackpad hover in SwiftUI is not offered by `onContinuousHover`; if that distinction is wanted, a `UIHoverGestureRecognizer` on the bar's UIKit view (`zOffset > 0` implies a hover-capable Pencil) is the documented route, which fits Pattern A from section 5.
- Hover interplay with the canvas: when the Pencil hovers over the bar, the canvas's own ink hover preview should not show under it; falls out of the UIKit sibling-view pattern if hover hit-testing follows touch hit-testing (untested).
- Also support Larger Text/Reduce Transparency/Increase Contrast: system glass adapts by itself, a reason to use real `glassEffect` rather than a custom blur.

### Gaps
- No Apple statement found that SwiftUI's `onContinuousHover`/`onHover` fire for Apple Pencil hover; the "for free" claim is community-sourced. Test on the Pencil Pro.
- Apple's article "Adopting hover support for Apple Pencil" (linked from the HIG) was not read in this pass.
- No documentation found on how VoiceOver users move Apple's own PencilKit palette (worth checking on device and matching its action names).
- `accessibilityDragPoint`/drag-related accessibility APIs were not found in the searched docs; not needed if custom actions are provided.

---

## Overall effort and risk summary (inference, for the report writer)

| Piece | Effort | Risk | Why |
|---|---|---|---|
| Drag + projected snap + spring | Low | Low | Well-trodden PiP pattern; SwiftUI gives velocity and prediction |
| Mid-flight grab that feels like Apple's | Medium | Medium | SwiftUI model-vs-presentation hit testing; may need UIKit view or self-driven spring |
| Turn horizontal ↔ vertical | Low | Low–Medium | `AnyLayout` works; open design question is tool rotation/readability per edge |
| Minimize to circle with glass | Low–Medium | Medium | APIs exist (iOS 26); glass cost over a live ink canvas unmeasured; glass near Apple's glass palette |
| Hit testing / Pencil not drawing from bar | Medium | **High** | No documented contract; community reports of leaks; likely needs the bar in its own UIKit view |
| Window controls / corners / keyboard | Medium | Medium | New APIs (26.0) with beta-era bugs; SwiftUI + UIKit variants |
| Avoiding Apple's palette | Medium | Medium–High | Only an obscured rect is public; PaperKit toolbar hooks unknown |
| Persistence, RTL | Low | Low | Store physical edge; small rules |
| Accessibility + hover | Low–Medium | Low | Standard actions/context menu; Pencil hover in SwiftUI needs a device check |

Suggested order of experiments (smallest first): (1) hit-testing spike with Pencil over the PaperKit canvas (decides SwiftUI overlay vs UIKit sibling view, which shapes everything else); (2) drag + snap + spring with four edges; (3) `AnyLayout` turn + per-edge tool lean; (4) corner minimize with glass; (5) allowed-rect inputs and re-snap; (6) palette avoidance; (7) persistence, RTL, accessibility.
