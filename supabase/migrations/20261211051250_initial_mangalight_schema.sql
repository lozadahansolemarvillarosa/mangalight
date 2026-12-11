-- Applied to Supabase project mangalightDB (20261211051250).
-- MangaLight PostgreSQL/Supabase schema converted from the supplied Loxada Books MySQL SQL.
-- Fresh-project migration. auth.users replaces the legacy users/password_hash table.
-- Demo seeds and destructive reset SQL are deliberately excluded.

create extension if not exists pgcrypto;
create schema if not exists private;
do $$ begin create type public.app_role as enum ('customer','author','admin'); exception when duplicate_object then null; end $$;

create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null, email text, role public.app_role not null default 'customer',
 status text not null default 'active' check(status in ('active','suspended')),
 avatar_path text, bio text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);

create or replace function private.is_admin() returns boolean language sql stable security definer set search_path='' as $$
 select exists(select 1 from public.profiles p where p.id=(select auth.uid()) and p.role='admin'::public.app_role and p.status='active');
$$;
revoke all on function private.is_admin() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.is_admin() to authenticated;

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into public.profiles(id,display_name,email)
 values(new.id,coalesce(nullif(new.raw_user_meta_data->>'display_name',''),split_part(new.email,'@',1),'Reader'),new.email)
 on conflict(id) do nothing;
 return new;
end;
$$;
revoke all on function public.handle_new_user() from public, anon, authenticated;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();

create table public.categories(id uuid primary key default gen_random_uuid(),name text not null unique,description text,created_at timestamptz not null default now());
create table public.suppliers(id uuid primary key default gen_random_uuid(),name text not null,contact_name text,email text,phone text,address text,terms text,status text not null default 'active' check(status in ('active','inactive')),created_at timestamptz not null default now(),updated_at timestamptz not null default now());
create table public.warehouses(id uuid primary key default gen_random_uuid(),name text not null,location text,created_at timestamptz not null default now());

create table public.products(
 id uuid primary key default gen_random_uuid(),sku text unique,title text not null,slug text unique,author text,publisher text,
 category_id uuid references public.categories(id) on delete set null,genre text,
 format text not null default 'Manga' check(format in ('Manga','Light Novel','Merchandise')),synopsis text,cover_path text,
 price numeric(12,2) not null default 0 check(price>=0),digital_price numeric(12,2) not null default 0 check(digital_price>=0),
 acquisition_cost numeric(12,2) not null default 0 check(acquisition_cost>=0),stock integer not null default 0 check(stock>=0),
 status text not null default 'draft' check(status in ('draft','active','archived')),
 digital_format text check(digital_format is null or digital_format in ('PDF','EPUB','CBZ')),digital_file_path text,
 creator_user_id uuid references public.profiles(id) on delete set null,
 product_review_status text check(product_review_status is null or product_review_status in ('pending','approved','rejected')),
 product_review_note text,source_series_id uuid,currency_code text not null default 'PHP' check(currency_code='PHP'),
 created_at timestamptz not null default now(),updated_at timestamptz not null default now()
);
create table public.product_variants(id uuid primary key default gen_random_uuid(),product_id uuid not null references public.products(id) on delete cascade,variant_name text not null,sku text unique,price numeric(12,2) not null check(price>=0),stock integer not null default 0 check(stock>=0),created_at timestamptz not null default now());

create table public.manga_series(
 id uuid primary key default gen_random_uuid(),creator_id uuid not null references public.profiles(id) on delete restrict,
 title text not null,slug text not null unique,synopsis text,genre text,cover_path text,
 story_type text not null default 'Manga' check(story_type in ('Manga','Light Novel')),
 publication_status text not null default 'draft' check(publication_status in ('draft','pending','approved','published','rejected','unpublished')),
 review_note text,approved_by uuid references public.profiles(id) on delete set null,approved_at timestamptz,release_schedule text,
 created_at timestamptz not null default now(),updated_at timestamptz not null default now()
);
alter table public.products add constraint products_source_series_id_fkey foreign key(source_series_id) references public.manga_series(id) on delete set null;

