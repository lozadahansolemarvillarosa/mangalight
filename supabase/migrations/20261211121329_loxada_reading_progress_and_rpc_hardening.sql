-- Loxada source SQL parity: reading follows/progress + RPC privilege hardening.
-- Safe additive migration; preserves all existing records.
create table if not exists public.series_follows (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  series_id uuid not null references public.manga_series(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint series_follows_user_series_key unique (user_id, series_id)
);
create index if not exists series_follows_series_idx on public.series_follows(series_id);

create table if not exists public.reading_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  series_id uuid not null references public.manga_series(id) on delete cascade,
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  page_number integer not null default 1 check (page_number >= 1),
  completed boolean not null default false,
  last_read_at timestamptz not null default now(),
  constraint reading_progress_user_series_key unique (user_id, series_id)
);
create index if not exists reading_progress_user_last_read_idx
  on public.reading_progress(user_id, last_read_at desc);

alter table public.series_follows enable row level security;
alter table public.reading_progress enable row level security;

drop policy if exists series_follows_read_own on public.series_follows;
create policy series_follows_read_own on public.series_follows
  for select to authenticated using (user_id = (select auth.uid()) or private.is_admin());
drop policy if exists series_follows_insert_own on public.series_follows;
create policy series_follows_insert_own on public.series_follows
  for insert to authenticated with check (
    user_id = (select auth.uid())
    and exists (select 1 from public.manga_series s
      where s.id = series_id and s.publication_status = 'published')
  );
drop policy if exists series_follows_delete_own on public.series_follows;
create policy series_follows_delete_own on public.series_follows
  for delete to authenticated using (user_id = (select auth.uid()) or private.is_admin());

drop policy if exists reading_progress_read_own on public.reading_progress;
create policy reading_progress_read_own on public.reading_progress
  for select to authenticated using (user_id = (select auth.uid()) or private.is_admin());
drop policy if exists reading_progress_insert_own on public.reading_progress;
create policy reading_progress_insert_own on public.reading_progress
  for insert to authenticated with check (
    user_id = (select auth.uid())
    and exists (select 1 from public.chapters c
      join public.manga_series s on s.id = c.series_id
      where c.id = chapter_id and c.series_id = reading_progress.series_id
        and c.status = 'published' and s.publication_status = 'published')
  );
drop policy if exists reading_progress_update_own on public.reading_progress;
create policy reading_progress_update_own on public.reading_progress
  for update to authenticated using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and exists (select 1 from public.chapters c
      join public.manga_series s on s.id = c.series_id
      where c.id = chapter_id and c.series_id = reading_progress.series_id
        and c.status = 'published' and s.publication_status = 'published')
  );
drop policy if exists reading_progress_delete_own on public.reading_progress;
create policy reading_progress_delete_own on public.reading_progress
  for delete to authenticated using (user_id = (select auth.uid()) or private.is_admin());

revoke execute on function public.admin_adjust_inventory(uuid, integer, text) from public, anon;
revoke execute on function public.admin_review_author_application(uuid, text, text) from public, anon;
revoke execute on function public.admin_review_chapter(uuid, text, text) from public, anon;
revoke execute on function public.admin_review_novel_chapter(uuid, text, text) from public, anon;
revoke execute on function public.admin_review_series(uuid, text, text) from public, anon;
revoke execute on function public.admin_update_order(uuid, text) from public, anon;
revoke execute on function public.cancel_my_order(uuid) from public, anon;
revoke execute on function public.confirm_my_delivery(uuid) from public, anon;
revoke execute on function public.place_order(jsonb, text, text, text, text) from public, anon;

grant execute on function public.admin_adjust_inventory(uuid, integer, text) to authenticated;
grant execute on function public.admin_review_author_application(uuid, text, text) to authenticated;
grant execute on function public.admin_review_chapter(uuid, text, text) to authenticated;
grant execute on function public.admin_review_novel_chapter(uuid, text, text) to authenticated;
grant execute on function public.admin_review_series(uuid, text, text) to authenticated;
grant execute on function public.admin_update_order(uuid, text) to authenticated;
grant execute on function public.cancel_my_order(uuid) to authenticated;
grant execute on function public.confirm_my_delivery(uuid) to authenticated;
grant execute on function public.place_order(jsonb, text, text, text, text) to authenticated;
