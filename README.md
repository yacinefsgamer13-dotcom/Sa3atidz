# Premium Watch Store System

A production-oriented full-stack luxury watch store built with:

- React + Vite frontend
- Node.js + Express backend
- SQLite by default, with a PostgreSQL-ready backend adapter
- Cookie + CSRF web admin authentication
- Bearer-token desktop admin authentication
- JWT + bcrypt session security
- Arabic RTL interface by default with a persistent English toggle
- Cash on Delivery checkout with server-side validation

## What Is New In This Version

- Arabic/English language toggle with persistent selection
- Admin image upload support in addition to image URLs
- Backend database adapter that supports both SQLite and PostgreSQL
- Static upload serving for product images
- Refreshed admin UX and storefront text for both languages
- Runtime preflight validation for production-critical environment mistakes
- Backup, restore, and PostgreSQL verification scripts
- Windows backup scheduling scripts and a ready Docker Compose file for PostgreSQL
- Backup/log retention controls and a database-backed readiness endpoint
- Desktop admin workspace with encrypted token storage
- Email OTP verification, CAPTCHA, rate limiting, and refresh-token rotation

## Main Features

### Customer Storefront

- Premium luxury homepage
- Full product catalog page
- Search, sorting, category filtering, in-stock filtering, featured filtering
- Product details page with stock state and COD messaging
- Cart persisted in `localStorage`
- Checkout with:
  - full name
  - phone
  - wilaya
  - commune
- Secure order submission to backend
- Server-side price validation and stock checks

### Admin Dashboard

- Secure admin login with cookies, CSRF, password hashing, CAPTCHA, and email OTP
- Dashboard stats for orders, products, stock, and delivered revenue
- Product create/edit/delete
- Manual stock control
- Product category selection
- Product image URL or direct image upload
- Order status updates:
  - `PENDING`
  - `PROCESSING`
  - `SHIPPED`
  - `DELIVERED`
  - `CANCELLED`
- Settings management:
  - store name
  - phone number
  - WhatsApp link
  - password change

### Desktop Admin App

- Separate Electron workspace under `desktop/`
- Uses Bearer tokens instead of browser cookies
- Requires the same admin account and email OTP flow
- Stores desktop session tokens with Electron `safeStorage`
- Refuses sign-in if OS secure storage is unavailable
- Can manage dashboard data without relaxing web CSRF protections

### Backend / Data Layer

- SQLite runtime using Node `node:sqlite`
- PostgreSQL runtime using `pg`
- Database adapter selected through environment variables
- REST API structure with protected admin routes
- Zod request validation
- Helmet, rate limiting, and CORS
- Local image upload storage in `backend/uploads`

## Stack

- Frontend: React, React Router, Context API, Vite
- Backend: Node.js, Express
- Database: SQLite or PostgreSQL
- Auth: web cookies + CSRF, desktop Bearer tokens, JWT refresh rotation, bcrypt
- Validation: Zod

## Project Structure

```text
project/
  backend/
    src/
      config/
      controllers/
      database/
      middleware/
      routes/
      utils/
      validators/
    uploads/
    data/
    .env.example
  frontend/
    src/
      components/
      hooks/
      i18n/
      pages/
      store/
      utils/
    .env.example
  desktop/
    src/
      main.cjs
      preload.cjs
      renderer.js
      apiClient.cjs
  README.md
  PROJECT_GUIDE.md
```

## Local Setup

1. Install dependencies:

```bash
npm install
```

If PowerShell blocks `npm`, use:

```bash
npm.cmd install
```

2. Create environment files:

- copy `backend/.env.example` to `backend/.env`
- copy `frontend/.env.example` to `frontend/.env`

3. Replace required placeholders in `backend/.env`:

- `JWT_SECRET`
- `TOKEN_HASH_SECRET`
- `ADMIN_PASSWORD`

You can generate strong random secrets with:

```powershell
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

Configure Gmail SMTP before testing admin login. `SMTP_PASS` must be a Gmail App Password, not the normal Gmail account password.

4. Seed the database:

```bash
npm run seed
```

5. Run backend preflight:

```bash
npm run preflight
```

6. Start frontend and backend together:

```bash
npm run dev
```

If a previous local backend is still holding the development ports, run:

```bash
npm run dev:clean
```

The backend can also fall back from `PORT` to the next two ports, for example `5000 -> 5001 -> 5002`, and logs the selected port as `server_started`.

## Default Local URLs

- Frontend: `http://localhost:5173`
- Backend API: `http://localhost:5000/api`
- Backend uploads: `http://localhost:5000/uploads/...`
- Desktop app: `npm run dev:desktop`

## Environment Variables

### Backend

`backend/.env.example`