create table public.chapters(
 id uuid primary key default gen_random_uuid(),series_id uuid not null references public.manga_series(id) on delete cascade,
 chapter_number numeric(8,2) not null,title text not null,synopsis text,
 access_type text not null default 'free' check(access_type in ('free','paid')),
 price numeric(10,2) not null default 0 check(price>=0),
 status text not null default 'draft' check(status in ('draft','pending','approved','published','rejected')),
 release_at timestamptz,review_note text,created_at timestamptz not null default now(),unique(series_id,chapter_number)
);
create table public.chapter_pages(id uuid primary key default gen_random_uuid(),chapter_id uuid not null references public.chapters(id) on delete cascade,page_number integer not null check(page_number>0),image_path text not null,created_at timestamptz not null default now(),unique(chapter_id,page_number));

create table public.novel_chapters(
 id uuid primary key default gen_random_uuid(),series_id uuid not null references public.manga_series(id) on delete cascade,
 chapter_number numeric(8,2) not null,title text not null,access_type text not null default 'free' check(access_type in ('free','paid')),
 price numeric(10,2) not null default 0 check(price>=0),status text not null default 'pending' check(status in ('draft','pending','approved','published','rejected')),
 review_note text,created_at timestamptz not null default now(),unique(series_id,chapter_number)
);
-- Split prose from chapter metadata so paid novel text cannot leak through public catalog queries.
create table public.novel_chapter_content(novel_chapter_id uuid primary key references public.novel_chapters(id) on delete cascade,body text not null,updated_at timestamptz not null default now());

create table public.product_chapters(id uuid primary key default gen_random_uuid(),product_id uuid not null references public.products(id) on delete cascade,chapter_id uuid not null references public.chapters(id) on delete cascade,unique(product_id,chapter_id));
create table public.product_novel_chapters(id uuid primary key default gen_random_uuid(),product_id uuid not null references public.products(id) on delete cascade,novel_chapter_id uuid not null references public.novel_chapters(id) on delete cascade,unique(product_id,novel_chapter_id));

create table public.author_applications(
 id uuid primary key default gen_random_uuid(),user_id uuid not null unique references public.profiles(id) on delete cascade,
 pen_name text not null,bio text not null,portfolio_url text,sample_work_url text,
 status text not null default 'pending' check(status in ('pending','approved','rejected')),admin_note text,
 reviewed_by uuid references public.profiles(id) on delete set null,reviewed_at timestamptz,created_at timestamptz not null default now()
);
create table public.user_library(id uuid primary key default gen_random_uuid(),user_id uuid not null references public.profiles(id) on delete cascade,chapter_id uuid not null references public.chapters(id) on delete cascade,order_item_id uuid,granted_at timestamptz not null default now(),unique(user_id,chapter_id));
create table public.novel_library(id uuid primary key default gen_random_uuid(),user_id uuid not null references public.profiles(id) on delete cascade,novel_chapter_id uuid not null references public.novel_chapters(id) on delete cascade,granted_at timestamptz not null default now(),unique(user_id,novel_chapter_id));
create table public.product_digital_assets(id uuid primary key default gen_random_uuid(),product_id uuid not null references public.products(id) on delete cascade,format text not null check(format in ('PDF','EPUB','CBZ')),file_path text not null,created_at timestamptz not null default now(),unique(product_id,format));
create table public.cart_items(id uuid primary key default gen_random_uuid(),user_id uuid not null references public.profiles(id) on delete cascade,product_id uuid not null references public.products(id) on delete cascade,edition text not null default 'physical' check(edition in ('physical','digital')),quantity integer not null default 1 check(quantity>0),created_at timestamptz not null default now(),updated_at timestamptz not null default now(),unique(user_id,product_id,edition));

