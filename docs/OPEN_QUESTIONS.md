# Open questions for Avra

Each question has a number, a date, context, options and a recommendation. When answered,
write the answer here, and add an ADR if it is a real decision.

| # | Question | Recommendation | Answer |
| --- | --- | --- | --- |
| Q1 | **Price and currency** of the lifetime licence | ₹ price in India + a regional USD price elsewhere, through a merchant of record that localises prices | **₹399 in India, US$4.99 elsewhere** (Avra, 2026-12-05, option A). ADR-0007 |
| Q2 | **Apple Developer Program** account (US$99/yr) for Developer ID signing and notarisation. Without it, Gatekeeper blocks the DMG (testers must use System Settings › Open Anyway). The one known exception to "$0 until sales" | Needed before M6 and the M7 beta | |
| Q3 | **Licence server hosting**: A) Cloudflare Workers + D1 (free) · B) the Adrian Azure VM · C) the payment provider's licence API | A | **A: Cloudflare Workers + D1** (Avra, 2026-12-05) |
| Q4 | **Minimum macOS 26** (needed for native Liquid Glass) and **Apple Silicon only**? | Yes to both | **Yes to both**: macOS 26+, Apple Silicon only (Avra, 2026-12-05). ADR-0003 accepted |
| Q5 | How many Macs per key? | 2 (like Droppy), with self-service deactivation | |
| Q6 | "Lifetime" = all future versions, or through v2? | All future versions (simpler, sells better) | |
| Q7 | **Your flavour**: the goblin personality (how much?), accent colour, sounds, the app icon direction | Subtle personality in empty states and onboarding only | **Ask on the go.** Default: look and feel as close to Droppy as we can: layouts, density, interactions, motion. Name, icon, art, words and code stay our own (Avra, 2026-12-05). See DESIGN.md §1 |
| Q8 | Refund policy | 14 days, no questions asked | **7 days** (Avra, 2026-12-05). Exact refund wording is legal text: Avra writes or approves it |
| Q9 | Shelf: reference files (light) or copy them (safe if the original moves)? | Reference, and offer "keep a copy" per file | |
| Q10 | Sparkle for auto-updates (new dependency, MIT) | Yes | |
| Q11 | Per-app volume needs an audio driver (a big, risky job) | Move to v2 or drop | |
| Q12 | Any analytics in v1? | None; only crash reports through Apple's built-in reports | |
| Q13 | Launch target (paid licences in 60 days) | 100 | |
| Q14 | Offline: should an activated, unrevoked key **ever** lock for being offline? (New keys under 14 days old already expire in 14 days offline, to make refunds stick.) | **Never lock**; show a banner after 60 days offline | |
| Q15 | **Payment provider / merchant of record** (must support ₹ + UPI, payout to an Indian bank, global tax) | Apply to **Dodo Payments and Paddle** together (free); pick Dodo unless Paddle confirms its standard rate under $10 with UPI. Blocks the M5 webhook | |
| Q16 | Marketing website: a domain, and where to host it ($0 options: Vercel/Cloudflare Pages) | Cloudflare Pages or Vercel hobby; domain to be decided | |
| Q17 | The product name "NotchGoblin": final? It goes on the waitlist, domain and every recording, so settle it **before any public asset (G1)**. Free searches: USPTO, IP India, Mac App Store (legal, your call) | Keep it, after a free trademark search | |
| Q18 | Prices **tax-inclusive** (₹399 including GST, $4.99 including VAT where the merchant of record allows)? | Yes: no surprise at checkout | |
| Q19 | **Now Playing from the browser** (F5) needs private MediaRemote through a perl adapter (fragile, an ADR). The public route covers Music and Spotify only | v1: Music + Spotify only. Browser through the adapter as a later opt-in, after spike S3 | |
| Q20 | **System HUDs** (F6): hiding Apple's bezel and setting brightness or keyboard backlight need private APIs or unofficial tricks. Volume can be done publicly | v1: our own volume HUD; brightness and backlight after spike S4, with an ADR if private | |
| Q21 | **Notification mirroring** (F22) is impossible with public APIs (it needs Full Disk Access and an undocumented database) | Park it until Apple offers an API; keep it on the list | |
| Q22 | **Synced lyrics** (F19): no public Apple lyrics API; LRCLIB has unclear rights; Musixmatch costs money (legal) | Park it until v1.2 and a licensed source | |
| Q23 | Move the **global hotkey** (F18) into v1.0, plus an optional menu bar icon, so keyboard and VoiceOver users can open the shelf | Yes (cheap, and PRD §7 needs it) | |
| Q24 | If they slip, may **Calendar (F7) and Battery (F8)** ship in 1.0.x instead of 1.0? | Yes, only if they slip | |
| Q25 | Show the shelf over **full-screen apps**? | Yes on hover, never by itself | |
| Q26 | Start marketing at M1 (waitlist on Cloudflare Pages, build-in-public clips that you post)? Where do you post: X, Reddit, LinkedIn? | Yes; you post, the agents draft | |
| Q27 | Which Macs and displays can you test on (14"/16" notched, an external or non-notched screen)? | Needed for M0 spikes | |
| Q28 | Cap licence moves and resets at 3 per 30 days per key? | Yes | |
| Q29 | Domain: buy now (about $10/yr) or use a free pages.dev address until sales? | pages.dev until sales | |
| Q30 | The waitlist (G1) collects emails, so it needs a short privacy line (legal text). Will you write or approve it? | A 2-line notice: "We'll email you once at launch. Nothing else, ever." for you to approve | |
| Q31 | CodeRabbit (and Copilot) send our **private source code** to a third-party service for review. OK? (security-reviewer, PR #2) | Yes for app code (no secrets ever live in git); you enable it knowingly | **Yes** (Avra, 2026-12-05: enabled CodeRabbit, "yes to rest") |
| Q32 | The repo is public, so anyone can read and build the source. Add a source licence (e.g. "source-available, no redistribution") instead of the default "all rights reserved"? (ADR-0009) | Default (no LICENSE file) already means all rights reserved; a short source-available licence states it plainly. Legal text: you decide | |
