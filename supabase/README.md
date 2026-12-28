# Winek database setup

This repository contains the first Supabase-backed version of Winek and the owner submission portal.

## 1. Database setup and seed order

In the Supabase SQL Editor, run these files in this order:

1. `schema.sql` — creates the tables, indexes, triggers, and Row Level Security policies.
2. `seed-morocco-cities.sql` — adds the initial set of Moroccan destination cities.
3. `seed-agadir.sql` — adds the initial six curated Agadir restaurant listings and their gallery photos.

The seed scripts are designed to be safe to run again. The city list is an initial coverage set, not a complete gazetteer of every Moroccan town.

## 2. Browser configuration and security

- `config.js` contains the Winek Supabase project URL and its public publishable key.
- A publishable key is intended for browser use. Row Level Security remains responsible for data permissions.
- Never put a `service_role` key or any secret key in browser JavaScript, HTML, GitHub, or another public file.
- The business status trigger reserves publication and rejection decisions for Winek platform administrators.

## 3. Current website integration

- The public homepage reads published restaurant, hotel, and activity listings from Supabase when available.
- The six curated Agadir restaurant profiles retain their detailed static menu catalogue, photos, source links, and contact information.
- Hotels and activities appear when matching published records exist in the database. Empty categories show an honest empty-state message rather than invented businesses.
- The owner portal is available at `/owner.html`. It uses passwordless email sign-in, lets an authenticated owner submit a listing proposal, and shows that owner's submitted proposals and moderation statuses.
- Owner submissions are saved as `pending`; they are not published automatically.
- Owner city choices are limited to the cities included in `seed-morocco-cities.sql`.

## 4. Important launch work still required

- Run the three SQL files above in the Supabase project. Repository commits do not execute SQL in the Supabase dashboard.
- In Supabase Authentication settings, confirm the production site URL and allow the deployed Winek owner page as a redirect URL for email sign-in.
- Test email delivery, sign-in, proposal submission, RLS behavior, and the live Netlify deployment end-to-end.
- Add verified hotels, activities, attractions, and additional city content. Do not publish unverified business details or invented ratings.
- Migrate curated restaurant menus and social/contact details into structured database records so business owners and administrators can maintain them.
- Build moderation and owner-management workflows for platform administrators.
- Add CAPTCHA, abuse/rate limiting, and suitable verification before enabling public reservation and review submissions.
- Store uploaded images in Supabase Storage and save their public or signed URLs in the database.

## 5. Operational truth

GitHub stores the implementation files; it does not itself run Supabase SQL or prove that Netlify has deployed the latest commit. The site must be tested on its live URL after deployment. Do not treat a successful GitHub commit as proof that database seeding, authentication, or production deployment has completed.
