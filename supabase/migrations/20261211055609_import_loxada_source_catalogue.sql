-- Migration 20261211055609: import the Loxada source catalogue.
-- Requires the verified admin auth user admin@mail.com to exist first.
insert into public.categories(name,description) values
 ('Manga','Manga and comic series'),('Light Novel','Text-based light novels')
on conflict(name) do nothing;
insert into public.warehouses(name,location) values
 ('Main Warehouse','Loxada Books · Philippines')
on conflict do nothing;

with seed as (
 select * from jsonb_to_recordset($json$[
 {"sku":"MANGA-001","title":"Blade of the Last Dawn, Vol. 1","slug":"blade-of-the-last-dawn-vol-1","genre":"Action Fantasy","format":"Manga","synopsis":"Kaito sets out to seal the Night Gate in Emberfall, but Ryuu stands in the way. Volume 1 collects 5 chapters.","cover":"blade-of-the-last-dawn.png","price":299,"digital_price":99,"acquisition_cost":130,"stock":25},
 {"sku":"MANGA-002","title":"Starlight Cafe Diaries, Vol. 1","slug":"starlight-cafe-diaries-vol-1","genre":"Slice of Life Romance","format":"Manga","synopsis":"Mio sets out to win the Spring Festival in the Starlight Cafe, but Haru stands in the way. Volume 1 collects 5 chapters.","cover":"starlight-cafe-diaries.png","price":279,"digital_price":89,"acquisition_cost":115,"stock":30},
 {"sku":"MANGA-003","title":"Neon Circuit Zero, Vol. 1","slug":"neon-circuit-zero-vol-1","genre":"Cyberpunk Sci-Fi","format":"Manga","synopsis":"Rin sets out to reboot the city AI in Neo-Tokyo, but Vex stands in the way. Volume 1 collects 5 chapters.","cover":"neon-circuit-zero.png","price":319,"digital_price":109,"acquisition_cost":140,"stock":18},
 {"sku":"MANGA-004","title":"Ghost Hunters Club, Vol. 1","slug":"ghost-hunters-club-vol-1","genre":"Supernatural Comedy","format":"Manga","synopsis":"Sora sets out to free the haunted school in Old Academy, but Tama stands in the way. Volume 1 collects 5 chapters.","cover":"ghost-hunters-club.png","price":269,"digital_price":89,"acquisition_cost":110,"stock":22},
 {"sku":"MANGA-005","title":"Pixel Kingdom Champions, Vol. 1","slug":"pixel-kingdom-champions-vol-1","genre":"Sports Game","format":"Manga","synopsis":"Aki sets out to win the National Tournament in Pixel Arena, but Daichi stands in the way. Volume 1 collects 5 chapters.","cover":"pixel-kingdom-champions.png","price":289,"digital_price":99,"acquisition_cost":120,"stock":20},
 {"sku":"DEMO-MANGA-001","title":"The Clockwork Tide","slug":"the-clockwork-tide-demo","genre":"Fantasy Adventure","format":"Manga","synopsis":"When the ocean begins flowing backward, young mechanic Mira discovers a brass compass that points beneath the pier. A sleeping clockwork whale may hold the secret to restoring the tides.","cover":"clockwork-tide.svg","price":299,"digital_price":99,"acquisition_cost":120,"stock":20},
 {"sku":"DEMO-NOVEL-001","title":"Letters from the Last Star","slug":"letters-from-the-last-star-demo","genre":"Science Fiction","format":"Light Novel","synopsis":"Eleven years after the stars went silent, radio technician Nia receives a message addressed to her. Each transmission reveals a memory and a clue left by her missing mother.","cover":"last-star.svg","price":249,"digital_price":89,"acquisition_cost":95,"stock":20}
 ]$json$::jsonb) as x(sku text,title text,slug text,genre text,format text,synopsis text,cover text,price numeric,digital_price numeric,acquisition_cost numeric,stock integer)
)
insert into public.products(sku,title,slug,author,publisher,category_id,genre,format,synopsis,cover_path,price,digital_price,acquisition_cost,stock,status,creator_user_id,currency_code)
select x.sku,x.title,x.slug,'Loxada Original Stories','Loxada Press',c.id,x.genre,x.format,x.synopsis,
 (select id::text from auth.users where lower(email)='admin@mail.com' limit 1)||'/covers/'||x.cover,
 x.price,x.digital_price,x.acquisition_cost,x.stock,'active',
 (select id from auth.users where lower(email)='admin@mail.com' limit 1),'PHP'
