# PayQuest

A pixel-art game that explains the card payment journey on the four-corner model (cardholder, merchant, acquirer, Visa / Mastercard, issuer), from authorization to clearing, settlement and disputes, with PowerCARD upskilling, quizzes and trainer learning links.

Static site (one `index.html`, no build step) hosted on **Cloudflare Pages**, with **Supabase** for login, trainer rights, shared learning links and learner progress.

## Files

| File | Role |
|---|---|
| `index.html` | The whole game |
| `config.js` | Supabase URL and anon key (empty = offline mode, no login) |
| `supabase/schema.sql` | Tables and Row Level Security policies |
| `_headers` | Security headers for Cloudflare Pages |

## 1. Supabase

1. Create a project at supabase.com.
2. **SQL Editor → New query**: paste `supabase/schema.sql` and run it.
3. **Authentication → URL Configuration**: set *Site URL* to your Cloudflare address (e.g. `https://payquest.pages.dev`) and add it to *Redirect URLs*.
4. **Authentication → Providers → Email**: keep Email enabled (confirm email on is recommended).
5. **Project Settings → API**: copy the *Project URL* and the *anon public* key into `config.js`, then commit.

### Make someone a trainer
After the person has created an account in PayQuest, run in the SQL Editor:

```sql
insert into public.trainers (user_id)
select id from auth.users where email = 'trainer@example.com';
```

They sign out and in again; the button turns to TRAINER and DETAILS shows the "add a link" form.

## 2. Cloudflare Pages

1. Cloudflare dashboard → **Workers & Pages → Create → Pages → Connect to Git**.
2. Pick this repository, branch `main`.
3. Build settings: *Framework preset* **None**, *Build command* empty, *Build output directory* `/`.
4. Deploy. Every push to `main` redeploys automatically.
5. Optional: **Custom domains** to use e.g. `payquest.hps-academy.com` (then add it to the Supabase redirect URLs).

## Security notes

- The anon key is public by design; the database is protected by RLS: everyone can read links, only trainers can write them, each learner reads and writes only their own progress.
- Never put the Supabase **service_role** key in this repository.

Questions: academy@hps-worldwide.com
