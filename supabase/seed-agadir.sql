-- Winek: initial Agadir restaurant listings
-- Run in Supabase SQL Editor after schema.sql.
-- Safe to run again: rows are identified by stable slugs.

insert into public.cities (slug, name_ar, name_fr, name_en, region, is_published)
values ('agadir', 'أكادير', 'Agadir', 'Agadir', 'Souss-Massa', true)
on conflict (slug) do update set
  name_ar = excluded.name_ar,
  name_fr = excluded.name_fr,
  name_en = excluded.name_en,
  region = excluded.region,
  is_published = excluded.is_published;

insert into public.businesses
  (city_id, slug, category, name, name_ar, address, phone, website, cuisine, cover_image_url, source_url, status)
select c.id, v.slug, 'restaurant', v.name, v.name, v.address, v.phone, v.website,
       v.cuisine, v.cover_image_url, v.source_url, 'published'
from public.cities c
cross join (values
  ('the-blacksmith-agadir', 'The Blacksmith', '2 Rue des Orangers، أكادير', '+212808600401', null,
   array['international','grill','moroccan']::text[],
   'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/2d/a8/a1/fd/caption.jpg?h=1200&s=1&w=1200',
   'https://www.tripadvisor.com/Restaurant_Review-g293731-d26555772-Reviews-The_Blacksmith-Agadir_Souss_Massa.html'),
  ('restaurant-rafiq-agadir', 'Restaurant Rafiq', 'Boulevard Hassan II، Immeuble Assoulil، أكادير', '+212528842537', null,
   array['moroccan','international']::text[],
   'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/0e/20/92/96/facade-du-restaurant.jpg?h=500&s=1&w=800',
   'https://www.tripadvisor.com/Restaurant_Review-g293731-d11894152-Reviews-Restaurant_Rafiq-Agadir_Souss_Massa.html'),
  ('pure-passion-agadir', 'Pure Passion', 'Résidence N°02 M1، Complexe Marina، أكادير', '+212528840120', 'https://www.purepassion.ma/marina-agadir/',
   array['seafood','international']::text[],
   'https://biglittletravels.com/wp-content/uploads/2025/03/Pure-Passion.jpg',
   'https://biglittletravels.com/8-best-restaurants-in-agadir/'),
  ('o-playa-agadir', 'Ô Playa', 'Front de mer، Lot N°5، شاطئ أكادير', '+212528845867', null,
   array['seafood','international']::text[],
   'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/07/2e/82/11/o-playa.jpg?h=-1&s=1&w=1000',
   'https://www.tripadvisor.fr/Restaurant_Review-g293731-d6834306-Reviews-O_Playa-Agadir_Souss_Massa.html'),
  ('ma-poele-smoke-house-agadir', 'Ma Poêle Smoke House', 'Local 18، Immeuble F، Rue de l’Hôtel de Ville، أكادير', '+212679523257', 'https://poelesmokehouse.com/',
   array['grill','international']::text[],
   'https://images.deliveryhero.io/image/global-menu-service/GV_MA/vendor/772623/PRODUCT/35695972647/14051ba4-692b-4493-9fcb-f4df459057ae.jpg',
   'https://glovoapp.com/en/ma/agadir/stores/ma-poele-smoke-house-agd'),
  ('el-toro-agadir', 'El Toro', 'N°7 Route de l’Oued Souss، Front de mer، أكادير', '+212626469374', 'https://eltoroagadir.com/',
   array['seafood','grill']::text[],
   'https://eltoroagadir.com/assets/img/new/n05-lg.webp',
   'https://eltoroagadir.com/')
) as v(slug, name, address, phone, website, cuisine, cover_image_url, source_url)
where c.slug = 'agadir'
on conflict (slug) do update set
  city_id = excluded.city_id,
  category = excluded.category,
  name = excluded.name,
  name_ar = excluded.name_ar,
  address = excluded.address,
  phone = excluded.phone,
  website = excluded.website,
  cuisine = excluded.cuisine,
  cover_image_url = excluded.cover_image_url,
  source_url = excluded.source_url;

-- Additional gallery images, matching the curated profiles already shown on the site.
-- NOT EXISTS keeps this section idempotent when the seed is run more than once.
insert into public.business_photos (business_id, image_url, alt_text, sort_order)
select b.id, v.image_url, v.alt_text, v.sort_order
from public.businesses b
join (values
  ('the-blacksmith-agadir', 'https://img.restaurantguru.com/rc27-Blacksmith-agadir-coffee-restaurant-food.jpg', 'أطباق ومقهى The Blacksmith', 1),
  ('restaurant-rafiq-agadir', 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/0e/20/92/cc/couscous-du-vendredi.jpg?h=-1&s=1&w=800', 'كسكس Restaurant Rafiq', 1),
  ('pure-passion-agadir', 'https://img05.restaurantguru.com/r10a-dishes-Pure-Passion-2025-08-3.jpg', 'أطباق Pure Passion', 1),
  ('pure-passion-agadir', 'https://cdn.rents.ma/storage/listinglarge/restaurants/restaurants-for-rent_6891d321a3077.webp', 'قاعة Pure Passion', 2),
  ('o-playa-agadir', 'https://img02.restaurantguru.com/ce33-Restaurant-O-Playa-meals.jpg', 'أطباق Ô Playa', 1),
  ('ma-poele-smoke-house-agadir', 'https://menu02.restaurantguru.com/m5/menu-Ma-Poele-Smoke-House-restaurant-agadir-Agadir-qs8.jpg', 'قائمة Ma Poêle Smoke House', 1),
  ('el-toro-agadir', 'https://dynamic-media-cdn.tripadvisor.com/media/photo-o/2a/3d/50/e3/caption.jpg?h=1200&s=1&w=1200', 'أطباق El Toro', 1),
  ('el-toro-agadir', 'https://www.communesmaroc.com/media/cache/squared_690x535/media/uploads/2025/02/image/el-toro-aycglanenwbarcct-67a9d22f80320906061453.jpg', 'مطعم El Toro', 2)
) as v(slug, image_url, alt_text, sort_order) on b.slug = v.slug
where not exists (
  select 1 from public.business_photos p
  where p.business_id = b.id and p.image_url = v.image_url
);