from seed x join public.categories c on c.name=x.format
on conflict(sku) do update set title=excluded.title,slug=excluded.slug,genre=excluded.genre,format=excluded.format,synopsis=excluded.synopsis,cover_path=excluded.cover_path,price=excluded.price,digital_price=excluded.digital_price,acquisition_cost=excluded.acquisition_cost,stock=excluded.stock,status='active',creator_user_id=excluded.creator_user_id,updated_at=now();

with seed as (
 select * from jsonb_to_recordset($json$[
 {"slug":"blade-of-the-last-dawn","title":"Blade of the Last Dawn","genre":"Action Fantasy","story_type":"Manga","cover":"blade-of-the-last-dawn.png","synopsis":"Kaito sets out to seal the Night Gate in Emberfall, but Ryuu stands in the way. Volume 1 collects 5 chapters."},
 {"slug":"starlight-cafe-diaries","title":"Starlight Cafe Diaries","genre":"Slice of Life Romance","story_type":"Manga","cover":"starlight-cafe-diaries.png","synopsis":"Mio sets out to win the Spring Festival in the Starlight Cafe, but Haru stands in the way. Volume 1 collects 5 chapters."},
 {"slug":"neon-circuit-zero","title":"Neon Circuit Zero","genre":"Cyberpunk Sci-Fi","story_type":"Manga","cover":"neon-circuit-zero.png","synopsis":"Rin sets out to reboot the city AI in Neo-Tokyo, but Vex stands in the way. Volume 1 collects 5 chapters."},
 {"slug":"ghost-hunters-club","title":"Ghost Hunters Club","genre":"Supernatural Comedy","story_type":"Manga","cover":"ghost-hunters-club.png","synopsis":"Sora sets out to free the haunted school in Old Academy, but Tama stands in the way. Volume 1 collects 5 chapters."},
 {"slug":"pixel-kingdom-champions","title":"Pixel Kingdom Champions","genre":"Sports Game","story_type":"Manga","cover":"pixel-kingdom-champions.png","synopsis":"Aki sets out to win the National Tournament in Pixel Arena, but Daichi stands in the way. Volume 1 collects 5 chapters."},
 {"slug":"the-clockwork-tide-demo-series","title":"The Clockwork Tide","genre":"Fantasy Adventure","story_type":"Manga","cover":"clockwork-tide.svg","synopsis":"When the ocean begins flowing backward, young mechanic Mira discovers a brass compass that points beneath the pier. A sleeping clockwork whale may hold the secret to restoring the tides."},
 {"slug":"letters-from-the-last-star-demo-series","title":"Letters from the Last Star","genre":"Science Fiction / Light Novel","story_type":"Light Novel","cover":"last-star.svg","synopsis":"Eleven years after the stars went silent, radio technician Nia receives a message addressed to her. Each transmission reveals a memory and a clue left by her missing mother."}
 ]$json$::jsonb) as x(slug text,title text,genre text,story_type text,cover text,synopsis text)
)
insert into public.manga_series(creator_id,title,slug,synopsis,genre,cover_path,story_type,publication_status,approved_by,approved_at)
select (select id from auth.users where lower(email)='admin@mail.com' limit 1),x.title,x.slug,x.synopsis,x.genre,
 (select id::text from auth.users where lower(email)='admin@mail.com' limit 1)||'/covers/'||x.cover,
 x.story_type,'published',(select id from auth.users where lower(email)='admin@mail.com' limit 1),now()
from seed x
on conflict(slug) do update set title=excluded.title,synopsis=excluded.synopsis,genre=excluded.genre,cover_path=excluded.cover_path,story_type=excluded.story_type,publication_status='published',approved_by=excluded.approved_by,approved_at=excluded.approved_at,updated_at=now();

update public.products p set source_series_id=s.id from public.manga_series s where
 (p.sku='MANGA-001' and s.slug='blade-of-the-last-dawn') or
 (p.sku='MANGA-002' and s.slug='starlight-cafe-diaries') or
 (p.sku='MANGA-003' and s.slug='neon-circuit-zero') or
 (p.sku='MANGA-004' and s.slug='ghost-hunters-club') or
 (p.sku='MANGA-005' and s.slug='pixel-kingdom-champions') or
 (p.sku='DEMO-MANGA-001' and s.slug='the-clockwork-tide-demo-series') or
 (p.sku='DEMO-NOVEL-001' and s.slug='letters-from-the-last-star-demo-series');

