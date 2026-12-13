# How other iPad apps place and move their toolbars (state as of 2026-12-13)

Labels used on every finding:
- **[APPLE]** = Apple documentation or Apple developer material.
- **[VENDOR]** = the app maker's own help center, manual, blog, or an official staff post.
- **[COMMUNITY]** = reviews, user forum posts, press. Less certain.
- **(snippet)** = I only saw this text in a search-result excerpt; the page itself could not be opened (403 / connection reset). Treat as slightly less certain than a page I read.

Research limits to know before reading: the Procreate Handbook, the Goodnotes help center and the Miro help center all refused direct fetches during this session, so those three rest on search excerpts of the official pages plus forum threads. No source at all was found for several questions (overlap rules, RTL mirroring, position memory, small-window behavior); those are listed under Gaps for each app rather than guessed.

---

## 1. Apple's system tool palette (the Markup toolbar / PKToolPicker) as the user sees it

### Takeaway
Apple documents exactly three user controls for the system palette: drag it to any screen edge, auto-minimize it, and hide it. Apple's user guide says nothing about what happens when the palette meets an app's own bar.

### Cited Findings
- [APPLE] Move: "Drag the toolbar to any edge of the screen. (Drag from the edge of the toolbar closest to the center of the screen.)" Page links are versioned for iPadOS 27. — [iPad User Guide: Draw in apps](https://support.apple.com/guide/ipad/draw-in-apps-ipad6350b8dc/ipados)
- [APPLE] Minimize: "Collapse the toolbar automatically: Tap [More], then turn on Auto-minimize. To show the full toolbar again, tap the minimized version." — [iPad User Guide: Draw in apps](https://support.apple.com/guide/ipad/draw-in-apps-ipad6350b8dc/ipados)
- [APPLE] Hide / bring back: hide with the Show Handwriting Tools button or Done; show again with the same button or "Markup"; "If the toolbar is minimized, tap its minimized version." — [iPad User Guide: Draw in apps](https://support.apple.com/guide/ipad/draw-in-apps-ipad6350b8dc/ipados)
- [APPLE] The user guide page does not mention corners, squeeze, double tap, or hover in connection with the toolbar. — [iPad User Guide: Draw in apps](https://support.apple.com/guide/ipad/draw-in-apps-ipad6350b8dc/ipados)
- [APPLE] Apple Pencil Pro squeeze "brings up a new palette so you can quickly switch tools, line weights, and colors"; double tap switches "between tools, like a pen and eraser"; hover previews the touch-down point (hover limited to specific iPad Pro / Air / mini models). The page does not say where the squeeze palette appears. — [Apple Pencil Pro tech specs/overview](https://support.apple.com/en-us/120123)
- [APPLE] (snippet) WWDC24 session 10214: the tool picker "has deep support for features like squeeze on Apple Pencil Pro" with no additional code; the squeeze undo/redo slider is available in all apps "even if you don't use PKToolPicker"; there is a device-global preference for what squeeze does, and apps are asked to honor it. — [WWDC24: Squeeze the most out of Apple Pencil](https://developer.apple.com/videos/play/wwdc2024/10214/)
- [COMMUNITY] (snippet) A user reports that in Notes "I can drag the palette to either side or the top of the screen", but in Pages the palette kept returning to the bottom, with auto-minimize both off and on. So the same system palette behaves differently per host app. — [Apple Community thread 254440593](https://discussions.apple.com/thread/254440593) (thread now redirects; could not be re-read, date not confirmed)
- [COMMUNITY] (snippet) A user fixed a "flashing pencil drawer in the top right corner" in Notes by turning Auto-minimize off. This confirms the minimized palette sits in a corner and can misbehave there. — [Apple Community thread 256192972](https://discussions-cn-prz.apple.com/thread/256192972)
- [COMMUNITY] Digital Trends: iPadOS works out which hand holds the Apple Pencil Pro and shows the squeeze palette where the hand will not cover it; left-handed users still reported problems. — [Digital Trends](https://www.digitaltrends.com/tablets/i-got-an-apple-pencil-pro-for-new-ipad-and-found-a-big-problem-left-handed/)
- [COMMUNITY] A Zotero forum request asks for "Apple Pencil Pro Squeeze gesture (PKToolPicker) & Toolbar Locking" — evidence that users of third-party apps want the palette to stay put / want accidental moves prevented. (Title only; thread not read.) — [Zotero forum](https://forums.zotero.org/discussion/131504/feature-request-ipad-apple-pencil-pro-squeeze-gesture-pktoolpicker-toolbar-locking)

### Inferences
- Because Pages pins the palette back to the bottom while Notes lets it travel, a host app evidently has some say in where the palette may live. This is an inference from one user report, not a documented API fact.
- Apple's own answer to "the palette is in the way" is to shrink or hide the palette (auto-minimize, Done), not to move other UI out of its path — at least that is all the user guide describes.

### Gaps
- No Apple user-facing text was found describing the four-edge + corner states in detail (for example whether the palette turns vertical on side edges, though that is well known from use), nor whether position is remembered per app, per document or per orientation.
- No Apple text found on palette behavior in Split View, Stage Manager, or iPadOS 26/27 windowing.
- No Apple text found on whether the palette mirrors in right-to-left languages.

---

## 2. Apple Freeform (iPad)

### Takeaway
Freeform is the closest match to our case: it has its own bar of insert buttons (sticky note, shape, text box, media) plus Apple's drawing tools, which appear only after tapping a dedicated "Drawing and Handwriting Tools" button and go away with Done. Apple's guide does not say whether the Freeform palette can be moved or minimized, and no source describes a collision rule.

### Cited Findings
- [APPLE] Drawing is a mode you enter and leave: "Tap the Drawing and Handwriting Tools button, then draw with your finger or Apple Pencil" and "Tap the Done button when you finish drawing." Page links versioned for iPadOS 27. — [iPad User Guide: Draw or handwrite in Freeform](https://support.apple.com/guide/ipad/drawings-ipadf825a0bd/ipados)
- [APPLE] Inside the drawing tools: tap to switch tool, swipe to reach more tools (Fill, Crayon, Fountain Pen, Reed Pen, Watercolor Brush), tap a tool again for angle/thickness/opacity; a More button holds "Draw with Finger" and "Auto-refine Handwriting". — [iPad User Guide: Draw or handwrite in Freeform](https://support.apple.com/guide/ipad/drawings-ipadf825a0bd/ipados)
- [APPLE] "By default, Apple Pencil works only as a drawing and writing tool"; a setting lets it also select and scroll. — [iPad User Guide: Draw or handwrite in Freeform](https://support.apple.com/guide/ipad/drawings-ipadf825a0bd/ipados)
- [APPLE] The Freeform drawing page does not say whether the palette can be moved or minimized, and does not mention squeeze or double tap. — [iPad User Guide: Draw or handwrite in Freeform](https://support.apple.com/guide/ipad/drawings-ipadf825a0bd/ipados)
- [APPLE] On Mac, Freeform's drawing tools are in "the tools menu at the bottom of the window" (Mac layout; may differ from iPad). (snippet) — [Freeform User Guide for Mac](https://support.apple.com/guide/freeform/draw-and-sketch-frfm6e3d132d2/mac)
- [APPLE] Freeform kept gaining features through iPadOS 26: tables in 26.2, image creation/editing tools and a content library in 26.4. (snippet) — [About iPadOS 26 Updates](https://support.apple.com/en-us/123074)
- [COMMUNITY] Paperless X review (marked "Updated December 2026"; first published Dec 2022): items you can add are sticky notes, shapes, text boxes, photos, videos, links; the reviewer complains you must "keep scrolling back and forth through the toolbar" to change writing tools and asks for a favourites bar; the older text says the toolbar "feels familiar but lost" and that the pen toolbar comes from PencilKit as used in the iWork apps rather than Notes. The review does not describe moving or minimizing the palette. — [Being Paperless: Apple Freeform in iPadOS 26 (review)](https://beingpaperless.com/apple-freeform-in-ipados-26-review/)

### Inferences
- Freeform avoids most collisions by making the palette temporary: it is only on screen during drawing mode, and Done removes it. The insert bar is the permanent one. This "palette is a guest, own bar is the host" arrangement is the main lesson for a two-bar app.
- Apple gives users no documented rule for the two bars meeting; if a rule exists it is implicit in the app.

### Gaps
- Could not confirm from any source: where exactly Freeform's insert bar sits on iPad in iPadOS 26/27 (top vs. bottom, Liquid Glass changes), whether the Freeform palette can be dragged to all four edges, whether it minimizes to a corner, and what happens when it reaches the edge where the insert bar is. **This needs a hands-on check on the iPad** — it is the single most valuable unknown.
- No source on Freeform toolbar mirroring in Arabic/Hebrew, on position memory, or on small-window behavior.

---

## 3. Apple Notes (iPad)

### Takeaway
Notes uses the system palette with the full set of user controls (drag to any edge, auto-minimize, hide), alongside Notes' own top toolbar. User reports confirm the palette really can be parked on the sides or top in Notes.

### Cited Findings
- [APPLE] The move / auto-minimize / hide rules in section 1 are the documented behavior for the Markup toolbar "in a supported app", Notes included. — [iPad User Guide: Draw in apps](https://support.apple.com/guide/ipad/draw-in-apps-ipad6350b8dc/ipados)
- [COMMUNITY] (snippet) "In Notes I can drag the palette to either side or the top of the screen." — [Apple Community thread 254440593](https://discussions.apple.com/thread/254440593)
- [COMMUNITY] (snippet) Notes: minimized "pencil drawer" flashing in the top right corner; cured by turning off Auto-minimize. — [Apple Community thread 256192972](https://discussions-cn-prz.apple.com/thread/256192972)
- [COMMUNITY] (snippet) Threads titled "Notes toolbar missing" and "Pen tool disappeared in notes" exist — users lose track of the palette after it is hidden or minimized. (Titles only; not read.) — [Apple Community 254617369](https://origin-discussions2-us-dr-prz.apple.com/thread/254617369), [Apple Community 253442991](https://discussions.apple.com/thread/253442991)

### Inferences
- In Notes the palette is allowed at the top edge even though Notes has its own top toolbar, so Apple appears to permit the two to share an edge region rather than forbidding the position. How they are arranged there (stacked below the nav bar, presumably) was not documented in any source found.

### Gaps
- No documented rule for palette vs. Notes' own toolbar; no source on per-note vs. global position memory; nothing on RTL mirroring or small windows.

---

## 4. Goodnotes (6, then the 7.x redesign of Sep 2025)

### Takeaway
Goodnotes uses its own toolbars, not Apple's palette. Since the Sep 2025 redesign it has a main toolbar plus small floating menus (Writing Tools, Shapes, later Text); since 7.0.14 (Nov 2025) the floating menus can be dragged to any of the four screen edges, where they snap, and the layout can be reset. The redesign drew heavy complaints about bars covering the page.

### Cited Findings
- [VENDOR] Admin update, Nov 20 2025, version 7.0.14: "Drag the Shapes or Writing Tools floating menu to any screen edge" (top, bottom, left, right) and it snaps into place; "Restore the original setup anytime." — [Goodnotes feedback: [Toolbar] Support Customization](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50583833--toolbar-support-customization?page=3)
- [VENDOR] (snippet) Help article "Customize the toolbar": hold and drag the floating menu to a screen edge "to dock it vertically"; under More, Undo and Redo can be switched between left or right placement on the screen. (Article could not be opened; a search tool estimated it as roughly 2.5 years old, so parts may predate the redesign — conflicting signal, flag as uncertain.) — [Goodnotes Support: Customize the toolbar](https://support.goodnotes.com/hc/en-us/articles/8900755183631-Customize-the-toolbar)
- [VENDOR] Admin, Dec 4 2025: a dedicated text floating menu with a "Pin Text Tool" option was added. Admin, Dec 22 2025: "Over time, we've addressed most of the points raised", thread closed. — [Goodnotes feedback: [Sep 2025 Launch] New Toolbar Suggestions](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50550846-new-toolbar-is-really-really-bad-we-want-to-get-b?page=4)
- [VENDOR] Admin, Feb 10 2026: toolbar customization also live on Android, Windows, Web. — [Goodnotes feedback: [Toolbar] Support Customization](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50583833--toolbar-support-customization?page=3)
- [VENDOR] (snippet) The sidebar position (left/right) is one global setting covering Page Layout, Search and Goodnotes AI — a separate thing from the toolbar. — [Goodnotes feedback: [Sidebar] Allow to move on the right side](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes-apple/suggestions/46252684--sidebar-allow-to-move-on-the-right-side)
- [VENDOR] (snippet, old) Goodnotes 4/5 era: staff pointed left-handers to Options > Settings > Document Editing > Toolbar Position to move the toolbar to the bottom. Likely outdated. — [Goodnotes Support: Using GoodNotes as a left-hander](https://support.goodnotes.com/hc/en-us/articles/360000374076--GoodNotes-4-Using-GoodNotes-as-a-left-hander)
- [VENDOR] (snippet) Apple Pencil Pro: squeeze opens a Goodnotes-made "Palette" to swap tools, undo, and change ink style, thickness, color (announced May 2024). — [MacRumors, May 15 2024](https://www.macrumors.com/2024/05/15/goodnotes-apple-pencil-pro-support/); vendor post at [Goodnotes blog](https://www.goodnotes.com/blog/apple-pencil-pro-features) (could not be opened)
- [COMMUNITY] (snippet) Limitation: when moved, the floating menu "always centers itself in that area" — users cannot slide it along the edge. — [Goodnotes feedback search excerpt, thread "Reporting issues regarding the update of floating toolbar"](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes-apple/suggestions/50507532-reporting-issues-regarding-the-update-of-floating)
- [COMMUNITY] Oct 16 2025, iPad mini in landscape: user must move the document so "the floating toolbar and undo/redo buttons don't block it". Oct 17 2025: toolbar takes about a sixth of the screen. Oct 16 2025: toolbar shrinks the workspace further in split screen, which students use next to textbooks. Oct 14–17 2025: requests to dock the toolbar, choose toolbar style, or revert. — [Goodnotes feedback: [Sep 2025 Launch] New Toolbar Suggestions](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50550846-new-toolbar-is-really-really-bad-we-want-to-get-b?page=4)
- [COMMUNITY] Sep 18 2023 (Goodnotes 6): undo button moved to top right "gets in the way"; accidental taps on neighbors including the exit arrow. Jun 13 2024: left-hander asks for a left-side toolbar reachable by thumb. — [Goodnotes feedback: [Toolbar] Support Customization](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50583833--toolbar-support-customization?page=3)
- [COMMUNITY] Jan 15 2026: a new request says the main toolbar is "only available at the top in a horizontal layout" and asks for vertical/floating; 1 vote, no staff reply. So as of 2026 the main bar is fixed at the top and only the small floating menus move. — [Goodnotes feedback: Vertical or Floating Toolbar Option](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes-apple/suggestions/50899625-vertical-or-floating-toolbar-option)

### Inferences
- Goodnotes' rule is "one fixed main bar at the top + small satellites that snap to the center of any edge". Snapping to the edge center is simple but is itself a complaint (no fine positioning).
- A "restore default layout" button was shipped together with movability — a cheap safety net worth copying.
- The backlash (Oct 2025) was mostly about floating bars covering content on small screens and in split screen, and about forced change — not about bars colliding with each other.

### Gaps
- No vendor text found on what happens if two floating menus are dropped on the same edge, or a floating menu on the top edge under the main toolbar.
- No vendor text on position memory (per document / per device / synced), RTL mirroring, or Stage Manager.
- Double tap / hover details for Goodnotes not retrieved.

---

## 5. Notability

### Takeaway
Notability uses its own "Moveable Toolbox" (floating and movable since version 14.0, July 2023) plus an optional small Favorites panel that snaps to a screen edge. The official articles found describe customizing tool contents, not the placement rules.

### Cited Findings
- [VENDOR] "Our Moveable Toolbox is fully customizable to suit your specific needs." No drag instructions, default location, collapse or left-hand setting on the page. Page marked "Updated this week", footer 2026. — [Notability Support: Getting Started with Notability](https://support.gingerlabs.com/hc/en-us/articles/4867633230234-Getting-Started-with-Notability)
- [VENDOR] Top bar in small sizes: "When the top bar runs out of room, like in portrait or Split View, some buttons move into the overflow menu." — [Notability Support: Getting Started with Notability](https://support.gingerlabs.com/hc/en-us/articles/4867633230234-Getting-Started-with-Notability)
- [VENDOR] Toolbox contents: swipe left on the toolbox for settings; hold the handle and drag to reorder tools; duplicate pen/pencil/highlighter/eraser; hide tools (they move to "Hidden Tools"). "Updated over 2 weeks ago", 2026. — [Notability Support: Customize your Toolbox](https://support.gingerlabs.com/en-us/articles/16300068-customize-your-toolbox)
- [VENDOR] (snippet) Favorites panel: "snaps to the edge of your screen"; hold its drag handle and "drag the panel to the desired edge of your screen"; close icon hides it; the Star icon at the bottom left of the note brings it back. (The article URL returned 404 when opened, so it may have been moved or retired — flag as possibly outdated.) — [Notability Support: Favorite Tools](https://support.gingerlabs.com/hc/en-us/articles/360048463032-Favorite-Tools)
- [COMMUNITY] Notability 14.0 (July 2023) introduced "a new movable and floating toolbox". (snippet) — [AppAdvice](https://appadvice.com/post/note-taking-app-notability-updated-with-customizable-toolbox-and-more/777878)
- [COMMUNITY] (snippet, secondhand, on a competitor's forum) Notability's toolbar can sit at top, bottom, left or right. — [Goodnotes feedback: Customizable Floating Quick tools bar](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/36938065-customizable-floating-quick-tools-bar)

### Inferences
- Notability is a "two own bars" app (toolbox + favorites) where both are edge-snapping. No published rule for the two meeting was found; the hide/show star button suggests the small bar is the one expected to yield.
- Notability's top navigation bar adapts to narrow windows by overflow, not by moving.

### Gaps
- Exact toolbox positions, whether it turns vertical on side edges, whether it collapses, position memory, left-hand setting, RTL, squeeze/double-tap behavior: not found in vendor docs this session.

---

## 6. Procreate

### Takeaway
Procreate uses only its own interface: a fixed top bar (menus on one side, painting tools on the other) and a slim sidebar on one side edge. The sidebar can switch sides with one setting and slide up/down along its edge; nothing floats freely, and the whole interface can be hidden.

### Cited Findings
- [VENDOR] (snippet of the official handbook; page itself reset the connection three times) The sidebar defaults to the left; Actions > Prefs > "Right-hand interface" moves it to the other side. — [Procreate Handbook: Interface](https://help.procreate.com/procreate/handbook/interface-gestures/interface), [Procreate Handbook: Actions > Preferences](https://help.procreate.com/procreate/handbook/actions/actions-preferences)
- [VENDOR] (snippet) Vertical move: "Drag a finger from the edge of the interface over the Modify button. Your sidebar will slide out from the side of the canvas. You can then drag it up or down, then release your finger to place it." Older handbook (5.0): tap and hold between the two sliders, the sidebar pops up and can be moved. — [Procreate Handbook: Interface](https://help.procreate.com/procreate/handbook/interface-gestures/interface), [Procreate Handbook 5.0: Interface](https://help.procreate.com/procreate/handbook/5.0/interface-gestures/interface)
- [VENDOR] (snippet) The sidebar can be hidden by a toggle in Actions > Prefs, separately from full-screen mode. — [Procreate Handbook: Actions > Preferences](https://help.procreate.com/procreate/handbook/actions/actions-preferences)
- [COMMUNITY] A Q&A page titled "How do I move toolbar to bottom of screen in Procreate" exists — users ask for positions Procreate does not offer. (Title only.) — [Techjockey Q&A](https://www.techjockey.com/question/5796/how-do-i-move-toolbar-to-bottom-of-screen-in-procreate)

### Inferences
- Procreate's movement is deliberately constrained to one axis on one edge (plus a left/right flip). The awkward "drag from the edge over Modify" gesture makes accidental moves unlikely. Constrained movement = no collision cases to solve.
- "Right-hand interface" is a handedness setting, not a language-direction setting.

### Gaps
- Handbook pages could not be opened, so exact current wording, handbook version, full-screen gesture, QuickMenu, hover/squeeze/double-tap details are unverified here.
- No source on RTL mirroring, position memory, or small windows (Procreate has historically been full-screen only; not verified for 2026).

---

## 7. Concepts (iPad)

### Takeaway
Concepts has the most complete published placement system: every menu is movable, and while you drag one, a map of allowed docking positions appears. Several menus may share one docking station and are then stacked and reorderable. The tool wheel turns into a tool bar at a side edge and shrinks into a compact form in a corner.

### Cited Findings
- [VENDOR] "Every menu on the screen can be moved to maximize your Canvas space and tool usability." Movable: Tool Wheel, Precision menu, Layers menu, Object Library — tap+hold, drag, drop. Footer 2026; asset paths suggest version 6.x. — [Concepts Manual (iOS): Your Workspace](https://concepts.app/en/ios/manual/yourworkspace)
- [VENDOR] Drag guide: tap+hold+drag the outer ring of the wheel (inner rings open other menus); "You'll see a layout of your docking positions appear to show you where you can place it." — [Concepts tutorial: Setting Your Menus, Brushes and Presets](https://concepts.app/en/tutorials/setting-your-menus-brushes-and-presets/)
- [VENDOR] Wheel to bar: on iOS, drag the Tool Wheel to either side edge: "The canvas layout manager will highlight, and the Tool Wheel will change into the Tool Bar." Also switchable in Settings > Workspace > Tool Setup. — [Concepts Manual (iOS): Your Workspace](https://concepts.app/en/ios/manual/yourworkspace)
- [VENDOR] **Sharing a spot is allowed and stacked:** "You can dock multiple menus inside one station to maximize your canvas space" and "drag them up or down to rearrange their order." — [Concepts tutorial: Setting Your Menus, Brushes and Presets](https://concepts.app/en/tutorials/setting-your-menus-brushes-and-presets/)
- [VENDOR] Three interface modes: normal, compact, hidden. Compact: swipe outward on Layers/Precision, or drag the Tool Wheel into a corner — labels shrink to icons, the wheel docks, bar sliders hide. Hidden: swipe outward again; tap the Concepts icon on the canvas to bring menus back. A gesture can be assigned to toggle hidden mode. Status bar toggles show/hide individual menus. — [Concepts Manual (iOS): Your Workspace](https://concepts.app/en/ios/manual/yourworkspace)
- [VENDOR] Handedness: "If you're right-handed, move your menus to the left; if you're left-handed, move them to the right." Moving the Tool Wheel to the opposite side makes the menus switch orientation. — [Concepts tutorial](https://concepts.app/en/tutorials/setting-your-menus-brushes-and-presets/), [Concepts Manual (iOS): Your Workspace](https://concepts.app/en/ios/manual/yourworkspace)
- [VENDOR] "Concepts remembers every setting you used in each drawing" (about tool settings; whether this includes menu layout is not stated). — [Concepts tutorial](https://concepts.app/en/tutorials/setting-your-menus-brushes-and-presets/)

### Inferences
- Concepts solves collision by design: a fixed set of docking stations, shown during the drag, and a stacking rule when two menus pick the same station. Nothing can overlap because nothing is free-floating at rest.
- Showing the legal drop zones during the drag is a low-cost teaching device, and it suits a visual first-time user.
- Corner = compact form in Concepts mirrors Apple's palette (corner = minimized). Two independent designs agree that corners are for the small state.

### Gaps
- Number of stations, exact snapping behavior, whether layout is saved per drawing or globally: not stated.
- Apple Pencil squeeze/double-tap/hover specifics are behind the "Interactions" settings page, not retrieved.
- No source on RTL or on Split View / Stage Manager behavior.

---

## 8. FigJam for iPad

### Takeaway
The standalone FigJam iPad app was announced for retirement on January 8, 2026, so it is a historical reference now. It used its own fixed bottom toolbar and top toolbar (no Apple palette); the only placement choice was putting the drawing-options panel on the left or right.

### Cited Findings
- [VENDOR] "We will be retiring our FigJam for iPad app on January 8, 2026." — [Figma Help: FigJam for iPad](https://help.figma.com/hc/en-us/articles/4502073572247)
- [VENDOR] Bottom toolbar: "Tap the Sticky Note or Shape tool in the bottom toolbar to add a new object to the board"; also Text, a plus button (Table, Section, Add image, Stamp, More), Marker and Highlighter. Top toolbar: pages icon; three-dot menu with Drawing preferences and Show timer. — [Figma Help: FigJam for iPad](https://help.figma.com/hc/en-us/articles/4502073572247)
- [VENDOR] Tool mode exit: "To deactivate a tool, tap Done at the bottom of the tool's icon." — [Figma Help: FigJam for iPad](https://help.figma.com/hc/en-us/articles/4502073572247)
- [VENDOR] Pencil vs. finger: "Apple Pencil will always be used to draw using the last used drawing tool when no other tool is selected"; fingers pan with one or two fingers; finger drawing can be disabled; "You can only select when drawing tools are inactive." — [Figma Help: FigJam for iPad](https://help.figma.com/hc/en-us/articles/4502073572247)
- [VENDOR] Only placement option: the drawing options panel can be set to the left or right side via the three-dot menu. Moving/hiding the toolbars, double tap, hover, squeeze, Split View: not mentioned. — [Figma Help: FigJam for iPad](https://help.figma.com/hc/en-us/articles/4502073572247)
- [COMMUNITY] (snippet) A third-party directory says FigJam remains usable on iPad through the Figma app or the web after retirement. Unconfirmed by Figma in what I read. — [macmyths.com FigJam page](https://macmyths.com/apps/figjam/)
- [COMMUNITY] Forum threads: a left-handed/right-handed cursor complaint with Pencil, a request to turn off palm-triggered hand mode, and a request for Apple Pencil Pro support. (Titles/excerpts only.) — [Figma forum 3498](https://forum.figma.com/t/uncomfortable-while-working-with-pencil-on-ipad-because-of-cursor-for-right-handed-persons/3498), [Figma forum 15047](https://forum.figma.com/archive-21/figjam-mobile-make-toggle-to-turn-off-hand-pen-recognition-15047), [Figma forum 53972](https://forum.figma.com/suggest-a-feature-11/apple-pencil-pro-support-53972)

### Inferences
- FigJam put creation tools (sticky, shape, text) and pens in ONE bottom bar, so it never had a two-bar collision. Its one concession to handedness was a left/right switch for the secondary options panel.
- "Pencil always draws, finger always moves" removed the need for a visible mode switch — relevant for a creation bar whose tools are finger-tapped while the Pencil keeps drawing.

### Gaps
- What FigJam on iPad looks like after January 2026 (inside the Figma iPad app or web) was not researched.
- No information on RTL, position memory, or windowing.

---

## 9. Miro (iPad / tablet app)

### Takeaway
Miro uses its own fixed toolbar, which on iPad sits on the left and cannot be moved, collapsed or hidden. This has been an open, highly voted complaint since 2020, mainly from left-handed Pencil users whose palm hits the bar.

### Cited Findings
- [VENDOR] (snippet; help page returned 403) "Reordering tools in the toolbar is not available on touch devices, including the Tablet app." A stylus is automatically treated as a pen while fingers select and move; toggle "Only draw with Stylus" in Settings > Preferences; full stylus support incl. palm rejection on iPad with Apple Pencil. — [Miro Help: Tablet app](https://help.miro.com/hc/en-us/articles/360017731633-Tablet-app)
- [VENDOR] (snippet) Known issue on iPad: "the toolbars can disappear and re-appear occasionally" due to a rendering memory limit. — [Miro Help: Tablet app](https://help.miro.com/hc/en-us/articles/360017731633-Tablet-app)
- [VENDOR] (snippet) On interactive displays the creation toolbar is placed at the bottom of the screen; on a 4K+ touch device in a browser without Quick sign-in it is placed on the left. (Displays, not iPad.) — [Miro Help: Interactive displays](https://help.miro.com/hc/en-us/articles/360017572794-Supported-Devices)
- [VENDOR] Miro Community Team, Apr 4 2024: the right-side-toolbar idea is "under review". Dec 29 2024: merged into the older thread; no timeline given. — [Miro Community: Ability to shift toolbar to the right on iPad](https://community.miro.com/ideas/ability-to-shift-toolbar-to-the-right-on-ipad-for-left-handed-users-8981)
- [COMMUNITY] Idea "Move the toolbar to the other side": opened Mar 5 2020, 128 upvotes, status Open, 53 replies. Users say the bar is on the left and want it "to the right or down". — [Miro Community idea 99](https://community.miro.com/ideas/move-the-toolbar-to-the-other-side-99)
- [COMMUNITY] Left-handers (thread opened Jun 29 2022): left toolbar makes Miro "Unusable as a leftie"; palm repeatedly selects tools and leaves marks; the inability to "collapse, move, or hide the toolbar" is the stated obstacle. Latest comment seen is dated Dec 10 2026, still complaining. — [Miro Community: Ability to shift toolbar to the right on iPad](https://community.miro.com/ideas/ability-to-shift-toolbar-to-the-right-on-ipad-for-left-handed-users-8981)
- [COMMUNITY] A separate idea asks for the ability to "pin" the pen toolbar so it stays open. (Title only.) — [Miro Community idea 13358](https://community.miro.com/ideas/need-ability-to-pin-the-pen-toolbar-to-keep-it-open-13358)

### Inferences
- Miro is the cautionary example: a fixed side bar under the writing hand, with no escape, produces accidental taps and a six-year-old complaint. Whatever rule we pick, the creation bar must never be stuck under the user's palm.
- For an Arabic-first app the "wrong side" problem doubles: handedness and reading direction both influence which side is natural.

### Gaps
- Exact current iPad layout (which tools on the left bar, what is at the bottom) could not be confirmed from the help center. Double tap / squeeze support not found. No RTL or windowing information.

---

## 10. tldraw / Excalidraw on iPad

### Takeaway
Nothing notable found. Both are web apps; one search surfaced no toolbar-placement feature worth copying.

### Cited Findings
- [VENDOR] tldraw's blog has a post on touch input experiments on iPad (second finger as a shift key); it does not cover toolbar placement in the excerpt seen. — [tldraw blog: A touchy subject](https://tldraw.dev/blog/a-touchy-subject)

### Inferences
- None.

### Gaps
- Not researched further (out of budget, low expected value).

---

## 11. Common patterns across apps, and which apps pair Apple's palette with a second bar

### Takeaway
Only Apple's own apps (Freeform, Notes; Pages by user report) pair the system palette with a second custom bar; every third-party app studied builds its own pen bar and so never faces our exact case. Nobody — Apple included — publishes a collision rule for the system palette versus an app bar. The published rules that do exist fall into four families: forbid (fixed bars), constrain (few snap positions), stack (shared docking station), and shrink/hide (minimize, Done, compact mode).

### Cited Findings
Pattern A — "The pen palette is a temporary guest; the app's own bar is permanent."
- [APPLE] Freeform: palette appears on tapping the Drawing and Handwriting Tools button, leaves on Done. — [Freeform draw guide](https://support.apple.com/guide/ipad/drawings-ipadf825a0bd/ipados)
- [APPLE] Markup toolbar generally: hide with Done, auto-minimize while drawing or typing. — [Draw in apps](https://support.apple.com/guide/ipad/draw-in-apps-ipad6350b8dc/ipados)

Pattern B — "One movable bar that snaps to edges; corner means small."
- [APPLE] System palette: any edge; tap minimized version to restore. — [Draw in apps](https://support.apple.com/guide/ipad/draw-in-apps-ipad6350b8dc/ipados)
- [VENDOR] Goodnotes 7.0.14: floating menus snap to any of four edges, with restore-default. — [Goodnotes feedback, admin Nov 20 2025](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50583833--toolbar-support-customization?page=3)
- [VENDOR] Notability Favorites panel snaps to a screen edge (snippet). — [Notability Favorite Tools](https://support.gingerlabs.com/hc/en-us/articles/360048463032-Favorite-Tools)
- [VENDOR] Concepts: wheel becomes a bar on a side edge and a compact dock in a corner. — [Concepts Workspace](https://concepts.app/en/ios/manual/yourworkspace)

Pattern C — "Fixed bar + limited handedness switch."
- [VENDOR] Procreate: sidebar left by default, Right-hand interface flips it, slides vertically only (snippet). — [Procreate Handbook](https://help.procreate.com/procreate/handbook/interface-gestures/interface)
- [VENDOR] FigJam: fixed bottom bar; only the drawing-options panel picks left/right. — [Figma Help](https://help.figma.com/hc/en-us/articles/4502073572247)
- [VENDOR] Goodnotes: undo/redo left-or-right placement (snippet). — [Goodnotes Customize the toolbar](https://support.goodnotes.com/hc/en-us/articles/8900755183631-Customize-the-toolbar)
- [COMMUNITY] Miro: fixed left, no switch, long-running complaint. — [Miro idea 99](https://community.miro.com/ideas/move-the-toolbar-to-the-other-side-99)

Pattern D — "Shared docking stations with a stacking rule" (the only published multi-bar collision rule found).
- [VENDOR] Concepts: "You can dock multiple menus inside one station"; reorder by dragging up/down; docking positions are shown while dragging. — [Concepts tutorial](https://concepts.app/en/tutorials/setting-your-menus-brushes-and-presets/)

Pattern E — "One merged bar" (no second bar at all).
- [VENDOR] FigJam put sticky note, shape, text and marker/highlighter in a single bottom toolbar. — [Figma Help](https://help.figma.com/hc/en-us/articles/4502073572247)

Recurring complaints.
- [COMMUNITY] Bars covering content on small screens / split screen (Goodnotes, Oct 2025). — [Goodnotes Sep 2025 launch thread](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes/suggestions/50550846-new-toolbar-is-really-really-bad-we-want-to-get-b?page=4)
- [COMMUNITY] Bars that cannot be moved and sit under the palm (Miro, 2020–2026). — [Miro idea 8981](https://community.miro.com/ideas/ability-to-shift-toolbar-to-the-right-on-ipad-for-left-handed-users-8981)
- [COMMUNITY] Bars that snap only to an edge center, no fine placement (Goodnotes, snippet). — [Goodnotes floating toolbar issues thread](https://feedback.goodnotes.com/forums/191274-customer-suggestions-for-goodnotes-apple/suggestions/50507532-reporting-issues-regarding-the-update-of-floating)
- [COMMUNITY] Palette lost or flickering after minimize/hide (Apple Notes). — [Apple Community 256192972](https://discussions-cn-prz.apple.com/thread/256192972)
- [COMMUNITY] Palette position inconsistent between host apps (Notes vs. Pages, snippet). — [Apple Community 254440593](https://discussions.apple.com/thread/254440593)
- [COMMUNITY] Too much scrolling inside Freeform's pen palette. — [Being Paperless review](https://beingpaperless.com/apple-freeform-in-ipados-26-review/)

### Inferences
- Candidate collision rules for a "system palette + creation bar" app, mapped to precedent:
  1. **Creation bar yields** (moves to another edge or slides along its edge when the palette lands on it). No direct precedent found; closest is Concepts' orientation switch when the wheel changes sides.
  2. **Stack on the same edge** (creation bar sits just inside the palette). Precedent: Concepts stations; apparently Notes when the palette is at the top (unverified).
  3. **Restrict the palette** to edges the creation bar does not use. Precedent: Pages reportedly forcing the palette to the bottom (one user report) — and users noticed and disliked the inconsistency with Notes.
  4. **Time-share** (creation bar hides or shrinks while drawing tools are showing, or the palette shows only in drawing mode). Precedent: Freeform's Done button; Apple's auto-minimize; Concepts compact/hidden modes.
- The user's hand is the real collision. The loudest complaints (Miro, Goodnotes) are about bars under the palm or over content, not about bars touching each other. A rule that keeps both bars away from the writing hand's side matters more than pixel-perfect avoidance.
- A reset-to-default control (Goodnotes) and a visible drop-zone map during drag (Concepts) are the two cheapest proven aids for movable bars.
- No app studied documents RTL mirroring of its toolbars. For an Arabic-first app this is open ground: there is no competitor convention to follow or break.

### Gaps
- **No source — Apple or otherwise — states what the system palette does when it meets an app's own bar** (Freeform's insert bar, Notes' top toolbar). Must be observed on device: drag Freeform's palette to each edge and into the corner, in landscape and portrait, in a narrow window, and with the device language set to Arabic.
- Position memory (per session / per document / per orientation) is undocumented for every app studied.
- Small-window behavior (Split View, Stage Manager, iPadOS 26/27 windowing) is documented only for Notability's top bar (overflow menu) and, anecdotally, Goodnotes (bar eats workspace in split screen).
- Apple Pencil Pro squeeze support in Notability, Procreate, Concepts and Miro was not confirmed.
- Procreate, Goodnotes and Miro vendor pages could not be opened directly; their entries rely on search excerpts and should be spot-checked.
