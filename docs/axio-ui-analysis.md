# axio app: feature, data and UI teardown, from 31 screenshots (2026-11-29)

**Source:** a real axio install (Android, dark theme, Nov 2026). Personal details visible in the screenshots (phone number, names, account digits) are left out of this report.

## 1. App structure (information architecture)

**Bottom navigation, 4 tabs:**
1. **Home** (axio logo)
2. **Insights / Trends** (bar icon)
3. **Splits** (shuffle icon)
4. **Pay Later / credit** (₹ icon)

Only tabs 1 and 2 are about expense tracking.

**Home is one long scroll of cards, in this order:**
1. Greeting with avatar ("Hi <name>") and search.
2. **Hero ring:** "Spent in <month>" with the total in the centre (↗ means money out). Below it: last month's income, and a monthly budget (or "Set monthly budget").
3. Two pill buttons: **Trends** and **Categories**.
4. A progress card: "Categorising your N spends". It appears after a restore or import.
5. A promo card ("Invest in FD @ 8.75%"), which can be dismissed.
6. A permissions warning ("axio needs certain permissions… Check now").
7. **Recent transactions:** 5 rows, a green **+ Add** button (manual entry), and a ">" to see all.
8. **Dues & Reminders:** auto-detected recurring payments ("Repeats Monthly · 08 Dec · <fuel station> ₹100 · Set reminder? No / Yes") and bills.
9. **Categories:** the top 3 for the month, each with its amount, number of spends, and "Set budget >" (or "Categorise >" for Unknown).
10. **Accounts:** a horizontal carousel of bank cards (logo, bank name, last 4 digits, month's spend, **last known balance with its timestamp**, and a refresh button).
11. Deposits (an FD ad).
12. **Splits:** split groups with avatars and a Settled state.
13. **Tags:** #hashtag chips with counts.
14. Footer: "Made with ❤ in India".

**Other screens:**

| Screen | What's on it |
|---|---|
| **All transactions** | Month picker; tabs **Transactions / Categories / Merchants**; top icons for statement (SMS list), filter, and export. Tapping the month opens a **bar chart of monthly spend** (pill bars with 26.4K-style labels). |
| ↳ Transactions tab | The spend ring, income for the month, the budget, and a transaction list. Each row has a category icon, payee, amount with ↗ (out) or ↙ (in), and a date. |
| ↳ Categories tab | A **donut chart with a % legend** (Unknown, Travel, Food & Drinks… with %), then category cards (amount, number of spends, Set budget or Categorise). |
| ↳ Merchants tab | Merchant cards (name, number of spends, total), sorted by amount. |
| **Account filter** (bottom sheet) | Select multiple accounts (bank logo with last 4 digits). **CASH appears as an account**. Unselect all, Apply. |
| **Transaction detail** | A hero card whose background image is themed by category (car for Travel, "?" for Unknown). Payee (underlined, tappable), **visit count** ("38 visits" or "1st visit"), big amount, category chip (tap to change), date and time. Account row with the bank and last 4 digits plus an **Expense toggle** (exclude from spends). **Notes**, **Split** with friends, **Attach** a receipt or warranty photo, **Tags**. **Other info:** ref number and the **full raw SMS with its sender ID**. |
| **Category picker** (bottom sheet, credit side) | Two groups: **"Mark as income"** (Bank Deposit, Business, Interest, Salary) and **"Mark as not an income"** (A/C Transfer, Bill Payment, Credit, Investment, Loan, Recharge, Refund, Reimbursement, Rewards). You can create a **custom category** with a colour and a "Mark as income" toggle. |
| **Trends by month** | A combined chart: **bars for spend** and a **line for income**. Each column can be selected and the chart scrolls horizontally. Below it: a period card with an account dropdown, a Spends ring, an Income tile with a hide-amount eye, a budget tile, and a "Review Nov'26" button. |
| ↳ Filter trends (side drawer) | Show trends by **Day / Week / Month / Quarter**; source account; **Show ATM only**; category chips (Debit and Credit sections); tag chips; Clear or Apply. |
| **Budget planner** | An overall budget plus **category-wise budgets** ("Setting a budget reduces expenditures about 10%"), with a gauge illustration. A mock-up also shows **"Safe to spend ₹/day"** and budget % on the ring. |
| **Account / settings** | Profile (phone verified, add email); Pay Later (Bills & Dues, FAQ); **Expense tracking:** Preferences, **Weekly summary**, **Export statement**, **Report undetected SMS**. |
| **Onboarding** | 3 dark welcome slides, then "**Backup found — Restore my backup (N transactions, last sync…)**", then "Restoring 75/N" while feature slides play (Bill reminders, Split expenses, "money made simple"). |

## 2. Features list

**Expense tracking**
- **Bank SMS → transactions:** UPI, card, NEFT and others; payee, amount, direction, account, ref number; the raw SMS is kept.
- **Categories:** 12 debit categories, 13 credit categories, and custom categories. **Your category list is exactly axio's.**
- **An income flag per credit category.** Only Salary, Business, Interest and Bank Deposit count as income. Refunds, transfers, loans, rewards and bill payments are money in but **not income**.
- **An Expense toggle on each transaction**, to exclude it from spend totals.
- **Unknown category and a "Categorise" flow:** bulk-fix the unknown spends.
- **Merchants view and visit counts per merchant.**
- **Accounts:** auto-discovered from SMS (bank plus last 4 digits). The **latest balance and timestamp come from the SMS**, with a manual refresh. **Cash** is a pseudo-account.
- **Manual add** of a transaction, plus notes, tags and receipt photos.
- **Recurring detection** ("Repeats Monthly"), which offers to set a reminder.
- **Dues & Reminders:** bills (electricity, card dues with the minimum due, insurance, loan EMIs) detected from SMS, with a days-to-go countdown and a mark-paid tick.
- **Budgets:** overall and per category, budget % on the ring, and safe-to-spend per day.
- **Trends:** day, week, month or quarter; spend bars and an income line; filters for account, ATM, category and tag.
- **Weekly summary**, **Export statement**, **Search**.
- **Splits:** groups, shares, settle-up, and a chat-like split timeline.
- **Report undetected SMS:** a feedback loop for parser misses.

**Not about expense tracking** (Pay Later, FD and loan promos): this is the monetisation layer, mixed into Home.

## 3. Data handling (what the screens show)

- **Cloud account and backup.** Login by phone number. Transactions are **stored on axio's servers** ("Backup found: N transactions, last sync"), and a reinstall restores them, so your transaction history lives off the device.
- **Server or bulk categorisation after a restore** ("Categorising your N spends" with a progress bar).
- **Raw SMS and the sender ID are kept with each transaction**, as is the ref number.
- **Account identity is bank + last 4 digits.** In the tested account list the same last 4 appeared under two banks (for example HDFC 1234 *and* SBI 1234). axio probably attributes SBI-UPI-app SMS to "SBI" even when the money moved in another bank's account. That's an axio bug.
- **Balances come from SMS** ("₹79,489 · 01:23 AM · 30 Oct"), so they're only as fresh as the last SMS that carried a balance.
- **New sign-ups are temporarily disabled**, which suggests the product is in maintenance mode after the Amazon deal.

## 4. Visual design (what makes it look clean)

| Element | Pattern |
|---|---|
| Theme | Near-black background (#121212-ish), cards a step lighter (#1E1E20). A **single lime-green accent** (pale lime #C8F0A0 for buttons, a bright green gradient for the brand chevron), with white and grey text. |
| Shape | Large radii (about 24–28dp cards, fully rounded pill buttons), generous padding, one idea per card. |
| Typography | Big bold numbers (amount is the hero), a light geometric sans for headings, sentence case. |
| Direction cue | **↗ for debit and ↙ for credit**, in a small grey circle next to every amount. No red or green colour coding for amounts. |
| Category identity | Each category has a **fixed colour and icon** (Food pink fork-and-knife, Travel purple suitcase, Shopping cyan cart, Fuel orange pump, Health yellow heart, Unknown red "!"). The same colour is used in the donut, chips and detail hero. |
| Charts | Donut with the legend on the side; pill-shaped bars with value labels on top; bars plus a line for spend vs income; the selected period highlighted with a grey column. |
| Sheets | Filters and pickers are **bottom sheets** or a side drawer with chips; primary actions are lime pill buttons at the bottom. |
| Empty and progress states | Friendly illustrations, progress bars with counts ("75/3884"). |
| Weak spots | Promo cards and permission nags clutter Home. Raw VPAs are shown as payee names ("name-4@okaxis"). Income line drops to 0 for the current month, which looks like a crash. |

## 5. Quality issues seen in a real account

- **More than half of a month's spend was "Unknown"**. Most are payments to people or VPAs.
- **A fuel station was categorised as Travel.** Koin puts it in Fuel.
- **Duplicate or misattributed accounts** (same last 4 under two banks).
- **Raw UPI handles shown as merchant names**, with no person or merchant clean-up.

## 6. What this means for our app (Koin plus a Flutter UI)

**What Koin already covers:**
- direction
- the identical 12 debit and 13 credit category lists
- merchant, VPA, ref number, account last 4, balance, raw SMS and sender
- dedupe (better than axio's reported duplicates)
- self-transfer pairing as Transfer and A/C Transfer
- Fuel vs Travel handled correctly

**Engine gaps to close, since axio relies on these:**
1. **An income flag per credit category.** Total income should count only Salary, Business, Interest and Bank Deposit. Our `summary.income_by_category` currently counts all credits.
2. **An exclude-from-spend flag per transaction** (the Expense toggle). Self-transfers are excluded by default.
3. **An accounts table:** bank + last 4 → latest balance and time, from SMS balances. Avoid axio's cross-bank duplicates by attributing sender-app SMS (SBI UPI) to the account's real bank when the last 4 match.
4. **Recurring detection:** same payee, similar amount, monthly or weekly cadence → "Repeats Monthly".
5. **Dues & reminders:** we currently *reject* bill-due and card-statement SMS as `reminder_due`. Instead we could **parse them into reminders** (biller, amount, minimum due, due date). The rejected SMS are already sorted for this.
6. **Merchant display names:** clean VPAs (`swiggy.stores@axb` → "Swiggy"), title-case names, and show "Ramesh K (UPI)" for people. Also count **visits per merchant**.
7. **Category metadata:** a fixed colour and icon per category, kept with `keywords.json`.

**App-layer features to build in Flutter** (no engine work):
- Home ring
- Transactions / Categories / Merchants tabs
- donut, bars and the trends line
- filters (account, ATM, category, tag, period)
- budgets and safe-to-spend
- notes, tags, receipt photos
- manual and cash entries
- category correction that is remembered (learned map)
- export
- "report undetected SMS", which saves the SMS to a local review list

**Deliberately do differently:**
- **On-device only**, with an optional *local* encrypted backup file instead of axio's server copy.
- **No promos on Home.**
- **Show people as people**, with a "Transfers" breakdown, so they don't pile up in Unknown.
- **The current month's income line stops at today** instead of dropping to 0.
