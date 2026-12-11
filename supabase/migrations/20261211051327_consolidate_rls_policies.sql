-- Applied to Supabase project mangalightDB (20261211051327).
-- Consolidate administrator access into existing row policies to avoid overlapping permissive policies.
drop policy admin_all on public.profiles;
drop policy admin_all on public.categories;
drop policy admin_all on public.products;
drop policy admin_all on public.manga_series;
drop policy admin_all on public.chapters;
drop policy admin_all on public.chapter_pages;
drop policy admin_all on public.novel_chapters;
drop policy admin_all on public.novel_chapter_content;
drop policy admin_all on public.author_applications;
drop policy admin_all on public.user_library;
drop policy admin_all on public.novel_library;
drop policy admin_all on public.cart_items;
drop policy admin_all on public.orders;
drop policy admin_all on public.order_items;
drop policy admin_all on public.refunds;
drop policy admin_all on public.product_digital_assets;

drop policy profiles_read_self on public.profiles;
drop policy profiles_insert_self on public.profiles;
drop policy profiles_update_self on public.profiles;
create policy profiles_read_self on public.profiles for select to authenticated using(id=(select auth.uid()) or private.is_admin());
create policy profiles_insert_self on public.profiles for insert to authenticated with check((id=(select auth.uid()) and role='customer') or private.is_admin());
create policy profiles_update_self on public.profiles for update to authenticated using(id=(select auth.uid()) or private.is_admin()) with check(id=(select auth.uid()) or private.is_admin());

drop policy categories_public_read on public.categories;
create policy categories_public_read on public.categories for select to anon,authenticated using(true);
create policy categories_admin_insert on public.categories for insert to authenticated with check(private.is_admin());
create policy categories_admin_update on public.categories for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy categories_admin_delete on public.categories for delete to authenticated using(private.is_admin());

drop policy products_public_read on public.products;
drop policy products_author_insert on public.products;
drop policy products_author_update on public.products;
create policy products_public_read on public.products for select to anon,authenticated using(status='active' or creator_user_id=(select auth.uid()) or private.is_admin());
create policy products_author_insert on public.products for insert to authenticated with check(private.is_admin() or (creator_user_id=(select auth.uid()) and (select p.role from public.profiles p where p.id=(select auth.uid()))='author' and status='draft'));
create policy products_author_update on public.products for update to authenticated using(private.is_admin() or (creator_user_id=(select auth.uid()) and status='draft')) with check(private.is_admin() or (creator_user_id=(select auth.uid()) and status='draft'));
create policy products_admin_delete on public.products for delete to authenticated using(private.is_admin());

drop policy series_public_read on public.manga_series;
drop policy series_author_insert on public.manga_series;
drop policy series_author_update on public.manga_series;
create policy series_public_read on public.manga_series for select to anon,authenticated using(publication_status='published' or creator_id=(select auth.uid()) or private.is_admin());
create policy series_author_insert on public.manga_series for insert to authenticated with check(private.is_admin() or (creator_id=(select auth.uid()) and (select p.role from public.profiles p where p.id=(select auth.uid()))='author' and publication_status in ('draft','pending')));
create policy series_author_update on public.manga_series for update to authenticated using(private.is_admin() or (creator_id=(select auth.uid()) and publication_status in ('draft','pending','rejected'))) with check(private.is_admin() or (creator_id=(select auth.uid()) and publication_status in ('draft','pending','rejected')));
create policy series_admin_delete on public.manga_series for delete to authenticated using(private.is_admin());

drop policy chapters_public_read on public.chapters;
drop policy chapters_author_manage on public.chapters;
create policy chapters_public_read on public.chapters for select to anon,authenticated using((status='published' and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.publication_status='published')) or private.is_admin());
create policy chapters_author_manage on public.chapters for all to authenticated using(private.is_admin() or (status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid())))) with check(private.is_admin() or (status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid()))));

drop policy chapter_pages_entitled_read on public.chapter_pages;
drop policy chapter_pages_author_manage on public.chapter_pages;
create policy chapter_pages_entitled_read on public.chapter_pages for select to anon,authenticated using(private.is_admin() or exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status='published' and s.publication_status='published' and (c.access_type='free' or exists(select 1 from public.user_library ul where ul.chapter_id=c.id and ul.user_id=(select auth.uid())))));
create policy chapter_pages_author_manage on public.chapter_pages for all to authenticated using(private.is_admin() or exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))) with check(private.is_admin() or exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));

