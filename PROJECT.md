# B.E.G. Quote Builder — Project Document

**Owner:** Pramod Uprety (Sales, B.E.G. Australia, Sydney) · **Team:** Louis Oberholster (QLD), Niveen Kheir (VIC)
**Last updated:** 21 December 2026

---

## 1. Summary

A quotation tool for the B.E.G. Australia sales team. Salespeople pick a customer, add products from the 2026 Nett Price Book at the right price level, and produce a branded PDF quote with datasheet links. Quotes, customers and follow-ups are shared across the team.

There are **two versions**:

| | **Claude version** (in use now) | **Web version** (being set up) |
|---|---|---|
| Where | claude.ai artifact — https://claude.ai/artifact/LMr5DZeqzaEMar7U6KYdsr | GitHub Pages — https://prom9.github.io/beg-quote-builder/ |
| Sign-in | Claude account | Work email + password, approved by admin |
| Data | Claude artifact database | Supabase project "BEG Quote Builder" (`itcsqszpnbeureslpfab`, Sydney ap-southeast-2) |
| Quote assistant | ✅ | ❌ (needs Anthropic API key) |
| Desktop app install | ✅ | ❌ (browser bookmark) |
| Morning summary | ✅ (Claude scheduled task, weekdays 7:37am) | ❌ |
| Code | Published artifact | GitHub `prom9/beg-quote-builder` (public; no prices or customer data in it) |

The two versions do **not** share data.

---

## 2. Features

**Quoting**
- 181 price-book entries (178 products), searchable by part no./name/description and category; 10 results at a time.
- Price levels: **List**, **WS 30% / 35% / 40%**, **SI 55% / 57.5% / 60% / 62%**. Default level per quote; each line can have its own level or a custom %.
- Nett = list × (1 − discount), rounded to the cent; × quantity.
- Custom lines (delivery, installation, programming, non-catalogue items). Quantity and price optional — a line with no price prints as text only.
- Freight, optional GST 10%, notes & terms.
- Quote numbers: **initials, a dash, then DDMMYY** (e.g. PU-211226, NK-211226, LO-211226); second quote the same day by the same person → `-2`, `-3` (PU-211226-2). Quotes made before 21 Dec 2026 keep their old numbers (e.g. PU171226).
- **Revisions:** Revise → `PU-211226 Rev 1`, `Rev 2`…; earlier versions kept and marked *Revised*.
- **Preview** (no save, no status change) and **Download PDF** (saves the quote and marks it *Sent*).
- PDF: B.E.G. logo, red header, salesperson contact details from their initials, nett prices only (no list price or discount columns), clickable datasheet links.

**Customers**
- Shared customer list: name, type (Branch / System integrator / Other), group, contact, phone, email, street address, suburb, state, postcode, default price level, notes. Older one-line addresses are split into these fields automatically when opened; the quote gets the full address on one line; the customer list shows a Location column.
- Choosing a customer fills the quote and applies their price level.
- Duplicate warning when adding a similar name; "Use this customer" suggestion when typing a known company on a quote.
- Import from Excel/CSV; export to CSV.

**Team & follow-up**
- Quotes list: search, status (Draft / Sent / Won / Lost / Revised), Only mine, Open / Revise / Copy / Delete.
- Follow-ups: Sent quotes with no follow-up for 7+ days (team setting), ready-written email, Open in Gmail / Copy, Mark followed up, Won/Lost.
- Insights: quoted, won, win rate, open pipeline, average quote; by month, customer type, salesperson, customer and product.
- **Download PDF report** (Insights): a branded A4 report for the chosen period and filter (whole team or only mine): headline figures, 6-month chart, by salesperson, by customer type, by customer, top 15 products, and every quote in the period.

**Datasheets**
- 153 products link to `https://www.beg-luxomat.com/en_AU/datasheet/<slug>`; 25 accessories link to their product page `https://www.beg-luxomat.com/en-au/products/details/<slug>/`.

---

## 3. Team

| Initials | Name | Phone | Email | Role |
|---|---|---|---|---|
| PU | Pramod Uprety | 0498 503 171 | pramod.uprety@beg-luxomat.au | Admin |
| LO | Louis Oberholster | 0458 645 604 | louis.oberholster@beg-luxomat.au | Sales |
| NK | Niveen Kheir | 0498 962 933 | niveen.kheir@beg-luxomat.au | Sales |

Company address on quotes: B.E.G. Australia Pty Ltd, L18, 324 Queen Street, Brisbane QLD 4000 (to be confirmed).

---

## 4. Web version — how it works

**Files (repository `prom9/beg-quote-builder`)**

