# Cua (cua.ai, GitHub trycua/cua): product and architecture, as of 14 December 2026

Method note: nearly everything here comes from primary sources: the trycua/cua repository (read through the GitHub API on 2026-12-14), the docs source in that repo (published at cua.ai/docs), and the cua.ai homepage. GitHub's web pages could not be fetched directly, so the links below point to files in the repo. Abbreviations: GH = https://github.com/trycua/cua/blob/main/.

## What is Cua, and what components does it offer?

### Takeaway
Cua (Cua AI, Inc., YC X25) began in 2025 as an open-source "Docker for computer-use agents": the Lume VM manager plus Python computer and agent SDKs. By December 2026 it had changed shape. The flagship is now **Cua Spaces**, a paid desktop app with a free tier that turns the computers you own into shared desktops ("Spaces") for you and your agents. Around it sit **Cua Driver** (background desktop automation over MCP, CLI or SDK), **Lume** (macOS/Linux VMs on Apple Silicon), a Rust-core **cua SDK/CLI** for sandboxes, the in-guest daemon **cua-spacesd**, **Cua Bench** (evals and RL), and **CUA-S1** (small decision models). Cua Cloud, the hosted service, was shut down on 18 Oct 2026. The older pieces (Lumier, cua-computer, cua-computer-server, cua-agent, cuabot) are deprecated.

