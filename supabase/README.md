# Winek database setup

The public site remains a static HTML site until its data-loading interface is connected. This folder prepares the first secure Supabase integration layer. Creating these files does not automatically activate login, owner dashboards, reviews, or reservations on the live site.

## 1. Create the database

1. Create a Supabase project for Winek.
2. Open **SQL Editor** in the Supabase dashboard.
3. Paste and run `schema.sql`.
4. The schema creates profiles, Moroccan cities, business listings, owner membership, photos, menus, reviews, and reservation requests.
5. Keep the project URL and the public/publishable key available for website configuration.

## 2. Configure the browser client

1. `config.js` is already configured with the Winek project URL and its public publishable key.
2. A publishable key is intended for browser use; all database permissions must still be enforced by Row Level Security (RLS).
3. Never put a `service_role` or secret key in browser JavaScript, HTML, GitHub, or any public file.

## 3. Browser data helpers

`client.js` exports helpers to:
- List published businesses with optional city/category/search filters.
- Read a published business menu and photo gallery.
- Submit a reservation request.
- Submit a review that remains pending moderation.
- Send a passwordless email sign-in link and sign out.

These helpers are not yet wired into the visible website interface. They must be imported from a module script after `config.js` is loaded.

## 4. Launch safeguards

- Public listings and reviews remain hidden until approved.
- Business owners cannot publish or reject their own listings; publication status is reserved for platform moderation.
- Reservation requests are visible only to the relevant business owner.
- Add CAPTCHA, abuse/rate limiting, and phone/email verification before enabling public reservation forms.
- Verify business ownership and listing information before publication.
- Store images in Supabase Storage and save only their public or signed URLs in the database.
- Never display a rating or review count unless it comes from verified, published reviews.
- Keep the existing static site working until the database integration is tested end-to-end.

## 5. Current status

Database schema, browser helper module, and public project configuration are present in the repository. The SQL schema has not yet been run in Supabase, and the visible website components are not yet wired to the data helpers. Login, owner dashboards, live database listings, reviews, and reservations are therefore not active yet.