create table public.orders(
 id uuid primary key default gen_random_uuid(),order_number text not null unique,user_id uuid not null references public.profiles(id) on delete restrict,
 subtotal numeric(12,2) not null check(subtotal>=0),shipping_fee numeric(12,2) not null default 0 check(shipping_fee>=0),
 total numeric(12,2) not null check(total>=0),currency_code text not null default 'PHP' check(currency_code='PHP'),
 payment_method text,payment_status text not null default 'pending' check(payment_status in ('pending','paid','failed','refunded','awaiting_cod')),
 order_status text not null default 'placed' check(order_status in ('placed','processing','packed','shipped','delivered','cancelled')),
 recipient text,phone text,shipping_address text,created_at timestamptz not null default now(),updated_at timestamptz not null default now()
);
create table public.order_items(
 id uuid primary key default gen_random_uuid(),order_id uuid not null references public.orders(id) on delete cascade,
 product_id uuid not null references public.products(id) on delete restrict,variant_id uuid references public.product_variants(id) on delete set null,
 title_snapshot text not null,quantity integer not null check(quantity>0),unit_price numeric(12,2) not null check(unit_price>=0),
 unit_cost numeric(12,2) not null default 0 check(unit_cost>=0),edition text not null default 'physical' check(edition in ('physical','digital')),
 created_at timestamptz not null default now()
);
alter table public.user_library add constraint user_library_order_item_id_fkey foreign key(order_item_id) references public.order_items(id) on delete set null;
create table public.refunds(id uuid primary key default gen_random_uuid(),order_item_id uuid not null references public.order_items(id) on delete restrict,quantity integer not null check(quantity>0),amount numeric(12,2) not null check(amount>=0),reason text,status text not null default 'requested' check(status in ('requested','approved','rejected','completed')),created_at timestamptz not null default now());

create table public.inventory_movements(id uuid primary key default gen_random_uuid(),product_id uuid not null references public.products(id) on delete restrict,warehouse_id uuid references public.warehouses(id) on delete set null,movement_type text not null check(movement_type in ('opening','purchase','sale','return','adjustment','transfer_in','transfer_out')),quantity_change integer not null,unit_cost numeric(12,2) not null default 0 check(unit_cost>=0),reference text,note text,created_by uuid references public.profiles(id) on delete set null,created_at timestamptz not null default now());
create table public.purchase_orders(id uuid primary key default gen_random_uuid(),po_number text not null unique,supplier_id uuid not null references public.suppliers(id) on delete restrict,status text not null default 'draft' check(status in ('draft','ordered','partially_received','received','cancelled')),order_date date not null default current_date,expected_date date,notes text,created_by uuid references public.profiles(id) on delete set null,created_at timestamptz not null default now());
create table public.purchase_order_items(id uuid primary key default gen_random_uuid(),purchase_order_id uuid not null references public.purchase_orders(id) on delete cascade,product_id uuid not null references public.products(id) on delete restrict,quantity integer not null check(quantity>0),received_quantity integer not null default 0 check(received_quantity>=0),unit_cost numeric(12,2) not null check(unit_cost>=0));
create table public.operating_expenses(id uuid primary key default gen_random_uuid(),category text,amount numeric(12,2) not null check(amount>=0),expense_date date not null,reference text,created_by uuid references public.profiles(id) on delete set null,created_at timestamptz not null default now());
create table public.sales_targets(id uuid primary key default gen_random_uuid(),target_year smallint not null,target_month smallint check(target_month is null or target_month between 1 and 12),target_revenue numeric(14,2) not null default 0 check(target_revenue>=0),target_units integer not null default 0 check(target_units>=0),status text not null default 'draft' check(status in ('draft','approved')),notes text,unique nulls not distinct(target_year,target_month));
create table public.sales_forecasts(id uuid primary key default gen_random_uuid(),forecast_year smallint not null,forecast_month smallint not null check(forecast_month between 1 and 12),product_id uuid references public.products(id) on delete set null,projected_units numeric(12,2) not null,projected_revenue numeric(14,2) not null,method text not null default 'Moving average simulation',created_at timestamptz not null default now());
create table public.analytics_history(id uuid primary key default gen_random_uuid(),record_date date not null,product_id uuid references public.products(id) on delete set null,category_name text,supplier_name text,warehouse_name text,units_sold integer not null default 0,revenue numeric(14,2) not null default 0,acquisition_cost numeric(14,2) not null default 0,operating_expense numeric(14,2) not null default 0,returns_amount numeric(14,2) not null default 0,inventory_balance integer not null default 0,data_type text not null default 'historical_actual' check(data_type in ('historical_actual','projected')));
create table public.supplier_products(id uuid primary key default gen_random_uuid(),supplier_id uuid not null references public.suppliers(id) on delete cascade,product_id uuid not null references public.products(id) on delete cascade,supplier_sku text,lead_time_days smallint not null default 14 check(lead_time_days>=0),last_unit_cost numeric(12,2) not null default 0 check(last_unit_cost>=0),is_preferred boolean not null default false,unique(supplier_id,product_id));
create table public.warehouse_inventory(id uuid primary key default gen_random_uuid(),warehouse_id uuid not null references public.warehouses(id) on delete cascade,product_id uuid not null references public.products(id) on delete cascade,variant_id uuid references public.product_variants(id) on delete set null,quantity_on_hand integer not null default 0,reorder_point integer not null default 5 check(reorder_point>=0),updated_at timestamptz not null default now(),unique(warehouse_id,product_id));
create table public.bi_sales_facts(id uuid primary key default gen_random_uuid(),fact_date date not null,product_id uuid references public.products(id) on delete set null,variant_id uuid references public.product_variants(id) on delete set null,category_name text not null default 'Uncategorized',supplier_id uuid references public.suppliers(id) on delete set null,warehouse_id uuid references public.warehouses(id) on delete set null,units_sold integer not null default 0,revenue numeric(14,2) not null default 0,acquisition_cost numeric(14,2) not null default 0,operating_expense numeric(14,2) not null default 0,returns_amount numeric(14,2) not null default 0,data_class text not null default 'actual' check(data_class in ('actual','simulated','projected')),source_order_item_id uuid unique references public.order_items(id) on delete set null,source_note text,created_at timestamptz not null default now());
create table public.audit_logs(id uuid primary key default gen_random_uuid(),user_id uuid references public.profiles(id) on delete set null,action text not null,entity_type text,entity_id uuid,details jsonb not null default '{}'::jsonb,created_at timestamptz not null default now());