### Cited Findings
**Repo facts (2026-12-14)**
- Repo created 2025-01-31. 35,670 stars, MIT licence, primary language Rust, last push 2026-12-14. Description: "Scale computer-use 2.0 with open-source drivers, cross-OS sandboxes, and benchmarks for training, evaluation, and data generation." — [GitHub API, repos/trycua/cua](https://github.com/trycua/cua)
- The README tagline is "Combine your existing computers into one supercomputer." The repo holds Cua Spaces, Cua Driver, Lume, CUA-S1 and Cua Bench. — [README](https://github.com/trycua/cua/blob/main/README.md)
- Releases are very frequent. Examples from 8–13 Dec 2026: lume-v0.11.0 (2026-12-12), cua-spacesd-v0.19.5 (2026-12-13), cua-spaces-v0.41.71 (2026-12-11), cua-sdk-v0.31.22 (2026-12-11), cua-driver-rs-v0.73.7 (2026-12-08), bench-v0.4.36 (2026-12-10). — [GitHub releases API](https://github.com/trycua/cua/releases)
- Cua describes itself as "Cua (YC X25)". The CEO is Francesco Bonacci. — [blog/clawcon-multiplayer.md](https://github.com/trycua/cua/blob/main/blog/clawcon-multiplayer.md)

**Current components**
- **Cua Spaces**
  - What it is: a desktop app that "gives your agents full desktops." Each Space is a macOS VM built locally on your Mac, or a Linux or Omarchy image.
  - Where Spaces run: on your Mac, on other computers you own, or in your own AWS, Google Cloud or Modal account. The app lives in the menu bar and the notch.
  - Features: Teleport (move a signed-in app such as Chrome or Slack into a Space); Multiplayer (described below); and agent-ready images that ship cua-spacesd.
  - Requirements: macOS 26 or later.
  - Pricing: free for individuals, Pro $18/mo, Teams $30/seat/mo.
  - Licence: source-available under FSL-1.1-MIT.
  - Source: [README](https://github.com/trycua/cua/blob/main/README.md)
- **Homepage pricing detail.** Free tier: up to 2 computers at once and 20 remote hours a month. Pro: 5 computers and 200 hours. Teams: each seat adds 5 computers and 200 hours. The homepage also lists **Relay** (reach your computers without port forwarding). It notes that Relay "can read traffic passing through it, though it doesn't store it." — [cua.ai homepage](https://cua.ai/)
- **Cua Driver.** Tools that let an agent "inspect and operate native desktop apps and browsers on macOS, Windows, and Linux," through a CLI, MCP or typed SDKs. With "background delivery," agents work without moving your pointer or taking focus. It is standalone: no Spaces and no VM needed. MIT licence. — [README](https://github.com/trycua/cua/blob/main/README.md); requires macOS 14+ on Mac — [libs/cua-driver/README.md](https://github.com/trycua/cua/blob/main/libs/cua-driver/README.md)
- **Lume.** "Create and manage local macOS and Linux VMs on Apple Silicon using Apple's Virtualization.Framework." — [README](https://github.com/trycua/cua/blob/main/README.md)
- **cua SDK and CLI.** "One SDK and one `cua` command for local VMs and containers, and for any computer that runs cua-spacesd." It has a Rust core with Python (`pip install cua`), TypeScript (`@trycua/cua`) and Rust (`cua-sdk`) bindings. It runs either embedded in your process or through a shared `cua daemon`. — [README](https://github.com/trycua/cua/blob/main/README.md)
- **cua-spacesd.** The daemon that runs inside a sandbox (or on any machine you want to reach as a Space). It serves the `cua.env.v1` gRPC contract on one port, 3211, with these services: System, Process, Filesystem, Computer, Windows, Accessibility, Driver, Stream, Presence, Teleport and Tunnel. It also serves `/mcp` (Streamable-HTTP MCP) and media (H.264 video and Opus audio; QUIC on 3212). It replaces the old computer-server on port 8000. — [libs/cua-spacesd/README.md](https://github.com/trycua/cua/blob/main/libs/cua-spacesd/README.md)
- **CUA-S1.** "Small, specialized System 1 models for computer use." The first profile is forms (CUA-S1-FORMS), with weights on Hugging Face. It is an early, source-only research release. — [README](https://github.com/trycua/cua/blob/main/README.md)
- **Cua Bench.** "Build computer-use tasks, evaluate agents, and export trajectories for training." It includes benchmarks and RL environments. — [README](https://github.com/trycua/cua/blob/main/README.md)
- **MCP server.** cua.ai says Claude Code, Codex, Cursor, Gemini CLI, Cline, Kiro and OpenClaw connect through the Cua MCP server. — [cua.ai](https://cua.ai/). There are two MCP surfaces: `cua-driver mcp` (desktop control), and the Spaces MCP in `cua daemon` at `/mcp` (manage Spaces). — [how-cua-driver-works.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-driver/concepts/how-cua-driver-works.mdx); [libs/cua/README.md](https://github.com/trycua/cua/blob/main/libs/cua/README.md)

**Ended and deprecated**
- **Cua Cloud has ended.** "Cua Cloud, including Cua Fleets (pools, claims, warm replicas and the Terraform provider), ended on 18 October 2026." Code that uses `on="cloud"` now fails with "Cua Cloud has ended; use a local sandbox or your own computer." — [cua-cloud-ended.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-sdk/guides/cua-cloud-ended.mdx)
- **Contradiction on Cua Cloud.** The cua.ai homepage (fetched 2026-12-14) still describes "Cua Cloud: dedicated Apple silicon macOS environments… with a 24-hour minimum lease." The repo docs say Cua Cloud ended. This may be a new, Mac-only hosted offering under the same name, or the homepage may be out of date. Unresolved. — [cua.ai](https://cua.ai/) vs [cua-cloud-ended.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-sdk/guides/cua-cloud-ended.mdx)
- **Deprecated packages, with last release and replacement.** Source: [cua-cloud-ended.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-sdk/guides/cua-cloud-ended.mdx); [README](https://github.com/trycua/cua/blob/main/README.md)

  | Package | Last release | What it was | Use instead |
  | --- | --- | --- | --- |
  | `cuabot` (npm) | 1.0.14 | n/a | Nothing; "Do not run cuabot," because it has "known security issues" |
  | `cua-computer` | 0.5.19 | The Python `Computer` class | The cua SDK |
  | `cua-computer-server` | 0.3.46 | HTTP/WebSocket server inside the guest | cua-spacesd |
  | `cua-agent` | 0.9.1 | The Python `ComputerAgent` loop with LiteLLM | A coding agent with the Cua Driver MCP, or `sandbox.agents()` |
  | Lumier (Docker Hub) | n/a | n/a | Lume |
  | xfce, kasm, qemu-docker images | n/a | n/a | `ghcr.io/trycua/linux`, `windows`, `macos` |

### Inferences
- In 2026 Cua's strategy moved away from "we provide the agent loop and the cloud VMs" toward three things. First, bring-your-own agent (Claude Code, Codex and others over MCP). Second, desktop automation that runs on the user's own machines. Third, a paid collaborative app (Spaces) on hardware the user owns. The hosted cloud was dropped.
- The project changes very quickly: daily releases, packages renamed or deprecated within months. Anything said about Cua goes stale fast.

### Gaps
- Pricing for the homepage's "Cua Cloud" Macs is not listed, and it is unclear whether that offering is live.
- I did not verify funding amount or team size.

## How do sandboxes and VMs work? Which OSes and hosts? Does it use Apple Virtualization.framework?

### Takeaway
Yes. On Apple Silicon Macs, macOS and Linux VMs run through Lume, which is built on Apple's Virtualization.framework. Elsewhere, the cua SDK's local runtime layer (`cua-vmm`) uses QEMU for VMs and Docker/Podman containers, hardened with gVisor when available. The published images are Ubuntu 24.04 (XFCE), Windows Server 2022 (QEMU VM, bring your own licence), and macOS Tahoe 26 / Sequoia 15 (Lume VMs, Apple Silicon only). There is also a legacy Android emulator runtime in the Python wrapper. A sandbox can run on the local machine, in your own AWS/GCP/Modal account, or on any computer you have joined to your account through the relay.

### Cited Findings
- **Lume uses Virtualization.framework.** Lume is a "CLI and framework for macOS and Linux VMs using Apple Virtualization Framework."
  - Built-in `--unattended tahoe` and `sequoia` presets create a `lume` user, enable SSH, set autologin, and disable sleep and screen lock. Default SSH credentials are lume/lume.
  - Tahoe is "E2E verified from a local IPSW."
  - Telemetry is on by default and can be turned off with `lume config telemetry disable`.
  - Source: [libs/lume/README.md](https://github.com/trycua/cua/blob/main/libs/lume/README.md)
- **Local runtimes need no setup.** "`cua-vmm` starts `lume serve` on macOS, fetches QEMU when absent, and runs container images with Docker/Podman and gVisor `runsc` when available." `cua-vmm` = "Local runtimes: Lume, QEMU and OCI containers (gVisor when available)." — [libs/cua/README.md](https://github.com/trycua/cua/blob/main/libs/cua/README.md)
- **CLI example.** `cua sb create ubuntu --name dev` creates "a gVisor container, set up on first use." It is followed by `cua sb exec`, `cua sb screenshot` and `cua sb rm`. Python equivalent: `Sandbox.ephemeral(Image.linux(), local=True)`. — [README](https://github.com/trycua/cua/blob/main/README.md)
- **Image catalog.** Source: [os-image-catalog.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-sdk/reference/os-image-catalog.mdx)
  - Linux: `ghcr.io/trycua/linux:24.04` (Ubuntu, amd64 and arm64, XFCE on Xvfb, HTML5 viewer at `/viewer/`). Runs as a container (Docker/Podman/gVisor) or a QEMU VM.
  - Linux: Omarchy (Arch-based, Hyprland/Wayland), and NixOS candidate images.
  - Windows: `ghcr.io/trycua/windows:2022` (Server 2022, a QEMU VM with EFI). It ships cua-spacesd plus the Windows cua-driver. "Windows images do not include a Windows license."
  - macOS: `ghcr.io/trycua/macos:26` (Tahoe) and `:15` (Sequoia) as local Lume VMs. "Compatible Apple silicon host required."
  - Tiers: full, slim, and xcode (macOS only, "one pinned Xcode, its iOS simulator runtime and the Metal toolchain"). The xcode tier is "Not published yet."
- **Sandboxes need no agent inside.** Readiness comes from the runtime and port probes. Images that ship cua-spacesd add processes, files, screenshots, input and streaming. — [README](https://github.com/trycua/cua/blob/main/README.md)
- **What cua-spacesd reports.** It reports its runtime ("kubevirt, gvisor, lume, qemu, bare") and per-feature capabilities, for example `a11y`, `background_input`, `desktop_stream` and `presence.cursor_shape`. Capture and encode per platform:

  | Platform | Capture and encode | Runs as |
  | --- | --- | --- |
  | macOS | ScreenCaptureKit and VideoToolbox H.264 | LaunchAgent |
  | Windows | Windows.Graphics.Capture and OpenH264 | Scheduled task in the interactive session |
  | Linux | X11/Hyprland capture and OpenH264 | systemd |

  Source: [libs/cua-spacesd/README.md](https://github.com/trycua/cua/blob/main/libs/cua-spacesd/README.md)
- **Reaching a machine behind NAT.** `cua-spacesd join --relay wss://...` publishes the machine over one outbound WSS connection (yamux), so no inbound port is needed. `cua host setup` joins the cua.ai relay using your account. — [libs/cua-spacesd/README.md](https://github.com/trycua/cua/blob/main/libs/cua-spacesd/README.md)
- **Where sandboxes run after Cua Cloud.** Three options: this machine; your own AWS, Google Cloud or Modal (`on="aws"|"gcp"|"modal"`); or a machine you run, shared through Cua Spaces. — [cua-cloud-ended.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-sdk/guides/cua-cloud-ended.mdx)
- **Pool coordinator.** `cua-spaces-cluster` (FSL) is a "pool coordinator… durable job queue, scheduler, leases" that spreads sandbox runs across all of a user's signed-in machines (`cua sb run --on auto`). — [libs/cua/README.md](https://github.com/trycua/cua/blob/main/libs/cua/README.md)
- **Homepage platform statements.** Spaces need macOS 26 or later, and macOS VMs need Apple silicon. Windows Spaces are a "preview." Linux Spaces run as Docker/Podman containers. — [cua.ai](https://cua.ai/)
- **Android emulator.** The Python `cua-sandbox` package has an Android Emulator runtime. It uses the official Android SDK emulator, creates an AVD and launches it headless, and on Apple Silicon "uses ARM64 system images with HVF acceleration." — [android_emulator.py](https://github.com/trycua/cua/blob/main/libs/python/cua-sandbox/cua_sandbox/runtime/android_emulator.py). The `cua-sandbox` README lists "Tart, Hyper-V, Android emulator, OSWorld" as "Legacy Python adapters." — [libs/python/cua-sandbox/README.md](https://github.com/trycua/cua/blob/main/libs/python/cua-sandbox/README.md)

### Inferences
- On a Mac, a macOS sandbox is a real, full macOS guest under Virtualization.framework. That brings Apple's limit of two concurrent macOS VMs per host. That limit comes from Apple's licence and framework and is not stated in the sources read here, so verify it.
- Android is a side path (a legacy Python adapter), not part of the main image catalog. No iOS guest exists; only iOS Simulator tooling inside a planned macOS "xcode" image.

### Gaps
- I did not confirm Lume's concurrency limits, disk format, or registry details from the Lume docs.
- Whether Windows Spaces (the "preview") run as QEMU VMs or on bare Windows hosts is not fully clear.

## How do agents control a computer, and which models and agent loops are supported?

### Takeaway
Today Cua does not ship an agent loop: "Bring your own agent and model." Cua Driver gives an agent observations that combine the **accessibility tree and a screenshot** in one call. Actions follow a "background-first action ladder": accessibility actions first, then background pixel events, then DOM actions over CDP for browsers, then foreground input as a last resort. The former `cua-agent` (deprecated autumn 2026; last release 0.9.1) is where the loops for Anthropic, OpenAI, UI-TARS, OmniParser, MLX, Hugging Face and others lived. Coding agents now run inside sandboxes through `sandbox.agents()` over the Agent Client Protocol.

### Cited Findings
- **The pipeline.** "Cua Driver is the UI layer of a computer-use agent. The harness runs the model and the loop":
  `model -> agent harness -> Cua Driver (MCP, CLI, or SDK) -> OS accessibility + input -> apps`
  — [how-cua-driver-works.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-driver/concepts/how-cua-driver-works.mdx)
- **Observe.** `get_window_state(pid, window_id)` "returns the window's accessibility tree and a screenshot in one call." Each element carries an `element_token`. `get_desktop_state` captures the whole primary display. — same source
- **Act.** Input tools are `click`, `type_text`, `press_key`, `hotkey`, `scroll`, `drag` and `move_cursor`. Each call names a target (a window or the desktop) and a delivery mode (background by default, or foreground). — same source
- **The action ladder:**
  1. Element, background. Uses UIA Invoke (Windows), `AXPerformAction` (macOS) or AT-SPI (Linux). This is "the only rung the driver can verify itself."
  2. Pixel, background.
  3. Page: DOM over CDP.
  4. Foreground. "Needed for games, canvas apps such as Blender."

  Each response reports an `effect` (confirmed, unverifiable, suspected_noop, partial or refused) and a recommended `escalation`. — same source
- **Platform mechanisms.**

  | Platform | Semantic route | Background input | Notes |
  | --- | --- | --- | --- |
  | macOS | Accessibility API | Scoped CoreGraphics/SkyLight events, ScreenCaptureKit per window | Needs TCC grants |
  | Windows | UI Automation | Window messages to the HWND | n/a |
  | Linux X11 | AT-SPI | X11 input | n/a |
  | Linux Wayland | AT-SPI | Raw background keys refused | n/a |

  — same source
- **Perception extension.** The optional `cua-perception` extension (OmniParser icon detector under AGPL-3.0, plus PP-OCR) parses a screenshot into labelled regions on the user's machine. It is for canvas apps and custom-drawn views that have no accessibility tree. Its status is "frozen: no new work." — [libs/cua-driver/README.md](https://github.com/trycua/cua/blob/main/libs/cua-driver/README.md); [README licensing section](https://github.com/trycua/cua/blob/main/README.md)
- **Integrations.** MCP (`cua-driver mcp`) for agents such as Claude Code, Codex and Cursor. CLI (`cua-driver call <tool>`). SDK (`CuaDriver.create()`) for apps with built-in computer use. On macOS, permissions belong to the `CuaDriver.app` daemon (`com.trycua.driver`). — [how-cua-driver-works.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-driver/concepts/how-cua-driver-works.mdx)
- **Agents inside sandboxes.** `sandbox.agents()` runs "Claude Code, Codex, Gemini CLI, OpenCode, Goose, ..." inside a sandbox. It installs them "from pinned, checksum-verified sources" and drives them "over the Agent Client Protocol." — [run-a-coding-agent.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-sdk/guides/run-a-coding-agent.mdx)
- **Historical model support (deprecated cua-agent).** The repo still contains these agent-loop modules: anthropic, openai, gemini, uitars, uitars2, omniparser, opencua, glm45v, gta1, holo, internvl, moondream3, qwen3vl, qwen35, uiins, gelato, yutori, generic_vlm, and composed_grounded. Adapters include huggingfacelocal, mlxvlm (local models through MLX), azure_ml and human. — [libs/python/agent/cua_agent/](https://github.com/trycua/cua/tree/main/libs/python/agent/cua_agent)
- **cua-agent's framing and fate.** It was described as a "Computer-Use framework with liteLLM integration." It is now deprecated, with "tests, builds and publishing… switched off." The `omni` extra (OmniParser) was removed because of its AGPL licence. — [libs/python/agent/README.md](https://github.com/trycua/cua/blob/main/libs/python/agent/README.md)
- **Cua's stated philosophy.** "Computer-use works best as a tool inside more general agentic systems like OpenClaw rather than as standalone screen-takeover agents." (Feb 2026.) — [blog/clawcon-multiplayer.md](https://github.com/trycua/cua/blob/main/blog/clawcon-multiplayer.md)

### Inferences
- The control model is accessibility-first, with pixels as the fallback. It is a hybrid: tree plus screenshot, not screenshot-only.
- Ollama support was historically reached through LiteLLM. I did not see an Ollama-specific module, so treat that as uncertain.

### Gaps
- The exact date `cua-agent` was deprecated is not confirmed. The deprecation-related README commits are dated 2026-09-29 to 2026-11-06, and Cua Cloud ended 2026-10-18.
- I did not check which model versions each loop targeted.

## Does anything run on iPad/iOS? Local versus cloud

### Takeaway
No sandbox or driver runs **on** iOS or iPadOS. What exists is remote clients:
- A React Native (Expo) "Cua Spaces for iPhone, iPad and Android" app, partly built and not shown as released. It lets you chat with agents, approve actions, review diffs and watch or touch a live desktop.
- A Swift sample "Cua Bots (iPhone)" app that uses the Cua Swift SDK to stream and take over a bot's Mac.

All compute runs on Macs, Linux or Windows machines the user owns, or in the user's own cloud account.

### Cited Findings
- **The mobile app.** "React Native (Expo) client for Cua Spaces: your Spaces grouped by computer, each Space as a chat with its agents, approvals with Deny and Allow, and the live desktop one tap away." — [apps/cua-spaces-mobile/README.md](https://github.com/trycua/cua/blob/main/apps/cua-spaces-mobile/README.md)
  - Status of features: home, threads, approvals, voice dictation, diff review and push are "Built." Some were seen only "on the iOS Simulator with labelled sample data."
  - Live desktop: "the daemon's HTML5 viewer in a web view"; "a native media client is the later step."
  - Android: "No Android build was made."
  - Hosting: "hosting a Space on the phone" is "Not available yet (hosting is out of scope)."
  - Licence: FSL-1.1-MIT.
- **The iPhone sample.** "Cua Bots (iPhone)… It is a remote client: bots are created and run by the Mac app." It uses `SpacesdClient.openMediaDecoded` for streaming and `SpacesdClient.click(x:y:)` / `typeText` to take over. It needs the cua SDK XCFramework with iOS slices. — [examples/cua-bots-ios/README.md](https://github.com/trycua/cua/blob/main/examples/cua-bots-ios/README.md)
- **No iPad mention on the homepage.** cua.ai does not mention iOS, iPadOS or Android. — [cua.ai](https://cua.ai/)
- **Cua Driver's platforms.** It runs on "macOS 14 or later, Windows and Linux." — [libs/cua-driver/README.md](https://github.com/trycua/cua/blob/main/libs/cua-driver/README.md)

### Inferences
- iPad is a viewer and controller of agents running elsewhere. It is not a host. iOS sandboxing and the lack of Virtualization.framework guests on iPadOS make hosting impractical there; that is a platform constraint, not something Cua stated.
- The Spaces mobile app appears unreleased (it needs an OAuth client registered, and parts were tested against fakes).

### Gaps
- No App Store listing was found or checked.

## Multi-agent support, parallel sandboxes, and multiple cursors

### Takeaway
Yes, and multiple cursors are a signature Cua idea. Cua calls it "multi-player computer-use":
- Each agent gets its own coloured, animated overlay cursor.
- Agents and humans share a desktop without fighting over the real pointer.
- You can run many sandboxes or Spaces in parallel, each with its own agent.

The cursor animation is an open-source Rust library with a TypeScript port. The Spaces "Presence" service streams every participant's cursor position and shape to viewers.

### Cited Findings
- **ClawCon launch.** "Announcing the First Multi-Player Computer-Use" (6 Feb 2026). "The agent and the human each have their own cursor, their own keyboard focus, and their own window management, all coexisting on the same screen."
  - Each cuabot agent ran in its own container with Xpra.
  - `cuabot claude` and `cuabot gemini -n second` ran in parallel, "each with their own cursor (rendered with a different color)."
  - Inspiration was credited to Peekaboo (a macOS screenshot and accessibility tool for agents).
  - Source: [blog/clawcon-multiplayer.md](https://github.com/trycua/cua/blob/main/blog/clawcon-multiplayer.md)
  - Note: cuabot itself is now deprecated for security reasons.
- **Spaces Multiplayer.** "You and your agents work on the same desktop, each with your own cursor. Step in to make a choice, then hand the desktop back." — [README](https://github.com/trycua/cua/blob/main/README.md)
- **Driver background delivery.** It "does not raise the window, move the real pointer, or switch the frontmost app. The agent gets its own cursor overlay." A `session` label on each call gives "a readable name and a cursor badge." However: "All sessions still share one screen, keyboard, and focus, and native input is admitted one action at a time." — [how-cua-driver-works.mdx](https://github.com/trycua/cua/blob/main/docs/content/docs/cua-driver/concepts/how-cua-driver-works.mdx)
- **Multi-cursor demo (Windows).** One human action in a foreground window is replayed onto four background windows "at the same time." Each is "driven by its own cua-driver session = its own uniquely-coloured agent cursor" (crimson, amber, aqua, mint_lime), "with no window ever raised and the user's mouse never moved." Cursors "glide to the target." — [examples/driver/multi-cursor/README.md](https://github.com/trycua/cua/blob/main/examples/driver/multi-cursor/README.md)
- **cua-cursor-motion.** "Six motion styles, seven timing modes, the comet trail and the other effects." Moves are planned as 120 Hz samples, with styles such as `CometSwoop` and `Fitts` timing; the same seed gives the same motion. A web port, `@trycua/cursor-motion`, is "tested against the same golden trajectories." — [libs/cua-driver/rust/crates/cua-cursor-motion/README.md](https://github.com/trycua/cua/blob/main/libs/cua-driver/rust/crates/cua-cursor-motion/README.md)
- **Presence.** Participants get each cursor's shape (arrow, I-beam, hand, resize and others) through system read, an idle "probe," or an accessibility hit-test. Agent cursors leave when their session ends or "after 15 s idle." A human cursor idle for 60 s is hidden. Cursors can travel as QUIC datagrams. — [libs/cua-spacesd/README.md](https://github.com/trycua/cua/blob/main/libs/cua-spacesd/README.md)
- **Parallel agents on the homepage.** Cua describes many agents at once, each on its own Mac, and eval/RL rollouts running side by side from a clean state. Concurrency limits depend on the plan. — [cua.ai](https://cua.ai/)
- **Phone side.** The mobile app shows "each Space as a chat with its agents," with @mentions and approval cards. — [apps/cua-spaces-mobile/README.md](https://github.com/trycua/cua/blob/main/apps/cua-spaces-mobile/README.md)

### Inferences
- There are two levels of parallelism. Strong isolation is one agent per sandbox or Space, each its own VM or container. Lighter co-presence is several driver sessions on one desktop, each with its own visible cursor, but sharing one keyboard and focus with input serialized.
- The cursor visualization (coloured, named, animated with a comet trail, Fitts-law timing) is a deliberate UX layer for making agent actions legible to humans.

### Gaps
- I did not look at screenshots or video of the cursor overlay, so there is no visual description beyond the text.
- How the Spaces viewer draws several remote cursors (overlay rendering in the viewer) was not examined in detail.

## Languages and SDKs

### Takeaway
The core is Rust (the repo's primary language). It has Python and TypeScript bindings (released), a Swift binding (XCFramework, "not yet released" as a package but used in samples), Kotlin (generated only), and a wasm browser subset. The macOS Spaces app is a thin Swift shell. Linux and Windows Spaces use Tauri. The mobile app is React Native.

### Cited Findings
- **cua SDK.** "The same API in Python (`pip install cua`), TypeScript (`@trycua/cua`) and Rust (`cua-sdk`)… Swift and Kotlin bindings are not yet released." — [README](https://github.com/trycua/cua/blob/main/README.md)
- **Binding mechanism.** `cua-sdk` is "the only `#[uniffi::export]` crate (UniFFI =0.31.0)… a wasm32 browser subset." Swift is built through `build-xcframework.sh`. Kotlin is "Generated only, no published artifact yet." — [libs/cua/README.md](https://github.com/trycua/cua/blob/main/libs/cua/README.md)
- **Cua Driver SDKs.** Python applications import `cua_driver`; TypeScript applications import `@trycua/cua-driver`. Both sit above a Rust SDK and a versioned C ABI. — [libs/cua-driver/README.md](https://github.com/trycua/cua/blob/main/libs/cua-driver/README.md)
- **Spaces apps.** The macOS app is "a thin Swift shell" (menu bar, notch panel, TCC prompts) and needs macOS 26. Linux and Windows use a Tauri app built on the shared core. — [apps/cua-spaces-macos/README.md](https://github.com/trycua/cua/blob/main/apps/cua-spaces-macos/README.md); [README packages table](https://github.com/trycua/cua/blob/main/README.md)
- **Wire contract.** Protobuf/gRPC `cua.env.v1` and `cua.daemon.v1`. — [libs/cua/README.md](https://github.com/trycua/cua/blob/main/libs/cua/README.md)

### Inferences
- For an iPad or Swift project, the relevant pieces would be the Swift SDK (once released) and `@trycua/cursor-motion` / `cua-cursor-motion` as reference designs for agent cursor animation. Cua offers no iPadOS automation driver.

### Gaps
- No release date has been announced for the Swift SDK.
