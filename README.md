# SweetSuite

Free classroom apps from across the web, sorted by the teachers who use them.

SweetSuite is a static website (one `index.html`) that runs on GitHub Pages. Teachers can browse, search by #hashtag and standard, tap **#i-use-it!**, add tags, confirm standards, add apps, and keep a private **My SweetSuite** shelf. No accounts: each browser gets an anonymous voter ID.

## Files

| File | What it is |
|---|---|
| `index.html` | The whole site |
| `config.js` | Two settings that switch on shared voting |
| `supabase-setup.sql` | The database and its rules, run once in Supabase |

## 1. Put it on GitHub (about 5 minutes)

1. Sign in to GitHub as **mrab-asdk12** and click **+ → New repository**.
2. Name it `sweetsuite`, choose **Public**, tick **Add a README file**, and click **Create repository**.
3. Click **Add file → Upload files**, drag in `index.html`, `config.js`, `supabase-setup.sql` and this `README.md`, then click **Commit changes**.
4. Open **Settings → Pages**. Under **Branch**, pick `main` and `/ (root)`, then **Save**.
5. After a minute or two the site is live at **https://mrab-asdk12.github.io/sweetsuite/**

The site now works in **demo mode**: everything runs, but each visitor's votes stay in their own browser.

## 2. Turn on shared voting (about 10 minutes, free)

1. Go to **supabase.com**, sign up, and click **New project**. Name it `sweetsuite`, pick a region near you (US West is fine for Alaska), set a database password, and create it.
2. Open **SQL Editor → New query**, paste everything from `supabase-setup.sql`, and click **Run**. It should say *Success*.
3. Open **Authentication → Sign In / Providers** and turn on **Allow anonymous sign-ins**. Save.
4. Open **Authentication → Rate Limits** and raise **anonymous sign-ins per hour** to 300 or more. A whole school shares one internet address, so the default would stop a staff meeting after about 30 teachers.
5. Open **Project Settings → API** (or **Connect**) and copy the **Project URL** and the **anon / publishable** key.
6. On GitHub, open `config.js`, click the pencil, paste both values between the quotes, and **Commit changes**.

Reload the site: under *All apps* it should say **"Your votes are shared with everyone on SweetSuite."**

Both values in `config.js` are meant to be public. The rules in the SQL file let each visitor change only their own votes, and let only owners change tag cleanup. Never paste the **service_role** / secret key anywhere on the site.

## 3. Make yourself the owner

1. Open the site in the browser you'll manage it from and scroll to the bottom. Copy **Your voter ID**.
2. In Supabase, open **SQL Editor** and run (with your ID):
   ```sql
   insert into ss_admins (uid) values ('paste-your-voter-id-here');
   ```
3. Reload SweetSuite and tap **+ Add an app**. A **Tag cleanup** panel appears there for you: merge look-alike tags, hide a tag, and see problem reports.

Your voter ID belongs to that browser. If you clear its data, you get a new ID and need to add it again.

## 4. Later: sweetsuite.org

Once the domain is registered: in **Settings → Pages → Custom domain** type `sweetsuite.org`, then add the DNS records GitHub shows at your domain registrar.

## Known limits of the prototype

- Voting is per browser. Someone who clears their browser or switches devices can vote again, and loses the ability to take back old votes.
- My SweetSuite stays in each browser. **Put on my phone** carries it to a phone.
- The free Supabase plan pauses a project after a week with no visits; one click in the dashboard wakes it.