with seed as (
 select e->>0 as series_slug,(e->>1)::numeric as chapter_number,e->>2 as title,
        e->>3 as synopsis,e->>4 as access_type,(e->>5)::numeric as price
 from jsonb_array_elements($json$[
 ["blade-of-the-last-dawn",1,"The Broken Sword","Kaito finds a cracked sword in the ruins","free",0],
 ["blade-of-the-last-dawn",2,"Ryuu the Wanderer","A rival swordsman challenges Kaito","free",0],
 ["blade-of-the-last-dawn",3,"Fires of Emberfall","Shadow beasts attack the city","paid",29],
 ["blade-of-the-last-dawn",4,"The Hollow King","The Hollow King reveals the gate's secret","paid",29],
 ["blade-of-the-last-dawn",5,"Last Dawn","Kaito awakens the Dawn Blade for one final strike","paid",29],
 ["starlight-cafe-diaries",1,"Opening Day","Mio opens her tiny cafe on a rainy morning","free",0],
 ["starlight-cafe-diaries",2,"The Rival Barista","Haru opens a cafe right across the street","free",0],
 ["starlight-cafe-diaries",3,"Midnight Latte","A late-night customer shares an old recipe","paid",29],
 ["starlight-cafe-diaries",4,"Festival Preparations","Everyone in town pitches in for the festival","paid",29],
 ["starlight-cafe-diaries",5,"Spring Blossom","Mio and Haru serve the festival crowd together","paid",29],
 ["neon-circuit-zero",1,"Ghost in the Wires","Rin hears a voice inside a dead terminal","free",0],
 ["neon-circuit-zero",2,"Vex the Broker","A data broker offers Rin a dangerous deal","free",0],
 ["neon-circuit-zero",3,"Chrome Rain","Security drones hunt Rin through the slums","paid",29],
 ["neon-circuit-zero",4,"The Core Tower","Rin infiltrates the AI core tower","paid",29],
 ["neon-circuit-zero",5,"Zero Hour","Rin uploads the final reboot sequence","paid",29],
 ["ghost-hunters-club",1,"Club Room 13","Sora joins a strange after-school club","free",0],
 ["ghost-hunters-club",2,"The Crying Piano","A ghost pianist plays every midnight","free",0],
 ["ghost-hunters-club",3,"Tama's Secret","Tama admits she can talk to spirits","paid",29],
 ["ghost-hunters-club",4,"The Locked Library","The club hunts a book-eating poltergeist","paid",29],
 ["ghost-hunters-club",5,"Graduation Night","Every ghost of the academy says goodbye","paid",29],
 ["pixel-kingdom-champions",1,"Press Start","Aki enters his very first tournament","free",0],
 ["pixel-kingdom-champions",2,"Daichi's Challenge","The regional champion calls Aki a rookie","free",0],
 ["pixel-kingdom-champions",3,"Lag Spike","A rigged match nearly ends Aki's run","paid",29],
 ["pixel-kingdom-champions",4,"Team Pixel","Aki forms a team with unlikely allies","paid",29],
 ["pixel-kingdom-champions",5,"Final Boss","Aki faces Daichi in the national final","paid",29],
 ["the-clockwork-tide-demo-series",1,"The Backward Tide","Mira follows the brass compass beneath the pier","free",0]
 ]$json$::jsonb) e

)
insert into public.chapters(series_id,chapter_number,title,synopsis,access_type,price,status)
select s.id,x.chapter_number,x.title,x.synopsis,x.access_type,x.price,'draft' from seed x join public.manga_series s on s.slug=x.series_slug
on conflict(series_id,chapter_number) do update set title=excluded.title,synopsis=excluded.synopsis,access_type=excluded.access_type,price=excluded.price;

with seed as (
 select * from jsonb_to_recordset($json$[
 {"series_slug":"letters-from-the-last-star-demo-series","chapter_number":1,"title":"The Signal","body":"At 02:17, the old radio woke by itself. Nia had not heard a human voice from the stars in eleven years, yet the message spoke her name.\n\n“Keep the light on,” it said.\n\nBeyond the station window, the last observatory lamp blinked against a violet sky. Nia opened the brass notebook her mother had left behind. On its first page was a map of a constellation that no longer existed.","access_type":"free","price":0},
 {"series_slug":"letters-from-the-last-star-demo-series","chapter_number":2,"title":"A Map of Quiet Places","body":"The signal returned every seventh night. Each time, it carried a memory: a train crossing a winter bridge, a garden under two moons, a little paper boat floating through a dark room. Nia copied every sound into her notebook.\n\nWhen the coordinates finally formed a pattern, she understood. The voice was not calling from a distant planet. It was answering a message her mother had sent long ago.","access_type":"paid","price":29}
 ]$json$::jsonb) as x(series_slug text,chapter_number numeric,title text,body text,access_type text,price numeric)
)
insert into public.novel_chapters(series_id,chapter_number,title,access_type,price,status)
select s.id,x.chapter_number,x.title,x.access_type,x.price,'published' from seed x join public.manga_series s on s.slug=x.series_slug
on conflict(series_id,chapter_number) do update set title=excluded.title,access_type=excluded.access_type,price=excluded.price,status='published';