- `PORT=5000`
- `NODE_ENV=development`
- `DB_CLIENT=sqlite`
- `DATABASE_PATH=./data/store.db`
- `DATABASE_URL=postgres://<db_user>:<db_password>@localhost:5432/watch_store`
- `POSTGRES_SSL=false`
- `PUBLIC_SERVER_URL=http://localhost:5000`
- `UPLOAD_DIR=./uploads`
- `BACKUP_DIR=./backups`
- `LOG_DIR=./logs`
- `BACKUP_RETENTION_COUNT=30`
- `BACKUP_RETENTION_DAYS=30`
- `LOG_RETENTION_DAYS=14`
- `JSON_LIMIT=10mb`
- `JWT_SECRET=<generate-strong-random-value>`
- `TOKEN_HASH_SECRET=<generate-different-strong-random-value>`
- `EMAIL_OTP_ENABLED=true`
- `EMAIL_OTP_TTL_MS=300000`
- `EMAIL_OTP_MAX_ATTEMPTS=5`
- `SMTP_HOST=smtp.gmail.com`
- `SMTP_PORT=465`
- `SMTP_SECURE=true`
- `SMTP_AUTH_REQUIRED=true`
- `SMTP_USER=<your-admin-gmail-address@gmail.com>`
- `SMTP_PASS=<your-16-character-gmail-app-password>`
- `SMTP_FROM=<same-as-smtp-user@gmail.com>`
- `ADMIN_USERNAME=admin`
- `ADMIN_PASSWORD=<generate-strong-admin-bootstrap-password>`
- `CLIENT_URL=http://localhost:5173`

Production startup behavior:

- if `DB_CLIENT=postgres` and `DATABASE_URL` is missing, startup fails immediately
- if `STORAGE_DRIVER=cloudinary` and Cloudinary credentials are missing, startup fails immediately
- if required secret values such as `JWT_SECRET`, `TOKEN_HASH_SECRET`, or `ADMIN_PASSWORD` are missing or weak, startup fails immediately
- production warnings are logged if you still use SQLite, local upload storage, non-HTTPS `PUBLIC_SERVER_URL`, or `TRUST_PROXY=false`
- `EMAIL_OTP_ENABLED=true` requires complete Gmail SMTP configuration in production

### Frontend

`frontend/.env.example`

- `VITE_API_URL=http://localhost:5000/api`

## Database Modes

### SQLite (default)

Use:

- `DB_CLIENT=sqlite`
- `DATABASE_PATH=./data/store.db`

Best for local development and lighter deployments.

### PostgreSQL

Use:

- `DB_CLIENT=postgres`
- `DATABASE_URL=postgres://...`

The backend now contains a real PostgreSQL adapter and schema file at `backend/src/database/postgres-schema.sql`.

If Docker is available locally, you can start a matching PostgreSQL instance with:

```bash
docker compose -f docker-compose.postgres.yml up -d
```

Then verify the backend against PostgreSQL with:

```bash
npm run verify:postgres
```

Important note:
PostgreSQL runtime was prepared in code, but the live smoke test in this workspace was executed against SQLite because no local PostgreSQL server was configured here.

## Image Upload Notes

Admin product images now support two paths:

- paste an external image URL
- upload an image file directly from the admin panel

Upload behavior:

- supported types: PNG, JPG, WEBP
- uploaded files are stored in `backend/uploads`
- backend returns a full image URL using `PUBLIC_SERVER_URL`
- uploaded product images are cleaned up automatically when the product is replaced or deleted, when possible

For production:

- keep `STORAGE_DRIVER=local` only if you run a single backend server with persistent disk
- switch to `STORAGE_DRIVER=cloudinary` for safer real-world media hosting
- Cloudinary mode now fails fast during startup if required credentials are missing

## API Overview

### Public

- `GET /api/health`
- `GET /api/ready`
- `GET /api/products`
- `GET /api/products/meta`
- `GET /api/products/:slug`
- `GET /api/settings/public`
- `POST /api/orders`
- `POST /api/auth/login`

### Protected Admin

- `GET /api/auth/me`
- `PATCH /api/auth/password`
- `GET /api/admin/stats`
- `GET /api/settings`
- `PUT /api/settings`
- `POST /api/products`
- `PUT /api/products/:id`
- `DELETE /api/products/:id`
- `GET /api/orders`
- `PATCH /api/orders/:id/status`

Web admin uses secure cookies plus `X-CSRF-Token` for unsafe methods. Desktop admin uses `Authorization: Bearer <access_token>` and does not use browser cookies.

### Desktop Admin

- `POST /api/desktop/auth/login`
- `POST /api/desktop/auth/verify-2fa`
- `POST /api/desktop/auth/refresh`

Legacy desktop IP-management endpoints remain registered for old clients, but they return `410` because IP allowlist controls are disabled.

