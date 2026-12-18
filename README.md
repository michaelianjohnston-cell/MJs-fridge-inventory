# Fridge Freezer Inventory

A visual inventory for a fridge freezer and a deep freezer: tap a shelf or drawer to add or remove items,
set use by dates, and keep a shared shopping list. No login: everyone with the link sees the same data.

## Files
- `index.html` — the whole app
- `config.js` — your Supabase connection details
- `supabase-setup.sql` — creates the database table (run once)
- `supabase-history.sql` — optional: keeps the last 500 saved versions so lost data can be restored

## Setup
1. **Database:** create a free project at https://supabase.com. In the SQL Editor, run `supabase-setup.sql`.
   Then copy the Project URL and the `anon` `public` key (Project Settings → API) into `config.js`.
2. **Hosting:** in this GitHub repo go to Settings → Pages → Build and deployment → Source: *Deploy from a branch*,
   Branch: `main`, folder `/ (root)`. The site appears at `https://<your-username>.github.io/<repo-name>/`.

Anyone with the link can change the inventory, so only share it with people you trust.

## Saving and syncing
Each change is saved only after the page has read the current data from the database,
and only if nobody else has saved in the meantime. If another phone saved first, the page
fetches their version and re-applies its own changes on top, so changes are merged rather
than overwritten. If the database can't be reached, changes stay on screen and are saved
once it connects.
