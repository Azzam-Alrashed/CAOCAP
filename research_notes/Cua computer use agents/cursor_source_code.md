# Cua agent cursors: what the source code actually does

Research date: 2026-12-14. Source: `trycua/cua` at `main`, commit `35a52b1cc816f6b4f227ada223587ea7f91a4c53` (shallow sparse clone, read only, nothing built or run; clone deleted afterwards).
Link base: `https://github.com/trycua/cua/blob/main/` (abbreviated **G/** below). Line numbers are from that commit and may drift.

Purpose: borrow ideas for CoCaptain (blue iPadOS-style AI pointer) and later helper pointers on the CAOCAP canvas (Swift/SwiftUI, iPad).

---

## 0. Map of where things live

| Piece | Path | Language | License |
|---|---|---|---|
| Motion library (paths, timing, effects geometry) | `libs/cua-driver/rust/crates/cua-cursor-motion/` | Rust | **MIT** (own `LICENSE`, `Cargo.toml` `license = "MIT"`, every file `SPDX-License-Identifier: MIT`) |
| TypeScript port `@trycua/cursor-motion` (+ canvas player) | `libs/typescript/cursor-motion/` | TS | **MIT** (own `LICENSE`, `package.json` `"license": "MIT"`); `private: true`, not on npm |
| Motion design source ("motion lab") | `libs/cua-driver/tools/cursor-gallery/motion-lab/motion/*.js` | JS | No own license file; falls under repo root `LICENSE.md` = **MIT**. (Not read in detail; Rust/TS are ports of it.) |
| Overlay renderer core (shared by macOS/Windows/Linux) | `libs/cua-driver/rust/crates/cursor-overlay/` | Rust + tiny-skia | **MIT** (workspace `libs/cua-driver/rust/Cargo.toml:25` `license = "MIT"`, files SPDX MIT). Bundled font `assets/Inter.ttf` is **OFL** (`assets/Inter-OFL.txt`) |
| Cursor visibility lifecycle (15 s idle, 180 ms fade) | `libs/cua-driver/rust/crates/cua-driver-core/src/agent_cursor.rs` | Rust | **MIT** |
| macOS overlay window (NSWindow + render thread) | `libs/cua-driver/rust/crates/platform-macos/src/cursor/overlay.rs` | Rust (objc msg_send) | **MIT** |
| Default cursor artwork generator | `libs/cua-driver/rust/crates/cursor-overlay/assets/build_default_theme.py` | Python | **MIT** (in the MIT crate) |
| Spaces Presence wire model | `libs/cua/proto/cua/env/v1/presence.proto`, `common.proto` | protobuf | **MIT** (`libs/cua/Cargo.toml` workspace `license = "MIT"`; no separate file) |
| Spaces Presence server (`cua-spacesd`) | `libs/cua-spacesd/crates/cua-spacesd-desktop/src/grpc/presence.rs`, `libs/cua-spacesd/crates/cua-spacesd/src/presence.rs` | Rust | **FSL-1.1-MIT** (`libs/cua-spacesd/LICENSE`; SPDX headers) — source-available, non-compete; each version becomes MIT 2 years after release |
| **Swift example** that draws Cua cursors on a canvas (very relevant to us) | `examples/infinite-canvas-swift/Sources/CanvasModel/Presence.swift`, `.../InfiniteCanvasApp/Cursor/AgentCursorLayer.swift` | Swift / Core Animation | **FSL-1.1-MIT** (`examples/infinite-canvas-swift/LICENSE`, SPDX headers) |
| Named-colour demo (crimson, amber, ...) | `examples/driver/jukebox/orchestrator/src/main.rs`, `examples/driver/multi-cursor/` | Rust | No license file in those folders, so root `LICENSE.md` (MIT) presumably applies — not 100% verified |

**License bottom line:** everything about *motion math* and *how the driver's overlay draws cursors* is MIT (copy freely with the copyright notice). The *Swift canvas example* and the *Spaces Presence server* are FSL-1.1-MIT: reading them for ideas is fine; copying code into a commercial product is allowed unless it is a "Competing Use" (a product substituting for Cua's). Safest: reimplement from the MIT pieces and treat FSL code as reference only.

---

## 1. `cua-cursor-motion` (Rust, MIT)

README: G/libs/cua-driver/rust/crates/cua-cursor-motion/README.md

### 1.1 Architecture: plan once, play by time
- A move is planned **once** as a list of timed samples at **120 Hz**; the renderer only advances a clock and linearly interpolates between two samples, so any frame rate plays the same motion. `plan.rs:5-8`, `DT_MS = 1000.0 / 120.0` at `plan.rs:30`.
- `Sample = { t (s), x, y, heading }`; `Trajectory = { samples, arrival_t, snap_t, target, target_known, effects, trail, style }` (`plan.rs:432-459`).
- `sample_at(t)`: binary search + lerp of x/y, heading lerped along the shortest angle (`plan.rs:471-490`):
  ```rust
  let idx = self.samples.partition_point(|s| s.t <= t);
  let a = self.samples[idx - 1]; let b = self.samples[idx];
  let f = (t - a.t) / (b.t - a.t);
  Sample { t, x: lerp(a.x, b.x, f), y: lerp(a.y, b.y, f),
           heading: a.heading + wrap_angle(b.heading - a.heading) * f }
  ```
- `velocity_at(t)`: central difference over ±8 ms (`plan.rs:493-501`). Used by glow.
- Inputs: `MoveRequest { from, from_heading, to, end_heading, target: Option<[x,y,w,h]>, seed, reduced_motion }` (`plan.rs:505-521`). With no target rect a **24 pt box** is assumed (`DEFAULT_TARGET_PT`, `plan.rs:33`).
- `arrival_t` = first sample within **1 pt** of the final point (`ARRIVAL_TOLERANCE_PT`, `plan.rs:36`, `arrival_time` at `plan.rs:745-750`). The driver clicks at arrival and lets the overshoot/settle keep playing *during* the click.

### 1.2 The six styles (`style.rs`, `spec.rs:150-210`, `plan.rs`)
Three are declarative "specs", three are small simulations.

| Style | Path | Speed curve (ease) | Settle | Native duration | Default effects |
|---|---|---|---|---|---|
| `signature_arc` (**default**) | Cua bezier, arc 0.16, flow 0.15 | min-jerk | FollowThrough 1.8 % of distance, max 8 pt, peak at 0.82 | Fitts ×1.1 | none |
| `spring_settle` | arc 0.12, flow 0 | min-jerk (glide ends at 68 % of time) | Spring: amp 5 %, max 6 pt, 1.3 cycles, decay 2.6, starts 0.55 | Fitts ×1.35 | glow + squish |
| `comet_swoop` | arc 0.24, flow 0.2 | in-out cubic | none | Fitts ×1.15 | **trail** + ripple |
| `magnetic` | quadratic bow 4 % | simulated: accelerate, then pulled into a 40 pt capture radius | — | simulated | magnet glow + ripple |
| `adaptive` | picks: target < 16 pt → precise-click; distance > 900 pt → keynote-swoop; else Fitts min-jerk with 2 % bow | | | | squish |
| `classic` | Dubins arc–straight–arc, turn radius 80 pt | smootherstep speed envelope 300→900→200 pt/s | damped spring k=400, c=17 (at spring 0.72), impulse 0.8 | speed-based | none |

Spec excerpt (`spec.rs:176-205`):
```rust
MotionStyle::SignatureArc => Some(base(
    PathShape::Arc(knob_shape(params, 0.16, 0.15)), Ease::MinJerk,
    Settle::FollowThrough { amount: 0.018, max_pt: 8.0, at: 0.82 },
    Duration::fitts(1.1))),
MotionStyle::CometSwoop => Some(base(
    PathShape::Arc(knob_shape(params, 0.24, 0.2)), Ease::InOutCubic,
    Settle::None, Duration::fitts(1.15))),
```
Default knobs (`params.rs:49-66`): `start_handle 0.3, end_handle 0.3, arc_size 0.25 (= "use the style's own arc"), arc_flow 0, spring 0.72, glide_duration_ms 0, peak_speed 900, min_start_speed 300, min_end_speed 200, turn_radius 80`.

### 1.3 Path math (`path.rs`) — cubic bezier, not a spring
- **Cua bezier** (`cua_path`, `path.rs:139-160`): control points sit along the chord at `start_handle` / `1-end_handle`, pushed sideways by `arc_size × distance`; `arc_flow` shifts the bend toward start (-1) or end (+1):
  ```rust
  let deflection = len * shape.arc_size;
  let flow = (shape.arc_flow + 1.0) / 2.0;
  let c1d = deflection * (1.0 - 0.5 * flow);
  let c2d = deflection * (1.0 - 0.5 * (1.0 - flow));
  let c1 = Pt::new(a.x + dx*shape.start_handle + px*c1d, a.y + dy*shape.start_handle + py*c1d);
  let c2 = Pt::new(b.x - dx*shape.end_handle + px*c2d, b.y - dy*shape.end_handle + py*c2d);
  Path::new(cubic(a, c1, c2, b), 256)
  ```
- **Which side it bends**: `natural_side` = bend **upward** for horizontal moves (left→right uses -1, right→left +1), `path.rs:182-188`.
- **Arc-length table** (256 steps) so the ease acts on *distance travelled*, not on bezier parameter (`Path::new`, `at_fraction`, `path.rs:23-91`). Values outside [0,1] extrapolate along the end tangent — that is how overshoot leaves the curve and comes back.
- **Bow**: quadratic with apex `amount × distance` at the midpoint (`path.rs:163-169`). **Straight**: lerp.

### 1.4 Speed curves (`ease.rs`)
`linear`, `min_jerk` (`t³(10 − 15t + 6t²)`, "relaxed human reach"), `smootherstep`, `in_out_cubic`, `in_out_sine`, `out_cubic`, CSS `cubic_bezier` (solved by 52-step bisection for cross-language bit-identity, `ease.rs:33-55`).

**Overshoot ("follow-through")** = base ease + a smooth bump that peaks at `over_at` and returns to 0 (`ease.rs:91-99`):
```rust
let bump = move |tau: f64, at: f64| {
    let a = (at * 10.0).max(1.5); let b = ((1.0 - at) * 10.0).max(1.5);
    let peak = (a/(a+b)).powf(a) * (b/(a+b)).powf(b);
    (tau.powf(a) * (1.0 - tau).powf(b)) / peak };
move |tau| base(tau) + over * bump(tau, over_at)
```
Overshoot amount is capped: `over = amount.min(max_pt / distance)` (`plan.rs:181`), so long moves never overshoot more than 8 pt.

**Spring settle** = a damped sine added after `start`, faded in by smootherstep and forced to zero at the end by `(1-u)²` (`ease.rs:102-118`):
```rust
let u = (tau - start) / (1.0 - start);
let ramp = smootherstep((u / 0.18).min(1.0));
base(tau) + (amp * ramp * (-decay*u).exp() * (2.0*PI*cycles*u).sin() * (1.0-u).powi(2))
          / ((-decay * 0.12).exp() * 0.77).max(1e-6)
```

### 1.5 Seven timing modes (`style.rs:117-185`, `plan.rs:150-159, 378-425`)
| Mode | Rule |
|---|---|
| `native` | the style's own duration |
| `fitts` | `150 + 120·log2(D/W + 1)` ms, clamped 300–1000. `W` = target's smaller side (min 4 pt) |
| `fixed` | `glide_duration_ms`, or **1430 ms** when 0 ("the Codex-style spring cursor") |
| `relaxed` / **`steady` (default)** / `calm` | native duration but **at least 450 / 600 / 750 ms**, and the ease is replaced by **in-out sine** |
| `deliberate` | `400 + 120·log2(D/W + 1)` ms, clamped 450–1300 |

Floor-mode code (`plan.rs:381-385`):
```rust
if let Some(floor) = params.timing.floor_ms() {
    let ms = spec.duration.ms(ctx.d(), ctx.target_width());
    spec.duration = Duration::Fixed { ms: ms.max(floor) };
    spec.ease = Ease::InOutSine;
}
```
Worked numbers (default 24 pt target): a 500 pt comet_swoop → `150+120·log2(21.8)` ≈ 684 ms × 1.15 ≈ **786 ms**; a 100 pt hop → ≈ 434 × 1.15 ≈ 499 ms → **stretched to 600 ms** by `steady`.

Other timing models in the lab-ported generators: keynote-swoop `350 + 0.35·D` ms (450–1100), lab Fitts `50 + 150·log2(D/W+1)` (180–1400) (`plan.rs:263-304`).

### 1.6 Heading (the arrow turns to face travel)
- Convention: **rest heading = π/4** (tip up-left, like a system arrow); artwork rotated by `heading − π/4` (`plan.rs:566-567`).
- `Heading::Tangent`: target rotation follows the velocity direction, weighted by speed so slow motion stays upright (`w = clamp((speed−40)/260, 0, 1)`), then low-passed with `k = 1 − e^(−22·dt)` (~45 ms time constant). After the move, extra samples (up to 36 × 8.3 ms) let the heading relax back to rest. `plan.rs:683-731`:
  ```rust
  let w = ((speed - 40.0) / 260.0).clamp(0.0, 1.0);
  wrap_angle(vy.atan2(vx) - TIP_ANGLE) * w      // TIP_ANGLE = -0.75π
  ...
  let k = 1.0 - (-step * 22.0).exp();
  rot += wrap_angle(want - rot) * k;
  ```
- `magnetic` and reduced motion use `Heading::Fixed` (never rotates).

### 1.7 Magnetic simulation (`plan.rs:209-248`)
Plain integrator at 120 Hz: accelerate at 7000 pt/s² up to 1500 pt/s, but cap speed to `300 + 5.5·remaining` so it slows approaching a **40 pt capture radius**; inside it, speed grows by `26000 · 0.45 · radius/remaining` per second (pulled in). `snap_t` = moment of capture → drives the magnet glow.

### 1.8 Classic (Dubins + spring) (`plan.rs:757-864`, `dubins.rs`)
1:1 port of the original **Swift** `AgentCursorRenderer` (comment `dubins.rs:4-5`). Speed envelope `30u²(1−u)²/1.875` between floors and 900 pt/s peak; then an explicit spring with 4 sub-steps per 8.3 ms frame:
```rust
vx += (-SPRING_K * ox - spring_c * vx) * sdt;   // SPRING_K = 400
ox += vx * sdt;                                 // spring_c = 17 * spring / 0.72
if ox.hypot(oy) < 0.3 && vx.hypot(vy) < 2.0 { break; }
```

### 1.9 Seeded randomness (`rng.rs`)
FNV-1a hash of the seed string (UTF-16 units) → **mulberry32** PRNG, bit-identical to the JS lab. Seed in the driver = `"<cursor_id>|<move counter>"` (`cursor-overlay/src/render_state.rs:968`). Same seed ⇒ same motion (tested, `plan.rs:977-985`). Only `keynote_swoop` actually draws a random number (arc 0.25–0.35, `plan.rs:285`), so most styles are deterministic anyway.

### 1.10 Reduced motion (`plan.rs:38-39, 548-563`)
`reduced_motion: true` ⇒ **straight line, min-jerk, 120 ms, no effects, fixed heading**. The library does *not* read any OS setting; the caller decides (see 3.8).

### 1.11 Effects geometry (`effects.rs`) — the library returns shapes, you paint them
All drawn in the cursor colour **lifted 45 % toward white** (`effect_rgb`, `effects.rs:259-263`).

| Effect | Numbers |
|---|---|
| **Comet trail** | looks back **0.18 s**, 26 round-capped segments, width 2 pt (tail) → 12 pt (head), opacity up to 0.38 falling with position², fades in until the trail is 60 pt long; anchored on the arrow **body 16 pt behind the tip** and drawn **under** the cursor so the tip stays clean (`TrailSpec::default`, `effects.rs:36-48`) |
| **Speed glow** | radial gradient, alpha `min(speed·0.00014, 0.42)`, radius `30·(1+min(speed·0.00024, 0.44))`, offset up to 18 pt *behind* the motion (`effects.rs:111-129`) |
| **Magnet glow** | 3 rounded-rect strokes (14/8/3 pt, alpha 0.1/0.22/0.9) 6 pt outside the target, fades over 0.7 s after capture |
| **Click ripple** | ring radius 8→52 pt (out-cubic), stroke 5→1 pt, alpha 0.75→0, **0.52 s**, drawn **over** the cursor (`effects.rs:178-191`) |
| **Click squish** | cursor scales down 12 % in 50 ms while pressed (90 ms), then springs back over 0.22 s with a 1.5π cosine (`effects.rs:195-207`) |

Trail code (`effects.rs:133-163`), the core idea:
```rust
let anchor_at = |k: f64| { let s = traj.sample_at(t - spec.secs + spec.secs * k);
                           anchor(s.x, s.y, s.heading, spec.anchor_offset) };
...
width: spec.tail_width + (spec.head_width - spec.tail_width) * k,
alpha: spec.alpha * k * k * fade,
```
`linger(traj)` keeps the trajectory alive after the last sample until the trail has caught up and the magnet glow faded (`effects.rs:246-256`).

### 1.12 Tests
Golden trajectories in `fixtures/golden.json` must be reproduced by the TS port within 1e-6 pt; parity with the JS motion lab within 0.5 pt (`tests/golden.rs`, `tests/motion_parity.rs`).

---

## 2. TypeScript port `@trycua/cursor-motion` (MIT)
Location: G/libs/typescript/cursor-motion/ (README, `src/*.ts`). Not published to npm (`"private": true`); you vendor the built single file.

- Files mirror the Rust crate 1:1: `dubins.ts, ease.ts, effects.ts, geom.ts, params.ts, path.ts, plan.ts, rng.ts, spec.ts, style.ts`, plus `render.ts` (canvas player) and `driver.ts` (prints matching `cua-driver` CLI snippets).
- Golden test replays every Rust case; worst deviation 5e-10 pt (README "Tests").
- **`render.ts` is the most readable reference renderer** (G/libs/typescript/cursor-motion/src/render.ts):
  - Cursor path on a 128-unit canvas, hotspot (55, 30), drawn at **42 pt** (`CURSOR_DISPLAY_SIZE`), fill Cua blue **#5ec0e8**, **5-unit white outline**, plus **8 stacked translucent strokes as glow** (widths 44→7 units, opacity 0.02→0.095) (`render.ts:27-45`, `drawCursor` at `69-109`).
  - Draw order per frame: scene → effects *under* (glow, trail, magnet) → cursor → effects *over* (ripple) (`paint`, `render.ts:325-346`).
  - **Idle float**: 4 s loop; `dx = 5·sin a`, `dy = 6·cos a − 5`, tilt `2.5°·cos a` (canvas units, ×42/128 to points) (`render.ts:81-86`).
  - `MotionPlayer.moveTo()` returns a Promise that resolves **at arrival**, then fires the click (ripple/squish) while the settle keeps playing (`render.ts:245-304`). Frame `dt` capped at 0.1 s.
  - Reduced motion is a per-move option the *caller* passes; the player does not read `prefers-reduced-motion` (grep found no `matchMedia`).
  - Note: `render.ts`'s `CURSOR_PATH` is the original 45° "dart"; the driver's current artwork rotates it 20° clockwise to stand upright like the system arrow (`build_default_theme.py:202-245`).

---

## 3. The overlay renderer that actually draws agent cursors (MIT)

It is **Rust, not Swift**: shared core `cursor-overlay` + thin platform adapters. On macOS: a transparent, click-through `NSWindow`; a GCD background thread renders each frame into a `tiny_skia::Pixmap` → `CGImage` → `CALayer.contents` (G/libs/cua-driver/rust/crates/platform-macos/src/cursor/overlay.rs:4-17).

### 3.1 Window & frame rate (macOS)
- `setIgnoresMouseEvents: true`, `setSharingType: 1`, **window level 0 (normal)**, collection behaviour joins all Spaces (`overlay.rs:1014-1027`).
- **~60 fps** while pixels change (`target_frame_ms = 16 ms`), parks (no redraw) at rest; hover poll every 80 ms (`overlay.rs:1148-1149`). The 120 Hz trajectory is sampled at render time.
- **Z-order**: overlay sits exactly **one level above the window the agent is acting on** (so other apps in front still cover it); with no target, top of the normal band, never permanently "always on top" (G/libs/cua-driver/rust/crates/cursor-overlay/src/z_order.rs:4-38).

### 3.2 Shape and size
- Theme `cua.default`, 128-unit canvas, `DISPLAY_SIZE = 42 pt`, default fill `[94,192,232]` = **#5EC0E8** (G/libs/cua-driver/rust/crates/cursor-overlay/src/theme.rs:21-24).
- Artwork authored as dotLottie and compiled to a vector `.cua-theme` (no runtime Lottie parsing); only the Cua-blue "palette key" is recoloured per session, white outline stays (`assets/README.md`).
- Body = fill + white stroke 5; glow = 8 strokes of the same path (`build_default_theme.py:258-289`). Animations exist for `action_idle/observe/click/drag/scroll/text/key/navigate/app/transfer/record/system` at 30 fps (`build_default_theme.py:28, 616-632`), **but** the current default never shows action marks: "whatever the agent does... the cursor stays the plain arrow" (G/libs/cua-driver/rust/crates/cursor-overlay/src/cursor_options.rs:6-25).
- Default extras (`cursor_options.rs:94-100`): **float on, halo on, rotate = heading**.
  - **Halo**: radial glow radius 14 pt, peak alpha 0.11, stops (0→1, 0.45→0.55, 1→0) (`cursor_pose.rs:137-141`).
  - **Float**: 4 s loop, sway ±1.6 pt, bob ±2 pt, lifted 1.6 pt, tilt ±2.5° (`cursor_pose.rs:24-32`).
  - **Rotate**: `heading` (tip follows path) / `lean` (max 30°, 15° while dragging, `tanh`-softened) / `off`. Hops **< 40 pt never rotate**; rotation ramps in 0.15 s and out 0.25 s (stretched for big turns) and is **exactly upright at arrival** (`cursor_pose.rs:118-124, 180-224`).

### 3.3 "Settle before click"
Three cooperating rules:
1. **Release at arrival, keep animating**: the action (click) fires at `arrival_t`; overshoot/bounce play during it (`render_state.rs:785-835`). With floor timings (`steady` etc.) the click fires at the *native* arrival time, so stretching a short hop for the viewer never delays the real action (`release_time`, `render_state.rs:1185-1206`).
2. **Float settles to exactly 0** before the hotspot arrives (ramps 0.25 s in / 0.35 s out), **holds at 0 for 0.5 s** after a click/press/typing, then eases back in over 0.8 s (`cursor_pose.rs:34-45, 92-116`). Purpose: "clicks land where they did".
3. A click that arrives while a move is still settling onto the same point (≤ 2 pt) does not snap the cursor; the settle finishes on its own (`render_state.rs:1020-1027`).
Also: `dwell_after_click_ms` default **80 ms**, `press_duration_ms` **120 ms** (`motion.rs:66-80`; lineage credits trope-cua's C# `AgentCursorMotion.cs`, MIT).

### 3.4 Colour per session
`session_fill_rgba(session_id)` (`theme.rs:26-78`):
```rust
const SESSION_CURSOR_FILLS: &[[u8; 4]] = &[
    [178,132,255,255], [247,132,170,255], [96,218,174,255], [244,178,66,255],
    [76,204,224,255],  [221,113,236,255], [232,82,98,255],  [184,220,54,255],
    [80,126,236,255] ];
```
- `""`/`"default"` → Cua blue #5EC0E8. Otherwise: numeric suffix (`agent-3`) → index 2; single-letter suffix (`a`, `b`) → letter index; else FNV-1a hash mod 9. Agents cannot pick their own colour ("without accepting an agent-controlled styling argument").
- **The names** (crimson, amber, aqua, mint_lime...) are **not in the driver**; they appear in the example `examples/driver/jukebox/orchestrator/src/main.rs:54-64`, which maps them to the same nine colours: crimson #e85262, amber #f4b242, aqua #4ccce0, mint_lime #60daae, orchid #dd71ec, soft_purple #b284ff, rose_gold #f784aa, chartreuse #b8dc36, cobalt #507eec. Its comment cites `Palette::for_instance(session)` (name picks colour directly), which no longer exists in the current overlay — the example docs look stale; today a name is just hashed.
- Effect colours = fill lifted 45 % toward white (1.11).

### 3.5 Name badge ("session badge") rules
Mode `cursor.badges`, default **`minimal`** (G/libs/cua-driver/rust/crates/cursor-overlay/src/badge_mode.rs:12-18):
- **minimal**: no badge at rest; the session name shows **only on hover or while two or more agent cursors are on screen**; **never while the cursor is moving** (drops to 0 instantly on motion, fades back in over 0.2 s at rest). `render_state.rs:584-600, 670-676, 895-925`; peer count in `render_map.rs:197-207` (`peer_cursors_visible = shown >= 2`).
- **verbose**: name shows on reveal, holds **2 s**, fades **0.4 s** (smoothstep); delivery/target chips after actions; brief key-combo chip (e.g. ⌘C): 0.12 s delay, 0.08 s in, 0.5 s hold, 0.3 s out (`render_state.rs:48-65`).
- **off**.
- Geometry (G/libs/cua-driver/rust/crates/cursor-overlay/src/session_badge.rs:21-31, 365-382): pill centred horizontally under the cursor, **25 pt below**, height 28, fully rounded (radius = h/2), max width 188, label max 28 chars, Inter 11.5 pt, padding 10. Background = dark diagonal gradient tinted by the session colour; rim = white tinted 55 % to session colour; soft black shadow + session-colour glow. **Not rotated with the arrow.** Kept on screen by clamping 2 pt inside the display.
- Hover hit area = circle of radius 0.82 × 42 pt around the cursor, or the pill rect (`render_state.rs:740-767`).

### 3.6 Idle fade / removal
G/libs/cua-driver/rust/crates/cua-driver-core/src/agent_cursor.rs:124-160:
```rust
pub const AGENT_CURSOR_IDLE_TIMEOUT: Duration = Duration::from_secs(15);
pub const AGENT_CURSOR_FADE: Duration = Duration::from_millis(180);
...
if idle_secs <= fade_start { 1.0 } else if idle_secs >= fade_start + fade { 0.0 }
else { 1.0 - (idle_secs - fade_start) / fade }
```
- **15 s** without activity → linear fade over **180 ms**; reappears on next action. Moving, a click pulse, a held button or an active cue count as activity (`render_state.rs:870-886`).
- Session end → hidden **at once**. Each session's cursor is independent.
- The same 15 s is Spaces Presence's `AGENT_IDLE` (agent participant leaves with `TIMEOUT`), so local overlay and remote viewers hide an idle agent together.
- Human-relayed input never draws an agent cursor (`InputOrigin::Human`, `agent_cursor.rs:21-29`).

### 3.7 Click feedback
- Default style `signature_arc` has **no** click ripple/squish ("No click effect", `cursor_options.rs:17-18`); ripple/squish come from styles (comet_swoop, magnetic → ripple; spring_settle, adaptive → squish) or explicit `effects.ripple/squish = on`.
- Internal 0.25 s `click_t` pulse is used only as a "busy" flag in the current code (found no painting use).

### 3.8 Reduced motion in the overlay
`ReducedMotion { Auto (default), On, Off }` (`cua-driver-contract/src/cursor.rs:153-158`). The overlay only treats `On` as reduced (`render_state.rs:338-340`): then no effects, no float, still frame, 120 ms straight glides. **I found no code mapping `Auto` to the OS "Reduce Motion" setting** (GitHub code search for `accessibilityDisplayShouldReduceMotion` in the repo returned nothing), so `Auto` currently behaves like `Off`.

### 3.9 Multiple cursors
- One `RenderStateCore` per session key; insertion order = paint order (`render_map.rs:50`). No explicit z-sorting between agent cursors.
- A new cursor first appears **140 pt up-left of its first target** (flipped down-right near the top-left corner) and glides in, so the first move is visible (`SEED_OFFSET`, `render_map.rs:44, 160-183`).

---

## 4. Spaces Presence: how multiple cursors are represented
Wire model (MIT): G/libs/cua/proto/cua/env/v1/presence.proto, `common.proto:171-192`.
- `Principal { id, display_name, color "#RRGGBB" (preferred; server may substitute), kind HUMAN|AGENT }`.
- `Participant { participant_id, principal, joined_at }`.
- `CursorPosition { display_id, window (WindowRef, optional), position (Point, **normalized 0..1** in window or display), visible, shape (ARROW, TEXT, POINTER, RESIZE_*, WAIT, GRAB, ...), shape_source }`.
- Events: `PresenceJoined{participant, roster[ParticipantCursor]}`, `CursorMoved{participant_id, cursor, at}`, `CursorBatch{moves[], tick, at}`, `CursorShapeChanged`, `ParticipantLeft{participant_id, reason LEFT|DISCONNECTED|TIMEOUT|RUN_ENDED}`, `RosterHeartbeat`.

Server behaviour (FSL): G/libs/cua-spacesd/crates/cua-spacesd-desktop/src/grpc/presence.rs:7-72
- Cursors coalesced "latest wins", broadcast at **20 Hz** (`CURSOR_INTERVAL = 50 ms`); senders never get their own position back.
- **Colour assignment**: requested colour kept if unused, else first free of a 12-colour palette `#e6194b #3cb44b #4363d8 #f58231 #911eb4 #46f0f0 #f032e6 #bcf60c #008080 #9a6324 #800000 #000075` (`presence.rs:51-54, 327-352`). Driver agent cursors join with `session_fill_hex(cursor_id)`; the anonymous agent is "CUA agent", **#3b82f6** (`cua-spacesd-desktop/src/lib.rs:718-731`).
- Agents leave after 15 s idle; human cursors are broadcast hidden after 60 s.
- (A separate daemon-level presence in `libs/cua-spacesd/crates/cua-spacesd/src/presence.rs:24-26` has yet another 8-colour list — three palettes in total across the repo.)

How the **Swift canvas example** renders those 20 Hz updates smoothly (FSL; ideas only) — G/examples/infinite-canvas-swift/Sources/CanvasModel/Presence.swift:
- `CursorGlide`: **critically damped spring toward the latest target**, ω = 18 /s, exact closed-form step (stable at any dt, dt capped 0.1 s), snaps when within 0.25 pt and < 1 pt/s (`Presence.swift:192-230`).
- `CursorHeading`: low-pass of the heading toward velocity direction (+π), only above 60 pt/s; τ = 0.08 s while moving, 0.35 s back to rest π/4 (`Presence.swift:358-399`).
- `AgentStyle { fill, text, name }`; text colour black/white by contrast; grey `unassigned` colour until presence assigns one (`Presence.swift:40-86`).
- `AgentCursorLayer` (Core Animation): layer `position` = tip; art layer `anchorPoint` = hotspot (55/128, 30/128) so rotation pivots on the tip; name pill 11 pt semibold, corner radius 7, at offset (16, 22) from the tip, filled with the agent colour; **humans get a plain arrow, agents get the Cua theme**, "so people and agents read differently at a glance" (`AgentCursorLayer.swift:9-127`).
- `HumanPath`: scripted human pointer = cubic bezier with random 8–18 % bow, min-jerk timing, 2–4.5 % overshoot then 0.12 s settle, tiny tremor; SplitMix64 seeded (`Presence.swift:264-346`).

---

## 5. Not found / caveats
- No Swift version of the *driver* overlay in the current tree; the original Swift `AgentCursorRenderer.swift` / `CursorMotionPath.swift` are cited as lineage only (`motion.rs:5-14`, `dubins.rs:4`).
- No OS reduce-motion detection (see 3.8).
- Crimson/amber/... names exist only in examples; the driver uses an unnamed 9-colour array (see 3.4).
- Motion-lab JS (`tools/cursor-gallery/motion-lab/`) not read; it is the design source the Rust is tested against.
- Licenses of `examples/driver/*` not explicitly stated in those folders (root MIT assumed).

---

## 6. What to copy into a Swift/SwiftUI pointer (CoCaptain + helpers)

### 6.1 Architecture to adopt (MIT ideas, easy to port)
1. **Plan once, play by clock.** When CoCaptain decides to move, compute a `Trajectory` (array of `{t, x, y, heading}` at 120 Hz) in canvas coordinates; a `TimelineView(.animation)` or `CADisplayLink` just calls `sample(at: elapsed)`. ProMotion 120 Hz iPads then get every sample; nothing depends on frame rate. Port `plan.rs` + `path.rs` + `ease.rs` (~400 lines of plain math) to Swift — no dependencies.
2. **Arrival callback separate from animation end.** `arrivalT` (within 1 pt) triggers the action (e.g. "drop the note", "select this shape"); the follow-through keeps playing. Gives snappy actions with soft motion.
3. **Distance-aware timing.** Use Fitts: `ms = clamp(150 + 120·log2(D/W + 1), 300, 1000) × 1.1`, with `W` = the smaller side of the target node (24 pt default). Add the `steady` floor of 600 ms so short hops stay watchable. Remember to measure `D` in **screen points**, not canvas units, or zoom will change the feel (our canvas zooms).
4. **Default style for CoCaptain: `signature_arc`** (arc 0.16, flow 0.15, min-jerk, 1.8 % / max 8 pt follow-through). It reads "confident, human". Use `spring_settle` for a friendlier helper personality, `comet_swoop` + trail for a "fast" helper. Personality per helper = different spec, same engine.
5. **Bend upward on horizontal moves** (`natural_side`); in RTL Arabic layouts this rule is direction-based, so it stays correct either way.
6. **Seeded randomness**: seed = `"\(agentID)|\(moveCount)"` so replays/tests are reproducible.

### 6.2 What needs a custom path sampler vs plain SwiftUI animation
| Idea | Plain SwiftUI is enough? |
|---|---|
| Curved arc path (bezier) between two points | **No** — SwiftUI animates position in a straight line. Need the sampler (or a `keyframeAnimator` fed with sampled points). |
| Min-jerk / sine easing along a straight line | Yes: `.timingCurve(...)` or `.easeInOut(duration:)` (sine ≈ ease-in-out). |
| Overshoot + settle on a straight line | Roughly: `.spring(response:dampingFraction:)` / `.bouncy`. But not the bounded "max 8 pt" behaviour, and not along a curve. |
| Overshoot that leaves the *curve* along its tangent and returns | **Sampler** (arc-length table + bump profile). |
| Arrow turning to face travel, back upright before arrival | **Sampler** (needs velocity) — or derive from consecutive positions with the low-pass (`k = 1 − e^(−22·dt)`, only above ~40 pt/s, never for hops < 40 pt). |
| Comet trail | **Sampler** (needs the last 0.18 s of positions); draw in a `Canvas` view under the pointer: 26 round-capped segments, 2→12 pt, alpha 0.38·k². |
| Speed glow | Sampler (velocity); `RadialGradient` in `Canvas`. |
| Idle float (4 s loop, ±1.6 pt sway, ±2 pt bob, ±2.5° tilt) | Yes: `TimelineView` + `sin/cos` of time, or `.repeatForever` animations. Must be forced to 0 when acting. |
| Halo (14 pt radius, 11 % alpha) | Yes: `RadialGradient` behind the shape. |
| Click ripple (8→52 pt ring, 0.52 s, out-cubic) and squish (−12 %) | Yes: `.scaleEffect` + `.opacity` with `.easeOut`, or `PhaseAnimator`. |
| Name pill fade rules | Yes: `.opacity` with `.animation(.easeInOut(duration: 0.2))`. |
| Following another live source (helper pointer driven by remote/streamed positions) | Use the **critically damped spring step** (`CursorGlide`, ω ≈ 18) per frame — a few lines; SwiftUI `.interpolatingSpring` on every update also works but restarts per update. |

### 6.3 Look (adapt to "blue iPadOS-style pointer")
- Cua's look = 42 pt dart, white 5-unit outline, stacked-stroke glow, halo. For CoCaptain keep the *structure* (fill + white rim + soft same-colour glow + halo) but draw our own iPadOS-like shape. Effects colour = pointer colour lifted 45 % to white — a nice simple rule.
- Rotation pivot must be the **tip (hotspot)**, not the centre (Cua sets the art's anchor to the hotspot so the tip never moves while turning). In SwiftUI: `.rotationEffect(angle, anchor: UnitPoint(x: 55/128, y: 30/128))`-style anchor at the tip.
- Rest heading π/4 = tip up-left. For Arabic (RTL) we may want to consider whether the pointer should mirror; Cua has no RTL logic.

### 6.4 Multi-agent rules worth copying
- **Colour**: stable per agent ID from a fixed palette (Cua: 9 bright colours; CoCaptain keeps a fixed blue like Cua's "default" cursor). Agents never pick their own colour.
- **Name pill**: hidden when only CoCaptain is on the canvas; shown at rest **only when 2+ agent pointers are visible** or on hover/Pencil hover; **hidden instantly while moving**, fades back in 0.2 s. Pill centred 25 pt below the tip, rounded, not rotated, clamped on screen.
- **Idle**: fade out after 15 s of inactivity (180 ms fade), reappear on next action; hide immediately when the agent's session ends.
- **First appearance**: spawn 140 pt up-left of the first target and glide in, so the user sees where it came from.
- **People vs agents**: different shapes (Cua: plain arrow for humans, themed pointer for agents). Useful later if CAOCAP gets collaboration.
- **Network presence (later)**: normalized 0..1 positions per window/board, 20 Hz coalesced, smoothed on the client with a critically damped spring.

### 6.5 Accessibility
Honour iPadOS **Reduce Motion** ourselves (`@Environment(\.accessibilityReduceMotion)`): Cua's library supports it as "straight line, 120 ms, min-jerk, no effects, no float, no rotation" — copy that recipe, and unlike Cua actually wire it to the system setting.

### 6.6 Suggested build order (small, explainable steps)
1. `Trajectory` + `sample(at:)` + straight path + min-jerk + Fitts timing; pointer moves in a `TimelineView`. (Pure SwiftUI + ~60 lines.)
2. Cua bezier path + arc-length table (curved moves).
3. Follow-through bump + `arrivalT` callback.
4. Heading (tip follows path, upright at arrival).
5. Idle float + halo + idle fade.
6. Second helper pointer: colour palette, name-pill rules.
7. Optional: comet trail / ripple for specific helper personalities.
