-- Migration 20261211055000: customer access to purchased downloads and free novel previews.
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