create index idx_products_status_created on public.products(status,created_at desc);
create index idx_products_category on public.products(category_id);
create index idx_series_status_created on public.manga_series(publication_status,created_at desc);
create index idx_series_creator on public.manga_series(creator_id);
create index idx_chapters_series_status on public.chapters(series_id,status,chapter_number);
create index idx_novel_chapters_series_status on public.novel_chapters(series_id,status,chapter_number);
create index idx_orders_user_created on public.orders(user_id,created_at desc);
create index idx_orders_payment_status on public.orders(payment_status);
create index idx_order_items_product on public.order_items(product_id);
create index idx_inventory_product_created on public.inventory_movements(product_id,created_at desc);
create index idx_bi_date_class on public.bi_sales_facts(fact_date,data_class);
create index idx_bi_product_date on public.bi_sales_facts(product_id,fact_date);
create index idx_analytics_history_date on public.analytics_history(record_date,data_type);

-- RLS and admin-only baseline for every public application table.
do $$
declare t text;
begin
 foreach t in array array['profiles','categories','suppliers','warehouses','products','product_variants','manga_series','chapters','chapter_pages','novel_chapters','novel_chapter_content','product_chapters','product_novel_chapters','author_applications','user_library','novel_library','product_digital_assets','cart_items','orders','order_items','refunds','inventory_movements','purchase_orders','purchase_order_items','operating_expenses','sales_targets','sales_forecasts','analytics_history','supplier_products','warehouse_inventory','bi_sales_facts','audit_logs'] loop
  execute format('alter table public.%I enable row level security',t);
  execute format('grant select,insert,update,delete on public.%I to authenticated',t);
  execute format('create policy admin_all on public.%I for all to authenticated using (private.is_admin()) with check (private.is_admin())',t);
 end loop;
end $$;
grant usage on schema public to anon,authenticated;
grant select on public.categories,public.products,public.manga_series,public.chapters,public.novel_chapters to anon;
grant select on public.categories,public.products,public.manga_series,public.chapters,public.novel_chapters to authenticated;
revoke update on public.profiles from authenticated;
grant update(display_name,avatar_path,bio) on public.profiles to authenticated;

create policy profiles_read_self on public.profiles for select to authenticated using(id=(select auth.uid()));
create policy profiles_insert_self on public.profiles for insert to authenticated with check(id=(select auth.uid()) and role='customer');
create policy profiles_update_self on public.profiles for update to authenticated using(id=(select auth.uid())) with check(id=(select auth.uid()));
create policy categories_public_read on public.categories for select to anon,authenticated using(true);