| File | Purpose |
|---|---|
| `index.html` | The whole app: sign-in, Admin panel, quote builder. Contains **no prices**. |
| `config.js` | Supabase project URL + anon public key; allowed email domain (`beg-luxomat.au`). |
| `ds.json` | Datasheet link map (public information). |
| `supabase/01_schema.sql` | Tables, security rules, permissions, live updates. |
| `supabase/02_price_book.sql` | Price book load (replace when prices change). |
| `supabase/03_make_me_admin.sql` | Makes Pramod the first admin after he signs up. |
| `README.md` | Step-by-step setup guide. |

**Database tables (Supabase)**
- `profiles` — one per user: name, initials, phone, role (`admin`/`sales`), `active` (approved).
- `products` — the price book (`sort`, `code`, `name`, `description`, `list`, `category`).
- `customers`, `quotes`, `meta` — app records stored as JSON documents (`id`, `data`).

**Security**
- Not signed in → no access to any table.
- Signed in but not approved → sees nothing (verified on the live database: 0 products, 0 quotes, 0 profiles).
- Approved users → read/write customers, quotes and settings; read the price book and team list.
- Admins only → approve people, change roles/initials, change the price book.
- New accounts are restricted to `@beg-luxomat.au` emails in the app.

**User flow**
1. Person opens the site → *Create an account* → confirms email.
2. Admin opens **Admin** → sets initials and phone → Access **On**.
3. Person signs in; their initials, phone and email appear on their quotes.

---

## 5. Status and next steps

| Step | Status |
|---|---|
| GitHub repository created and files pushed | ✅ Done |
| Supabase tables, security and price book loaded (181 entries, list total $40,488.38) | ✅ Done |
| `config.js` connected to Supabase | ✅ Done |
| Repository public + GitHub Pages live at https://prom9.github.io/beg-quote-builder/ | ✅ Done |
| Supabase Site URL and Redirect URL set to the Pages address | ✅ Done |
| Pramod creates account → run `03_make_me_admin.sql` | ⏳ To do |
| Louis and Niveen create accounts → approve in Admin | ⏳ To do |
| Database moved to Sydney (ap-southeast-2); old Ireland project "Pramod project" no longer used | ✅ Done |
| Clear test data from the Claude version before go-live (January) | ⏳ To do |

---

## 6. Maintenance

- **New price book:** upload the Excel file to Claude → Claude regenerates `02_price_book.sql` (and the Claude version's built-in list) and runs it. Saved quotes keep their prices.
- **App changes:** ask Claude; it updates `index.html` in GitHub (web version) and/or republishes the artifact (Claude version).
- **Capacity:** Claude version ~25,000 records; Quotes list shows the newest 1,000. Plan a yearly archive/export.
- **Free Supabase projects** may pause after about a week without use — press *Restore* in the Supabase dashboard.
- **Price-book data issues to fix in the Excel master:** 93314 appears at $99.55 and $101.42; 92121 at $39.40 and $19.70; 93854 has no list price.

---

## 7. Decision log

| Date | Decision |
|---|---|
| 10 Dec 2026 | Build as a Claude artifact from the 2026 Nett Price Book; B.E.G. logo from beg-luxomat.com. |
| 10 Dec 2026 | Shared customer list (branches, system integrators) with default price level. |
| 15 Dec 2026 | Follow-ups and Insights; weekday morning summary (no Gmail connection). |
| 15 Dec 2026 | Quote numbers = initials + DDMMYY. |
| 15 Dec 2026 | Datasheet links from beg-luxomat.com (Australian datasheets). |
| 16 Dec 2026 | Price levels changed to WS 30/35/40 and SI 55/57.5/60/62. |
| 16 Dec 2026 | Everyone sees all quotes; customer list not locked; only Pramod changes the app. |
| 16 Dec 2026 | Revisions (Rev 1, Rev 2…), PDF preview, duplicate-customer warning. |
| 22 Dec 2026 | "Show list price & discount on PDF" option removed; PDFs show nett prices only. |
| 22 Dec 2026 | "Customers going quiet" removed from Insights and the report. |
| 22 Dec 2026 | Insights can be downloaded as a PDF report. |
| 21 Dec 2026 | Quote numbers changed to initials-dash-DDMMYY (PU-211226). |
| 21 Dec 2026 | Customer address split into street, suburb, state and postcode. |
| 21 Dec 2026 | Database hosted in Sydney (ap-southeast-2) so data stays in Australia. |
| 21 Dec 2026 | Web version without Claude accounts: Supabase login + database, GitHub Pages hosting, admin approval. Quote assistant left out. |
