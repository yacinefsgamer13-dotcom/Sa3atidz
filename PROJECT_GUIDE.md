# Project Guide

## 1. What This Project Is

This project is a premium full-stack e-commerce system for selling luxury watches.

It includes:

- a customer-facing storefront
- a secure admin dashboard
- a separate Electron desktop admin app
- a backend API
- a local database by default
- an upgrade path to PostgreSQL
- bilingual UI support with Arabic as the default language

The current checkout model is:

- Cash on Delivery only

## 2. How The System Works

### Customer side

1. The frontend loads products from the backend API.
2. The customer browses watches, reads details, and adds items to the cart.
3. The cart is stored in browser `localStorage`.
4. At checkout, the frontend sends customer info and selected item IDs to the backend.
5. The backend re-checks prices and stock from the database.
6. If valid, the order is stored and stock is decreased automatically.

### Admin side

1. The admin signs in with username and password.
2. The backend checks the password hash with bcrypt.
3. The backend sends a short-lived email OTP after password validation.
4. The admin verifies the email OTP before a session is created.
5. The web admin receives HTTP-only cookies and uses CSRF tokens for unsafe requests.
6. The desktop admin receives Bearer tokens and stores them with Electron `safeStorage`.
7. The admin can manage products, orders, settings, password updates, and security controls.

## 3. Main Components

### Frontend

Important folders:

- `frontend/src/components`
- `frontend/src/pages`
- `frontend/src/store`
- `frontend/src/i18n`

Important responsibilities:

- page rendering
- cart logic
- language switching
- admin forms
- product filtering and browsing
- web auth calls with cookies and CSRF headers

### Desktop

Important folders:

- `desktop/src/main.cjs`
- `desktop/src/preload.cjs`
- `desktop/src/renderer.js`
- `desktop/src/apiClient.cjs`

Important responsibilities:

- desktop-only admin login
- Bearer-token API calls
- encrypted local token storage through Electron `safeStorage`
- no browser cookies or CSRF coupling

### Backend

Important folders:

- `backend/src/controllers`
- `backend/src/routes`
- `backend/src/database`
- `backend/src/utils`
- `backend/src/validators`

Important responsibilities:

- authentication
- product CRUD
- order creation
- order status updates
- settings updates
- image storage
- database access
- session, email OTP, CAPTCHA, CSRF, and desktop-auth enforcement

### Database

The backend supports two database runtimes:

- SQLite
- PostgreSQL

SQLite is the default local mode.

## 4. Language Support

The app now supports:

- Arabic RTL
- English LTR

How it works:

- language preference is stored in `localStorage`
- switching language updates document direction and language automatically
- UI labels, buttons, headings, and admin text change instantly
- Arabic remains the default language

## 5. Product Image Support

The admin can now use either:

- image URL
- direct file upload

How uploads work:

- files are converted to a data URL in the frontend form
- backend validates the image type
- backend saves the image into `backend/uploads`
- backend stores a full public image URL in the product record

## 6. Database Switching

### SQLite mode

Use:

- `DB_CLIENT=sqlite`

SQLite file path:

- `backend/data/store.db`

### PostgreSQL mode

Use:

- `DB_CLIENT=postgres`
- `DATABASE_URL=postgres://...`

The codebase now includes:

- SQLite adapter
- PostgreSQL adapter
- separate PostgreSQL schema file

## 7. How To Run The Project

1. Install dependencies:

```bash
npm install
```

2. Copy env files:

- `backend/.env.example` -> `backend/.env`
- `frontend/.env.example` -> `frontend/.env`

3. Replace required secret placeholders in `backend/.env`:

- `JWT_SECRET`
- `TOKEN_HASH_SECRET`
- `ADMIN_PASSWORD`

For admin login with email OTP, configure Gmail SMTP in `backend/.env`. `SMTP_PASS` must be a Gmail App Password, and `SMTP_FROM` must match `SMTP_USER`.

4. Seed database:

```bash
npm run seed
```

5. Run preflight:

```bash
npm run preflight
```

6. Start both web apps:

```bash
npm run dev
```

If a stale local backend process is holding the dev ports, use:

```bash
npm run dev:clean
```

The backend tries the configured `PORT` and the next two ports before failing startup, so `5000` can safely fall back to `5001` or `5002` during development.

7. Start the desktop admin flow when needed:

```bash
npm run dev:desktop
```

## 8. Admin Guide

Admin can:

- log in
- complete email OTP verification
- add product
- edit product
- delete product permanently
- upload product image
- manage stock
- review all orders
- change order status
- update store name, phone number, and WhatsApp link
- change admin password
- review active sessions and security events

## 9. Security Summary

The system protects core business logic by keeping it on the backend.

Important protections:

- password hashing with bcrypt
- web admin cookies with CSRF validation
- desktop Bearer-token authentication isolated under `/api/desktop`
- JWT access tokens backed by server-side sessions
- refresh-token rotation and token-reuse detection
- email OTP verification before session creation
- desktop token storage through Electron `safeStorage`
- IP allowlist middleware kept as a compatibility no-op to avoid lockouts
- Zod validation on incoming requests
- server-side total calculation
- server-side stock validation
- duplicate-order protection using database-backed idempotency keys
- transaction-safe order creation and stock updates
- admin-only product management
- startup preflight checks for weak production configuration
- `.env`, logs, backups, database files, and runtime artifacts excluded from Git

## 10. Current Production Notes

This repo is much closer to a real deployment than a demo, but keep these points in mind:

- payment is still Cash on Delivery only
- SQLite is fine for smaller use, PostgreSQL is better for scaling
- local file uploads are good for a VPS or single backend server, but cloud storage is better at larger scale
- admin credentials must come from environment variables or a managed secret store
- IP allowlist is disabled to avoid accidental admin lockouts during development and solo operation
- `JWT_SECRET`, `TOKEN_HASH_SECRET`, and `ADMIN_PASSWORD` are required at startup
- startup now fails fast if required credentials are missing or weak
- configure SMTP before production so email OTP delivery works reliably
- Windows backup scripts now exist under `ops/windows`
- a PostgreSQL Docker Compose file now exists at `docker-compose.postgres.yml`
- backups now support automatic retention limits
- the backend now exposes `/api/ready` for real readiness checks

## 11. Recommended Next Improvements

If you continue improving the project, the strongest next upgrades would be:

1. Move uploaded images to cloud storage such as S3 or Cloudinary.
2. Add customer accounts and order history.
3. Add email or WhatsApp order confirmation automation.
4. Add automated tests for API and frontend flows.
5. Add analytics charts to the admin dashboard.
