# iPad → Mac link: requirements

**Goal:** the iPad finds the user's Mac on its own and sends the drawing to it, and the Mac replies. This is roadmap step 1, part 1. Handing the drawing to Codex or Claude Code comes next.

## Must

1. **Transport:** Network.framework with Bonjour, using service `_caocap._tcp`.
   - Use the new async APIs:
     - On the Mac: `NetworkListener`
     - On the iPad: `NetworkBrowser` and `NetworkConnection`
   - Minimum: iPadOS 26 and macOS 26.
2. **Discovery:**
   - The Mac app advertises the service while it is running.
   - The iPad browses for it and connects without the user typing an IP address.
3. **Pairing:**
   - The Mac writes a random key to iCloud key-value storage. The devices share the same Apple Account.
   - The iPad reads the key and uses it for TLS 1.3 PSK.
   - If iCloud isn't available, the Mac shows a 6-digit code and the user types it on the iPad.
4. **Security:** encrypted connection only. Reject peers that don't have the key.
5. **Send (iPad → Mac):**
   - A "Send to Mac" button on the canvas.
   - It sends:
     - a PNG snapshot of the visible board (`PaperMarkup.draw(in:frame:)`)
     - the board data (`dataRepresentation()`)
     - a small JSON header: message type, id, sizes
   - Each message is prefixed with its length.
6. **Reply (Mac → iPad):**
   - The Mac saves the files to a folder and shows the PNG in its window.
   - It replies "received" with the message id.
   - The iPad shows that the drawing arrived.
7. **Status on iPad:** a small indicator with four states: searching, connected, sending, delivered. It is right-to-left and in Arabic.
8. **Permissions:**
   - Both apps: `NSLocalNetworkUsageDescription`, written in Arabic and English.
   - iPad: `NSBonjourServices`.
   - If permission is denied, show a hint that opens Settings.
9. **Resilience:**
   - Reconnect when the app comes back to the foreground or the network changes.
   - Keep the Mac awake while the app is running (`ProcessInfo.beginActivity`).

## Done when

- On the user's real iPad and Mac, both on the same Wi-Fi, pairing happens with no manual step.
- One tap sends the drawing, the Mac shows it, and the iPad shows "delivered" within about 1 second.
- After Wi-Fi drops and comes back, the iPad reconnects.

## Not in scope

- Sending to Codex or Claude Code
- The iPhone
- The mesh with more than two devices
- USB
- Guest Wi-Fi fallback by IP address or QR code
- Final UI design

## Open questions

1. ~~Which Mac target?~~ **Decided 2026-12-19: reuse the existing `caocap-mac` target.**
2. ~~Button or automatic?~~ **Decided 2026-12-19: a "Send to Mac" button for now; automatic later.**
3. ~~Is iCloud pairing OK?~~ **Decided 2026-12-19: yes.** iCloud key-value pairing is the main path; the 6-digit code is the fallback.
