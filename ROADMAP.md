# CAOCAP Roadmap

**CAOCAP is an Apple-first, local-AI computer-use agent that controls other agents (Codex, Claude Code, T3, OpenCode, Hermes and similar). You draw, and CAOCAP sends the drawing to the right agent for the job.**

First goal: build a small game just by drawing.

1. **Draw** — draw a character and the ground; the iPad sends a snapshot to the Mac, where Codex / Claude Code makes it playable.
2. **Play** — the AI makes the drawing playable.
3. **Rules** — add game rules by drawing.
4. **Share** — share the game with others.

## Architecture

- **100% offline, zero backend.**
- iPad, iPhone and Mac connect over the local network.
- Apple's on-device AI handles ~90% of the work.
- The Mac relays heavy prompts to the user's own Codex / Claude Code and sends replies back to the iPad (~10%), so the user's subscription covers LLM costs.
