# CAOCAP Roadmap

**CAOCAP is an Apple-first, local-AI computer-use agent that controls other agents (Codex, Claude Code, T3, OpenCode, Hermes and similar). You draw, and CAOCAP sends the drawing to the right agent for the job.**

First goal: build a small game just by drawing.

1. **Draw** — draw a character and the ground; the iPad sends a snapshot to the Mac, where Codex / Claude Code makes it playable.
2. **Play** — the AI makes the drawing playable.
3. **Rules** — add game rules by drawing.
4. **Share** — share the game with others.

## Architecture

- **v1 needs all three devices:** iPad (canvas), iPhone (AI chat beside the iPad), Mac (hub).
- **No backend of our own.** iPad, iPhone and Mac connect over the local network (Bonjour + Network.framework).
- **The Mac's agents understand the drawing.** The Mac sends it to the user's own Codex / Claude Code, which read Arabic and images, then sends the reply back to the iPad. The user's subscription covers LLM costs.
- **Apple's on-device AI only does light work.** It has no Arabic yet.
- **The Mac app ships outside the App Store** because it does computer use.
- **What you build runs natively.** The Mac builds your apps and games with Xcode and installs them on your iPad or iPhone, so there is nothing to host.
- **CAOCAP never needs a backend.** To share, you publish your creation to the App Store, or build it as a website hosted on your own Firebase (or another backend).
