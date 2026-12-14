# Cua (cua.ai / trycua/cua): company, business, maturity, competitors (as of 2026-12-14)

Research date: 2026-12-14. GitHub numbers were pulled from the GitHub API that day. The product has changed a lot since the April 2025 launch. The 2025 "Docker for computer-use agents" framing, with `cua-agent`, `cua-computer` and `lumier`, is now **deprecated**. Today the company is built around **Cua Driver**, **Cua Spaces**, **Lume**, **Cua Bench** and **Cua Cloud** (a dedicated Apple-silicon Mac pool).

## Founders, team, location, accelerator, funding

### Takeaway
Cua AI, Inc. is a small San Francisco startup from Y Combinator's Spring 2025 batch. Francesco Bonacci (ex-Xbox / Microsoft AI) leads it, and a co-founder named Alessandro appeared at launch. Only about $500K of funding is publicly reported, and no primary source confirms it.

### Cited Findings
- YC lists Cua as **Spring 2025** batch, founded 2025, San Francisco, **team size 3**, status Active, primary partner **Diana Hu**. Tagline: "Give every agent a cloud desktop. Built for Claude Code, Codex, OpenClaw, and any computer-use agents." — [YC company page](https://www.ycombinator.com/companies/cua)
- YC page lists **Francesco Bonacci, Founder/CTO**, "Previously at Xbox, Microsoft AI", as the only founder shown. — [YC company page](https://www.ycombinator.com/companies/cua)
- The Launch HN post (23 Apr 2025, by `frabonacci`) was signed by "Francesco and Alessandro", so there were two founders at launch. — [Launch HN: Cua](https://news.ycombinator.com/item?id=43773563)
- Open YC roles: Founding Engineer, Infra & Agent Systems ($100K–$150K, 0.50–0.75% equity); Research Intern, Summer 2026 ($8K–$9.25K/month); Founding Technical GTM Lead ($150K–$200K, 0.50–1.50% equity). — [YC company page](https://www.ycombinator.com/companies/cua)
- GitHub org "Cua": created 2024-12-09, location "United States of America", 48 public repos, about 646 followers. The main repo was created 2025-01-31. — GitHub API (`gh api orgs/trycua`, `repos/trycua/cua`), queried 2026-12-14
- Top human committers to trycua/cua: `f-trycua` (2,254 commits), `ddupont808` (1,255), `injaneity` (896), `r33drichards` (382), `jamesmurdza` (266). The rest is release and CI bots. This points to an engineering team larger than the 3 people YC shows. — GitHub API contributors endpoint, 2026-12-14
- Funding: aggregators report **about $500K in June 2025**, linked to Y Combinator. One calls it Seed and another Pre-Seed. One listing names angel investor Mark Kahn. — [startupintros](https://startupintros.com/news/2025-06-01-cua-seed); [VCBacked](https://www.vcbacked.co/company/cua); [FundUp](https://fundup.ai/recently-funded-startups/company/055ac3dc5fabe6ffad45ea42b7d91436731b64ba4478d3dac61f5305b224f413/cua)
- The YC page and cua.ai give no funding amounts or investors. — [YC company page](https://www.ycombinator.com/companies/cua); [cua.ai](https://cua.ai/)
- Legal entity named on the site: "© 2026 Cua AI, Inc." — [Cua Bench](https://cua.ai/cuabench)

### Inferences
- The $500K matches YC's standard deal amount, so it may be just the YC investment and not a separate priced round. This is unconfirmed.
- YC's "team size 3" is probably stale or counts only full-time founders and staff. The commit history shows at least 4–5 regular engineers.
- Bonacci is the only founder YC lists today, which may mean the co-founder Alessandro has left. Nothing confirms this.

### Gaps
- Alessandro's surname and current role could not be confirmed.
- No primary funding announcement was found, and no later round (seed or Series A) turned up for 2025–2026. Crunchbase was not accessible.
- The batch label varies by source: YC says "Spring 2025", aggregators say "X25", and the HN mirror shows "P25". These probably all mean the same YC Spring 2025 batch. Treat "Spring 2025 (X25)" as authoritative because it is on YC's own page.

## License: what is open vs paid

### Takeaway
Most of the code is MIT. The newest commercial core, **Cua Spaces** and **Cua Driver Bench**, is source-available under **FSL-1.1-MIT**, and each release converts to MIT after two years. A few optional perception components are AGPL. The paid parts are Spaces remote-use plans and the hosted Cua Cloud Mac pool.

### Cited Findings
- "Everything outside Cua Spaces and Cua Driver Bench is MIT-licensed." Cua Spaces and Cua Driver Bench are "source-available" under FSL-1.1-MIT, and each release becomes MIT two years after it ships. — [GitHub trycua/cua README](https://github.com/trycua/cua)
- CUA-S1 model source is MIT. Model weights are on Hugging Face under per-artifact terms. — [GitHub README](https://github.com/trycua/cua)
- `cua-som` is AGPL-3.0-or-later. The `cua-perception` extension bundles AGPL-3.0-only model artifacts. — [GitHub README](https://github.com/trycua/cua)
- The GitHub API reports the repo license as MIT. — GitHub API, 2026-12-14
- Cua Driver is described as open-source (MIT) and lets agents use native desktop apps "without taking over your cursor or keyboard". Lume is listed as MIT. — [cua.ai](https://cua.ai/)
- At launch in April 2025, the whole framework was MIT. — [Launch HN](https://news.ycombinator.com/item?id=43773563)
- Active packages: Cua Driver (macOS/Windows/Linux), Rust-core `cua` SDK + CLI, Python `cua`, TypeScript `@trycua/cua`, Swift (unreleased), `cua-sandbox`, `cua-spacesd` (in-sandbox daemon, port 3211), Cua Spaces (macOS), `cua-bench`, `lume`. **Deprecated:** cuabot, cua-computer, cua-computer-server, cua-agent, cua-som, cua-core, cua-bench-ui, cua-sandbox-apps, @trycua/core, lumier, and several Docker images. — [GitHub README](https://github.com/trycua/cua)

### Inferences
- Moving the main product (Spaces) from MIT to FSL is a typical "open core with delayed open source" step. It stops competitors from hosting it while keeping the code readable. This happened in 2025–2026, so anyone who built on the 2025 MIT SDK (`cua-agent` / `cua-computer`) now depends on deprecated packages.

### Gaps
- No date was found for when FSL was introduced.

## Pricing of the cloud offering

### Takeaway
No public per-hour sandbox price exists as of Dec 2026. The older hosted per-hour "Fleet" rate has been withdrawn. Public pricing now covers only **Cua Spaces**, which runs on your own computers (Free / $18 per month Pro / $30 per seat per month Teams). **Cua Cloud** offers dedicated Apple-silicon macOS pools with a 24-hour minimum lease, and its prices are given only on a sales call.

### Cited Findings
- **Spaces Free ($0):** no account needed to start (an account is needed for sharing and remote use). Up to 2 computers in use at once, 20 remote hours per month. — [cua.ai/pricing](https://cua.ai/pricing)
- **Spaces Pro:** $15/month billed yearly ($180/year) or $18/month billed monthly. One person, up to 5 computers at once, 200 remote hours per month. Expiring share links and a 90-day audit history are "Coming soon". — [cua.ai/pricing](https://cua.ai/pricing)
- **Spaces Teams:** $25/seat/month billed yearly ($300/seat/year) or $30/seat/month. 1–100 seats, and each seat adds 5 computers and 200 remote hours to a shared pool. Adds shared team computers, roles and device approval. SSO and audit export are not included yet. — [cua.ai/pricing](https://cua.ai/pricing)
- Remote hours count only time spent using your computers from elsewhere. Local use is free. Nothing is cut off over the limit, and the app shows an upgrade notice instead. No trial. — [cua.ai/pricing](https://cua.ai/pricing)
- On the pricing page, Cua does **not** host or rent the computers for Spaces. Your cloud provider bills you for any VMs. — [cua.ai/pricing](https://cua.ai/pricing); [cua.ai](https://cua.ai/)
- **Cua Cloud:** "A dedicated pool of Apple silicon for your AI agents, computer-use evals and CI". Plans are Day Pass (24-hour minimum lease, which follows Apple's macOS licence), Starter / Team / Scale (monthly, unmetered), Per-Minute CI (waitlist) and Enterprise. **Prices are not listed and are "shared on the setup call".** macOS 26 and 27, US data center, "No other customer runs on your pool." First teams onboard in January 2027. SOC 2 Type 1 is complete, and the Type 2 audit period runs to Feb 2027. — [cua.ai/cloud](https://cua.ai/cloud)
- Third-party comparison: "Its earlier hosted Fleet rate is no longer published, so no managed-compute estimate is shown." — [Agent37 compare](https://www.agent37.com/compare/cua)
- Cua's own open-source sandbox framework runs Docker, QEMU and Apple VZ sandboxes locally for free. — via search summary of [cua.ai](https://www.cua.ai) (homepage text varies between fetches)

### Inferences
- The business model has moved from usage-based hosted sandboxes (Linux/Windows/macOS, 2025) toward (a) seat-based SaaS for Spaces on your own hardware and (b) high-touch dedicated Mac pools. Pay-as-you-go hosted Windows or Linux desktops no longer appear to be a public Cua product.

### Gaps
- Historical 2025 hosted sandbox prices (per hour or credits by OS and size) could not be recovered because the Wayback Machine is not reachable from this tool. Cua Cloud prices are not public.

## Maturity: stars, releases, users, benchmarks, hackathons

### Takeaway
By open-source measures it is very active and popular: about 35.7K stars, 2.7K forks, 8K+ commits, about 1,300 GitHub releases in under 2 years, and several releases a day. All products are still pre-1.0 (Spaces v0.41, SDK v0.31, Lume v0.11, Driver v0.75) and the product line has been rebuilt more than once. Cua publishes its own benchmark (Cua Bench) and no headline OSWorld score of its own.

### Cited Findings
- trycua/cua: **35,670 stars, 2,669 forks, 1,684 open issues**, MIT, last push 2026-12-14. — GitHub API, 2026-12-14; [GitHub](https://github.com/trycua/cua) (shows 35.7k / 2.7k / 8,157 commits)
- **About 1,306 GitHub releases and about 1,645 tags.** About 170 contributors, counting anonymous ones. — GitHub API pagination, 2026-12-14
- Latest versions (Dec 2026): `cua-spaces-v0.41.71` (2026-12-11), `cua-spacesd-v0.19.5` (2026-12-13), `cua-sdk-v0.31.22` (2026-12-11), `lume-v0.11.0` (2026-12-12), `cua-driver-rs-v0.73.7` (2026-12-08; nightly 0.75.5), `bench-v0.4.36` (2026-12-10). About 60 releases between 2 and 13 December 2026. — GitHub API releases, 2026-12-14
- The "Used in projects from" logo wall shows OpenAI, Meta, Microsoft, Google DeepMind, NVIDIA, Vercel, DeepSeek, Nous Research, Qwen Code, Factory, Scale AI, Open Interpreter, OpenClaw, Snorkel AI, Agents' Last Exam. The logos link to repos or blogs that *use* Cua, so they do not show paying customers. — [cua.ai](https://cua.ai/)
- **Cua Bench** headline: "The best frontier agent clears just 6 of 25 expert KiCad tasks". Claude Fable 5 and GPT-5.5 each scored 6/25. Gemini 3.5 Flash, Sonnet 4.5, Haiku 4.5, Gemini 3.1 Pro and GPT-5.6 Sol each scored 5/25. Opus 4.8 and Meta Muse Spark 1.1 scored 4/25. A Snorkel × Cua report is linked. — [cua.ai/cuabench](https://cua.ai/cuabench)
- On OSWorld, Cua documents *how to run* OSWorld-Verified (369 tasks) through a HUD integration. No Cua-agent OSWorld score was found. — [Cua × HUD blog](https://www.cua.ai/blog/hud-agent-evals); [Cua docs: OSWorld-Verified](https://cua.ai/docs/agent-sdk/benchmarks/osworld-verified)
- Vendor claim (AI Engineer World's Fair 2026 talk): switching an agent's computer tool to Cua Driver raised the pass rate from 62% to 80% and used 34% fewer tokens. — [AI Engineer talk "Computer-use 2.0"](https://ai.engineer/talks/computer-use-2-0-agents-just-got-multi-cursor) (via search summary; not independently verified)
- **Hackathons:** "Computer-Use Agents SOTA Challenge" (Aug–Sep 2025), with a Hack the North track (top team got a guaranteed YC partner interview) and a Global Online track co-run with Ollama (MacBook Air M4 first prize). The Hack the North winner scored 68.3% on the public-benchmark judging. Sources disagree on the deadline (Sept 15 vs Sept 22). — [cua.ai/blog/cua-hackathon](https://cua.ai/blog/cua-hackathon); [cua.ai/hackathon](https://cua.ai/hackathon); [Hack the North recap](https://cua.ai/blog/hack-the-north); [HF blog](https://huggingface.co/blog/dhruv3006/computer-use-agents-hackathon)
- The Homebrew cask `cuadriver` shows very low install counts, which suggests most installs go through other channels or adoption is still early. — [formulae.brew.sh](https://formulae.brew.sh/cask/cuadriver) (via search summary)
- Cua Spaces needs macOS 26+. Lume runs macOS/Linux VMs on Apple Silicon. — [GitHub README](https://github.com/trycua/cua)

### Inferences
- The high release count reflects automated per-package release trains, not big milestones. Pre-1.0 version numbers and the deprecation of the whole 2025 SDK mean the APIs are not stable. Anyone building on Cua should expect breaking changes.
- The star count is high for a two-year-old project. Star counts can be inflated, though, and the HN moderator noted launch-day boosting (see below).

### Gaps
- No named paying customers or revenue figures were found.
- No independent OSWorld or other third-party benchmark result for a Cua agent was found.
- No PyPI or npm download numbers were collected.

## Community reception

### Takeaway
Hacker News reception was strongly positive on two launches (172 and 192 points). There were real complaints about early reliability, telemetry being on by default, and a launch-day astroturfing flag. No substantial Reddit or independent review coverage turned up.

### Cited Findings
- **Launch HN (23 Apr 2025): 172 points, 73 comments.** Pitched as a Docker-like runtime for agents to run full OSes in lightweight VMs on Apple's Virtualization.Framework, growing out of Lume. Use cases given: Tableau, Photoshop batch edits, Fusion 360, legacy ERP. — [HN 43773563](https://news.ycombinator.com/item?id=43773563)
- In the same thread, one early tester reported the agent typing in the wrong place and that "cua can't interact with the VM at all". Founders pointed to a GitHub issue. — [HN 43773563](https://news.ycombinator.com/item?id=43773563)
- In the same thread, a user flagged new accounts as possible boosters. Moderator dang said the founders had asked friends and batchmates to comment (not AI-generated) and told them to stop. Another commenter alleged Reddit promotion, which was not verified. — [HN 43773563](https://news.ycombinator.com/item?id=43773563)
- Founders noted Apple's licence limits macOS VMs to 2 at a time per Mac, which constrains multi-VM designs. — [HN 43773563](https://news.ycombinator.com/item?id=43773563)
- **Show HN: Cua Driver ("Drive any macOS app in the background without stealing the cursor"): 192 points, 43 comments**, roughly May 2026 (the page said "about seven months" ago; exact date not shown). Uses SkyLight event posting (a private Apple framework) and a yabai-style focus-without-raise. Praise included "one of the coolest hacks I've seen recently". The main criticism was **telemetry on by default** ("If you enable telemetry by default I will do my best to never use your product"). The author said only command-level events are sent and no screenshots, keystrokes or prompts. — [HN 47936312](https://news.ycombinator.com/item?id=47936312)
- Driver limitations raised there: macOS 14+, Windows not yet available at the time, Chromium and Electron apps need accessibility tree plus screenshots, CAD and Blender apps expose little accessibility data, and dependence on the private SkyLight API may be fragile. — [HN 47936312](https://news.ycombinator.com/item?id=47936312)
- Other HN posts exist (Show HN Cua-Bench, App-Use), but exact dates and scores were not verified. — [news.facts.dev topic page](https://news.facts.dev/topic/cua)

### Inferences
- The private-API approach (SkyLight) is a key technical and business risk for Apple-side use: a macOS update could break it, and it would not be allowed in Mac App Store apps.

### Gaps
- No meaningful Reddit threads, X sentiment summary, G2 reviews or press articles (TechCrunch and similar) were found in this pass.

## Competitors and alternatives

### Takeaway
Cua's niche is **local, native-desktop computer use, especially macOS** (background driver on your own Mac, Apple-silicon VMs, dedicated Mac pools) plus an open benchmark. Most competitors are either model vendors' agent tools (Anthropic, OpenAI) or Linux/browser-first cloud sandboxes (E2B, Daytona, Browserbase, Scrapybara, Simular Box).

### Cited Findings
- HN commenters at launch compared Cua with e2b's computer-use offering, AgentDesk, Arrakis and pig.dev, and asked why plain Docker wouldn't do. The founders said Cua's difference was native macOS VMs plus an agent SDK. — [HN 43773563](https://news.ycombinator.com/item?id=43773563)
- The Cua Driver Show HN credited OpenAI's Codex computer-use release as the inspiration. Vercel agent-browser and browser-use CLIs, and tart.run (macOS VMs), came up as alternatives. — [HN 47936312](https://news.ycombinator.com/item?id=47936312)
- E2B Desktop runs an Ubuntu desktop (Chrome/Firefox) in Firecracker microVMs. Daytona offers Linux and Windows desktops over noVNC with snapshots and fork. Simular Box is a cloud computer that Claude Code, Codex, Cursor and ChatGPT share via one remote MCP server. Modal is the pick when GPUs are needed. — [Upstash 2026 sandbox comparison](https://upstash.com/blog/ai-agent-sandbox-providers-compared-2026); [Simular: Daytona alternatives](https://www.simular.ai/alternatives/daytona-alternatives-for-ai-agents); [Modal resource](https://modal.com/resources/best-code-execution-sandboxes-browser-use-agents)
- Cua's own positioning: "Built for Claude Code, Codex, OpenClaw, and any computer-use agents". It sits under the model vendors' agents as infrastructure, not as a rival model. — [YC page](https://www.ycombinator.com/companies/cua)
- Cua Bench evaluates Anthropic, OpenAI, Google and Meta models side by side, so Cua works as a neutral harness. — [cua.ai/cuabench](https://cua.ai/cuabench)

### Inferences
- How Cua differs: (1) macOS-first, with Apple-silicon VMs via Lume and a 24-hour-lease Mac pool, which Linux-first sandbox vendors mostly lack; (2) a background driver that shares the user's own Mac without taking the cursor; (3) open code (MIT/FSL) and an open benchmark. Weaknesses compared with cloud sandboxes: no public pay-as-you-go hosted pricing, Apple's 2-VM-per-Mac and 24-hour-lease licensing limits, and reliance on private macOS APIs.
- Anthropic computer use and OpenAI's CUA/Operator are model-side tool APIs that need an environment. Cua supplies the environment, so they work as complements as much as competitors. This is inferred from Cua's own positioning and was not verified in vendor docs during this pass.

### Gaps
- I did not fetch primary docs or Dec 2026 pricing for Anthropic computer use, OpenAI Operator/CUA, Browserbase, Scrapybara or Microsoft UFO, so no sourced feature or price comparison is available for them. Scrapybara and Browserbase did not appear in the comparison results. Whether Scrapybara is still operating in Dec 2026 was not checked.
- No Apple-native alternative (for example Apple Shortcuts/App Intents-based agent control, or Apple's own agent frameworks) was researched in this pass.
