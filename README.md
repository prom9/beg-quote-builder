# B.E.G. Quote Builder — web version (no Claude account needed)

This is the browser version of the Quote Builder. Your team signs in with their **work email and a password**.
You (the admin) approve each person and set their initials, phone and role in the **Admin** panel.

It has two parts:

| Part | What it does | Service (free tier) |
|---|---|---|
| **Website** (`index.html`, `config.js`, `ds.json`) | The app people open in their browser | **GitHub Pages** |
| **Database + login** (`supabase/*.sql`) | Sign-in, price book, customers, quotes | **Supabase** |

**What is public and what is protected**
- Public (anyone who finds the GitHub page): the app's code, the B.E.G. logo and the datasheet links to beg-luxomat.com.
- Protected (only approved, signed-in users): **the price book**, customers, quotes and team details. These are stored in Supabase and are never in the website files.

> Before you start, check with your manager/IT that B.E.G. is happy for its price book and customer data to be stored in Supabase.

---

## Step 1 — Create the database (Supabase, ~10 minutes)

1. Go to **supabase.com** → sign up (use your work email) → **New project**.
   - Name: `beg-quote-builder`
   - Database password: choose a strong one and keep it somewhere safe (you won't need it day to day).
   - Region: **Sydney (ap-southeast-2)**.
2. When the project is ready, open **SQL Editor → New query**.
   - Paste everything from `supabase/01_schema.sql` → **Run**.
   - New query → paste `supabase/02_price_book.sql` → **Run** (loads the 181 price-book entries).
3. Open **Project Settings → API** and copy:
   - **Project URL** (looks like `https://abcd1234.supabase.co`)
   - **anon public** key
   - ⚠️ Never copy or share the **service_role** key.
4. Open `config.js` in Notepad and paste those two values in place of `YOUR-PROJECT…` and `YOUR-ANON-PUBLIC-KEY`. Save.

## Step 2 — Put the website on GitHub Pages (~10 minutes)

1. Go to **github.com** → sign up or sign in.
2. **New repository** → name `beg-quote-builder` → **Public** → Create.
   (GitHub Pages from a *private* repository needs a paid GitHub plan. The price book is not in these files, so public is OK.)
3. **Add file → Upload files** → upload `index.html`, `config.js` and `ds.json` → **Commit changes**.
4. **Settings → Pages** → Source: **Deploy from a branch** → Branch: `main`, folder `/ (root)` → Save.
5. After a minute or two the address appears at the top of that page, e.g.
   `https://YOUR-GITHUB-NAME.github.io/beg-quote-builder/`

## Step 3 — Tell Supabase the website address

In Supabase → **Authentication → URL Configuration**:
- **Site URL**: your GitHub Pages address from Step 2.
- **Redirect URLs**: add the same address.

(This makes the "confirm your email" and "reset password" links come back to your app.)

## Step 4 — Make yourself the admin

1. Open your app address → **Create an account** with `pramod.uprety@beg-luxomat.au`.
2. Confirm the email Supabase sends you.
3. In Supabase → SQL Editor → run `supabase/03_make_me_admin.sql`.
4. Back in the app → **Sign in**. You'll see the **Admin** button in the top bar.

## Step 5 — Add Louis and Niveen

1. Send them the app address. They click **Create an account** with their work email and confirm it.
2. They appear in **Admin** as **Waiting** (the red number on the Admin button).
3. Set their **initials** (LO, NK) and **phone**, set **Access** to **On** → **Save**.
4. They sign in and their initials, phone and email appear on their quotes automatically.

To remove someone: set **Access → Off** (they can no longer see anything). To delete them completely, use Supabase → Authentication → Users.

---

## Everyday notes

- **Updating prices**: send the new Excel price book to Claude and ask for a new `02_price_book.sql`, then run it in the SQL Editor. Saved quotes keep their original prices.
- **Changing the app**: ask Claude for an updated `index.html` and upload it to GitHub (Add file → Upload files, same name, Commit). Everyone gets it on their next reload.
- **Only @beg-luxomat.au emails** can create accounts (set in `config.js`). Nobody sees anything until you turn their access on.
- **Free Supabase projects** may pause if nobody uses the app for about a week — open the Supabase dashboard and press *Restore* if that happens. Upgrading to a paid Supabase plan removes this.
- **Sign-up emails**: Supabase's built-in email only sends a few emails per hour — fine for a small team.
- **Not included in this version**: the Quote assistant (needs a paid Anthropic API key) and the Claude morning summary. Both can be added later.
- **Your existing Claude version keeps working separately.** Customers and quotes are not copied across automatically — start fresh, or ask Claude to export and import them.
