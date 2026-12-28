-- Winek database foundation for Supabase (PostgreSQL)
-- Run in Supabase SQL Editor only after creating a Supabase project.
-- This file creates the data model; it does not connect the live website by itself.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  preferred_language text not null default 'ar'
    check (preferred_language in ('ar','fr','en')),
  created_at timestamptz not null default now()
);

create table if not exists public.cities (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name_ar text not null,
  name_fr text,
  name_en text,
  region text,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.businesses (
  id uuid primary key default gen_random_uuid(),
  city_id uuid references public.cities(id) on delete set null,
  owner_id uuid references auth.users(id) on delete set null,
  slug text not null unique,
  category text not null check (category in ('restaurant','hotel','activity','attraction')),
  name text not null,
  name_ar text,
  name_fr text,
  name_en text,
  description_ar text,
  description_fr text,
  description_en text,
  cuisine text[] not null default '{}',
  address text,
  latitude double precision,
  longitude double precision,
  phone text,
  website text,
  cover_image_url text,
  price_level smallint check (price_level between 1 and 4),
  status text not null default 'pending'
    check (status in ('draft','pending','published','rejected')),
  source_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.business_members (
  business_id uuid not null references public.businesses(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'editor' check (role in ('owner','editor')),
  created_at timestamptz not null default now(),
  primary key (business_id, user_id)
);

create table if not exists public.business_photos (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  image_url text not null,
  alt_text text,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.menu_categories (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  name_ar text not null,
  name_fr text,
  name_en text,
  sort_order integer not null default 0
);

create table if not exists public.menu_items (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  category_id uuid references public.menu_categories(id) on delete set null,
  name_ar text not null,
  name_fr text,
  name_en text,
  description_ar text,
  price numeric(10,2) check (price is null or price >= 0),
  currency char(3) not null default 'MAD',
  is_available boolean not null default true,
  sort_order integer not null default 0,
  updated_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  title text,
  body text,
  status text not null default 'pending'
    check (status in ('pending','published','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (business_id, user_id)
);

create table if not exists public.reservations (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses(id) on delete cascade,
  user_id uuid references auth.users(id) on delete set null,
  customer_name text not null,
  customer_phone text not null,
  customer_email text,
  party_size smallint not null check (party_size between 1 and 30),
  reserved_for timestamptz not null,
  customer_note text,
  status text not null default 'pending'
    check (status in ('pending','confirmed','cancelled','completed')),
  created_at timestamptz not null default now()
);


-- Keep listing approval under platform moderation control.
create or replace function public.winek_guard_business_status()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.status is distinct from old.status
     and coalesce(auth.role(), '') <> 'service_role'
     and coalesce(auth.jwt() -> 'app_metadata' ->> 'winek_role', '') <> 'admin' then
    raise exception 'Only Winek platform administrators can change listing publication status.';
  end if;
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists winek_business_status_guard on public.businesses;
create trigger winek_business_status_guard
before update on public.businesses
for each row execute function public.winek_guard_business_status();

create index if not exists businesses_city_status_idx on public.businesses(city_id, status);
create index if not exists businesses_category_status_idx on public.businesses(category, status);
create index if not exists menu_items_business_idx on public.menu_items(business_id, sort_order);
create index if not exists reviews_business_status_idx on public.reviews(business_id, status);
create index if not exists reservations_business_date_idx on public.reservations(business_id, reserved_for);

alter table public.profiles enable row level security;
alter table public.cities enable row level security;
alter table public.businesses enable row level security;
alter table public.business_members enable row level security;
alter table public.business_photos enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.reviews enable row level security;
alter table public.reservations enable row level security;

drop policy if exists "Public can read published cities" on public.cities;
create policy "Public can read published cities" on public.cities
for select using (is_published = true);

drop policy if exists "Public can read published businesses" on public.businesses;
create policy "Public can read published businesses" on public.businesses
for select using (status = 'published');

drop policy if exists "Owners can read their businesses" on public.businesses;
create policy "Owners can read their businesses" on public.businesses
for select to authenticated using (owner_id = auth.uid());

drop policy if exists "Authenticated users can propose businesses" on public.businesses;
create policy "Authenticated users can propose businesses" on public.businesses
for insert to authenticated with check (owner_id = auth.uid() and status in ('draft','pending'));

drop policy if exists "Owners can update their businesses" on public.businesses;
create policy "Owners can update their businesses" on public.businesses
for update to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

drop policy if exists "Users can read their own profile" on public.profiles;
create policy "Users can read their own profile" on public.profiles
for select to authenticated using (id = auth.uid());

drop policy if exists "Users can insert their own profile" on public.profiles;
create policy "Users can insert their own profile" on public.profiles
for insert to authenticated with check (id = auth.uid());

drop policy if exists "Users can update their own profile" on public.profiles;
create policy "Users can update their own profile" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists "Users can read their own memberships" on public.business_members;
create policy "Users can read their own memberships" on public.business_members
for select to authenticated using (user_id = auth.uid());

drop policy if exists "Business owners manage memberships" on public.business_members;
create policy "Business owners manage memberships" on public.business_members
for all to authenticated
using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()))
with check (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));

drop policy if exists "Public can read photos of published businesses" on public.business_photos;
create policy "Public can read photos of published businesses" on public.business_photos
for select using (exists (select 1 from public.businesses b where b.id = business_id and b.status = 'published'));

drop policy if exists "Owners manage business photos" on public.business_photos;
create policy "Owners manage business photos" on public.business_photos
for all to authenticated
using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()))
with check (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));

drop policy if exists "Public can read menus of published businesses" on public.menu_categories;
create policy "Public can read menus of published businesses" on public.menu_categories
for select using (exists (select 1 from public.businesses b where b.id = business_id and b.status = 'published'));

drop policy if exists "Owners manage menu categories" on public.menu_categories;
create policy "Owners manage menu categories" on public.menu_categories
for all to authenticated
using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()))
with check (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));

drop policy if exists "Public can read available menu items" on public.menu_items;
create policy "Public can read available menu items" on public.menu_items
for select using (
  is_available = true and exists (
    select 1 from public.businesses b where b.id = business_id and b.status = 'published'
  )
);

drop policy if exists "Owners manage menu items" on public.menu_items;
create policy "Owners manage menu items" on public.menu_items
for all to authenticated
using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()))
with check (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));

drop policy if exists "Public can read published reviews" on public.reviews;
create policy "Public can read published reviews" on public.reviews
for select using (status = 'published');

drop policy if exists "Users can create pending reviews" on public.reviews;
create policy "Users can create pending reviews" on public.reviews
for insert to authenticated with check (user_id = auth.uid() and status = 'pending');

drop policy if exists "Users can update their pending reviews" on public.reviews;
create policy "Users can update their pending reviews" on public.reviews
for update to authenticated
using (user_id = auth.uid() and status = 'pending')
with check (user_id = auth.uid() and status = 'pending');

drop policy if exists "Customers can submit reservations" on public.reservations;
create policy "Customers can submit reservations" on public.reservations
for insert with check (
  status = 'pending'
  and party_size between 1 and 30
  and reserved_for > now()
);

drop policy if exists "Business owners can view reservations" on public.reservations;
create policy "Business owners can view reservations" on public.reservations
for select to authenticated using (
  exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid())
);

drop policy if exists "Business owners can update reservations" on public.reservations;
create policy "Business owners can update reservations" on public.reservations
for update to authenticated
using (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()))
with check (exists (select 1 from public.businesses b where b.id = business_id and b.owner_id = auth.uid()));
