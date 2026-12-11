-- Explicit table grants complement the row-level security policies.
grant select, insert, delete on table public.series_follows to authenticated;
grant select, insert, update, delete on table public.reading_progress to authenticated;
