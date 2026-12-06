# PixelMarket

A digital game-key marketplace in the style of eneba.com. Built for the Eneba Intern Assignment 2027.

**Live demo:** https://pixelmarket-7mv2.onrender.com
(free hosting: after a period of inactivity the first load can take up to about a minute while the server wakes up)

**Test checkout:** register any account, add an offer to the cart and pay with the test card `4242 4242 4242 4242` (any expiry and CVC). No real money is involved.

**Stack:** React 19 + TypeScript + Vite (frontend), PHP 8 REST API (backend), MySQL/MariaDB (database).

## What is implemented

| Part | How it works |
|---|---|
| **Store** | `/store` lists every product. Filters (platform, region, price range), sorting, pagination. State lives in the URL, so filtered pages can be shared. |
| **Homepage** | Layout is read from `GET /api/home/blocks.php`; each block (banners, best sellers, hot deals, new releases) then loads its own endpoint. Nothing is hardcoded in React. |
| **Search** | Header search works on every page. The backend matches substrings, partial words and typos (Levenshtein distance), e.g. `eldn` finds Elden Ring. |
| **Product page** | Product details plus offers from several sellers (price, seller rating, stock). Cheapest offer is marked. |
| **Checkout** | Cart (persisted in the browser), simulated card payment, one unsold digital key is assigned per item inside a database transaction. Prices and keys always come from the database. |
| **Authentication** | Register / log in with PHP sessions and `password_hash`. Checkout and order history require a signed-in user (`RequireAuth` on the frontend, `require_user()` on the backend). |
| **Order history** | Signed-in users see their orders with the delivered keys. |
| **Eneba styling** | Brand purple (`#4618AC`), two-row header, category bar, card layout and footer modelled on eneba.com. Other tones are approximations. |

## Scope decisions

* I chose depth on the purchase flow (offers per seller, real key inventory, transactional checkout) over many shallow features.
* Payment is simulated: only the test card `4242 4242 4242 4242` succeeds. No real money, no card data is stored.
* Search runs the typo matching in PHP over product names. That is fine for a few hundred products; for a large catalog I would move it to a search engine (e.g. Meilisearch or MySQL FULLTEXT with trigrams).
* Seller side (adding offers/keys) is not built; the data is seeded in `schema.sql`.

## Deployment

One Docker container (see `Dockerfile`) builds the React app and serves it together with the PHP API from the same address (no CORS, same-origin login cookie). It runs on Render's free tier; the database is a free TiDB Cloud Starter instance (MySQL compatible). Database settings are passed as environment variables (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`, `DB_SSL`).

## Run locally (XAMPP)

1. Start Apache and MySQL, create a database named `pixelmarket`.
2. Import `schema.sql` (tables + seed data).
3. Copy `backend/` to `htdocs/pixelmarket/backend/`.
4. In `fronted/`: `npm install`, then `npm run dev` and open http://localhost:5173.

Optional environment variables:

* Backend: `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`, `FRONTEND_ORIGIN` (allowed CORS origin, default `http://localhost:5173`).
* Frontend: `VITE_API_URL` (default `http://localhost/pixelmarket/backend`).

## API overview

| Endpoint | Purpose |
|---|---|
| `GET /api/products.php` | Catalog: `q`, `platform`, `region`, `min_price`, `max_price`, `sort`, `page`, `limit` |
| `GET /api/product.php?slug=` | One product with all seller offers |
| `GET /api/filters.php` | Filter options and sort choices |
| `GET /api/home/blocks.php`, `banners.php`, `bestsellers.php`, `deals.php`, `new.php` | Homepage blocks |
| `POST /api/auth/register.php`, `login.php`, `logout.php`, `GET /api/auth/me.php` | Accounts |
| `POST /api/checkout.php` | Pay and receive keys (signed-in only) |
| `GET /api/orders.php` | Order history (signed-in only) |

## How AI was used

The project was built in a conversation with Claude; the full chat log is included in the submission.
