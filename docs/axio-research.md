# axio (formerly Walnut): SMS parsing and expense tracking (2026-11-29)

**Sources:** web research on public pages only. Axio's engineering is not public, so anything about its internals is marked *inferred*.

## 1. What it is now

**History:**

| When | What happened |
|---|---|
| 2014 | Walnut launches, built by Thumbworks Technologies (Pune). It was among the first Indian apps built entirely on bank-SMS parsing. ([YourStory](https://yourstory.com/2014/10/sms-startups-tbox-walnut)) |
| Aug 2018 | Capital Float (an NBFC lender) acquires it, reported at about $30M. ([tldrmoney](https://tldrmoney.in/compare/walnut-alternative-india)) |
| Jul 2022 | Rebranded as **axio**, merging pay-later, personal loans and the money manager. The Android package ID is still `com.daamitt.walnut.app`. |
| 4 Sep 2025 | **Amazon completes the acquisition** after RBI approval. Reported at about $200M (undisclosed officially). Axio runs as a separate subsidiary and gives Amazon a direct lending licence. ([Business Standard](https://www.business-standard.com/industry/news/amazon-completes-acquisition-axio-rbi-approval-125090401170_1.html), [The Paypers](https://thepaypers.com/mergers-aquisitions-and-investments/news/amazon-completes-axio-acquisition)) |

**Scale:**
- Google Play: **10M+ downloads**, **3.9★ from about 192k reviews**. ([Play](https://play.google.com/store/apps/details?id=com.daamitt.walnut.app&hl=en), [AppGrooves](https://appgrooves.com/android/com.daamitt.walnut.app/axio-expense-tracker-and-bnpl/thumbworks-technologies-pvt-ltd))
- **No iOS app** was found in the Indian App Store (Nov 2026).

**Business model:** the tracker is free with no ads. Revenue comes from credit products: Pay Later, and personal loans at 14–35% a year. **The tracker is the funnel; lending is the product.**

## 2. SMS parsing and expense tracking

| Area | axio / Walnut | Evidence |
|---|---|---|
| Input | Bank and merchant SMS on Android; claims **40+ banks and cards** | Play listing |
| Features | auto-categorised spends, monthly summaries, bill reminders, balance view, a "report undetected SMS" option | Play listing, reviews |
| Parsing method | not public. *Inferred:* regex/templates per bank, plus a **server-side merchant → category map crowdsourced from all users**, cached on the phone | [raqm issue](https://github.com/rahatsayyed/raqm/issues/2) (third-party inference) |
| Data handling | "messages from businesses" are saved on its servers **if backup is on**; anonymised merchant data is sent when you categorise; reinstalling restores spends from the server | old Walnut help page (now offline), [2016 review](https://avinashadluri.medium.com/walnut-an-intelligent-expense-manager-app-363fe78bacdf) |
| Accuracy | **no published figures** | none |
| Recent quality, from user reviews (2026) | **missed SMS**, **duplicates** ("captured twice or sometimes even 5 times"), auto-detection stopping for days, "report undetected SMS" not helping. Complaints since the 2022 rebrand. | Play reviews via search results (anecdotal) |

## 3. What this means for us

**Lessons from axio:**
1. **SMS tracking works at scale in India.** Walnut reached 10M+ installs on SMS parsing alone. A credit company and then Amazon paid for that user base and data.
2. **The tracker decays once it stops being the core product.** After the shift to lending, reviews describe missed and duplicated transactions. That opens room for a focused, accurate tracker.
3. **Their two main pain points are exactly what we've tested:**
   - Missed SMS: Koin finds 100% on the private test set and 98–100% on the external English sets.
   - Duplicates: Koin has a 5-step dedupe (IOB/BoB double SMS, same reference, HDFC card-payment pairs). It removes 749 duplicates from the private test set with no wrong merges in the checks.
4. **Crowdsourced categories are their moat.** A server-side merchant map learned from millions of users is something we can't match on day one. Our substitute: about 1,680 keywords plus on-device user corrections. An opt-in, anonymised shared merchant map could come later.
5. **Privacy is a differentiator.** Axio keeps SMS on its servers (with backup) and is owned by a lender and Amazon. An **on-device only** engine (Koin ported to Dart) is a clear selling point.

**Risks the research raised for our app:**
- **Google Play policy:** `READ_SMS`/`RECEIVE_SMS` are restricted. Budgeting apps are allowed only through a **Permissions Declaration Form**, which developers report has inconsistent reviews, and a privacy policy is required. Sideloaded APKs that request SMS permissions get flagged by Play Protect. Plan for this from day one. ([dev.to](https://dev.to/shadowmonarch9/i-built-an-sms-reading-expense-tracker-then-i-learned-why-nobody-else-does-that-309a))
- **iOS cannot read SMS.** An iPhone version would need manual entry, a share-sheet or Shortcuts flow, or the Account Aggregator framework.
- **Account Aggregator** (RBI framework, used by Fold and others) is the other data path. It's consent-based, covers all banks, and needs no SMS permission. It's worth considering as a second input later.

## 4. Feature comparison

| | axio | Koin (today) |
|---|---|---|
| Banks | "40+" (claimed) | 4 exact templates plus a general extractor for any bank |
| Accuracy | unknown; users report misses and duplicates | the private 6,386 SMS: 100%; external English: 98–100% |
| Dedupe | users report duplicates | 5-step dedupe, tested |
| Categories | crowdsourced server map | about 1,680 keywords and user corrections (in the app) |
| Privacy | server backup; lender-owned | can run fully on the device |
| Credit, loans, bill reminders | yes | no (out of scope) |
| iOS | no | no; SMS is impossible on iOS |