with seed as (
 select * from jsonb_to_recordset($json$[
 {"series_slug":"letters-from-the-last-star-demo-series","chapter_number":1,"body":"At 02:17, the old radio woke by itself. Nia had not heard a human voice from the stars in eleven years, yet the message spoke her name.\n\n“Keep the light on,” it said.\n\nBeyond the station window, the last observatory lamp blinked against a violet sky. Nia opened the brass notebook her mother had left behind. On its first page was a map of a constellation that no longer existed."},
 {"series_slug":"letters-from-the-last-star-demo-series","chapter_number":2,"body":"The signal returned every seventh night. Each time, it carried a memory: a train crossing a winter bridge, a garden under two moons, a little paper boat floating through a dark room. Nia copied every sound into her notebook.\n\nWhen the coordinates finally formed a pattern, she understood. The voice was not calling from a distant planet. It was answering a message her mother had sent long ago."}
 ]$json$::jsonb) as x(series_slug text,chapter_number numeric,body text)
)
insert into public.novel_chapter_content(novel_chapter_id,body)
select n.id,x.body from seed x join public.manga_series s on s.slug=x.series_slug join public.novel_chapters n on n.series_id=s.id and n.chapter_number=x.chapter_number
on conflict(novel_chapter_id) do update set body=excluded.body,updated_at=now();

insert into public.product_chapters(product_id,chapter_id)
select p.id,c.id from public.products p join public.chapters c on c.series_id=p.source_series_id
where p.sku in ('MANGA-001','MANGA-002','MANGA-003','MANGA-004','MANGA-005','DEMO-MANGA-001')
on conflict(product_id,chapter_id) do nothing;
insert into public.product_novel_chapters(product_id,novel_chapter_id)
select p.id,n.id from public.products p join public.novel_chapters n on n.series_id=p.source_series_id
where p.sku='DEMO-NOVEL-001' on conflict(product_id,novel_chapter_id) do nothing;

insert into public.chapter_pages(chapter_id,page_number,image_path)
select c.id,g.n,s.id::text||'/'||c.id::text||'/page-'||lpad(g.n::text,2,'0')||'.png'
from public.chapters c join public.manga_series s on s.id=c.series_id cross join generate_series(1,10) g(n)
where s.slug in ('blade-of-the-last-dawn','starlight-cafe-diaries','neon-circuit-zero','ghost-hunters-club','pixel-kingdom-champions')
on conflict(chapter_id,page_number) do update set image_path=excluded.image_path;
insert into public.chapter_pages(chapter_id,page_number,image_path)
select c.id,g.n,s.id::text||'/'||c.id::text||'/page-'||lpad(g.n::text,2,'0')||'.png'
from public.chapters c join public.manga_series s on s.id=c.series_id cross join generate_series(1,3) g(n)
where s.slug='the-clockwork-tide-demo-series' and c.chapter_number=1
on conflict(chapter_id,page_number) do update set image_path=excluded.image_path;

insert into public.inventory_movements(product_id,movement_type,quantity_change,unit_cost,note,created_by)
select p.id,'opening',p.stock,p.acquisition_cost,'Imported opening inventory from Loxada source ZIP',
 (select id from auth.users where lower(email)='admin@mail.com' limit 1)
from public.products p where p.sku in ('MANGA-001','MANGA-002','MANGA-003','MANGA-004','MANGA-005','DEMO-MANGA-001','DEMO-NOVEL-001')
and not exists(select 1 from public.inventory_movements m where m.product_id=p.id and m.note='Imported opening inventory from Loxada source ZIP');
insert into public.warehouse_inventory(warehouse_id,product_id,quantity_on_hand,reorder_point)
select w.id,p.id,p.stock,5 from public.warehouses w cross join public.products p
where w.name='Main Warehouse' and p.sku in ('MANGA-001','MANGA-002','MANGA-003','MANGA-004','MANGA-005','DEMO-MANGA-001','DEMO-NOVEL-001')
on conflict(warehouse_id,product_id) do update set quantity_on_hand=excluded.quantity_on_hand,updated_at=now();
