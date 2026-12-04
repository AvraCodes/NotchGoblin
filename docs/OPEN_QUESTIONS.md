# Open questions for Avra

Each question has a number, a date, context, options and a recommendation. When answered,
write the answer here, and add an ADR if it is a real decision.

| # | Question | Recommendation | Answer |
| --- | --- | --- | --- |
| Q1 | **Price and currency** of the lifetime licence | ₹ price in India + a regional USD price elsewhere, through a merchant of record that localises prices | **₹399 in India, US$4.99 elsewhere** (Avra, 2026-12-05, option A). ADR-0007 |
| Q2 | **Apple Developer Program** account (US$99/yr) for Developer ID signing and notarisation. Without it, Gatekeeper blocks the DMG. | Needed before M6; can wait until then | |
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
| Q14 | Offline grace: 60 days with a banner, lock at 90 days? | Yes | |
| Q15 | **Payment provider / merchant of record**: Lemon Squeezy, Paddle, Polar, Gumroad, or Razorpay (India only, no global tax handling) | A merchant of record (Paddle or Lemon Squeezy) handles global sales tax for a solo founder | |
| Q16 | Marketing website: a domain, and where to host it ($0 options: Vercel/Cloudflare Pages) | Cloudflare Pages or Vercel hobby; domain to be decided | |
| Q17 | The product name "NotchGoblin": final? Check trademarks before launch (legal, your call) | Keep it as the working name | |
