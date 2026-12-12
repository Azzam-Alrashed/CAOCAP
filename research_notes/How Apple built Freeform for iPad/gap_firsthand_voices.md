# Gap pass: first-hand public voices on building Freeform and the engine and frameworks under it

Research date: 2026-12-12 (iOS, iPadOS and macOS 27.2; Freeform 5.1). This pass retried the routes the first pass could not reach (see people_and_firsthand_sources.md and patents.md). "First-hand" means words published or presented by the person themselves, or by Apple. Relayed accounts are marked **second-hand**. Quotes are kept to one short quote (under 15 words) per source; everything else is paraphrased. People are named only as they named themselves in public professional settings. Where a link between two appearances of the same name is drawn, it is marked as a name-match inference.

**Bottom line:** I still found no first-hand public account by anyone of building Freeform itself, on any route. Several first-hand statements do exist about the building blocks:

- iWork's shared canvas engine, from a WWDC14 iWork engineer, a former iWork graphics engineer's résumé and HN comments by former iWork staff.
- PencilKit's architecture and stroke data model, from the WWDC19 and WWDC20 presenter.
- A 2010 iWork graphics-team job post from the GitHub account "benstiglitz". That name matches a co-inventor on the scenes patent application that patents.md ties to Freeform. The post's wording survives in Apple's live 2026 iWork-and-Freeform listing.

## 1. Hacker News: are self-identified Apple, Freeform, iWork or PencilKit engineers commenting about how it was built?

### Takeaway
The HN Algolia API works from this environment once forced onto IPv4. Exact-match sweeps found no Hacker News comment or story by anyone who says they worked on Freeform, PencilKit or PaperKit.

The complete iWork sweep (1,677 items) found five self-identified former Apple people. All of them speak about iWork, between 2010 and 2022:
- Keynote's graphics were OpenGL work.
- iWork on iPad had document-persistence problems at unusual scale.
- iWork.com was built with SproutCore.
- iWork collaboration reached near feature parity across Mac, iOS and web.
- The cloud (web) versions forced UI redesigns that flowed back into the desktop apps.

### Cited Findings

