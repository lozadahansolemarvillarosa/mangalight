# MangaLight

MangaLight is a manga and light-novel platform for readers, creators, publishers, and administrators. The legacy Loxada Books PHP/MySQL application has been moved onto the existing **Next.js App Router + Supabase** foundation. PHP/XAMPP is no longer the application runtime.

## Stack

- Next.js App Router, React, TypeScript, Tailwind CSS
- Supabase Auth, PostgreSQL, Row Level Security, and Storage
- Vercel deployment
- Philippine Peso (PHP / ₱) as the commerce currency

## Supabase project setup

The PostgreSQL schema is deployed to the connected Supabase project. Its versioned source is in `supabase/migrations/`.

```bash
npm install
npx supabase login
npx supabase link --project-ref khkckboclmjchsaoldev
npx supabase migration list
```

For a new environment, apply the checked-in migrations with:

```bash
npx supabase db push
```

Demo seed scripts are intentionally disabled. Do not run the legacy `reset_admin_dashboard.sql` against a live environment.

## Environment

Copy `.env.example` to `.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Use the publishable key in browser/server Supabase clients. Never expose a Supabase secret/service-role key in a `NEXT_PUBLIC_*` variable. Privileged checkout, order creation, payment verification, and library grants must run server-side.

## First administrator

New signups are created in Supabase Auth and mirrored to `public.profiles` with the safe default role `customer`. Do not let an arbitrary first public signup self-promote to administrator.

1. Create the project owner's account through the MangaLight sign-up page.
2. In Supabase Dashboard → Authentication → Users, copy that account's UUID.
3. In SQL Editor, promote that exact account:

```sql
update public.profiles
set role = 'admin'
where id = 'PASTE_OWNER_AUTH_USER_UUID_HERE'::uuid;
```

The profile role is not writable by normal authenticated clients. Use the dashboard SQL editor or a trusted server-side admin workflow for role changes.

## Data model and security

The initial migrations convert the XAMPP schema to PostgreSQL and include catalog, manga series, chapters/pages, light-novel chapters, author applications, library entitlements, products/variants, carts, orders, refunds, suppliers, warehouses, inventory, purchasing, operating expenses, targets, forecasts, BI facts, and audit logs.

- Legacy numeric IDs are UUIDs; references point to Supabase Auth-backed `profiles`.
- Legacy `users.password_hash` is not imported. Supabase Auth owns passwords and sessions.
- Paid novel text is stored separately in `novel_chapter_content` so catalog metadata does not expose the full chapter body.
- Every public application table has RLS enabled. Public catalog reads are limited to published/active records; author writes are limited to their own draft submissions; admin access is role-gated.
- Manga page images and digital editions use private Storage buckets. Cover art uses a public bucket.
- Digital download delivery and paid chapter/library grants must be issued by trusted server-side code after payment verification.
- BI facts are captured once per paid order item; simulated classroom data is not inserted into production.

Storage path conventions:
- Covers: `<auth-user-uuid>/<filename>`
- Manga pages: `<series-uuid>/<chapter-uuid>/<page-file>`
- Digital files: `<product-uuid>/<filename>`

## App routes and project structure

- `app/` — Next.js routes and layouts
- `app/catalog/` — live public catalog backed by Supabase
- `app/auth/` — Supabase authentication routes
- `app/protected/` — authenticated workspace
- `lib/supabase/` — typed browser/server clients and generated database types
- `supabase/migrations/` — versioned PostgreSQL schema and RLS changes
- `supabase/config.toml` — linked Supabase CLI configuration

## Local development and checks

```bash
npm run dev
npm run lint
npm run build
```

Open [http://localhost:3000](http://localhost:3000).

## Current implementation status

The project is now on the Next.js runtime, the Supabase schema is deployed, and the public catalog reads from the database. The reader, creator publishing workflow, payment/checkout flow, inventory operations, and BI dashboards remain the next implementation phases. The database foundation does not imply that those UI workflows are already complete.