drop policy novel_chapters_public_read on public.novel_chapters;
drop policy novel_chapters_author_manage on public.novel_chapters;
create policy novel_chapters_public_read on public.novel_chapters for select to anon,authenticated using((status='published' and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.publication_status='published')) or private.is_admin());
create policy novel_chapters_author_manage on public.novel_chapters for all to authenticated using(private.is_admin() or (status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid())))) with check(private.is_admin() or (status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid()))));

drop policy novel_content_entitled_read on public.novel_chapter_content;
drop policy novel_content_author_manage on public.novel_chapter_content;
create policy novel_content_entitled_read on public.novel_chapter_content for select to authenticated using(private.is_admin() or exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status='published' and s.publication_status='published' and (nc.access_type='free' or exists(select 1 from public.novel_library nl where nl.novel_chapter_id=nc.id and nl.user_id=(select auth.uid())))));
create policy novel_content_author_manage on public.novel_chapter_content for all to authenticated using(private.is_admin() or exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))) with check(private.is_admin() or exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));

drop policy author_applications_read_self on public.author_applications;
drop policy author_applications_insert_self on public.author_applications;
create policy author_applications_read_self on public.author_applications for select to authenticated using(user_id=(select auth.uid()) or private.is_admin());
create policy author_applications_insert_self on public.author_applications for insert to authenticated with check((user_id=(select auth.uid()) and status='pending') or private.is_admin());
create policy author_applications_admin_update on public.author_applications for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy author_applications_admin_delete on public.author_applications for delete to authenticated using(private.is_admin());

drop policy user_library_read_self on public.user_library;
create policy user_library_read_self on public.user_library for select to authenticated using(user_id=(select auth.uid()) or private.is_admin());
create policy user_library_admin_insert on public.user_library for insert to authenticated with check(private.is_admin());
create policy user_library_admin_update on public.user_library for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy user_library_admin_delete on public.user_library for delete to authenticated using(private.is_admin());

drop policy novel_library_read_self on public.novel_library;
create policy novel_library_read_self on public.novel_library for select to authenticated using(user_id=(select auth.uid()) or private.is_admin());
create policy novel_library_admin_insert on public.novel_library for insert to authenticated with check(private.is_admin());
create policy novel_library_admin_update on public.novel_library for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy novel_library_admin_delete on public.novel_library for delete to authenticated using(private.is_admin());

drop policy cart_items_owner_all on public.cart_items;
create policy cart_items_owner_all on public.cart_items for all to authenticated using(user_id=(select auth.uid()) or private.is_admin()) with check(user_id=(select auth.uid()) or private.is_admin());

drop policy orders_owner_read on public.orders;
create policy orders_owner_read on public.orders for select to authenticated using(user_id=(select auth.uid()) or private.is_admin());
create policy orders_admin_insert on public.orders for insert to authenticated with check(private.is_admin());
create policy orders_admin_update on public.orders for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy orders_admin_delete on public.orders for delete to authenticated using(private.is_admin());

drop policy order_items_owner_read on public.order_items;
create policy order_items_owner_read on public.order_items for select to authenticated using(exists(select 1 from public.orders o where o.id=order_items.order_id and o.user_id=(select auth.uid())) or private.is_admin());
create policy order_items_admin_insert on public.order_items for insert to authenticated with check(private.is_admin());
create policy order_items_admin_update on public.order_items for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy order_items_admin_delete on public.order_items for delete to authenticated using(private.is_admin());

drop policy refunds_owner_read on public.refunds;
create policy refunds_owner_read on public.refunds for select to authenticated using(exists(select 1 from public.order_items oi join public.orders o on o.id=oi.order_id where oi.id=refunds.order_item_id and o.user_id=(select auth.uid())) or private.is_admin());
create policy refunds_admin_insert on public.refunds for insert to authenticated with check(private.is_admin());
create policy refunds_admin_update on public.refunds for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy refunds_admin_delete on public.refunds for delete to authenticated using(private.is_admin());

drop policy product_digital_assets_entitled_read on public.product_digital_assets;
create policy product_digital_assets_entitled_read on public.product_digital_assets for select to authenticated using(private.is_admin() or exists(select 1 from public.order_items oi join public.orders o on o.id=oi.order_id where oi.product_id=product_digital_assets.product_id and oi.edition='digital' and o.user_id=(select auth.uid()) and o.payment_status='paid'));
create policy product_digital_assets_admin_insert on public.product_digital_assets for insert to authenticated with check(private.is_admin());
create policy product_digital_assets_admin_update on public.product_digital_assets for update to authenticated using(private.is_admin()) with check(private.is_admin());
create policy product_digital_assets_admin_delete on public.product_digital_assets for delete to authenticated using(private.is_admin());

