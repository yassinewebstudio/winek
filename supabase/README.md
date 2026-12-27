# Winek database setup

The current public website is still a static HTML site. The SQL in `schema.sql` prepares the first database layer; it does not connect the live website or activate login, owner dashboards, reviews, or reservations by itself.

## Setup

1. Create a Supabase project for Winek.
2. Open **SQL Editor** in the Supabase dashboard.
3. Paste and run the contents of `schema.sql`.
4. Keep the project URL and the public anon/publishable key for the website integration.
5. Never put the Supabase `service_role` secret in browser JavaScript or commit it to GitHub.

## Data model

- Cities and published business listings.
- Restaurant menus, categories, dishes, prices, and photos.
- Business owner profiles and memberships.
- Visitor reviews with moderation status.
- Reservation requests with private customer details.

## Important launch safeguards

- Business listings and reviews are not public until approved.
- Reservation requests are private to the business owner.
- Add CAPTCHA/rate limiting and email or WhatsApp verification before enabling public reservation submissions.
- Verify business ownership and listing information before publishing.
- Store image files in Supabase Storage and save only their public or signed URLs in the database.
- The existing `index.html` must be updated to read and write through Supabase before these tables affect the website.