**How the search was run (route log)**
- **The IPv6 stall.** The HN Algolia API connects but stalls during the TLS handshake over this environment's IPv6 route; that was the first pass's failure. Forcing IPv4 (`curl -4`) returns HTTP 200. — [HN Algolia API](https://hn.algolia.com/api/v1/search?query=freeform&tags=comment)
- **Typo tolerance.** Algolia is typo-tolerant by default. A plain "iwork" comment query reported about 1.77 million hits, because it also matches "work". Adding `typoTolerance=false` cut that to 1,490. Results are capped at 1,000 per query, so the iWork sweep was split by date to cover all 1,677 comments and stories. — [HN Algolia API](https://hn.algolia.com/api/v1/search?query=iwork&tags=comment&typoTolerance=false)
- Each result set was filtered locally for the literal keyword plus self-identification phrases ("I worked", "on the … team", "at Apple, I", "Disclosure:", "ex-Apple" and similar).

| Exact-match query (comments + stories) | Items | Self-identified Apple staff speaking about the work |
|---|---|---|
| "freeform", since 1 Jun 2022 | 890 | 0. Hits are Show HNs for unrelated products named Freeform, and users describing their workflows |
| "pencilkit", all time | 12 | 0. Third-party developers only |
| "paperkit", all time | 3 | 0. All three refer to an unrelated 2013 graph-paper website |
| "iwork", all time (date-split) | 1,677 | 5 (listed below) |
| "thimbleby", all time | 35 | 0 about Apple work. Links to will.thimbleby.net projects, and a different researcher with the same surname |
| phrases "worked on freeform" / "freeform team" | 0 / 0 | — |
| phrases "keynote team" / "worked on keynote" / "worked on numbers" / "pages team" | 3 / 1 / 2 / 13 | 1 (the 2010 Keynote OpenGL comment). The "pages team" hits are about Cloudflare Pages |
| "crdt apple notes" / "coherence crdt" | 17 / 4 | 0 |

**First-hand comments by self-identified former Apple staff (all about iWork)**
- **2010-08-24, user saikat.** "At Apple, I did all OpenGL stuff (worked on Keynote)". Said in passing while discussing a later startup. — [HN 1631273](https://news.ycombinator.com/item?id=1631273)
- **2010-09-03, user asml, "Who's hiring" post for Apple's iWork team, Cupertino.**
  - The job was about how documents are persisted to storage.
  - The poster said iWork on iPad works at a scale most other iPad apps had not reached.
  - The role also covered iWork for the Mac.
  - The poster described a distributed team.
  - — [HN 1660665](https://news.ycombinator.com/item?id=1660665)
- **2010-09-15, user apike.** Says they spent a couple of years on Apple's iWork.com team building SproutCore projects; SproutCore is a JavaScript framework. — [HN 1693573](https://news.ycombinator.com/item?id=1693573)
- **2020-03-30, user minimaxir, a former Apple QA engineer on iWork collaboration** (self-disclosed).
  - All iWork apps have collaboration with mostly full feature parity across macOS, iOS and the web.
  - In a follow-up, the apps use the device's system iCloud login; each app cannot sign into a separate account.
  - — [HN 22732395](https://news.ycombinator.com/item?id=22732395), [follow-up](https://news.ycombinator.com/item?id=22739324)
- **2022-06-23, user JKCalhoun:** "I worked on this team for a bit, years ago." Speaking of the team behind Pages, Numbers, Keynote, iBooks and iBooks Author:
  - He was there near the start of the new cloud (web) versions of the iWork apps.
  - Some redesign required by the web versions moved back into the desktop apps for consistency. For example, a browser can't host a floating inspector window, so the inspector became a column along the right edge of the document.
  - He was only a user, not a team member, during the later Mac Catalyst transition.
  - In a reply he confirmed that one team owning several apps means some apps get less attention in a given cycle.
  - — [HN 31848082](https://news.ycombinator.com/item?id=31848082), [reply](https://news.ycombinator.com/item?id=31854847)

**Excluded or third-party**
- **2020-03-30, user xenadu02.** Argued that iWork had to unify desktop and mobile code and file formats before collaboration could work. The comment ends "Hypothetical, I don't have any knowledge of any of this", so it is not first-hand. — [HN 22732840](https://news.ycombinator.com/item?id=22732840)
- **User dunham, not Apple.**
  - He reverse-engineered the ink inside Apple Notes, and says he had to read disassembled PencilKit libraries to decode stroke fields. — [HN 24550480](https://news.ycombinator.com/item?id=24550480)
  - He also reverse-engineered iWork files. — [HN 45599874](https://news.ycombinator.com/item?id=45599874)
- **User wijt.** Links to its own algorithm-visualization project on will.thimbleby.net. Its three comments say nothing about Apple work. — [HN 6932178](https://news.ycombinator.com/item?id=6932178)

### Inferences
- Freeform-era staff are silent on HN. What exists there is older iWork knowledge from people who had already left. The most useful first-hand point for Freeform's lineage is the 2022 comment: when the web versions arrived, design constraints set for all platforms reshaped the desktop UI.
- The 2010 posts show that at iWork's iPad launch, both document persistence at scale and Keynote's GPU graphics already had dedicated engineers. That fits the résumé in question 4.

### Gaps
- My filter needed the literal product word plus a self-identification phrase. A Freeform engineer who commented without naming the app, or without identifying themselves, would not surface.
- HN accounts are pseudonymous, so none of the self-identifications can be verified.

## 2. Bluesky, Mastodon and Reddit: are there first-hand posts?

### Takeaway
- **Bluesky:** searchable, using the `api.bsky.app` host instead of the blocked `public.` host.
- **Mastodon:** hashtag timelines are readable; full-text search is not.
- **Reddit:** blocked on every route.

No post on any of these networks comes from someone who says they built Freeform, PencilKit, PaperKit or iWork. The most useful item is **second-hand**: a developer's Mastodon summary of a WWDC25 one-on-one lab with Apple's PaperKit team. A Bluesky-archived 2012 retweet led to the iWork graphics job post covered in question 3.

### Cited Findings

**Route log**
- **Bluesky.** `public.api.bsky.app` returns HTTP 403 (the first pass's failure). The same `app.bsky.feed.searchPosts` endpoint on `api.bsky.app` returns HTTP 200. — [Bluesky API example](https://api.bsky.app/xrpc/app.bsky.feed.searchPosts?q=PaperKit)

| Bluesky query | Hits | Relevant first-hand posts |
|---|---|---|
| "worked on Freeform" | 0 | — |
| "Freeform team" | 5 | 0. Games, LARP, and a user praising Freeform |
| "work on Freeform" | 2 | 0. Fan fiction |
| "Freeform" "I worked" | 9 | 0. The Freeform TV network and freeform radio |
| "built Freeform" | 1 | 0. LEGO |
| "Freeform" Apple engineer | 0 | — |
| "Freeform" iWork | 20 | 0. News about Creator Studio |
| "Freeform" CRDT | 0 | — |
| PaperKit | 17 | 0 from Apple; third-party developer reactions |
| "worked on PencilKit" / "PencilKit team" / "Pencil and Paper team" | 0 / 0 / 0 | — |
| "worked on Keynote" / "worked on iWork" | 0 / 0 | — |
| "iWork team" | 5 | 0 first-hand. One 2012 retweet leads to the iWork graphics job gist (question 3). One unreliable book quote was excluded (see below) |
| Thimbleby | 28 | 0. Unrelated people and places |

- **Mastodon.** I read the hashtag timelines for #freeform, #applefreeform, #pencilkit, #paperkit and #iwork on mastodon.social and iosdev.space. Each returns at most the 40 most recent posts. hachyderm.io returned HTTP 422. Full-text search needs a login. — [mastodon.social #paperkit](https://mastodon.social/api/v1/timelines/tag/paperkit)
- **Reddit.**
  - `old.reddit.com/search.json` redirects to a login page (logged-out restriction).
  - `www.reddit.com/search.json` and `api.reddit.com` return HTTP 403.
  - The web-fetch tool refuses old.reddit.com.
  - A web search restricted to reddit.com returned no Reddit pages.
  - Reddit is therefore unsearched. — [Reddit search (blocked)](https://old.reddit.com/search.json?q=freeform%20apple)

**Content found**
- **Second-hand relay of Apple's PaperKit team (mastodon.social, 12 Jun 2025).** A developer summarizes what they learned in a WWDC25 one-on-one lab with Apple's PaperKit team:
  - There is no image picker; images go in programmatically or by drag.
  - There are no custom shapes.
  - "Data model is a black box."
  - State can be serialized for storage.
  - FeatureSet limits which features are available.
  - You may layer your own UI on top of PaperKit, but not below it.
  - A custom content view can inject a scroll view of content.
  - Pixel data is available through the render method.
  - — [Mastodon post](https://mastodon.social/@everyplace/114670670465808027)
- **2012 retweet (archived on Bluesky).** A Feb 2012 retweet of developer Matt Gemmell advertises a software engineer job on "the iWork team in Pittsburgh" and links to the gist covered in question 3. — [Bluesky post](https://bsky.app/profile/cepriano.bsky.social/post/3lgw5765mjj2y)
- **Third-party developers, not Apple.**
  - One notes that PaperKit is UIKit- and AppKit-first, with no class-name prefixes. — [Bluesky](https://bsky.app/profile/felixschwarz.bsky.social/post/3lrcycsogss2g)
  - Another says he dropped his own canvas system for PaperKit because it gives more features for free. — [Bluesky](https://bsky.app/profile/sergioribero.co/post/3mksqizphv52u)
- **Excluded.** A Bluesky post quoted an unnamed book about the iWork team's design language. The book could not be identified, and the account's other posts make unverifiable claims. — [Bluesky post](https://bsky.app/profile/dreamstep.education/post/3kdmjbg5nr22q)

### Inferences
- The 2025 lab relay (no custom shapes, data model a black box, layer on top only) describes PaperKit as shipped in iOS 26. WWDC26's "Unwrap PaperKit" opened a data model (`PaperMarkup.subelements`, `MarkupOrderedSet`) in iOS 27, per people_and_firsthand_sources.md, so the black-box limit may no longer fully apply on iPadOS 27.
- Apple engineers apparently share framework guidance mostly in private WWDC labs, not on public social media. Relays such as this one are the only public trace.

### Gaps
- **Not searchable here:** X/Twitter, Threads and LinkedIn.
- **Mastodon coverage is shallow:** only the latest 40 posts per hashtag per instance, so older posts would be missed.
- **Reddit:** completely unsearched.

## 3. What did people publicly tied to Freeform's building blocks say in talks, blogs or podcasts?

### Takeaway
None of these people has said anything in public about building Freeform itself. Four of them, plus Pencil & Paper team colleagues, have first-hand statements about the building blocks:

1. **Elizabeth Reid** (WWDC14 iWork engineer; WWDC22 Freeform demo). She explained iWork's cross-platform canvas:
   - identical Core Animation and Core Graphics rendering code on Mac and iPad;
   - a shared canvas controller for state, scrolling and zooming;
   - platform-specific view controllers and input handling.
2. **Will Thimbleby** (WWDC19 and WWDC20 PencilKit presenter; same name as the CRDT-patent inventor).
   - He described PencilKit's architecture: a scroll-view canvas, a separate drawing data model, a tool picker and tools.
   - He described its stroke model: strokes are B-spline control points with per-point attributes, and partial erasure works through masks.
   - He gave latency advice: render in Metal.
   - He has said nothing public about CRDTs.
3. **Benjamin Stiglitz** (co-inventor on the scenes patent application that patents.md ties to Freeform). In 2010 the GitHub account "benstiglitz" posted an iWork Productivity Graphics team job post whose wording survives in Apple's live 2026 iWork-and-Freeform listing. That the account is his is a name-match inference.
4. **The other board-patent inventors** have no public talks or posts.

### Cited Findings

**Elizabeth Reid: WWDC22 Freeform demo presenter, and WWDC14 iWork engineer**
- **WWDC22.** She presented Freeform on iPad in the keynote (established in people_and_firsthand_sources.md). — [Apple, WWDC22 Keynote](https://developer.apple.com/videos/play/wwdc2022/101/)
- **WWDC14 Session 233, "Sharing code between iOS and OS X".** The speaker introduces herself as Elizabeth Reid, an engineer on the iWork Team, with a co-worker named Chris. In the transcript she says:
  - iWork has well over a million lines of code and over 10,000 unique classes, and over 75% of the classes are shared between iOS and OS X.
  - The iWork canvas is the user content on screen, rendered from a layer tree: "the code that renders that canvas is exactly the same on both platforms". It uses Core Animation and Core Graphics so content looks identical on both.
  - Views are not shared. AppKit and UIKit should be treated as separate frameworks, and a Mac pointer is a precise single cursor while iOS has less precise fingers and needs 44-point targets.
  - Controllers that handle user interaction events, hot keys, mouse handling and Multi-Touch gestures stay platform-specific. Controllers that mostly talk to the model are shared.
  - iWork's canvas view controller, a UIViewController subclass, mixed true view-controller work with shareable logic: state, some rendering, scrolling and zooming. The team split it in half: a thin view controller per platform (iOS and OS X), plus a shared canvas controller that drives a shared canvas object.
  - Shared rendering code only needs two things from images: get a CGImage, or draw into a Core Graphics context. So the team built an image wrapper, a simple API implemented once per platform as a class cluster, so rendering code never deals with NSImage or UIImage directly.
  - — [nonstrict.eu transcript of WWDC14 #233](https://nonstrict.eu/wwdcindex/wwdc2014/233/); [ASCIIwwdc #233](https://asciiwwdc.com/2014/sessions/233). developer.apple.com no longer serves the 2014 page; my fetch returned 0 bytes.
- **Nothing else found.** A web search found no other talk, podcast or post by her; results were only the Computerworld coverage of the WWDC22 demo. — [Computerworld](https://www.computerworld.com/article/3669893/what-apples-freeform-collaboration-app-offers-remote-teams.html)

**Will Thimbleby and the Pencil & Paper team: PencilKit**
- **WWDC19 "Introducing PencilKit" (221).** The opening speaker introduces himself as Will Thimbleby, and Jenny co-presents. He says:
  - PencilKit is used across the whole OS: in Notes for low-latency drawing and note-taking, in **Pages for marking up documents**, and in Markup for screenshots and PDFs.
  - Latency advice: "First, you need to be rendering in Metal." You get only a few milliseconds per frame, and must hit that consistently; iOS 13 improved touch prediction, which apps should use.
  - Apple Pencil reports 240 times a second, with force, azimuth and altitude.
  - The architecture has four parts:
    - `PKCanvasView`, a scroll view for pan and zoom.
    - `PKDrawing`, the data model, with a data format for loading, storing and making thumbnails. It was the only piece also available on macOS in 2019.
    - `PKToolPicker`, the floating UI.
    - `PKTools`, the inks and interactions.
  - PencilKit is starting to unite bitmap and vector editing. Jenny explains that the bitmap (pixel) eraser doesn't just erase pixels but slices through strokes, while the vector (object) eraser removes whole strokes.
  - Ink adapts to Dark Mode.
  - — [Apple WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)
- **WWDC20 "Inspect, modify, and construct PencilKit drawings" (10148).** The speaker introduces himself as Will Thimbleby. He says:
  - iOS 14 opens the data model: drawings, strokes, inks, paths and points.
  - Strokes are kept in the order the user drew them. Each has an ink, a transform, an optional mask and render bounds.
  - "A PencilKit stroke path is a uniform cubic B-spline of PencilKit stroke points." The points are the spline's control points.
  - Each point carries appearance attributes (location, size, azimuth or rotation, opacity) plus non-appearance attributes (time, force, altitude).
  - Masks usually come from the pixel eraser removing part of a stroke. A mask clips the stroke when rendered and changes how users can interact with it. Masks can have holes. When the eraser cuts a stroke in two, the halves become independent strokes, each with its own transform.
  - Masked strokes expose masked path ranges. Spline-based recognition on those ranges is what Notes uses for handwriting recognition.
  - — [Apple WWDC20 10148](https://developer.apple.com/videos/play/wwdc2020/10148/)
- **WWDC20 "What's new in PencilKit" (10107).** Presenter Jenny introduces herself as an engineer on the **Pencil and Paper team**. Topics:
  - Handwriting gets text-like selection.
  - A system-wide Draw with Finger setting is shared between Notes, Markup and all PencilKit clients.
  - An app can have several tool pickers.
  - — [Apple WWDC20 10107](https://developer.apple.com/videos/play/wwdc2020/10107/)
- **WWDC24 "Squeeze the most out of Apple Pencil" (10214).** Presenter Sam, a software engineer on drawing features, shows the following in Notes:
  - Squeezing Apple Pencil Pro opens the tool picker at the hover point.
  - A squeeze-driven undo slider.
  - A haptic tap when shape recognition succeeds.
  - He says Notes uses PencilKit for this integration, and that APIs exist for custom canvases.
  - — [Apple WWDC24 10214](https://developer.apple.com/videos/play/wwdc2024/10214/)
- **CRDTs.** "William J. Thimbleby" is the listed inventor on US 12,468,682 B2, "Conflict-free graphs of distributed data structures" (filed Oct 2021), and on two drawing patents (patents.md). I found no talk, blog post or social post by him about CRDTs. — [Justia, US 12,468,682](https://patents.justia.com/patent/12468682)
- **His personal site.** will.thimbleby.net now redirects to a placeholder WordPress page, so I read it through the Wayback Machine. Archived pages on it:
  - A 2005 page for a new Mac vector drawing program, Imprint. Its comparison table lists Boolean operations, Bézier editing, a smooth Bézier pen and artistic strokes. — [archived /draw/](https://web.archive.org/web/20051210130833/http://will.thimbleby.net/draw/), [archived comparison](https://web.archive.org/web/20051211173517/http://will.thimbleby.net/draw/compare.html)
  - A mirrored Apple Developer Connection feature on Lineform, a vector drawing program built with Xcode and Core Image that won a 2006 Apple Design Award. — [archived ADC feature](https://web.archive.org/web/20110501133903/http://will.thimbleby.net/applepr/)
  - A post on coalescing undo in Cocoa. Live controls, such as a slider resizing an object while dragging, would otherwise record an undo step for every mouse movement; the post shows how to merge them into one step. — [archived 2007 copy](https://web.archive.org/web/20070108163241/http://will.thimbleby.net/undo.html), [2012 copy](https://web.archive.org/web/20120209134006/http://will.thimbleby.net/coalescing-undos-in-cocoa/)
- **Other searches.** A web search for talks, interviews or podcasts with him returned only the WWDC session pages. A Bluesky search for "Thimbleby" found nothing relevant. — [WWDC19 221](https://developer.apple.com/videos/play/wwdc2019/221/)

**Benjamin Stiglitz: scenes-patent co-inventor and the 2010 iWork graphics job post**
- **The patents.** He is a co-inventor on US 2025/0291469 A1 (Freeform-style scenes, filed 2024). He also has three graphics-editing patents filed on 11 Aug 2010, for smart graphics objects, dynamic previews of graphics objects and organizing drawing objects (patents.md). — [USPTO PDF](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/20250291469), [Google Patents US8547403](https://patents.google.com/patent/US8547403)
- **The 2010 job post.** A public gist by GitHub account **benstiglitz**, created 17 Nov 2010, says:
  - The **Productivity Graphics team** is hiring an engineer to help build iWork in **Pittsburgh, PA**, for both Mac OS and iOS.
  - The work is new graphics and drawing features in Keynote, Pages and Numbers.
  - It includes improving the code base behind "the graphical and interaction underpinnings of the iWork suite".
  - The engineer works with human interface designers.
  - The gist was retweeted in Feb 2012 (question 2).
  - — [gist](https://gist.github.com/benstiglitz/69d154b38f0a9bd1c8a9), [GitHub API record](https://api.github.com/gists/69d154b38f0a9bd1c8a9)
- **The 2026 listing reuses that template.** I verified Apple's live listing 200693162, posted 16 Nov 2026 for Cupertino and Pittsburgh:
  - It is for Apple's Visual Productivity Apps group, to help build the future of iWork, Freeform and other visual-creation apps.
  - It asks candidates to understand "the large code base which forms the graphical and interaction underpinnings of our products".
  - Its opening question about code as elegant as its output is word-for-word the 2010 gist's.
  - Its description of contributing new features to Freeform, Keynote, Numbers and Pages mirrors the gist's new graphics and drawing features for Keynote, Pages and Numbers.
  - — [jobs.apple.com 200693162](https://jobs.apple.com/en-us/details/200693162-2926/application-software-engineer-productivity-apps)
- **Nothing else found.** No HN comments exist under "benstiglitz", "stig" or "bstiglitz". A web search found no talks or podcasts. The account's 10 listed gists (2009–2016) show no other iWork material by description or file name; the job post itself is an unlisted gist reachable by its link. — [HN Algolia](https://hn.algolia.com/api/v1/search?tags=comment,author_benstiglitz), [GitHub API: listed gists](https://api.github.com/users/benstiglitz/gists)

**Other board-patent inventors**
- Evan S. Torchin, Emily L. Pepke, Faruk Yucel, Bicrumjit S. Bhullar and Timothy M. Oxenford: one combined web search returned only a patent-statistics page for Torchin. I found no talks, blogs, podcasts or posts. — [Patent Leaderboard, Torchin](https://www.patentleaderboard.com/2024/apple/evan-torchin/91073)

### Inferences
- **Name matches** (not confirmed by Apple):
  - The WWDC14 iWork engineer and the WWDC22 Freeform presenter are both named Elizabeth Reid.
  - The 2010 iWork Productivity Graphics job post and the 2024 scenes patent both carry the name Ben or Benjamin Stiglitz.
  - The PencilKit data-model presenter and the CRDT-graph patent inventor are both named (William J.) Thimbleby.

  If each match is one person, they support a single story. Freeform's canvas and board features came from **iWork's Pittsburgh-rooted graphics and interaction team**, and its ink came from the Pencil & Paper team. That ink side has CRDT expertise in-house.
- **The job-listing template is the strongest new link.** Apple's 2026 Freeform-and-iWork hiring copy reuses the 2010 iWork Productivity Graphics team's own wording. The same graphical-and-interaction-underpinnings phrase sits in the code-base sentence, and the elegance question is identical. That suggests the same team, and the same shared graphics code base, now carries Freeform. This agrees with the TS*/CRL class lineage reported by the binary researchers.
- **What the PencilKit statements give an iPad canvas builder** (first-hand):
  - Keep the canvas view separate from a serializable drawing model.
  - Store strokes as spline control points with per-point attributes.
  - Treat partial erasure as masks, not destructive edits.
  - Render ink in Metal on a strict per-frame budget, with predicted touches.
- **The engineering pattern from Reid's talk:**
  - Share the rendering code, the model, and a canvas controller that owns state, scrolling and zooming.
  - Keep a thin view controller and input handling per platform (today that means touch and Pencil versus pointer and keyboard).

### Gaps
- No public statement by any of these people mentions Freeform's internals, its iPad canvas or Coherence (the CRDT framework found in the binary).
- I did not read every archived page on will.thimbleby.net. Pages such as `/research/`, `/truetext/` and `/recdit/` were not checked.
- I did not search YouTube directly; it needs JavaScript or an API key. Web searches for these names plus "talk" or "podcast" surfaced only Apple WWDC pages.
- Name-based searches also return unrelated people with the same names, so a talk by one of these engineers could be buried.
- I found no WWDC session where a Freeform-team engineer, rather than a framework engineer, explains Freeform's architecture.

## 4. Former Apple employees and design-side voices on iWork or Freeform engineering

### Takeaway
The best new first-hand engineering source is a former iWork senior engineer's **self-published résumé**, archived in 2011 and 2024. In it he says he designed and built the **Core Animation-based graphics and interaction framework** for iWork on the first iPad (2010), used by all three apps. Before that he led iWork's Mac graphics framework, built on OpenGL and Quartz.

On the design side, two iWork designers at WWDC16 say their group designs its apps in Keynote. No Freeform designer has spoken publicly about Freeform's design, and I found no podcast with an iWork or Freeform engineer.

### Cited Findings
- **Former iWork engineer's résumé** (Kurt Revis, self-published; the live PDF URL now returns an HTML page, so I read the archived copies). It says:
  - He worked at Apple from January 2003 to April 2010 and shipped several releases of Keynote, Pages, Numbers and iWeb on Mac and iPad.
  - For iWork on iPad: "Designed and implemented a Core Animation-based graphics and interaction framework." The 2011 version says the framework was essential to all three apps.
  - The 2024 version says he led a team of three engineers on that framework. The team built a touch-based UI on an untried OS and hardware, and shipped all three apps on time with the first iPad.
  - For iWork and iWeb on Mac, he was lead engineer for the graphics framework, built on OpenGL and Quartz.
  - The work was mainly graphics and interaction, but also touched text layout and rendering, document storage, import/export, performance and HTML widgets.
  - — [archived résumé, 2024 capture](https://web.archive.org/web/20240716064951/http://www.snoize.com/resume/revis-resume.pdf); [2011 capture](https://web.archive.org/web/20111014141912/http://www.snoize.com/resume/revis-resume.pdf)
- **HN comments by former iWork staff** (detailed in question 1):
  - Keynote's graphics were OpenGL work (2010).
  - iWork's iPad persistence worked at unusual scale (2010).
  - Collaboration reached near feature parity across Mac, iOS and web (2020).
  - The web versions drove a desktop redesign, such as moving the floating inspector into a side column (2022).
  - — [HN 1631273](https://news.ycombinator.com/item?id=1631273), [HN 1660665](https://news.ycombinator.com/item?id=1660665), [HN 22732395](https://news.ycombinator.com/item?id=22732395), [HN 31848082](https://news.ycombinator.com/item?id=31848082)
- **WWDC16 "Iterative UI Design" (805).** Ryan Olshavsky and Jonathan Cho introduce themselves as designers on an iWork team at Apple that makes Numbers, Pages and Keynote for Mac, iOS and iCloud.
  - They say their group designs all its apps in Keynote ("even Keynote was designed using Keynote").
  - They demo layouts, animations and interactive prototypes, built in Keynote, that run on a phone.
  - — [Apple WWDC16 805](https://developer.apple.com/videos/play/wwdc2016/805/)
- **Freeform designers.** A web search for designer portfolios or case studies about Freeform found none. Apple design-team statements about Freeform exist only as examples inside WWDC design sessions (people_and_firsthand_sources.md, question 1). — [search result: Brayden Haws essay, third-party](https://world.hey.com/haws/beg-steal-or-borrow-the-making-of-apple-freeform-cacb4eb9)
- **Podcasts.** A web search for former iWork engineers on podcasts found no first-hand episode. It surfaced:
  - a third-party iWork history episode (Apple Core, "iWork: Steve Jobs' secret weapon"), not checked for guests;
  - a user-focused Mac Power Users episode ("Workin' with iWork");
  - Debug episodes with former iOS lead Nitin Ganatra about iPhone and iPad history, not iWork;
  - an a16z episode, "Inside Apple Software Design", not checked.
  - — [Apple Core](https://www.buzzsprout.com/2385245/episodes/15500616-iwork-steve-jobs-secret-weapon), [Mac Power Users 603](https://relay.fm/mpu/603), [Debug 41](https://www.imore.com/debug-41-nitin-ganatra-episode-iii-iphone-ipad), [a16z](https://a16z.com/podcast/inside-apple-software-design/)
- **Podcast transcript search.** The podcast-transcript index at podsearch.david-smith.org returned 404 for `/search?q=` and no parseable results for `/?q=`, so this route failed. — [podsearch](https://podsearch.david-smith.org/)
- **CRDT talks.** A search for Apple engineers speaking about CRDTs (for example at Local-First Conf) found none. The CRDT knowledge of Apple Notes in public comes from outside reverse engineering. — [Simon Willison, crdt tag](https://simonwillison.net/tags/crdt)

### Inferences
- **The canvas-engine lineage, as first-hand sources tell it:**
  1. **2003–2010, Mac:** iWork's graphics framework is built on OpenGL and Quartz (résumé, plus the 2010 Keynote OpenGL comment).
  2. **2010, first iPad:** a new Core Animation-based graphics and interaction framework is built for all three apps (résumé).
  3. **2014:** one canvas-rendering code base on Core Animation and Core Graphics serves both Mac and iOS. A shared canvas controller handles state, scrolling and zooming, with thin per-platform view and input controllers (Reid, WWDC14).
  4. **2026:** Apple hires engineers for the graphics-and-interaction code base of iWork and Freeform, using the 2010 graphics team's own wording (the benstiglitz gist and the live listing).

  Taken together, this strongly suggests Freeform's board canvas is the latest client of the iWork graphics-and-interaction framework, rather than a new engine. This is an inference: no source names Freeform's engine.
- **Design culture.** The iWork design group prototypes in its own product (Keynote). WWDC sessions show Apple's design team using Freeform as a reference canvas app. Both are consistent with Freeform's UI coming out of the same Visual Productivity design group, but no designer has said so.

### Gaps
- No Freeform-era engineer or designer, current or former, has published a first-person account that I could reach. LinkedIn (needs login), X/Twitter and Threads remain unsearched.
- The résumé ends in 2010 and describes iWork, not Freeform. Whether Freeform's canvas reuses that Core Animation framework is inferred, not stated.
- I did not listen to any podcast audio. The episodes listed above were not checked for iWork-engineering content.
