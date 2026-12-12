# People and first-hand sources: what Freeform's makers have said publicly, what Apple's job listings reveal, and what is open source

Research date: 2026-12-12 (current releases iOS/iPadOS/macOS 27.2; Freeform 5.1). "First-hand" here means material published by Apple or by Apple staff: keynotes, WWDC sessions, job listings and support docs. Everything else is marked as third-party. Quotes are kept under 15 words. Names are given only as people introduced themselves in public, professional settings.

## 1. Did anyone who worked on Freeform publish blogs, talks, podcasts, HN comments or social posts about building it?

### Takeaway
I found no first-person account of building Freeform by a current or former Apple employee: no blog post, podcast, conference talk, Hacker News comment or social post. The only first-hand voices are Apple people on Apple's own stage. Elizabeth Reid demoed Freeform on iPad in the WWDC22 keynote. In WWDC sessions from 2023 to 2026, Apple framework engineers and designers use Freeform as a reference app, and they let slip real tech-stack facts: CKSyncEngine for iCloud sync, SwiftUI and ornaments on visionOS, AppKit and Liquid Glass on Mac, PaperKit on Mac, and PencilKit handwriting search.

### Cited Findings

**Keynotes (Apple staff on stage)**
- **WWDC22 keynote, 6 June 2022.** Freeform was revealed inside the **iPadOS 16** section, which opens with "Now let's turn to iPadOS." Craig Federighi gave a "sneak peek at a brand-new app called Freeform" and handed over with "To tell you all about it, here's Elizabeth." — [Apple, WWDC22 Keynote](https://developer.apple.com/videos/play/wwdc2022/101/)
- **Elizabeth Reid's demo was on iPad.** She said "you can sketch or write a note anywhere you'd like with Apple Pencil." She showed touch and pinch-to-zoom navigation, inline previews of photos, video, audio, PDFs and links, and a FaceTime call where one tap starts a shared board ("you're all collaborating live on a Freeform board"). She also showed collaborators' live cursors and tapping to jump to a collaborator's location. Craig closed by saying it would be built into iPadOS, macOS and iOS "later this year". — [Apple, WWDC22 Keynote](https://developer.apple.com/videos/play/wwdc2022/101/)
- **Reid's title.** Computerworld calls her "Apple Senior Engineer Elizabeth Reid" (12 Aug 2022, Jonny Evans). — [Computerworld](https://www.computerworld.com/article/3669893/what-apples-freeform-collaboration-app-offers-remote-teams.html). A German outlet gives "Senior Engineer Applications"; I saw this only in a search snippet and did not open the page. — [apfelpatient.de](https://www.apfelpatient.de/news/iphone-ipad-mac-apple-stellt-freeform-collaboration-tool-vor). I found no other public material by her about Freeform.
- **WWDC23 keynote, 5 June 2023.** In the iPadOS 17 wrap-up, Craig Federighi said "Freeform, which gets new drawing tools like watercolor, fountain pen, and shape recognition," and announced "a new feature called Follow Along." In the visionOS segment, a presenter switches focus from Safari to a Freeform board on Vision Pro. — [Apple, WWDC23 Keynote](https://developer.apple.com/videos/play/wwdc2023/101/)

**WWDC sessions where Apple engineers and designers talk about Freeform**

Method: I searched the transcripts of 475 WWDC22–WWDC24 sessions (Apple transcript files listed in a [community index](https://gist.github.com/elkraneo/6015e04c81dd227dd9974a2ec9d89cff)) and all 122 WWDC25 and 138 WWDC26 session pages on developer.apple.com for "Freeform". No WWDC22 or WWDC24 session in that index mentions it. The keynotes are not in the index and were checked separately.

| Session | Speaker as introduced | What it says about Freeform |
|---|---|---|
| WWDC23 "Sync to iCloud with CKSyncEngine" (10188) | Tim, CloudKit team engineer | The sync engine is "being used by several apps and services across the system, including the Freeform app". NSUbiquitousKeyValueStore was also rewritten on top of it. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10188/) |
| WWDC23 "Build spatial SharePlay experiences" (10087) | Willem, engineer on group activities | Spatial participants sync each other's scroll position: "We actually do this when panning in a Freeform document while in SharePlay." For non-spatial participants, scrolling is not synced. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10087/) |
| WWDC23 "Elevate your windowed app for spatial computing" (10110) | Harlan, SwiftUI team | On visionOS, "most of the system applications are written with SwiftUI, like Keynote, Freeform, and TV." — [Apple](https://developer.apple.com/videos/play/wwdc2023/10110/) |
| WWDC23 "Meet SwiftUI for spatial computing" (10109) | Andrew, SwiftUI team | SwiftUI powers "3D boards in Freeform", and Freeform is cited as a rich windowed app. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10109/) |
| WWDC23 "What's new in SwiftUI" (10148) | SwiftUI team engineers | SwiftUI is "at the heart" of TV, Safari and Freeform on the new platform. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10148/) |
| WWDC23 "Meet UIKit for spatial computing" (111215) | Grace, UIKit team | "Freeform uses an ornament to create their bottom toolbar." — [Apple](https://developer.apple.com/videos/play/wwdc2023/111215/) |
| WWDC23 "Explore the USD ecosystem" (10086) | Dhruv, 3D software engineer | Freeform can embed USDZ content across macOS, iOS, iPadOS and visionOS. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10086/) |
| WWDC23 "What's new in AppKit" (10054) | AppKit team engineers | To show a change in how NSView clips drawing, they use a clipped Hindi glyph "in a FreeForm alert window". — [Apple](https://developer.apple.com/videos/play/wwdc2023/10054/) |
| WWDC23 "Design for spatial user interfaces" (10076) | Apple Design team | "in Freeform, the canvas extends horizontally and not vertically," because turning the head left or right is easier than up or down. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10076/) |
| WWDC23 "Principles of spatial design" (10072) | Apple Design team | Freeform "puts you in a big creative space" where you can see all your content at once. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10072/) |
| WWDC23 "Design Shortcuts for Spotlight" (10193) | Cameron, Human Interface designer | Uses a "New Board" action in Freeform as its example. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10193/) |
| WWDC25 "Build an AppKit app with the new design" (310) | Jeff Nadeau, frameworks engineering manager | "Freeform's inline editing controls are a great example" of Liquid Glass controls that float above content (NSGlassEffectView). — [Apple](https://developer.apple.com/videos/play/wwdc2025/310/) |
| WWDC26 "Unwrap PaperKit" (372) | Matt, Pencil and Paper team | "And when you're ideating in Freeform on macOS, that's also PaperKit." — [Apple](https://developer.apple.com/videos/play/wwdc2026/372/) |
| WWDC26 "Read between the strokes with PencilKit" (203) | Yichen, engineer on drawing features | "You've seen it power features like searching handwriting in Freeform and Notes." These APIs open to developers in iOS 27. — [Apple](https://developer.apple.com/videos/play/wwdc2026/203/) |
| WWDC26 "Build next-generation experiences with visionOS 27" (287) | Norman, a director in the Vision Products Group | Lists "Freeform updates" among what's new in visionOS 27. — [Apple](https://developer.apple.com/videos/play/wwdc2026/287/) |
| WWDC26 "Design intuitive search experiences" (292) | Rob, Apple Design team | In Freeform, Search directly filters the boards shown below it. — [Apple](https://developer.apple.com/videos/play/wwdc2026/292/) |
| WWDC26 sessions 375, 305 and 259 | Various engineers | Image Playground is used in Freeform; RAW files can be viewed in Freeform; an Xcode demo sketches an idea "in Freeform on my iPad". — [375](https://developer.apple.com/videos/play/wwdc2026/375/), [305](https://developer.apple.com/videos/play/wwdc2026/305/), [259](https://developer.apple.com/videos/play/wwdc2026/259/) |

**Blogs, Hacker News, social posts, podcasts (none by the makers)**
- **Hacker News launch thread (Dec 2022).** I read the whole thread. No commenter claims to have worked on Freeform, iWork or PencilKit. The closest is speculation from release notes that Apple "rewrote the collaboration syncing code for Freeform." — [HN thread](https://news.ycombinator.com/item?id=34078942), [comment](https://news.ycombinator.com/item?id=34097205). Web searches of other HN threads also found no self-identified Freeform team members. One thread only wishes Apple would reuse Keynote's codebase for such an app. — [HN item 37946599](https://news.ycombinator.com/item?id=37946599)
- **Michael Tsai's "Freeform Beta" (26 Oct 2022)** quotes Steve Troughton-Smith, an independent developer and not Apple staff. He says the Mac app is "an AppKit app built with ObjC/Swift," with some SwiftUI and Metal rendering. This is a third-party observation from the binary. — [mjtsai.com](https://mjtsai.com/blog/2022/10/26/freeform-beta/)
- **"Beg, Steal or Borrow: The Making of Apple Freeform"** (Brayden Haws, 15 Jan 2023) is a product-management analysis written from outside Apple. It argues Apple assembled Freeform from existing drawing, sharing, Messages and FaceTime pieces. The author claims no Apple role. — [world.hey.com](https://world.hey.com/haws/beg-steal-or-borrow-the-making-of-apple-freeform-cacb4eb9)
- **LinkedIn.** The only Freeform post that surfaced is a launch promotion by Nigel Hicks, listed as Apple Product Marketing ("makes visual collaboration easier than ever"). It is marketing, not an engineering account. — [LinkedIn post](https://lk.linkedin.com/posts/nigelrhicks_apple-launches-freeform-a-powerful-new-app-activity-7008618086887034880-RxDO)

### Inferences
- Apple's secrecy means Freeform's makers have left no first-person build story. The best first-hand technical source is the WWDC sessions in which framework teams use Freeform as a reference app. Freeform has been an early internal adopter of new frameworks: CKSyncEngine (2023), SwiftUI and ornaments on visionOS (2023), AppKit Liquid Glass (2025), PaperKit on Mac (2026) and PencilKit stroke recognition (2026).
- The UI stack differs by platform. **visionOS:** mostly SwiftUI (Apple said so). **Mac:** AppKit views plus some SwiftUI (AppKit-team examples, plus the third-party binary observation). **iPad:** probably UIKit, but Apple has not said so. The visionOS job listings ask for "UIKit and SwiftUI" (see question 3).
- The iPad was Freeform's launch stage: the 2022 reveal sat in the iPadOS section and centred on an Apple Pencil demo.

### Gaps
- Several web searches found no podcast episode, conference talk, Mastodon or Bluesky post, or personal blog in which the speaker or author says they built Freeform. Podcast hits were about educators using Freeform, not its makers.
- I could not run a full search of LinkedIn, X, Mastodon or Bluesky. LinkedIn needs a login and the search tool declined to locate personal profiles. Bluesky's public search API returned HTTP 403, and Mastodon full-text search needs a login. The Hacker News Algolia API was unreachable from this environment, so HN coverage relies on reading the launch thread plus web search. A Freeform engineer's post could exist on those networks and not have surfaced.
- I found no engineering statement specific to iPad beyond the keynote demos.
- I could not confirm Elizabeth Reid's exact title from an Apple primary source; the keynote transcript has no lower-thirds.

## 2. Are there interviews with Apple executives or designers about Freeform's design and development?

### Takeaway
I found none about how Freeform was designed or built. Executive material is either launch quotes (Bob Borchers, 2022) or Creator Studio business messaging (Eddy Cue, Bob Borchers and Brent Chiu-Watson, 2026). Design-press and podcast searches returned only reviews and how-tos. Apple designers speak about Freeform only as an example inside WWDC design sessions (see question 1).

### Cited Findings
- **Apple's launch press release (13 Dec 2022)** quotes Bob Borchers, VP of Worldwide Product Marketing. It is marketing copy with no development detail. — [Apple Newsroom](https://www.apple.com/newsroom/2022/12/apple-launches-freeform-a-powerful-new-app-designed-for-creative-collaboration/)
- **TechCrunch (9 Nov 2022, Ivan Mehta).** No Apple staff are named. Unnamed Apple statements say it will keep adding shapes based on community feedback, and won't notify collaborators about every small change. The hands-on used beta builds on iPhone and iPad. — [TechCrunch](https://techcrunch.com/2022/11/09/apples-freeform-aims-to-be-a-collaborative-whiteboard-for-everyone/)
- **Computerworld (12 Aug 2022)** quotes only keynote lines by Reid ("Now you can be on a FaceTime call"). — [Computerworld](https://www.computerworld.com/article/3669893/what-apples-freeform-collaboration-app-offers-remote-teams.html)
- **The Talk Show Live from WWDC 2022** (ep. 349, Craig Federighi and Greg Joswiak). Coverage lists SwiftUI, Stage Manager, CarPlay, the Lock Screen and System Settings, with no Freeform mention. I did not check the episode audio. — [Daring Fireball](https://daringfireball.net/thetalkshow/2022/06/13/ep-349), [MacRumors](https://macrumors.com/2022/06/10/craig-federighi-wwdc-2022-talk-show)
- **Fast Company (14 Jan 2026, Harry McCracken)** interviewed Bob Borchers and Brent Chiu-Watson, senior director of Worldwide Product Marketing, about Apple Creator Studio. The author says paid AI features make Freeform an "honorary member" of the Creator Studio portfolio. Chiu-Watson says the free versions are not becoming demoware, and that "AI should amplify one's ideas". Nothing about engineering. — [Fast Company (archived)](https://web.archive.org/web/20260128174455/https://www.fastcompany.com/91474228/apple-creator-studio)
- **Apple Creator Studio announcement (13 Jan 2026).** Eddy Cue, SVP of Internet Software and Services, is quoted. Freeform "will remain free for all users to create, edit, and collaborate"; premium Freeform features were "not currently available" and due later in the year. — [Apple Newsroom](https://www.apple.com/newsroom/2026/01/introducing-apple-creator-studio-an-inspiring-collection-of-creative-apps/)
- **Creator Studio update (29 Sep 2026).** According to a search summary of the newsroom post, Freeform boards adapt to Dark Mode, folders can hold boards and invited collaborators, and Writing Tools work on handwritten notes. — [Apple Newsroom](https://www.apple.com/newsroom/2026/09/new-updates-coming-to-apple-creator-studio/)

### Inferences
- Product Marketing, not an engineering or design lead, carries Freeform's public story. No "Freeform lead" has ever been named in public.
- Eddy Cue's organization announced Creator Studio, which bundles iWork, Freeform and the pro apps. Together with the job listings (question 3), this suggests Freeform's app team sits in the same apps organization as iWork. That is an inference, not a published org chart.

### Gaps
- I found no design-press feature (Wallpaper, Fast Company Design, etc.) on Freeform's design process, and no Apple designer interview about it.
- I did not check the full Talk Show 2022 audio or transcript for Freeform remarks.

## 3. What do Apple's job listings for Freeform reveal about the team, its responsibilities and its technologies?

### Takeaway
The job listings are the richest first-hand source. They show two Freeform teams:

- **The core app team** is the **Productivity Apps team**, also called Apple's **Visual Productivity Apps group**, the same organization as Keynote, Pages and Numbers. It shares a common UI layer, a **Productivity Apps Collaboration Team** that builds collaboration, persistence and sync APIs, and the Numbers tables-and-charts engine. The stack is Swift plus Objective-C, with C++ in shared engines, and listings ask for Metal or CoreGraphics. Its hubs are Pittsburgh, Vancouver and Cupertino.
- **The visionOS team** is the **"Vision Pro Freeform Team"** in Apple's **Vision Products Group**, based in Sunnyvale and Seattle. It works on collaboration over FaceTime, iCloud and SharePlay, lists CRDTs as optional, uses UIKit and SwiftUI, needs 3D math, and in 2026 hired for rendering performance with RealityKit, Metal and Core Animation.

Collaboration listings name **CRDTs (state- and operation-based), CloudKit and SQLite** outright. PaperKit's home, the **Pencil & Paper** team, is a separate "Input Experience" team, and its listings never mention Freeform.

### Cited Findings

**Vision Pro Freeform Team (2024)**
- **Senior Software Engineer, Freeform — Apple Vision Pro (200537409), posted 5 Feb 2024, Sunnyvale.** "As part of Apple's Vision Products Group." The team builds visionOS-unique Freeform capabilities and debugs "into lower-level system frameworks." It asks for 10+ years; Objective-C, Swift and C++; UIKit and SwiftUI. Optional: 3D math and linear algebra; daemons and cross-process communication. — [archived Apple listing](https://web.archive.org/web/20240425051630/https://jobs.apple.com/en-us/details/200537409/senior-software-engineer-freeform-apple-vision-pro?team=SFTWR)
- **Senior Software Engineer, Freeform Collaboration — Apple Vision Pro (200536360), posted 13 Feb 2024, Sunnyvale.** The team seeks someone to "lead our efforts in collaboration and sync," and works on "bringing users together through FaceTime and iCloud." Ideally the candidate has built production networked or collaborative systems. Optional: "Experience with Convergent Replicated Data Types (CRDTs)"; "CloudKit, SharePlay/GroupActivities"; daemons and cross-process communication. — [archived Apple listing](https://web.archive.org/web/20240425074249/https://jobs.apple.com/en-us/details/200536360/senior-software-engineer-freeform-collaboration-apple-vision-pro?team=SFTWR)
- **Senior Software Engineer, Freeform — Apple Vision Pro (200562115, 23 Aug 2024, Sunnyvale; 200562240, 22 Aug 2024, Seattle).** Leads "experience development". The engineer will "collaborate closely with Apple's Human Interface Design team" and prototype new experiences. Requires "Deep experience in development of UIs using UIKit and SwiftUI," 3D math and geometry, and C/C++, Objective-C or Swift. — [200562115](https://web.archive.org/web/20241104214638/https://jobs.apple.com/en-us/details/200562115/senior-software-engineer-freeform-apple-vision-pro?team=SFTWR), [200562240](https://web.archive.org/web/20241110184830/https://jobs.apple.com/en-us/details/200562240/senior-software-engineer-freeform-apple-vision-pro?team=SFTWR)
- **Software Engineer, Freeform Collaboration — Apple Vision Pro (200556085).** The live page now returns 404, and the November 2025 archive capture is a script-only shell. Search snippets describe collaboration and sync work and 3+ years shipping on Apple platforms. — [Apple URL](https://jobs.apple.com/en-us/details/200556085/software-engineer-freeform-collaboration-apple-vision-pro)

**visionOS Freeform rendering (2026)**
- **Software Engineer (200640422-3337) and Sr. Software Engineer (200642059-3337), "Systems & Rendering Performance (Freeform), Vision Products Software", posted 15 Jan 2026, Seattle.**
  - The "visionOS Freeform team" focuses on "rendering performance, frame pacing, and cross-layer systems debugging".
  - Requires experience with "CoreAnimation, CoreGraphics, RealityKit, Metal, or related technologies," rendering pipelines, frame scheduling and GPU/CPU coordination.
  - Tools named: Instruments, Time Profiler, signposts. Languages: Swift or Objective-C.
  - The role is expected to grow "across visionOS, iOS, and macOS."
  - Sources: [200640422](https://web.archive.org/web/20260217031029/https://jobs.apple.com/en-us/details/200640422-3337/software-engineer-systems-rendering-performance-freeform-vision-products-software?team=SFTWR), [200642059](https://web.archive.org/web/20260217031028/https://jobs.apple.com/en-us/details/200642059-3337/sr-software-engineer-systems-rendering-performance-freeform-vision-products-software?team=SFTWR)

**Freeform app team (Productivity Apps), 2026**
- **Software Engineer, Freeform Application (200645690-2926, posted 13 May 2026, Pittsburgh, 5+ years; reposted as 200693159, 16 Nov 2026, Pittsburgh and Vancouver, 2+ years, live on 12 Dec 2026).**
  - "On the Productivity Apps team", "building the future of Freeform as part of Apple Creator Studio".
  - The work covers "every part" of the app: UI, "unleashing the power of our infinite canvas," system integrations, performance, localization and accessibility.
  - "Write and maintain high-quality code in Swift and Objective-C." Integrate new system technologies "as they're being built."
  - Preferred: "Experience with Metal, CoreGraphics, or other 2D graphics environments"; concurrency; "Effective use of AI for coding."
  - Sources: [200645690 (archived)](https://web.archive.org/web/20260516172238/https://jobs.apple.com/en-us/details/200645690-2926/software-engineer-freeform-application), [200693159 (live)](https://jobs.apple.com/en-us/details/200693159-2926/software-engineer-freeform-application)
- Another "Software Engineer, Freeform Application" listing (200663712-3350) was archived in July 2026, but the captures do not contain its text. — [Apple URL](https://jobs.apple.com/en-us/details/200663712-3350/software-engineer-freeform-application)

**Shared Productivity Apps teams that work on Freeform**
- **Collaboration team: Swift Software Engineer, Productivity Apps (200694166, 18 Nov 2026, Cupertino/Pittsburgh/Vancouver; 200698818-3350, 9 Dec 2026, Vancouver; both live).**
  - "The Productivity Apps Collaboration Team" is responsible for "delivering world-class collaboration experiences in Keynote, Pages, Numbers, and Freeform."
  - It works on "designing and implementing new collaboration, persistence, and syncing APIs," and ensures "real-time collaborative edits are saved without conflicts."
  - Preferred: CloudKit and iCloud; "Experience with Conflict-Free Replicated Data Types (state and operation-based)"; "SQLite, PostgreSQL, SQL, Core Data"; performance tuning across memory, scheduling, IO, networking protocols and databases.
  - Sources: [200694166](https://jobs.apple.com/en-us/details/200694166-2926/swift-software-engineer-productivity-apps), [200698818](https://jobs.apple.com/en-us/details/200698818-3350/swift-software-engineer-productivity-apps)
- **Shared UI: Software Engineer, Productivity Apps (Vancouver).** These roles maintain the "shared user interface and experiences across Keynote, Pages, Numbers, and Freeform" and "foundational technologies". Postings: 200651293-3350 (12 Mar 2026), a 25 Sep 2026 posting (closed 8 Nov 2026) and 200695222-3350 (16 Nov 2026, live). — [200651293 (archived)](https://web.archive.org/web/20260606103535/https://jobs.apple.com/en-us/details/200651293-3350/software-engineer-productivity-apps), [Sep 2026 mirror](https://freehire.me/jobs/software-engineer-productivity-apps-apple-dnpehqzh), [200695222 (live)](https://jobs.apple.com/en-us/details/200695222-3350/software-engineer-productivity-apps)
- **Visual Productivity Apps group: Application Software Engineer, Productivity Apps (200693162, 16 Nov 2026, Cupertino and Pittsburgh, 7+ years).** "Apple's Visual Productivity Apps group" wants to "help build the future of iWork, Freeform, and other apps for visual creation" across macOS, iOS, iPadOS and visionOS. The role works in "the large code base which forms the graphical and interaction underpinnings of our products," and AI features are an emphasis. — [live listing](https://jobs.apple.com/en-us/details/200693162-2926/application-software-engineer-productivity-apps)
- **Numbers Software Engineer, Visual Productivity (200679493-2926, Aug 2026, Pittsburgh).** The Numbers team, inside the Visual Productivity Apps group, builds tables, charts and "data canvases" that are "used across Apple apps like Freeform, Keynote, Numbers, and Pages." The work includes the calculation engine. Languages: Swift, Objective-C and C++. — [AnitaB mirror](https://jobs.anitab.org/companies/apple/jobs/91117963-numbers-software-engineer-visual-productivity)
- **Interop: Software Engineer - Productivity Apps (200604530, 13 May 2025, Vancouver).** The work is to let the apps communicate with one another and with third-party apps, and to let developers integrate with them. "Our Apps include Freeform and the iWork Suite," which run across all Apple platforms and the Web. — [archived](https://web.archive.org/web/20250515223823/https://jobs.apple.com/en-us/details/200604530/software-engineer-productivity-apps)
- **Machine learning: Senior Machine Learning Engineer, Productivity Apps (200551400 and 200551406, 14 May 2024, Cupertino).** "The Productivity Apps team—the team behind apps like Notes, Freeform, and iWork." The role is an early member of a new engineering team building tools for creators. — [archived](https://web.archive.org/web/20240604025252/https://jobs.apple.com/en-us/details/200551400/senior-machine-learning-engineer-productivity-apps)

**Before Freeform: a 2020 signal**
- **Sr. Software Engineer - Apple Cloud Productivity Apps (200180934, 20 Jul 2020, Santa Clara Valley), backend.** The team owns services behind iCloud Drive, Apple News and "Productivity apps for collaboration, such as Apple Notes and the suite of iWork apps." A bonus qualification is "collaborative editing applications and services involving Operational Transformations and/or CRDT." The listing also mentions Cassandra. — [archived](https://web.archive.org/web/20200813194433/https://jobs.apple.com/en-us/details/200180934/sr-software-engineer-apple-cloud-productivity-apps-apple-park)

**Pencil & Paper team (where PaperKit comes from)**
- **iOS Software Engineer - Pencil & Paper (200069884, 19 Sep 2019); "Software and Services - Input Experience - Software Engineer, Paper and Pencil" (200231581, 23 Aug 2021); Senior iOS Software Engineer, Paper & Pencil (200571670, 4 Oct 2024).**
  - These listings talk about the "freeform input experience ... enabled by the iPad and Apple Pencil." This is a generic phrase that predates the app.
  - The team supports the "iOS Notes drawing experience, Screenshots, Markup, and beyond," builds cross-platform frameworks and applications, and works with machine learning.
  - Stack: Core Graphics, Core Animation and Metal; Swift, Objective-C, C and C++.
  - None of these listings mentions Freeform.
  - Sources: [2019](https://web.archive.org/web/20190919231137/https://jobs.apple.com/en-us/details/200069884/ios-software-engineer-pencil-paper), [2021](https://web.archive.org/web/20210827175731/https://jobs.apple.com/en-us/details/200231581/software-and-services-input-experience-software-engineer-paper-and-pencil), [2024](https://web.archive.org/web/20241004012430/https://jobs.apple.com/en-us/details/200571670/senior-ios-software-engineer-paper-pencil)

**Archive coverage**
- I searched the Wayback Machine for jobs.apple.com URLs containing "freeform". It found 14 en-us captures covering 9 job IDs, all from February 2024 or later, plus the same job IDs under en-gb, en-ca, en-au, en-il, de-de and fr-fr. No Freeform-titled listing from 2022–2023 surfaced. Every Freeform listing is filed under "Software and Services" (team code SFTWR). — [Wayback CDX API](https://web.archive.org/cdx/search/cdx?url=jobs.apple.com/en-us/details/&matchType=prefix&filter=original:.*reeform.*&collapse=urlkey)
- On 12 Dec 2026, a live search of Apple's job site for "Freeform" returned 9 postings for 5 distinct roles, all Productivity Apps or Freeform Application roles. Searches for "PaperKit", "PencilKit" and "CRDT" returned no postings. — [jobs.apple.com search](https://jobs.apple.com/en-us/search?search=freeform)

### Inferences
- **Organization.** The core Freeform app lives in the same Productivity Apps (Visual Productivity Apps) organization as iWork. A 2024 listing also counts Notes in "Productivity Apps". Freeform shares a UI layer, a collaboration, persistence and sync team, and the Numbers table and chart engine with iWork. This fits the binary findings (CRL classes, TS* frameworks) covered by other researchers. visionOS-specific Freeform work is done by a separate Vision Products Group team. PaperKit and PencilKit come from the Pencil & Paper team in "Input Experience". So three teams touch the Freeform canvas.
- **Tech stack implied by the listings.**
  - Languages: a mixed Swift and Objective-C codebase, with C++ in shared engines.
  - UI: AppKit on Mac (from WWDC sessions); UIKit plus SwiftUI on visionOS; probably UIKit on iPad (not stated).
  - Graphics: Metal, CoreGraphics and Core Animation, plus RealityKit on visionOS.
  - Sync and persistence: CloudKit, CRDTs (state- and operation-based) and SQLite.
  - Live collaboration: FaceTime, SharePlay and GroupActivities.
- **Timeline.** Apple's productivity backend was asking for OT and CRDT collaborative-editing experience by mid-2020, two years before the reveal. This suggests the collaboration groundwork predates Freeform; it is not proof that Freeform's CRDT stack began then.
- **Location.** Pittsburgh and Vancouver appear again and again in 2025–2026 Freeform and iWork listings, so they are likely engineering hubs for the app.
- **Relevance to an iPad-first canvas app.** Apple's own hiring bar for Freeform centres on infinite-canvas UI with Metal or CoreGraphics 2D drawing, conflict-free real-time collaboration (CRDTs plus CloudKit), and frame pacing and responsiveness.

### Gaps
- I found no listing from 2021–2023, when Freeform was being built and shipped, that names Freeform. Such roles may have been titled "iWork" or "Productivity Apps"; the 2021–2022 iWork listings I sampled contained no canvas or whiteboard hints.
- No listing describes the iPad app specifically. Freeform Application listings ask generically for "iOS and Mac software engineers."
- I could not retrieve the text of 200556085 and 200663712.

## 4. Who presented the PaperKit WWDC sessions, and is there public evidence linking them or PaperKit to the Freeform team?

### Takeaway
Engineers from Apple's **Pencil & Paper team** presented both PaperKit sessions: "Andreea" in WWDC25 285 and "Matt" in WWDC26 372. The only public link to Freeform is a statement that Freeform **on macOS** uses PaperKit, plus a PencilKit session saying Freeform's handwriting search uses the same recognition technology. Nothing public shows that the presenters, or the Pencil & Paper team, built Freeform itself. Freeform is a client of PaperKit, built by a different team.

### Cited Findings
- **WWDC25 "Meet PaperKit" (285), June 2025.** The presenter introduces herself as Andreea, "an engineer on the Pencil & Paper team"; WWDCNotes lists her full name with the title "Pencil & Paper Engineer". The apps she names are: "It's used in apps like Notes, Screenshots, QuickLook, and the Journal app." Freeform is not mentioned. The session covers PaperMarkupViewController, PaperMarkup and FeatureSet; on macOS the insertion UI is MarkupToolbarViewController. — [Apple](https://developer.apple.com/videos/play/wwdc2025/285/), [WWDCNotes](https://wwdcnotes.com/documentation/wwdc25-285-meet-paperkit/)
- **WWDC26 "Unwrap PaperKit" (372), June 2026.** Presented by Matt, "an engineer on the Pencil and Paper team." He says PaperKit is "what powers the canvas experience across many of Apple's own applications," including Notes and Preview, and "when you're ideating in Freeform on macOS, that's also PaperKit." The page summary calls PaperKit "the canvas behind Notes, Preview, and Freeform." The session says PaperKit "opens up" in iOS, macOS and visionOS 27 with a data model (PaperMarkup.subelements, MarkupOrderedSet), elements and adornments. The demo runs on iPad. — [Apple](https://developer.apple.com/videos/play/wwdc2026/372/)
- **WWDC26 "Read between the strokes with PencilKit" (203).** Presented by Yichen, an engineer who works on drawing features. The page says the technology is "behind Apple apps like Freeform and Notes." PKStrokeRecognizer (on-device, 29 languages), lossless Bézier conversion and stable stroke IDs open to developers in iOS 27. — [Apple](https://developer.apple.com/videos/play/wwdc2026/203/)
- **PaperKit documentation.** Available from iOS, iPadOS, Mac Catalyst, macOS and visionOS 26.0. The overview says PaperKit "powers the markup experience across all Apple platforms" and does not mention Freeform. — [Apple docs](https://developer.apple.com/documentation/paperkit) ([JSON](https://developer.apple.com/tutorials/data/documentation/paperkit.json))
- **Pencil & Paper job listings (2019–2024)** list Notes drawing, Screenshots and Markup, never Freeform. Freeform's own listings place the app in Productivity Apps or the Vision Products Group (question 3). — [2024 listing](https://web.archive.org/web/20241004012430/https://jobs.apple.com/en-us/details/200571670/senior-ios-software-engineer-paper-pencil)
- **Local check, macOS 27.2.** The Freeform 5.1 (656.40.9.0.2) Mac binary links PaperKit.framework (current version 384.1.2) and PencilKit.framework, according to otool. — [local: /System/Applications/Freeform.app](file:///System/Applications/Freeform.app)
- **Third-party format notes.** In Freeform's own object model, ink is stored as `CRLProto_PKStrokePathData` (a PencilKit stroke path), and Freeform also copies a `com.apple.drawing` PencilKit flavor to the clipboard. — [libfreeform FORMAT.md](https://github.com/can1357/libfreeform)

### Inferences
- PaperKit is a platform framework from the Pencil & Paper team in the "Input Experience" organization. Freeform, from Productivity Apps, adopted it on Mac by 2026. The presenters are framework engineers, not Freeform-team members, as far as public evidence shows.
- Apple said "Freeform on macOS" specifically. Either Freeform on iPad does not (yet) host its canvas in PaperKit, or Apple simply picked the Mac example. Public sources do not settle it.
- PaperKit's public `MarkupOrderedSet` type and the ordered sets in Freeform's CRDT data (timestamps and tombstones, per the community converters) share a naming idea. That could hint at a shared model design, but it is speculative and worth handing to the sync researcher.
- **Practical takeaway.** Two of the features Freeform shows off, handwriting search (PencilKit recognition) and the PaperKit canvas model, become public APIs on iPadOS 27.

### Gaps
- There is no public statement on whether Freeform on iPad uses PaperKit, and no evidence that any presenter worked on Freeform.
- The WWDC25 PaperKit session predates the Freeform-on-macOS statement. When Freeform's Mac version adopted PaperKit (macOS 26 or 27) is not stated publicly.

## 5. Open source: is any part of Freeform open, which Apple open-source projects does it use, and what community projects exist?

### Takeaway
No part of Freeform, its CRL engine, the Coherence CRDT framework, PaperKit or PencilKit is open source. The one identifiable Apple open-source building block is **Swift Protobuf**: Freeform links Apple's private InternalSwiftProtobuf framework, and macOS credits Swift Protobuf in its system acknowledgements. Apple's only public CRDT code turned up in **swift-distributed-actors** (2019–2021, later removed), which has no known link to Freeform. A cluster of 2026 community projects reverse-engineers Freeform's storage and clipboard formats. They show per-item CRDT records (with a `crdt` header and protobuf body) kept in a SQLite store and synced through CloudKit.

### Cited Findings

**Apple's own code**
- **No open-source repos.** A GitHub search on 12 Dec 2026 found no repositories for "freeform", "coherence", "paperkit" or "pencilkit" in the `apple` or `apple-oss-distributions` organizations, and no "crdt" repositories in `apple`. — [github.com/apple](https://github.com/apple), [github.com/apple-oss-distributions](https://github.com/apple-oss-distributions)
- **No acknowledgements in the app bundle.** The Freeform 5.1 bundle on macOS 27.2 has no open-source acknowledgements file; the only legal document is "Apple Creator Studio License Agreement.pdf". — [local: Freeform.app/Contents/Resources](file:///System/Applications/Freeform.app/Contents/Resources/)
- **Linked frameworks.** The Freeform binary links InternalSwiftProtobuf.framework, Coherence.framework, _Coherence_CloudKit_Private.framework, CloudKit, CloudKitCode, PaperKit and PencilKit, according to otool. — [local: Freeform binary](file:///System/Applications/Freeform.app/Contents/MacOS/Freeform)
- **System acknowledgements.** macOS 27.2's system-wide acknowledgements credit "Apple Inc. and the Swift project authors ( Swift Protobuf )" (© 2014–2022, Apache 2.0 with Runtime Library Exception) and Google's Protocol Buffers. — [local: /Library/Documentation/Acknowledgements.rtf](file:///Library/Documentation/Acknowledgements.rtf)
- **apple/swift-protobuf**, open source since September 2016: "Plugin and runtime library for using protobuf with Swift." — [GitHub](https://github.com/apple/swift-protobuf)
- **InternalSwiftProtobuf on iOS.** The framework also ships on iOS. Community firmware diffs track the InternalSwiftProtobuf dylib from iOS 17.5 through 26.x, so it is present on iPad builds too. — [blacktop/ipsw-diffs](https://github.com/blacktop/ipsw-diffs)
- **Apple's open-source CRDT code (unrelated to Freeform).** swift-distributed-actors carried a CRDT module from a "[DESIGN] CRDTs" commit (25 Jul 2019) through "CRDT: Implement ORSet" (26 Aug 2019) until "[CRDT] remove CRDTs for the time being" (23 Jun 2021). — [design](https://github.com/apple/swift-distributed-actors/commit/9d7ad14ea4dab31593e15bb2c702c5621f7ffd6a), [ORSet](https://github.com/apple/swift-distributed-actors/commit/5d11e5858a7b8ac59c41b6e9354f467cd2397e81), [removal](https://github.com/apple/swift-distributed-actors/commit/3b24756ca91fe6582dec2edcf4782343832b745a)
- **CKSyncEngine.** Freeform's sync uses CKSyncEngine, a public but closed-source CloudKit API, per WWDC23. — [Apple](https://developer.apple.com/videos/play/wwdc2023/10188/)
- **Apple's iCloud security documentation.** Freeform uses standard protection by default and is end-to-end encrypted under Advanced Data Protection. "the collaboration feature in Freeform" stays end-to-end encrypted when all participants use ADP. "Send a Copy" boards are stored unencrypted while the link is active. The page was published 5 Jan 2026. — [Apple Support](https://support.apple.com/en-us/102651)

**Community open-source projects (all 2026; unofficial; reverse-engineered)**

| Project (created; license) | What it does | What it reveals about Freeform |
|---|---|---|
| [can1357/libfreeform](https://github.com/can1357/libfreeform) (13 Jul 2026; Rust + WebAssembly on crates.io and npm) | Parses Freeform's clipboard (pasteboard) data | Flavors: `com.apple.drawing`, `com.apple.freeform.CRLNativeData`, `TSUDescription`, `CRLNativeMetadata`, `CRLAsset.*`. "Native decoding uses Freeform's object directories and Coherence schemas." FORMAT.md, checked against Freeform 5.1 on macOS 27.2: objects carry a `CRLProto.ObjectInfo` protobuf with minimum-required, good-enough-fidelity and full-fidelity versions. CRDT payloads start with `crdt` plus encoding version 6 or 7 and a `Proto_Document` protobuf. Values are stored in CRRegisters (a timestamp plus a value). Text is `CRAttributedString`; ink is `CRLProto_PKStrokePathData`. |
| [royalpinto007/boardeject](https://github.com/royalpinto007/boardeject) (12 Sep 2026; MIT) | Converts copied Freeform selections to Excalidraw; makes verified local archives | Built on libfreeform. Verified only for a subset of Freeform 4.5. No write-back into Freeform. iPad Pencil pressure round-trips are unverified. |
| [apendix123/freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio) (27 Nov 2026; MIT) | Converts the SQLite store to draw.io | "reads private Coherence CRDT encoding versions 6 and 7." Paint order comes from native ordered sets, which keep tombstones. Connectors are exported as contours that don't re-attach. |
| [soso-song/freeform-to-markdown](https://github.com/soso-song/freeform-to-markdown) (12 Aug 2026; Apache-2.0) | Archives boards as Markdown, assets and manifests | Copies the database and its write-ahead log after stability checks and never opens the live database. Calls itself an "independent, unofficial interoperability project." |
| [tqj103332-stack/freeform-knowledge-base](https://github.com/tqj103332-stack/freeform-knowledge-base) (17 Aug 2026; Apache-2.0) | Exports boards to a Markdown knowledge base (Chinese) | Store at `~/Library/Group Containers/group.com.apple.freeform/Boards/boards.db`. Can also read shared `.freeform` packages. Reverse-engineered on macOS 26.x, "schema v16". |
| [arraypress/swift-apple-freeform](https://github.com/arraypress/swift-apple-freeform) (27 Oct 2026; MIT) | Read-only Swift reader of the store | "Every item is a sync record": a `crdt` header, a version, then a protobuf. Measured item-type codes: 2 shape, 3 text box, 4 connector, 5 picture or file, 8 link, 12 sticky note. Refuses to write, because writing would bypass iCloud sync. |
| [drewocarr/freeform-mcp](https://github.com/drewocarr/freeform-mcp) (10 Oct 2026) | MCP server that drives Freeform through Shortcuts, structured clipboard JSON and Accessibility | Examined Freeform 5.0 (656.1.2) on macOS 27.0. Shortcuts shows 5 Freeform actions, but the app ships metadata for 24 intents. `/System/Library/FeatureFlags/Domain/Freeform.plist` lists `AppIntents` and `ContentLanguageCopyPaste`. "Hidden import/export utility operations are unimplemented in the shipped Mac binary," and a QA importer sits behind an internal-OS check. Advises against writing to the database because of the "Coherence CRDT/CloudKit model". |
| [ChrisvW56/freeform-mcp](https://github.com/ChrisvW56/freeform-mcp) (17 May 2026) | MCP server that controls Freeform by moving the mouse and using Accessibility | Nothing about internals. |
| Inspired-by projects, not Freeform code: [parkjaeuk0210/interectnote-ios](https://github.com/parkjaeuk0210/interectnote-ios), [DerKezorm/nexcanvas](https://github.com/DerKezorm/nexcanvas) | SwiftUI infinite-canvas note app; self-hosted live whiteboard | Nothing about Apple's code. |

**Conflicts between community sources**
- **Store location.** Two projects read `~/Library/Group Containers/group.com.apple.freeform/Boards/boards.db` ([swift-apple-freeform](https://github.com/arraypress/swift-apple-freeform), [freeform-knowledge-base](https://github.com/tqj103332-stack/freeform-knowledge-base)). freeform-to-drawio defaults to `~/Library/Containers/com.apple.freeform/Data/Library/Freeform/Boards` ([freeform-to-drawio](https://github.com/apendix123/freeform-to-drawio)). The location may differ by OS version.
- **Version numbers.** "Schema v16" ([freeform-knowledge-base](https://github.com/tqj103332-stack/freeform-knowledge-base)) and "CRDT encoding versions 6 and 7" ([libfreeform](https://github.com/can1357/libfreeform)) are probably different layers, not a contradiction.

### Inferences
- InternalSwiftProtobuf is very likely Apple's internal build of the open-source apple/swift-protobuf. The evidence is the name plus the system acknowledgement; Apple has not said so.
- Freeform's data design, as the community sees it, is a CRDT document per item (Coherence), stored in SQLite and synced via CKSyncEngine and CloudKit, wrapped in an iWork-style version-gated object and clipboard layer (CRL and TSU). This matches the job listings (CRDTs, CloudKit, SQLite) and the WWDC23 CKSyncEngine statement.
- There is no Apple code to reuse. The community repos, under MIT or Apache-2.0, are study material for how Apple structures canvas items, ordered sets, tombstones and ink inside a CRDT document. Their findings are fragile from version to version.

### Gaps
- Apple publishes no Freeform-specific open-source notice. The system-wide acknowledgement does not say which apps use Swift Protobuf.
- I did not inspect the iPad (iOS) Freeform bundle; the binary evidence here is from macOS only.
- All community format notes date from 2026 and are reverse-engineered. None is endorsed by Apple, and they may break with future Freeform updates.
- I found no Apple open-source canvas or whiteboard code of any kind.
