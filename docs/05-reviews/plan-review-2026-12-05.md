# Plan review (2026-12-05)

Docs reviewed: PRD, MARKET_AND_USERS, ARCHITECTURE, IMPLEMENTATION_PLAN, LICENSING, DESIGN.
Process: `.claude/skills/plan-review`.

## Round 1: 12 reviewers, all CHANGES NEEDED

| Reviewer | Top findings | Where they went |
| --- | --- | --- |
| cto-reviewer | Global mouse monitor too costly; drag detection unproven; clipboard polling wrong for an agent app; licensing must be a thin slice early; hour-72 server rule punishes honest users; update hosting undecided; Debug signing resets permissions | ARCH §3 §5 §8, PLAN M0/M1, LICENSING §2 |
| backend-engineer | Refund revocation was a 30–120 day no-op; webhook spec (raw-body HMAC, idempotency, event map); keys/activations tables; drop admin endpoint; rate limits; vitest + local D1 | LICENSING §3 §5, PLAN M5 |
| security-reviewer | Forged webhook = free keys; trial/licence token confusion (`typ`, `kid`); refunds; useless update gating; weak self-check; missing threats (VM, token restore); logging rules; clipboard deny list | LICENSING §2–§6, PLAN M3 |
| macos-engineer | Clipboard privacy prompt (15.4+) spike; SessionState; tracking area for hover; drag detection; displays/Spaces spike; perf baseline; permission table; spike order | ARCH §3 §5 §10, PLAN M0 |
| tech-researcher | MediaRemote private since 15.4; HUD bezel suppression and brightness need private APIs; glass in non-key panels may look foggy (high risk); notification mirroring impossible; lyrics licensing; notarisation needs the paid account; run spikes on 26 and 27 | PLAN M0, Q19–Q22, Q2 |
| ui-engineer | Morph during window resize stutters; pill vs black camera contradiction; non-key panel glass; `.clear` breaks accessibility; no glass while closed; lint rule against imitations; screenshot tooling | ARCH §3 §4, DESIGN §2–§5, PLAN M0/M1 |
| design-critic | No state specs; layout too thin; motion numbers; design gated only in M1; onboarding too late; untestable contrast rule; trade-dress risk | DESIGN §3–§8, PLAN "D first" |
| product-designer | No front door (Settings/Quit); keyboard users can't open the shelf; no permission map; hours 70/72 undesigned; seat reset; island spec; drop feedback; specs required before build | PLAN M1/M2/M5, DESIGN §7, LICENSING §3, Q23 |
| qa-engineer | Test seams; trial as a pure function with a decision table; grace start points; test keys out of the app; shared token fixtures; measurable criteria; manual test script | ARCH §9, LICENSING §2–§5, PLAN all |
| user-advocate | Trial notices; first-drop onboarding; say what the check-in sends; freeze rather than end on clock issues; don't lock paying users offline; locked state returns HUDs and clipboard; GST-inclusive copy | LICENSING §2–§3, PRD §4, Q14, Q18 |
| marketing-lead | Audience must start at M1 (waitlist, build in public); positioning; launch assets list; settle the name early; domain cost; measurable metric; soft launch first | PLAN G + M7, MARKET §5, Q17, Q26, Q29 |
| sales-lead | Funnel spec; key recovery; refunds revoke; tax-inclusive pricing; net-fee correction; no discounts; merchant-of-record table (Dodo / Paddle) | MARKET §5, LICENSING §5, Q15, Q18 |

### Merchant-of-record table (sales-lead, fees read 2026-12-05, $4.99 sale)

| Provider | Fee | Notes |
| --- | --- | --- |
| Paddle | 5% + $0.50 | UPI in INR supported; products under $10 need custom pricing; INR payout unconfirmed |
| Lemon Squeezy | 5% + $0.50, +1.5% intl | No UPI; India payouts via Stripe (invite-only) or PayPal: reject |
| Polar | 4% + $0.40 | No ₹/UPI found: reject for India |
| Dodo Payments | 4% + $0.40, +1.5% intl; INR/UPI 4% + ~$0.15 | ₹ + UPI + Indian bank payout + global tax; $1 per refund; young company |
| Gumroad | 10% + $0.50 | MoR, UPI, Indian payout; costliest: fallback |
| Razorpay | 2–3% + GST | Not a merchant of record: reject |

Sources: paddle.com/pricing, developer.paddle.com (UPI), docs.lemonsqueezy.com (fees,
payouts), polar.sh/resources/pricing, dodopayments.com/pricing, docs.dodopayments.com,
razorpay.com blog, winvesta.in (Gumroad India). Verify before signing up.

Not adopted: the CTO's "token-gated update downloads" (security showed gating protects
nothing, since the DMG is a free download). Questions raised for Avra: Q14, Q15, Q17–Q29.

## Round 2

(Changed parts only, sent to cto-reviewer, tech-lead, security-reviewer and design-critic,
to save credits per Avra.)

| Reviewer | Verdict | Remaining findings → fix |
| --- | --- | --- |
| cto-reviewer | CHANGES NEEDED | Open panel swallows clicks → only the drawn shape takes clicks (S1, ARCH §3). Island hot zone covers menus → thin top strip. Seven seams too early → four in M0. Spike hardware → API spikes in a free macOS 26 VM. Encrypted index → decrypt into memory. Debug builds lock at 72h → `-licenseState` flag. Waitlist privacy line → Q30. DMGs on R2 (Pages 25 MiB cap) |
| tech-lead | CHANGES NEEDED | No issues, templates or type/owner labels → issues per task, templates, labels. Folder layout under-specified → CLAUDE §2 tree (Core, fixtures, AppTests mirror). M0 task table with owners, sizes, dependencies. S1 → S2 first (S2 can stop the project). `ci-ok` needs #2 merged. Conventional PR titles; retitle #1. Demo per milestone |
| security-reviewer | CHANGES NEEDED | "Freeze" could stop the trial forever → `effectiveNow = max(wall, highWater + uptime)`. Repeatable offline trial → threat row (accepted). Webhook event + mint in one D1 batch. `/refresh` needs the token, deletes on revoke, rate-limited. Self-check only `#if DEBUG`, pins the bundle id. "Anonymous" not "random"; IP in PRD §7. ADR-0005 offline wording |
| design-critic | CHANGES NEEDED | Keyboard/VoiceOver state; `settings.md` in M1 D; closed island look; concentric corners; drag-out and locked-while-open states; contrast tool; `Color.accentColor` until Q7 |

All round-2 findings were applied on 2026-12-05. Round 3 is one combined check (to save
credits).

## Round 3 (one combined check for CTO, tech lead, security, design)

27 of 30 round-2 items were verified as applied. Three one-line gaps were fixed on
2026-12-05: LICENSING §1 wording now matches §2; the fallback rate limiter keys on a salted
IP hash that expires within an hour (so the PRD's "IP not stored" holds); ARCHITECTURE §9
marks which seams come in M0. The `type/*` and `agent/*` labels already exist on GitHub.
**Result: approved for building, pending Avra's OK.**
