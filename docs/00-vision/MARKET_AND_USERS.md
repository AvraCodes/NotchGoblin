# NotchGoblin: market, users and scope

Status: v0.1 (2026-12-05). Owner: Avra. Research by Claude. Keep it current with the
`market-researcher` agent. Each fact has a source and the date it was read. A vendor's own
claim is marked **(vendor)**.

Read this before the PRD when you need to know *why* a scope or price choice was made.

---

## 1. The project in one breath

NotchGoblin is a notch shelf for the Mac. You hover the notch and a native Liquid Glass panel
holds your files, clipboard, music, next meeting and small widgets. It ships as a DMG with a
72-hour full trial. After that you need a lifetime key, at **299** (currency still open, Q1).
One founder builds it, with $0 running costs until the first sales.

## 2. The market (read 2026-12-05)

| App | Price | Trial | Licence | Min macOS | Notes |
| --- | --- | --- | --- | --- | --- |
| **Droppy** (getdroppy.app) | **€9.13 once**, shown in local currency (vendor) | 3 days, all features, no card | Lifetime, all future versions, **2 Macs** per key, reset on the website | **macOS 14** | Around 16 built-in surfaces and 55 "Droplets" (vendor). iPhone and Android apps included. 28 languages. Stripe checkout. Refunds within 14 days. |
| **NotchNook** | About **$25 once**, or about $3/month, also on Setapp | 48 hours, no card | One-time or subscription | Not checked | Feature-rich; reviewers see it as the "substance" choice |
| **Alcove** | One-time (price not found) | Not checked | One-time | Not checked | Reviewers see it as the "style" choice |
| **Boring Notch** | **Free**, open source | Not needed | GPL-style open source (licence not checked) | Not checked | 5k+ GitHub stars. The free baseline every buyer will compare us with |
| Others (Seam, Notchly, Aurora Notch, …) | About $15–20 once | Varies | One-time | Not checked | A crowded long tail |

Sources: getdroppy.app and getdroppy.app/features (read 2026-12-05); macupdate.com NotchNook
vs Alcove comparison; inkl.com "$25 app" review; aisotools.com NotchNook pricing;
producthunt.com/products/theboringnotch; notchly.vercel.app comparison; makerstack.co
Aurora Notch review. **Verify Alcove's price and each app's minimum macOS before the launch
page goes up.**

### What this tells us

1. **The category is crowded and cheap.** A free open-source app exists, and the paid leader
   (Droppy) costs about €9 for life on 2 Macs. We can't win on feature count at launch.
   Droppy has 55+ droplets and phone apps.
2. **Our real edges are:**
   - **Exact native Liquid Glass**, done with more care than anyone else (ADR-0003).
   - **Fewer features, each one polished**, so the app feels like part of macOS.
   - **A personality** (the goblin), quiet and tasteful (Q7).
   - **Price.** If 299 means ₹299 (about US$3.40), we are the cheapest paid option.
3. **Our biggest scope risk is macOS 26+ only** (Q4). Droppy runs on macOS 14 and up. Native
   glass needs macOS 26, so every Mac on Sonoma or Sequoia is outside our market. We accept
   that because Avra wants the exact system glass, not a recreation. Know the cost.

## 3. Who buys it

| Persona | Who | Why they pay | What makes them leave |
| --- | --- | --- | --- |
| **Riya, designer or developer** | 14"/16" MacBook Pro, drags files between Figma, Slack, Finder and Mail all day | The file shelf saves dozens of trips a day, and it looks like Apple made it | Shelf lag, hover that opens by accident, lost files |
| **Karan, power user** | Already runs a menu bar manager, a clipboard manager and a media controller | One beautiful app that replaces three | Missing features compared with Droppy or NotchNook, battery drain |
| **Island users** | iMac, Mac mini, Studio Display or external screen, no notch | They want the notch experience without a notch | An island that looks bolted on |
| **Price-sensitive buyers (India, students)** | MacBook Air M-series owners, very aware of price | ₹299 is an impulse buy, below a pizza | A foreign-currency checkout, failed UPI or cards, GST surprises |

The fourth persona is new. A ₹ price makes India a real launch market. UPI and Indian cards
must work at checkout, which feeds Q15.

## 4. Scope: what goes in which version

The PRD §5 table stays the source of truth. The market changes the *order of emphasis*, not
the list:

- **v1.0 must be very good at:** the shelf (F1–F3), clipboard (F4), Now Playing (F5), HUDs
  (F6), and trial and licence (F10). These are what reviewers test first.
- **v1.x catches up on visible features** that reviewers compare: transforms, live
  activities, widgets, lyrics.
- **v2–v3** cover the long tail: launcher, window tools, phone apps, cloud. Droppy already
  has these. We don't race on them at launch.

All of Droppy's features stay on the roadmap (**requested by Avra**).

## 5. Price: 299 lifetime (Avra, 2026-12-05)

Avra changed the price from 399 to **299, one time, lifetime**. The currency is still open
(Q1).

- **If ₹299 (about US$3.40):** The cheapest paid notch app, an easy impulse buy. The risk is
  fees. Merchant-of-record fees are about 5% + US$0.50 per sale (Paddle and Lemon Squeezy
  list prices, **verify**). That takes about 20% of a US$3.40 sale before tax. On 100 sales
  you net roughly ₹23k–24k before income tax. A ₹ price also has to coexist with a USD
  price for other countries.
- **If US$2.99:** Same fee problem, and it looks cheaper than Droppy's €9, which could hurt
  how people judge the quality.
- **Recommendation for Q1:** ₹299 in India, and a regional price elsewhere (for example
  US$4.99 / €4.99) through a merchant of record that localises prices. Avra decides. The
  `sales-lead` agent owns the full comparison.

## 6. Success measures (from PRD §8)

100 paid licences in 60 days, 8%+ trial-to-paid, under 5% refunds, under 1 crash per 1,000
sessions. At ₹299 each, 100 licences is about ₹30k gross. That is a validation target, not a
business. A US-priced tier or a later Pro tier is how this grows. That is Avra's call, later.
