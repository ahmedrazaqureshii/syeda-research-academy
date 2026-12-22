# Syeda Research Academy, Qatar Conferences

Static site, no build step. Qatar based conferences only, free and paid, 14 verified listings.
Live target: https://syeda-research-academy.vercel.app/

## 1. Create the GitHub repo and push

Create a new public repo named `syeda-research-academy` under `ahmedrazaqureshii`, then from this folder:

```bash
git init
git add .
git commit -m "Syeda Research Academy Qatar conferences site"
git branch -M main
git remote add origin https://github.com/ahmedrazaqureshii/syeda-research-academy.git
git push -u origin main
```

## 2. Deploy on Vercel

1. Vercel Dashboard, Add New, Project.
2. Import `ahmedrazaqureshii/syeda-research-academy`.
3. Project name: `syeda-research-academy` so the domain becomes `syeda-research-academy.vercel.app`.
4. Framework preset: Other. No build command. Output directory: leave default (root).
5. Deploy. Future pushes to `main` auto deploy.

## 3. Supabase setup

Uses the existing Supabase project `syedaresearchacademy` (ref `geiyfgakhlxlcsuzqvoi`),
with separate tables so the courses site data is untouched:
`conferences_qatar`, `site_content_qatar`, `messages_qatar`.

1. Supabase Dashboard, SQL Editor, paste all of `supabase-setup.sql`, Run.
   This creates the tables, row level security, and seeds the 14 conferences and site content.
2. Supabase Dashboard, Project Settings, API, copy the `anon` public key.
   Never use the service role key in this site.
3. Paste the anon key in the clearly marked `SRA CONFIG` block at the top of each page that needs it:
   `index.html`, `about/index.html`, `founder/index.html`, `contact/index.html`,
   `terms-and-conditions/index.html`, `admin/index.html`.
   Replace `PASTE_SUPABASE_ANON_KEY_HERE` in each file, commit and push.
   Until the key is pasted, the public site falls back to `conferences.json` and embedded text,
   and the contact form falls back to email.
4. Supabase Dashboard, Authentication, Users, Add user:
   email `ahmedrqureshi04@gmail.com`, set a strong password, confirm the user.
   Only this email has write access under row level security.

## 4. Admin dashboard

Open `https://syeda-research-academy.vercel.app/admin/` (or `/dashboard/`, it redirects to admin).
Log in with the Supabase admin email and password. Sections: Dashboard, Conferences,
Pages, Media, Navigation, Site settings, SEO settings, Users, Messages, Analytics.
Conference edits save to `conferences_qatar`, page and settings edits save to
`site_content_qatar`, contact form messages appear under Messages.

## 5. Import or seed conferences

The SQL file already seeds the 14 verified conferences. To add more later, use
Admin, Conferences, Add conference, with the official organizer URL, exact dates,
Qatar venue and city. Entry type and price only where the organizer states them.
`conferences.json` is the offline fallback copy of the same 14 listings, keep it in
sync when listings change in a big way.

## Files

- `index.html` home with search, filters, cards, newest, updated, FAQ
- `about/`, `founder/`, `contact/`, `terms-and-conditions/` separate pages
- `admin/` dashboard, `dashboard/` redirect to admin
- `conferences.json` fallback listings
- `assets/` logo, favicon, hero, founder photo, card covers, site.css, site.js
- `sitemap.xml`, `robots.txt`, `vercel.json`, `supabase-setup.sql`