create policy products_public_read on public.products for select to anon,authenticated using(status='active' or creator_user_id=(select auth.uid()));
create policy products_author_insert on public.products for insert to authenticated with check(creator_user_id=(select auth.uid()) and (select p.role from public.profiles p where p.id=(select auth.uid()))='author');
create policy products_author_update on public.products for update to authenticated using(creator_user_id=(select auth.uid()) and status='draft') with check(creator_user_id=(select auth.uid()) and status='draft');

create policy series_public_read on public.manga_series for select to anon,authenticated using(publication_status='published' or creator_id=(select auth.uid()));
create policy series_author_insert on public.manga_series for insert to authenticated with check(creator_id=(select auth.uid()) and (select p.role from public.profiles p where p.id=(select auth.uid()))='author' and publication_status in ('draft','pending'));
create policy series_author_update on public.manga_series for update to authenticated using(creator_id=(select auth.uid()) and publication_status in ('draft','pending','rejected')) with check(creator_id=(select auth.uid()) and publication_status in ('draft','pending','rejected'));

create policy chapters_public_read on public.chapters for select to anon,authenticated using(status='published' and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.publication_status='published'));
create policy chapters_author_manage on public.chapters for all to authenticated using(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid()))) with check(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=chapters.series_id and s.creator_id=(select auth.uid())));
create policy chapter_pages_entitled_read on public.chapter_pages for select to anon,authenticated using(exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status='published' and s.publication_status='published' and (c.access_type='free' or exists(select 1 from public.user_library ul where ul.chapter_id=c.id and ul.user_id=(select auth.uid())))));
create policy chapter_pages_author_manage on public.chapter_pages for all to authenticated using(exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))) with check(exists(select 1 from public.chapters c join public.manga_series s on s.id=c.series_id where c.id=chapter_pages.chapter_id and c.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));

create policy novel_chapters_public_read on public.novel_chapters for select to anon,authenticated using(status='published' and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.publication_status='published'));
create policy novel_chapters_author_manage on public.novel_chapters for all to authenticated using(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid()))) with check(status in ('draft','pending','rejected') and exists(select 1 from public.manga_series s where s.id=novel_chapters.series_id and s.creator_id=(select auth.uid())));
create policy novel_content_entitled_read on public.novel_chapter_content for select to authenticated using(exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status='published' and s.publication_status='published' and (nc.access_type='free' or exists(select 1 from public.novel_library nl where nl.novel_chapter_id=nc.id and nl.user_id=(select auth.uid())))));
create policy novel_content_author_manage on public.novel_chapter_content for all to authenticated using(exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid()))) with check(exists(select 1 from public.novel_chapters nc join public.manga_series s on s.id=nc.series_id where nc.id=novel_chapter_content.novel_chapter_id and nc.status in ('draft','pending','rejected') and s.creator_id=(select auth.uid())));

create policy author_applications_read_self on public.author_applications for select to authenticated using(user_id=(select auth.uid()));
create policy author_applications_insert_self on public.author_applications for insert to authenticated with check(user_id=(select auth.uid()) and status='pending');
create policy user_library_read_self on public.user_library for select to authenticated using(user_id=(select auth.uid()));
create policy novel_library_read_self on public.novel_library for select to authenticated using(user_id=(select auth.uid()));
create policy cart_items_owner_all on public.cart_items for all to authenticated using(user_id=(select auth.uid())) with check(user_id=(select auth.uid()));
create policy orders_owner_read on public.orders for select to authenticated using(user_id=(select auth.uid()));
create policy order_items_owner_read on public.order_items for select to authenticated using(exists(select 1 from public.orders o where o.id=order_items.order_id and o.user_id=(select auth.uid())));
create policy refunds_owner_read on public.refunds for select to authenticated using(exists(select 1 from public.order_items oi join public.orders o on o.id=oi.order_id where oi.id=refunds.order_item_id and o.user_id=(select auth.uid())));
create policy product_digital_assets_entitled_read on public.product_digital_assets for select to authenticated using(exists(select 1 from public.order_items oi join public.orders o on o.id=oi.order_id where oi.product_id=product_digital_assets.product_id and oi.edition='digital' and o.user_id=(select auth.uid()) and o.payment_status='paid'));

-- Private storage buckets: cover art is public; manga pages and purchased editions are private.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values
 ('manga-covers','manga-covers',true,10485760,array['image/jpeg','image/png','image/webp','image/svg+xml']),
 ('manga-pages','manga-pages',false,20971520,array['image/jpeg','image/png','image/webp']),
 ('digital-downloads','digital-downloads',false,104857600,array['application/pdf','application/epub+zip','application/zip','application/octet-stream'])
