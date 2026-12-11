-- MangaLight operational workflows and entitlement policies.
-- Tracks the operational SQL already applied to the linked Supabase project.
CREATE INDEX idx_analytics_history_date ON public.analytics_history USING btree (record_date, data_type);
CREATE INDEX idx_audit_logs_user_created ON public.audit_logs USING btree (user_id, created_at DESC);
CREATE INDEX idx_author_applications_status ON public.author_applications USING btree (status, created_at DESC);
CREATE INDEX idx_bi_date_class ON public.bi_sales_facts USING btree (fact_date, data_class);
CREATE INDEX idx_bi_product_date ON public.bi_sales_facts USING btree (product_id, fact_date);
CREATE INDEX idx_cart_items_user ON public.cart_items USING btree (user_id, created_at DESC);
CREATE INDEX idx_chapter_pages_chapter ON public.chapter_pages USING btree (chapter_id, page_number);
CREATE INDEX idx_chapters_series_status ON public.chapters USING btree (series_id, status, chapter_number);
CREATE INDEX idx_inventory_product_created ON public.inventory_movements USING btree (product_id, created_at DESC);
CREATE INDEX idx_novel_chapters_series_status ON public.novel_chapters USING btree (series_id, status, chapter_number);
CREATE INDEX idx_novel_library_user ON public.novel_library USING btree (user_id);
CREATE INDEX idx_operating_expenses_date ON public.operating_expenses USING btree (expense_date);
CREATE INDEX idx_order_items_order ON public.order_items USING btree (order_id);
CREATE INDEX idx_order_items_product ON public.order_items USING btree (product_id);
CREATE INDEX idx_orders_payment_status ON public.orders USING btree (payment_status);
CREATE INDEX idx_orders_user_created ON public.orders USING btree (user_id, created_at DESC);
CREATE INDEX idx_product_chapters_chapter ON public.product_chapters USING btree (chapter_id);
CREATE INDEX idx_product_novel_chapters_novel ON public.product_novel_chapters USING btree (novel_chapter_id);
CREATE INDEX idx_product_variants_product ON public.product_variants USING btree (product_id);
CREATE INDEX idx_products_category ON public.products USING btree (category_id);
CREATE INDEX idx_products_creator ON public.products USING btree (creator_user_id);
CREATE INDEX idx_products_source_series ON public.products USING btree (source_series_id);
CREATE INDEX idx_products_status_created ON public.products USING btree (status, created_at DESC);
CREATE INDEX idx_purchase_order_items_po ON public.purchase_order_items USING btree (purchase_order_id);
CREATE INDEX idx_purchase_order_items_product ON public.purchase_order_items USING btree (product_id);
CREATE INDEX idx_refunds_order_item ON public.refunds USING btree (order_item_id);
CREATE INDEX idx_series_creator ON public.manga_series USING btree (creator_id);
CREATE INDEX idx_series_status_created ON public.manga_series USING btree (publication_status, created_at DESC);
CREATE INDEX idx_supplier_products_product ON public.supplier_products USING btree (product_id);
CREATE INDEX idx_user_library_user ON public.user_library USING btree (user_id);
CREATE INDEX idx_warehouse_inventory_product ON public.warehouse_inventory USING btree (product_id);
CREATE OR REPLACE FUNCTION private.record_paid_order(p_order_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
begin
  insert into public.analytics_history(record_date,product_id,category_name,units_sold,revenue,acquisition_cost,data_type)
  select current_date,oi.product_id,coalesce(nullif(p.genre,''),'Uncategorized'),oi.quantity,
         oi.unit_price*oi.quantity,oi.unit_cost*oi.quantity,'historical_actual'
  from public.order_items oi join public.products p on p.id=oi.product_id
  where oi.order_id=p_order_id;
  insert into public.bi_sales_facts(fact_date,product_id,category_name,units_sold,revenue,acquisition_cost,data_class,source_order_item_id,source_note)
  select current_date,oi.product_id,coalesce(nullif(p.genre,''),'Uncategorized'),oi.quantity,
         oi.unit_price*oi.quantity,oi.unit_cost*oi.quantity,'actual',oi.id,'Recorded from paid order'
  from public.order_items oi join public.products p on p.id=oi.product_id
  where oi.order_id=p_order_id
  on conflict(source_order_item_id) do nothing;
  insert into public.user_library(user_id,chapter_id,order_item_id)
  select o.user_id,pc.chapter_id,oi.id from public.orders o
  join public.order_items oi on oi.order_id=o.id and oi.edition='digital'
  join public.product_chapters pc on pc.product_id=oi.product_id
  join public.chapters c on c.id=pc.chapter_id and c.access_type='paid'
  where o.id=p_order_id on conflict(user_id,chapter_id) do nothing;
  insert into public.novel_library(user_id,novel_chapter_id)
  select o.user_id,pnc.novel_chapter_id from public.orders o
  join public.order_items oi on oi.order_id=o.id and oi.edition='digital'
  join public.product_novel_chapters pnc on pnc.product_id=oi.product_id
  join public.novel_chapters nc on nc.id=pnc.novel_chapter_id and nc.access_type='paid'
  where o.id=p_order_id on conflict(user_id,novel_chapter_id) do nothing;
end; $function$


CREATE OR REPLACE FUNCTION public.admin_adjust_inventory(p_product_id uuid, p_quantity integer, p_note text DEFAULT NULL::text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare v_stock integer;
begin
  if not private.is_admin() then raise exception 'Administrator access required.'; end if;
  if p_quantity=0 then raise exception 'Enter a non-zero stock adjustment.'; end if;
  update public.products set stock=stock+p_quantity,updated_at=now() where id=p_product_id and stock+p_quantity>=0 returning stock into v_stock;
  if not found then raise exception 'Product not found or stock cannot become negative.'; end if;
  insert into public.inventory_movements(product_id,movement_type,quantity_change,note,created_by) values(p_product_id,'adjustment',p_quantity,nullif(trim(p_note),''),auth.uid());
  insert into public.audit_logs(user_id,action,entity_type,entity_id,details) values(auth.uid(),'Inventory adjusted','products',p_product_id,jsonb_build_object('quantity_change',p_quantity,'new_stock',v_stock));
  return v_stock;
end; $function$


CREATE OR REPLACE FUNCTION public.admin_review_author_application(p_application_id uuid, p_status text, p_note text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare v_user uuid;
begin
  if not private.is_admin() then raise exception 'Administrator access required.'; end if;
  if p_status not in ('approved','rejected') then raise exception 'Choose approved or rejected.'; end if;
  select user_id into v_user from public.author_applications where id=p_application_id for update;
  if not found then raise exception 'Application not found.'; end if;
  update public.author_applications set status=p_status,admin_note=nullif(trim(p_note),''),reviewed_by=auth.uid(),reviewed_at=now() where id=p_application_id;
  update public.profiles set role=case when p_status='approved' then 'author'::public.app_role else 'customer'::public.app_role end,updated_at=now() where id=v_user;
  insert into public.audit_logs(user_id,action,entity_type,entity_id,details) values(auth.uid(),'Author application reviewed','author_applications',p_application_id,jsonb_build_object('status',p_status));
end; $function$


CREATE OR REPLACE FUNCTION public.admin_review_chapter(p_chapter_id uuid, p_status text, p_note text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare v_series uuid;
begin
  if not private.is_admin() then raise exception 'Administrator access required.'; end if;
  if p_status not in ('approved','rejected','published','draft') then raise exception 'Invalid chapter decision.'; end if;
  select series_id into v_series from public.chapters where id=p_chapter_id for update;
  if not found then raise exception 'Chapter not found.'; end if;
  if p_status='published' and (select publication_status from public.manga_series where id=v_series) not in ('approved','published') then raise exception 'Approve the series before publishing its chapters.'; end if;
  if p_status='published' and not exists(select 1 from public.chapter_pages where chapter_id=p_chapter_id) then raise exception 'Upload chapter pages before publishing.'; end if;
  update public.chapters set status=p_status,review_note=nullif(trim(p_note),''),release_at=case when p_status='published' then coalesce(release_at,now()) else release_at end where id=p_chapter_id;
  insert into public.audit_logs(user_id,action,entity_type,entity_id,details) values(auth.uid(),'Chapter reviewed','chapters',p_chapter_id,jsonb_build_object('status',p_status));
end; $function$


CREATE OR REPLACE FUNCTION public.admin_review_novel_chapter(p_chapter_id uuid, p_status text, p_note text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare v_series uuid;
begin
  if not private.is_admin() then raise exception 'Administrator access required.'; end if;
  if p_status not in ('approved','rejected','published','draft') then raise exception 'Invalid chapter decision.'; end if;
  select series_id into v_series from public.novel_chapters where id=p_chapter_id for update;
  if not found then raise exception 'Chapter not found.'; end if;
  if p_status='published' and (select publication_status from public.manga_series where id=v_series) not in ('approved','published') then raise exception 'Approve the series before publishing its chapters.'; end if;
  if p_status='published' and not exists(select 1 from public.novel_chapter_content where novel_chapter_id=p_chapter_id) then raise exception 'Add the chapter text before publishing.'; end if;
  update public.novel_chapters set status=p_status,review_note=nullif(trim(p_note),'' ) where id=p_chapter_id;
  insert into public.audit_logs(user_id,action,entity_type,entity_id,details) values(auth.uid(),'Light novel chapter reviewed','novel_chapters',p_chapter_id,jsonb_build_object('status',p_status));
end; $function$


CREATE OR REPLACE FUNCTION public.admin_review_series(p_series_id uuid, p_status text, p_note text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
begin
  if not private.is_admin() then raise exception 'Administrator access required.'; end if;
  if p_status not in ('approved','rejected','published','unpublished') then raise exception 'Invalid publishing decision.'; end if;
  update public.manga_series set publication_status=p_status,review_note=nullif(trim(p_note),''),approved_by=case when p_status in ('approved','published') then auth.uid() else approved_by end,approved_at=case when p_status in ('approved','published') then now() else approved_at end,updated_at=now() where id=p_series_id;
  if not found then raise exception 'Series not found.'; end if;
  insert into public.audit_logs(user_id,action,entity_type,entity_id,details) values(auth.uid(),'Series reviewed','manga_series',p_series_id,jsonb_build_object('status',p_status));
end; $function$


CREATE OR REPLACE FUNCTION public.admin_update_order(p_order_id uuid, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare v_order public.orders%rowtype; v_item record;
begin
  if not private.is_admin() then raise exception 'Administrator access required.'; end if;
  select * into v_order from public.orders where id=p_order_id for update;
  if not found then raise exception 'Order not found.'; end if;
  if v_order.order_status='cancelled' then raise exception 'Cancelled orders cannot be updated.'; end if;
  if p_status='paid' then
    if v_order.payment_status not in ('pending','awaiting_cod') then raise exception 'This order cannot be marked paid from its current state.'; end if;
    update public.orders set payment_status='paid',order_status=case when order_status='placed' then 'processing' else order_status end,updated_at=now() where id=p_order_id;
    perform private.record_paid_order(p_order_id);
  elsif p_status in ('processing','packed','shipped') then
    if v_order.payment_status not in ('paid','awaiting_cod') then raise exception 'Confirm payment before fulfillment.'; end if;
    update public.orders set order_status=p_status,updated_at=now() where id=p_order_id;
  elsif p_status='delivered' then
    if v_order.payment_status not in ('paid','awaiting_cod') then raise exception 'Confirm payment before delivery.'; end if;
    update public.orders set payment_status='paid',order_status='delivered',updated_at=now() where id=p_order_id;
    if v_order.payment_status<>'paid' then perform private.record_paid_order(p_order_id); end if;
  elsif p_status='cancelled' then
    if v_order.payment_status='paid' then raise exception 'Paid orders require a documented refund.'; end if;
    if v_order.order_status in ('shipped','delivered') then raise exception 'This order can no longer be cancelled.'; end if;
    for v_item in select * from public.order_items where order_id=p_order_id and edition='physical' loop
      update public.products set stock=stock+v_item.quantity,updated_at=now() where id=v_item.product_id;
      insert into public.inventory_movements(product_id,movement_type,quantity_change,unit_cost,reference,note,created_by)
      values(v_item.product_id,'adjustment',v_item.quantity,v_item.unit_cost,v_order.order_number,'Stock restored after cancellation',auth.uid());
    end loop;
    update public.orders set order_status='cancelled',updated_at=now() where id=p_order_id;
  else raise exception 'Invalid order status.'; end if;
  insert into public.audit_logs(user_id,action,entity_type,entity_id,details)
  values(auth.uid(),'Order updated','orders',p_order_id,jsonb_build_object('status',p_status));
  return jsonb_build_object('id',p_order_id,'status',p_status);
end; $function$


CREATE OR REPLACE FUNCTION public.cancel_my_order(p_order_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare v_order public.orders%rowtype; v_item record;
begin
  if auth.uid() is null then raise exception 'Sign in first.'; end if;
  select * into v_order from public.orders where id=p_order_id and user_id=auth.uid() for update;
  if not found then raise exception 'Order not found.'; end if;
  if v_order.payment_status='paid' or v_order.order_status in ('shipped','delivered','cancelled') then raise exception 'This order can no longer be cancelled.'; end if;
  for v_item in select * from public.order_items where order_id=p_order_id and edition='physical' loop
    update public.products set stock=stock+v_item.quantity,updated_at=now() where id=v_item.product_id;
    insert into public.inventory_movements(product_id,movement_type,quantity_change,unit_cost,reference,note,created_by)
    values(v_item.product_id,'adjustment',v_item.quantity,v_item.unit_cost,v_order.order_number,'Stock restored after customer cancellation',auth.uid());
  end loop;
  update public.orders set order_status='cancelled',updated_at=now() where id=p_order_id;
end; $function$


CREATE OR REPLACE FUNCTION public.confirm_my_delivery(p_order_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare v_order public.orders%rowtype;
begin
  if auth.uid() is null then raise exception 'Sign in first.'; end if;
  select * into v_order from public.orders where id=p_order_id and user_id=auth.uid() for update;
  if not found or v_order.order_status<>'shipped' then raise exception 'Only shipped orders can be confirmed as received.'; end if;
  update public.orders set order_status='delivered',payment_status=case when payment_status='awaiting_cod' then 'paid' else payment_status end,updated_at=now() where id=p_order_id;
  if v_order.payment_status='awaiting_cod' then perform private.record_paid_order(p_order_id); end if;
end; $function$


CREATE OR REPLACE FUNCTION public.place_order(p_items jsonb, p_payment_method text, p_recipient text DEFAULT ''::text, p_phone text DEFAULT ''::text, p_shipping_address text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'private', 'pg_temp'
AS $function$
declare
  v_uid uuid:=auth.uid(); v_line jsonb; v_product public.products%rowtype;
  v_order_id uuid; v_order_number text; v_qty integer; v_price numeric(12,2);
  v_subtotal numeric(12,2):=0; v_has_digital boolean:=false; v_has_physical boolean:=false;
  v_edition text; v_name text;
begin
  if v_uid is null then raise exception 'Sign in before placing an order.'; end if;
  if p_items is null or jsonb_typeof(p_items)<>'array' or jsonb_array_length(p_items)=0 then raise exception 'Select at least one item to check out.'; end if;
  if p_payment_method not in ('Cash on Delivery','GCash (demo)','Bank transfer (demo)') then raise exception 'Choose a valid payment method.'; end if;
  select display_name into v_name from public.profiles where id=v_uid and status='active';
  if v_name is null then raise exception 'Your account is not active.'; end if;
  for v_line in select value from jsonb_array_elements(p_items) loop
    v_edition:=coalesce(v_line->>'edition','');
    if v_edition not in ('physical','digital') then raise exception 'Invalid edition.'; end if;
    v_qty:=greatest(1,coalesce((v_line->>'quantity')::integer,1));
    if v_edition='digital' then v_qty:=1; v_has_digital:=true;
    else if v_qty>50 then raise exception 'Quantity must be between 1 and 50.'; end if; v_has_physical:=true; end if;
    select * into v_product from public.products where id=(v_line->>'product_id')::uuid and status='active' for update;
    if not found then raise exception 'An item in your order is no longer available.'; end if;
    if v_edition='digital' then
      v_price:=v_product.digital_price;
      if v_price<=0 or not exists(select 1 from public.product_digital_assets a where a.product_id=v_product.id) then raise exception 'The digital edition is not ready for purchase.'; end if;
      if exists(select 1 from public.orders o join public.order_items oi on oi.order_id=o.id where o.user_id=v_uid and o.payment_status='paid' and oi.product_id=v_product.id and oi.edition='digital') then raise exception 'You already own this digital edition.'; end if;
    else
      v_price:=v_product.price;
      if v_price<=0 then raise exception 'The physical edition is unavailable.'; end if;
      if v_product.stock<v_qty then raise exception 'Not enough stock for %.',v_product.title; end if;
      update public.products set stock=stock-v_qty,updated_at=now() where id=v_product.id;
    end if;
    v_subtotal:=v_subtotal+(v_price*v_qty);
  end loop;
  if v_has_digital and p_payment_method='Cash on Delivery' then raise exception 'Cash on Delivery is only available for physical items.'; end if;
  if v_has_physical and (coalesce(trim(p_recipient),'')='' or coalesce(trim(p_phone),'')='' or coalesce(trim(p_shipping_address),'')='') then raise exception 'Complete the recipient, phone number, and delivery address.'; end if;
  v_order_number:='ML-'||to_char(now(),'YYMMDD')||'-'||upper(encode(gen_random_bytes(3),'hex'));
  insert into public.orders(order_number,user_id,subtotal,shipping_fee,total,currency_code,payment_method,payment_status,order_status,recipient,phone,shipping_address)
  values(v_order_number,v_uid,v_subtotal,0,v_subtotal,'PHP',p_payment_method,case when p_payment_method='Cash on Delivery' then 'awaiting_cod' else 'pending' end,'placed',coalesce(nullif(p_recipient,''),v_name),coalesce(p_phone,''),coalesce(p_shipping_address,'')) returning id into v_order_id;
  for v_line in select value from jsonb_array_elements(p_items) loop
    v_edition:=v_line->>'edition'; v_qty:=case when v_edition='digital' then 1 else (v_line->>'quantity')::integer end;
    select * into v_product from public.products where id=(v_line->>'product_id')::uuid;
    v_price:=case when v_edition='digital' then v_product.digital_price else v_product.price end;
    insert into public.order_items(order_id,product_id,title_snapshot,quantity,unit_price,unit_cost,edition)
    values(v_order_id,v_product.id,v_product.title,v_qty,v_price,v_product.acquisition_cost,v_edition);
    if v_edition='physical' then
      insert into public.inventory_movements(product_id,movement_type,quantity_change,unit_cost,reference,note,created_by)
      values(v_product.id,'sale',-v_qty,v_product.acquisition_cost,v_order_number,'Stock reserved for order',v_uid);
    end if;
  end loop;
  insert into public.audit_logs(user_id,action,entity_type,entity_id,details)
  values(v_uid,'Order placed','orders',v_order_id,jsonb_build_object('order_number',v_order_number,'total',v_subtotal));
  return jsonb_build_object('id',v_order_id,'order_number',v_order_number,'subtotal',v_subtotal,'total',v_subtotal,'currency_code','PHP');
end; $function$

REVOKE ALL ON FUNCTION private.record_paid_order(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.place_order(jsonb,text,text,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_update_order(uuid,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.cancel_my_order(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.confirm_my_delivery(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_review_author_application(uuid,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_review_series(uuid,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_review_chapter(uuid,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_review_novel_chapter(uuid,text,text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_adjust_inventory(uuid,integer,text) TO authenticated;
DROP POLICY IF EXISTS "novel_chapter_content_free_read" ON public.novel_chapter_content;
CREATE POLICY "novel_chapter_content_free_read" ON public.novel_chapter_content FOR select TO anon, authenticated
USING (EXISTS ( SELECT 1
   FROM (novel_chapters nc
     JOIN manga_series s ON ((s.id = nc.series_id)))
  WHERE ((nc.id = novel_chapter_content.novel_chapter_id) AND (nc.access_type = 'free'::text) AND (nc.status = 'published'::text) AND (s.publication_status = 'published'::text))));

DROP POLICY IF EXISTS "product_digital_assets_entitled_read" ON public.product_digital_assets;
CREATE POLICY "product_digital_assets_entitled_read" ON public.product_digital_assets FOR select TO authenticated
USING (private.is_admin() OR (EXISTS ( SELECT 1
   FROM (order_items oi
     JOIN orders o ON ((o.id = oi.order_id)))
  WHERE ((oi.product_id = product_digital_assets.product_id) AND (oi.edition = 'digital'::text) AND (o.user_id = auth.uid()) AND (o.payment_status = 'paid'::text)))));

DROP POLICY IF EXISTS "digital_downloads_admin_delete" ON storage.objects;
CREATE POLICY "digital_downloads_admin_delete" ON storage.objects FOR delete TO authenticated
USING ((bucket_id = 'digital-downloads'::text) AND private.is_admin());

DROP POLICY IF EXISTS "digital_downloads_admin_update" ON storage.objects;
CREATE POLICY "digital_downloads_admin_update" ON storage.objects FOR update TO authenticated
USING ((bucket_id = 'digital-downloads'::text) AND private.is_admin())
WITH CHECK ((bucket_id = 'digital-downloads'::text) AND private.is_admin());

DROP POLICY IF EXISTS "digital_downloads_admin_upload" ON storage.objects;
CREATE POLICY "digital_downloads_admin_upload" ON storage.objects FOR insert TO authenticated
WITH CHECK ((bucket_id = 'digital-downloads'::text) AND private.is_admin());

DROP POLICY IF EXISTS "digital_downloads_entitled_read" ON storage.objects;
CREATE POLICY "digital_downloads_entitled_read" ON storage.objects FOR select TO authenticated
USING ((bucket_id = 'digital-downloads'::text) AND (private.is_admin() OR (EXISTS ( SELECT 1
   FROM (order_items oi
     JOIN orders o ON ((o.id = oi.order_id)))
  WHERE (((oi.product_id)::text = (storage.foldername(objects.name))[1]) AND (oi.edition = 'digital'::text) AND (o.user_id = auth.uid()) AND (o.payment_status = 'paid'::text))))));

DROP POLICY IF EXISTS "manga_pages_read_entitled" ON storage.objects;
CREATE POLICY "manga_pages_read_entitled" ON storage.objects FOR select TO authenticated
USING ((bucket_id = 'manga-pages'::text) AND (private.is_admin() OR (EXISTS ( SELECT 1
   FROM ((chapter_pages cp
     JOIN chapters c ON ((c.id = cp.chapter_id)))
     JOIN manga_series s ON ((s.id = c.series_id)))
  WHERE ((cp.image_path = objects.name) AND (c.status = 'published'::text) AND (s.publication_status = 'published'::text) AND ((c.access_type = 'free'::text) OR (EXISTS ( SELECT 1
           FROM user_library ul
          WHERE ((ul.chapter_id = c.id) AND (ul.user_id = auth.uid()))))))))));
