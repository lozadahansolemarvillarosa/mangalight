-- Applied to Supabase project mangalightDB (20261211051346).
drop policy chapters_author_manage on public.chapters;
drop policy chapters_public_read on public.chapters;
create policy chapters_public_read on public.chapters for select to anon,authenticated using(
 private.is_admin()
 or (status='published' and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.publication_status='published'))
 or (status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid())))
);
create policy chapters_author_insert on public.chapters for insert to authenticated with check(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid())));
create policy chapters_author_update on public.chapters for update to authenticated using(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid()))) with check(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid())));
create policy chapters_author_delete on public.chapters for delete to authenticated using(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid())));

drop policy chapter_pages_author_manage on public.chapter_pages;
drop policy chapter_pages_entitled_read on public.chapter_pages;
create policy chapter_pages_entitled_read on public.chapter_pages for select to anon,authenticated using(
 private.is_admin()
 or exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id
   where c.id=chapter_pages.chapter_id and c.status='published' and s.publication_status='published'
   and (c.access_type='free' or exists(select 1 from public.user_library ul where ul.chapter_id=c.id and ul.user_id=(select auth.uid()))))
 or exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))
);
create policy chapter_pages_author_insert on public.chapter_pages for insert to authenticated with check(exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));
create policy chapter_pages_author_update on public.chapter_pages for update to authenticated using(exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))) with check(exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));
create policy chapter_pages_author_delete on public.chapter_pages for delete to authenticated using(exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));

drop policy novel_chapters_author_manage on public.novel_chapters;
drop policy novel_chapters_public_read on public.novel_chapters;
create policy novel_chapters_public_read on public.novel_chapters for select to anon,authenticated using(
 private.is_admin()
 or (status='published' and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.publication_status='published'))
 or (status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid())))
);
create policy novel_chapters_author_insert on public.novel_chapters for insert to authenticated with check(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid())));
create policy novel_chapters_author_update on public.novel_chapters for update to authenticated using(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid()))) with check(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid())));
create policy novel_chapters_author_delete on public.novel_chapters for delete to authenticated using(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid())));

drop policy novel_content_author_manage on public.novel_chapter_content;
drop policy novel_content_entitled_read on public.novel_chapter_content;
create policy novel_content_entitled_read on public.novel_chapter_content for select to authenticated using(
 private.is_admin()
 or exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id
   where nc.id=novel_chapter_content.novel_chapter_id and nc.status='published' and s.publication_status='published'
   and (nc.access_type='free' or exists(select 1 from public.novel_library nl where nl.novel_chapter_id=nc.id and nl.user_id=(select auth.uid()))))
 or exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))
);
create policy novel_content_author_insert on public.novel_chapter_content for insert to authenticated with check(exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));
create policy novel_content_author_update on public.novel_chapter_content for update to authenticated using(exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))) with check(exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));
create policy novel_content_author_delete on public.novel_chapter_content for delete to authenticated using(exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));

