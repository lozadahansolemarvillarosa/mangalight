-- Applied to Supabase project mangalightDB (20261211051623).
-- Public catalog RLS predicates call this helper; it is safe for anon because auth.uid() is NULL.
grant usage on schema private to anon;
grant execute on function private.is_admin() to anon;
