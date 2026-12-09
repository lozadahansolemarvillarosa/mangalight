# MangaLight

MangaLight is a manga and light-novel platform for readers, creators, publishers, and administrators.

This repository contains the application foundation. The original Next.js + Supabase starter welcome screen and tutorial have been removed while the authentication foundation and reusable UI primitives are retained.

## Technology

- Next.js App Router
- React
- TypeScript
- Tailwind CSS
- Supabase Auth and PostgreSQL
- Vercel deployments

## Getting started

### Requirements

- Node.js (current LTS recommended)
- npm
- A Supabase project

### Install

```bash
npm install
```

### Configure environment

Create `.env.local` from `.env.example` and provide the values from your Supabase project's API settings:

```env
NEXT_PUBLIC_SUPABASE_URL=your-project-url
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=your-publishable-key
```

Never place a Supabase secret/service-role key in a `NEXT_PUBLIC_*` variable or expose it to browser code.

### Run locally

```bash
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

### Quality checks

```bash
npm run lint
npm run build
```

## Project structure

- `app/` — routes, layouts, and application pages
- `app/auth/` — Supabase authentication routes
- `app/protected/` — authenticated MangaLight workspace
- `components/` — shared React components and UI primitives
- `lib/supabase/` — browser, server, and session helpers

## Implementation principles

- Preserve server-side authentication and protected-route checks.
- Keep privileged Supabase credentials server-only.
- Enable Row Level Security on every application table in exposed schemas.
- Use migrations for schema changes and keep schema changes reviewable.
- Store digital manga assets in private Supabase Storage buckets and authorize access through server-side checks.
- Use Philippine Pesos (PHP / ₱) as the platform's default commerce currency when commerce is implemented.
- Keep demo data separate from production data.

## Current baseline

The public homepage and authenticated workspace are branded for MangaLight. The workspace currently contains module placeholders only; catalog, reading, publishing, commerce, and analytics functionality will be implemented incrementally.

The Supabase application schema is intentionally empty at this stage.
