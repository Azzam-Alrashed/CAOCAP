# Cua (cua.ai / trycua/cua): relevance to CAOCAP and lessons for AI agent pointers on an iPad canvas

Research date: 2026-12-14. Sources fetched live; the Cua README and docs change fast (several packages were recently marked deprecated), so check versions again before acting.

## Q1. Can Cua run on or drive an iPad / iOS app (simulator, real device, Swift SDK, on-device)? Or is it only useful on a Mac or in the cloud?

### Takeaway
Cua cannot run inside an iPad app and cannot drive a real iPad. Its parts run on macOS, Linux and Windows. The one real overlap with CAOCAP is a Mac "developer" sandbox that ships Xcode and the iOS Simulator, where an AI agent can build the app, tap it and take screenshots. That makes Cua, at most, a Mac-side tool for automated testing, not a feature of the product.

### Cited Findings
- Cua's current parts are: **Cua Spaces** (a desktop app that gives agents full desktops: a macOS VM on your Mac, Linux images, or your own AWS/Google Cloud/Modal account), **Cua Driver** (lets agents "inspect and operate native desktop apps and browsers on macOS, Windows, and Linux"), **Lume** (macOS/Linux VMs on Apple Silicon through Apple's Virtualization.Framework), the **Cua SDK/CLI** (Python, TypeScript, Rust), **CUA-S1** small computer-use models, and **Cua Bench** (tasks, evals, trajectory export). — [GitHub trycua/cua README](https://github.com/trycua/cua)
- The README does not mention iOS, iPhone, iPad or Android. — [GitHub trycua/cua](https://github.com/trycua/cua); the same is true of the homepage, [cua.ai](https://cua.ai/)
- Swift: the README lists "The cua SDK for Swift (SwiftPM, XCFramework; not yet released)" and says "Swift and Kotlin bindings are not yet released." — [GitHub trycua/cua](https://github.com/trycua/cua). **Conflict:** the docs index describes a "Cua Bots" SwiftUI Mac and iPhone app "built on the Cua Swift SDK" and lists Swift signatures in the SDK reference. — [cua.ai/docs/llms.txt](https://cua.ai/docs/llms.txt). It is unclear whether a public Swift SDK can be used today.
- iPhone/iPad support is limited to *watching*. The docs page "Cua Spaces on your phone" covers following agents from an iPhone or iPad. — [cua.ai/docs/llms.txt](https://cua.ai/docs/llms.txt) (index only; I did not open the page itself)
- **iOS Simulator testing:** "macOS Space with developer tools" (`cua sandbox create macos --tier dev`) includes Xcode, the iOS Simulator with an iPhone ready to boot, and build tools. The agent can run `xcodebuild`, boot the Simulator and "drive it with the same computer-use tools it uses on any Space, and take screenshots of what it built." — [Cua docs: macOS developer tools](https://cua.ai/docs/spaces/guides/macos-developer-tools.md)
  - It "runs only on a Mac with Apple silicon" and uses the Xcode already installed on the Mac (or a `.xip`). The image adds about 27 GB. "macOS runs at most two virtual machines at a time on one Mac." Xcode downloads need an Apple sign-in, which Cua does not handle. — same source
  - No iPad simulator is mentioned (only a "Cua iPhone"), and no real-device support. — same source
- The Cua homepage advertises "Xcode builds, tests and signing for every pull request." — [cua.ai](https://cua.ai/)
- Cua Cloud is "a dedicated pool of Apple silicon for your AI agents," with a 24-hour minimum lease and no public price ("Request access"). — [cua.ai](https://cua.ai/)
- Licensing: everything is MIT except Cua Spaces and Cua Driver Bench, which use FSL-1.1-MIT (source-available, each release becomes MIT after two years). — [GitHub trycua/cua](https://github.com/trycua/cua)
- Spaces pricing: Free for individuals; Pro $15/month billed yearly or $18 monthly; Teams $25/seat/month billed yearly or $30 monthly. — [cua.ai](https://cua.ai/); the README shows the monthly prices ([GitHub](https://github.com/trycua/cua))
- The README says the old `cuabot` package "has known security issues" and should be uninstalled. — [GitHub trycua/cua](https://github.com/trycua/cua)
- Alternatives built specifically for the iOS Simulator exist: ios-simulator-mcp (needs Xcode + Facebook IDB), agent-mobile, simulator-use, and Software Mansion's Argent. — [ios-simulator-mcp](https://docsearch.algolia.com/mcp/docs/repo/joshuayoes/ios-simulator-mcp), [agent-mobile](https://github.com/pupubird/agent-mobile), [simulator-use](https://mcpservers.org/servers/nomac-app/simulator-use), [Argent](https://url.swmansion.com/blog/control-your-i-os-simulator-with-an-ai-agent-on-a-local-llm/)

### Inferences
- CAOCAP's CoCaptain lives *inside* the app and edits the app's own data. Cua is built to drive *other* apps from outside, on a desktop OS, so it does not fit as a product feature. (Inference from platform knowledge: iPadOS apps are sandboxed and cannot screenshot or control other apps, so a Cua-style driver could not run on a user's iPad anyway.)
- Realistic use: a developer-side robot tester on the owner's Mac that builds CAOCAP, opens it in the Simulator and pokes at the canvas. Because the docs show only an iPhone simulator, an iPad simulator would probably need manual setup. Lighter simulator-focused tools such as ios-simulator-mcp, or the Xcode simulator tooling the project already uses, may be a better fit than a 27 GB VM.
- Computer-use testing would struggle exactly where CAOCAP is special: Pencil strokes, pinch-zoom and PaperKit gestures. Mouse-style clicks in a simulator do not reproduce Apple Pencil Pro pressure or hover. (Inference; not tested.)

### Gaps
- I could not confirm whether the Cua Swift SDK is public (README and docs disagree).
- No page confirms an iPad simulator, iPadOS 27 runtime, or Apple Pencil input in Cua's dev image.
- Cua Cloud pricing is not public.

## Q2. For an AI that edits a canvas inside its own app, is generic computer use (screenshots + clicks) the right approach, or direct tool/function calls on the app's data?

### Takeaway
Direct tool calls on the app's own data are the clear expert consensus and the pattern canvas companies actually ship. tldraw's agent kit and Figma's MCP both give the model typed actions, not mouse clicks. Computer use is slower, costs more and is less reliable, so it is a fallback for software that has no API. On iPad, Apple's Foundation Models framework already provides the tool-calling plumbing, and App Intents expose actions to Siri.

### Cited Findings
- **tldraw Agent starter kit:** "The agent captures both visual screenshots and structured shape data from the canvas." "Each action is a tool call" with a `_type` field, defined by schemas in `AgentActionSchemas.ts` and applied as they stream in. — [tldraw Agent starter kit](https://tldraw.dev/starter-kits/agent). The kit validates and cleans actions before applying them, fixing duplicate IDs, missing shapes and invalid coordinates. — [tldraw docs summary via search](https://tldraw.dev/starter-kits/agent)
- tldraw's Max Drake (talk "The Spatial Harness," write-up dated 2026-09-11) says screenshots and JSON shape data are needed *together*, and "agents are really really bad at working in 2D space." Canvas skill comes from engineering scaffolding (to-dos, viewport control), not from the model's own ability. — [Sean Weldon write-up of Max Drake talk](https://www.sean-weldon.com/blog/2026-09-11-the-spatial-harness-bringing-agents-to-the-canvas-max-drake-tldraw) (secondary write-up of a talk)
- **Figma** opened its canvas to agents through MCP with a `use_figma` tool (March 2026), which works with Claude Code, Codex, Cursor and others. — [Figma blog: Agents, meet the Figma canvas](https://www.figma.com/blog/the-figma-canvas-is-now-open-to-agents/) (search snippet), [idlen.io](https://www.idlen.io/news/figma-canvas-agents-mcp-server-skills-claude-codex-cursor/)
- **Anthropic's computer-use docs** (primary source): "Claude sometimes acts as if its actions succeeded without explicitly checking their results." "Some UI elements (such as dropdowns and scrollbars) might be tricky..." Screenshots cost "roughly 1,000–1,800 input tokens each." The docs recommend a dedicated VM, avoiding sensitive data, and human confirmation of consequential actions, and they warn about prompt injection from on-screen content. — [Claude docs: computer use tool](https://platform.claude.com/docs/en/agents-and-tools/tool-use/computer-use-tool)
- Cost comparisons (anecdotal, single-source): about 45x more tokens for computer use than a structured API call, citing a Reflex.dev measurement — [DEV: Computer Use Is 45x More Expensive](https://dev.to/pat9000/computer-use-is-45x-more-expensive-than-apis-heres-when-to-use-each-lpe); a 39x gap between a tool-calling loop and computer use — [DEV: cost-justified hierarchy](https://dev.to/amitrix/api-connector-browser-computer-use-human-a-cost-justified-hierarchy-for-agent-tooling-119b). Treat both multipliers as rough.
- Academic survey: GUI agents' multi-step process can compound errors at each step and reduce overall accuracy. — [API Agents vs. GUI Agents (arXiv 2503.11069)](https://arxiv.org/pdf/2503.11069)
- **Apple Foundation Models:** the `Tool` protocol is "a tool that a model can call to gather information at runtime or perform side effects," with typed arguments. The framework puts tool definitions in the prompt and feeds results back to the model. — [Apple docs: Tool](https://developer.apple.com/documentation/foundationmodels/tool.md)
- Apple says Foundation Models "now extends to server models — like Claude, Gemini, and more — all through the same Swift API, with full support for features like tool calling and guided generation." It lists Claude (github.com/anthropics/ClaudeForFoundationModels) and Gemini (Firebase) packages and describes "Dynamic Profiles" (each with its own model, temperature, reasoning level and toolset). — [Apple: Foundation Models framework](https://developer.apple.com/foundation-models-framework/)
- Cost: apps in the App Store Small Business Program with fewer than 2 million first-time downloads can use Apple Foundation Models on Private Cloud Compute "with no cloud API cost." Daily usage limits apply, and "Expanded access ... will be available for a fee in the future." — [Apple: Foundation Models framework](https://developer.apple.com/foundation-models-framework/)
- **App Intents** is Apple's supported path for Siri and system AI to reach app actions in iOS 27. Native MCP support in App Intents is **unconfirmed**: a 2025 9to5Mac report saw groundwork in macOS 26.1 beta, but Apple has not announced it. — [9to5Mac (Sept 2025)](https://9to5mac.com/2025/09/22/macos-tahoe-26-1-beta-1-mcp-integration/), [Apple WWDC26 iOS guide](https://developer.apple.com/wwdc26/guides/ios/), [Apple newsroom June 2026](https://www.apple.com/bw/newsroom/2026/06/apple-aids-app-development-with-new-intelligence-frameworks-and-advanced-tools/)

### Inferences
- For CoCaptain, the canvas-native pattern is: give the model a small set of typed canvas tools (add note, move object, connect, select, pan to), feed it a structured summary of what is on the canvas plus an optional screenshot, then validate each action in Swift before applying it. That is the tldraw recipe, translated to Foundation Models `Tool`s.
- With Foundation Models, the same tool definitions could run on the on-device model, Apple's Private Cloud Compute, or Claude/Gemini, picked per task through Dynamic Profiles. This keeps the app vendor-neutral.
- The blue pointer can still *move* the way a computer-use agent's cursor does. The movement would be animation driven by the tool calls (glide to the target, then the object appears), not real clicking. That gives the "watch it work" feeling without the cost and fragility of screenshots-and-clicks.
- App Intents are worth adding later so Siri and Shortcuts can reach CAOCAP actions. They are a system-level door, not the engine for in-canvas editing.

### Gaps
- I found no independent controlled benchmark of computer use versus tool calling on the same canvas tasks. The cost multipliers come from blogs.
- I did not find published accuracy figures for Apple's on-device model on multi-step tool calling.

## Q3. How do Cua and similar products show agent actions to humans (cursor overlays, multiple agent cursors, trajectories/replays)? Examples of multi-agent cursors on collaborative canvases?

### Takeaway
The emerging pattern has four parts: give each agent its own colored cursor or avatar, show a name label only when it helps, make motion smooth but settle before acting, and keep a replayable record of steps. tldraw "Fairies" is the closest match to CAOCAP's multi-pointer future: several visible agents on one canvas, each showing its state, with one orchestrator. tldraw also argues that agents need a way to *point*, and uses pinned comments for that.

### Cited Findings
- **Cua Driver cursor overlay:** "The agent's cursor is an overlay, not the real pointer: a plain session-colored arrow." Each session gets its own color, which "tells agents apart." The cursor is "a visual aid, not an authorization signal." — [Cua Driver: Operate](https://cua.ai/docs/cua-driver/guides/operate.md)
  - Names appear on hover, or when two or more agent cursors are on screen, but never while a cursor moves (`cursor.badges`: minimal/verbose/off; labels are cut at 28 characters). — same source
  - Motion styles: `signature_arc` (default, one arc with slight follow-through), `spring_settle`, `magnetic`, `comet_swoop`. Optional halo, glow, a click ring and a small press. "The float settles before each click, drag, scroll, or typing action so those land exactly." Reduced Motion turns movement into a short straight glide. Custom themes are dotLottie files with animations for twelve actions. — same source
  - The overlay does not move the user's real pointer. Cua says it works "without taking over your cursor or keyboard." — [Cua Driver: Operate](https://cua.ai/docs/cua-driver/guides/operate.md), [cua.ai](https://cua.ai/)
- **Cua recordings/trajectories:** a recording saves each action with its arguments plus before-and-after screenshots and an optional video. The renderer zooms in around each action so viewers can follow. Agent "trajectories" (why the agent acted) are a separate log. — [Cua Driver: Operate](https://cua.ai/docs/cua-driver/guides/operate.md), [Cua docs: record and render a trajectory](https://cua.ai/docs/how-to-guides/driver/record-and-render-a-trajectory)
- **Cua Spaces presence:** "Joining presence" gives each viewer one avatar and one cursor. A Space "streams to you as a live desktop" and "you can watch"; you can share a Space with named people ("Go multiplayer with your agents"). — [cua.ai/docs/llms.txt](https://cua.ai/docs/llms.txt), [cua.ai](https://cua.ai/)
- **tldraw Fairies:** several AI agents appear as draggable "fairies" on the canvas, each with a customizable avatar (hat and color) so agents can be told apart. Each shows its state (thinking, reviewing, working). One fairy can act as orchestrator, assigning tasks and reviewing the others' output, and coordination relies on task state visible on the canvas. Public at fairies.tldraw.com. — [Sean Weldon write-up of Max Drake talk](https://www.sean-weldon.com/blog/2026-09-11-the-spatial-harness-bringing-agents-to-the-canvas-max-drake-tldraw), [Fairies summary](https://ccm-design-engineer.netlify.app/summaries/fairies-ai-agents-as-canvas-collaborators-summary) (secondary sources)
- The tldraw SDK treats cursors, selections and viewports as shared multiplayer state, the same machinery that can make agents visible. — [Max Drake talk write-up](https://www.sean-weldon.com/blog/2026-09-11-the-spatial-harness-bringing-agents-to-the-canvas-max-drake-tldraw)
- **"Agents can't point"** (Tim Gilboy, tldraw, 11 Aug 2026): chat panels are detached from the work and handle "this/there" poorly. Pinned comments let an agent point at shapes. Agent output kept as comments, not loose shapes, stays attributed, threaded and clearable; work placed straight onto the board is "anonymous." Comments, with @mentions between agents, became "a surprisingly nice surface" for coordinating several agents. — [tldraw blog: Agents can't point](https://tldraw.dev/blog/agents-cant-point)
- tldraw's agent kit shows the agent in a chat panel on the right, and users "see the agent's thinking and its canvas modifications as they happen." The agent can move its own viewport. — [tldraw Agent starter kit](https://tldraw.dev/starter-kits/agent)
- **Figma** native agent (limited beta from 20 May 2026): "Users can even fire up multiple agents that can do various tasks simultaneously" on the same canvas. Coverage does not say how each agent is drawn (cursor, avatar, color). — [TechCrunch, 20 May 2026](https://techcrunch.com/2026/05/20/figma-adds-an-ai-assistant-to-its-collaborative-canvas/)

### Inferences
- Lessons for CAOCAP's blue pointer and future helper pointers:
  1. **One color per agent.** CoCaptain stays blue and helpers get distinct colors (Cua, Fairies).
  2. **Show labels only when there is more than one agent, and not while moving** (Cua's rule). This avoids clutter on a calm, Arabic-first canvas.
  3. **Glide, then settle, then act.** Motion is expressive, but the "landing" makes clear what was touched. Respect Reduced Motion.
  4. **Show state** (thinking / working / waiting for you) on or next to each pointer (Fairies).
  5. **Let agents point without editing**, for example with a pinned comment or highlight, so "this" and "there" are clear (tldraw blog).
  6. **One orchestrator.** CoCaptain assigns work to helper pointers and reviews it (Fairies pattern).
  7. **Keep a replay/undo trail per agent** (Cua recordings) so users can see and reverse what each agent did. The cursor is decoration and is not a permission check (Cua's wording).
- Because CAOCAP owns its canvas, it can draw these pointers natively in SwiftUI. Nothing from Cua is needed for this. Cua's cursor docs are best read as a design reference.

### Gaps
- No primary source describes how Figma or Miro draw multiple AI agents on screen. I did not find a Miro AI multi-agent cursor description in this pass.
- The Fairies details come from talk write-ups, not tldraw's own docs.

## Q4. Privacy and cost implications of cloud computer use for a consumer iPad app

### Takeaway
Cloud computer use would mean streaming screenshots of the user's board to a remote VM and model, at roughly 1,000–1,800 tokens per screenshot, inside a rented desktop with no public consumer pricing. That is costly, slow and privacy-heavy for a consumer app. Apple's on-device model and Private Cloud Compute, with tool calls on the app's own data, avoid most of that, and PCC is free for small developers within daily limits.

### Cited Findings
- Each screenshot costs roughly 1,000–1,800 input tokens, and long loops pile them up. Anthropic recommends a dedicated VM, avoiding sensitive data, allowlisted internet and human confirmation, and warns that on-screen content can hijack instructions (prompt injection). — [Claude docs: computer use tool](https://platform.claude.com/docs/en/agents-and-tools/tool-use/computer-use-tool)
- Cua's relay "terminates TLS," so it can read the desktop stream, input and files in transit. Cua says it "doesn't store them." Telemetry is on by default but anonymous, and "never includes screen content, file names, URLs, cookies, sign-ins ... or prompts." It can be turned off. — [cua.ai](https://cua.ai/)
- Cua Cloud: 24-hour minimum lease on dedicated Apple silicon, price not public. Spaces in your own cloud are billed by that cloud provider. — [cua.ai](https://cua.ai/)
- Apple Private Cloud Compute: "your users' data is not stored or accessible to Apple or anyone else." Free (no cloud API cost) for Small Business Program apps under 2 million first-time downloads, subject to daily limits; fees are planned for expanded access. The on-device model works "without internet connectivity." — [Apple: Foundation Models framework](https://developer.apple.com/foundation-models-framework/)

### Inferences
- For a consumer iPad app whose saving rule is "device only," cloud computer use would contradict the privacy promise. On-device first, then PCC, then an optional named provider (Claude/Gemini) with clear consent fits better.
- Cost scales with screenshots × steps × users under computer use. With tool calls it scales with compact text describing the canvas, which is far smaller.
- If Cua is used at all, it should stay on the developer's own Mac for testing, where privacy and per-user cost do not matter.

### Gaps
- No public per-hour price for Cua Cloud, and no figure for typical tokens per canvas edit with tool calling, so a side-by-side cost comparison could not be computed.
- Claude/Gemini pricing through Foundation Models packages was not stated on Apple's page.