on conflict(id) do nothing;
create policy covers_upload_own_folder on storage.objects for insert to authenticated with check(bucket_id='manga-covers' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy covers_update_own_folder on storage.objects for update to authenticated using(bucket_id='manga-covers' and (storage.foldername(name))[1]=(select auth.uid())::text) with check(bucket_id='manga-covers' and (storage.foldername(name))[1]=(select auth.uid())::text);
create policy covers_delete_own_folder on storage.objects for delete to authenticated using(bucket_id='manga-covers' and ((storage.foldername(name))[1]=(select auth.uid())::text or private.is_admin()));

create policy manga_pages_read_free on storage.objects for select to anon using(bucket_id='manga-pages' and exists(select 1 from public.chapter_pages cp join public.chapters c on c.id=cp.chapter_id join public.manga_series s on s.id=c.series_id where cp.image_path=storage.objects.name and c.status='published' and c.access_type='free' and s.publication_status='published'));
create policy manga_pages_read_entitled on storage.objects for select to authenticated using(bucket_id='manga-pages' and exists(select 1 from public.chapter_pages cp join public.chapters c on c.id=cp.chapter_id join public.manga_series s on s.id=c.series_id where cp.image_path=storage.objects.name and c.status='published' and s.publication_status='published' and (c.access_type='free' or exists(select 1 from public.user_library ul where ul.chapter_id=c.id and ul.user_id=(select auth.uid())))));
create policy manga_pages_author_upload on storage.objects for insert to authenticated with check(bucket_id='manga-pages' and exists(select 1 from public.manga_series s where s.id::text=(storage.foldername(name))[1] and s.creator_id=(select auth.uid())));
create policy digital_downloads_entitled_read on storage.objects for select to authenticated using(bucket_id='digital-downloads' and exists(select 1 from public.order_items oi join public.orders o on o.id=oi.order_id where oi.product_id::text=(storage.foldername(name))[1] and oi.edition='digital' and o.user_id=(select auth.uid()) and o.payment_status='paid'));

-- Trusted trigger records actual paid sales once; not exposed as a callable RPC.
create or replace function private.capture_paid_order_facts() returns trigger language plpgsql security definer set search_path='' as $$
begin
 if new.payment_status='paid' and old.payment_status is distinct from 'paid' then
  insert into public.bi_sales_facts(fact_date,product_id,variant_id,category_name,supplier_id,warehouse_id,units_sold,revenue,acquisition_cost,data_class,source_order_item_id,source_note)
  select new.created_at::date,oi.product_id,oi.variant_id,coalesce(nullif(p.genre,''),'Uncategorized'),
   (select sp.supplier_id from public.supplier_products sp where sp.product_id=oi.product_id order by sp.is_preferred desc,sp.id limit 1),
   (select wi.warehouse_id from public.warehouse_inventory wi where wi.product_id=oi.product_id and wi.quantity_on_hand>0 order by wi.quantity_on_hand desc,wi.id limit 1),
   oi.quantity,oi.quantity*oi.unit_price,oi.quantity*oi.unit_cost,'actual',oi.id,'Paid order '||new.order_number
  from public.order_items oi join public.products p on p.id=oi.product_id where oi.order_id=new.id
  on conflict(source_order_item_id) do nothing;
 end if;
 return new;
end;
$$;
revoke all on function private.capture_paid_order_facts() from public,anon,authenticated;
drop trigger if exists trg_capture_paid_order_facts on public.orders;
create trigger trg_capture_paid_order_facts after update of payment_status on public.orders for each row execute function private.capture_paid_order_facts();

create or replace function private.set_updated_at() returns trigger language plpgsql set search_path='' as $$
begin new.updated_at=now(); return new; end;
$$;
revoke all on function private.set_updated_at() from public,anon,authenticated;
do $$ declare t text; begin
 foreach t in array array['profiles','suppliers','products','manga_series','cart_items','orders','warehouse_inventory','novel_chapter_content'] loop
  execute format('create trigger set_updated_at before update on public.%I for each row execute function private.set_updated_at()',t);
 end loop;
end $$;