## Security Notes

- Admin passwords are hashed with `bcryptjs`
- Web admin routes are protected with HTTP-only auth cookies plus CSRF validation
- Desktop admin routes use Bearer tokens and are CSRF-exempt only under `/api/desktop`
- Admin IP allowlist checks are disabled so changing networks cannot lock out the admin
- After password validation, the backend sends a short-lived email OTP before creating the admin session
- Admin login keeps CAPTCHA, CSRF, rate limiting, bcrypt, JWT sessions, and refresh-token rotation
- JWT access tokens are backed by server-side sessions and refresh-token rotation
- Desktop tokens are stored through Electron `safeStorage`, not plaintext files
- Order totals are recalculated on the backend
- Product stock is checked on the backend before order creation
- Duplicate orders are blocked with an idempotency key stored in the database
- Order creation and stock updates run inside a database transaction
- Negative stock is blocked by application logic and database constraints
- The frontend never decides final order totals
- Secrets stay in backend environment variables
- `.env`, logs, database files, backups, and runtime artifacts are ignored by Git
- Cash on Delivery is the active payment method

## Operations

### Gmail SMTP

Admin email OTP uses Gmail SMTP only. Use a Gmail App Password; normal Gmail passwords are rejected by Google SMTP.

Required `backend/.env` values:

```env
SMTP_HOST=smtp.gmail.com
SMTP_PORT=465
SMTP_SECURE=true
SMTP_AUTH_REQUIRED=true
SMTP_USER=your-admin-gmail-address@gmail.com
SMTP_PASS=your-16-character-gmail-app-password
SMTP_FROM=your-admin-gmail-address@gmail.com
```

`SMTP_FROM` must match `SMTP_USER`.

Verify Gmail SMTP after editing `.env`:

```bash
npm run verify:gmail-smtp
```

The command sends one real test email to `SMTP_TEST_TO` if set, otherwise to `ADMIN_EMAIL`.

### Preflight

Run:

```bash
npm run preflight
```

This prints the current backend runtime mode and any production warnings.

### Development Restart Stability

Backend development uses `backend/nodemon.json` to ignore runtime folders such as `backend/logs`, `backend/data`, `backend/uploads`, and `backend/backups`. This prevents log writes, database files, uploads, and backups from causing restart loops.

Optional local port cleanup:

```bash
npm --workspace backend run free-ports
```

This terminates processes listening on the configured backend port and the next two fallback ports. Use it only for local development.

### Readiness

Use:

```bash
curl http://localhost:5000/api/ready
```

This endpoint verifies database readiness and returns `503` if the process is up but not actually ready for traffic.

### Backup

Run:

```bash
npm run backup
```

SQLite backups are copied into `backend/backups`.
PostgreSQL backups use `pg_dump` when `DB_CLIENT=postgres`.
Old backups are pruned automatically using:

- `BACKUP_RETENTION_COUNT`
- `BACKUP_RETENTION_DAYS`

### Restore

Run:

```bash
npm --workspace backend run restore -- --input backend/backups/<file>
```

### Windows daily backup scheduling

This repo now includes:

- `ops/windows/run-backup.ps1`
- `ops/windows/register-daily-backup.ps1`
- `ops/linux/run-backup.sh`
- `ops/linux/crontab.example`

To register a daily backup task at 02:30 on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\ops\windows\register-daily-backup.ps1
```

To choose a different time:

```powershell
powershell -ExecutionPolicy Bypass -File .\ops\windows\register-daily-backup.ps1 -Time 03:15
```

For Linux cron-based hosts, start from:

- `ops/linux/run-backup.sh`
- `ops/linux/crontab.example`

## Deployment Notes

- Frontend can deploy to Vercel or Netlify
- Backend can deploy to a VPS, Render, Railway, Fly.io, or AWS
- For uploaded images in production, set `PUBLIC_SERVER_URL` to the real backend URL
- For higher traffic, prefer PostgreSQL over SQLite
- Store admin credentials and signing secrets only in environment variables or a managed secret store
- Set strong unique values for `JWT_SECRET` and `TOKEN_HASH_SECRET`
- Configure SMTP before production so email OTP delivery works reliably

## Verified In This Workspace

- `npm run seed`
- `npm run preflight`
- `npm run backup`
- restore from backup into a test SQLite file
- backend build
- frontend production build
- Gmail SMTP verifier script for real App Password delivery
- live smoke test for:
  - health endpoint
  - protected admin access
  - admin login
  - expired token rejection
  - duplicate order detection
  - server-side order total recalculation
  - oversell protection
  - order rate limiting

PostgreSQL verification script is included and ready, but it could not complete live in this workspace because no PostgreSQL server was running on `localhost:5432`.
#   S a 3 a t i d z  
 