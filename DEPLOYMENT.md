# HostAfrica cPanel Deployment Guide — LoanAward Verify (MySQL)

This production copy is configured for **HostAfrica cPanel shared hosting** using:
- **MySQL** (via Prisma `mysql` provider)
- **cPanel Setup Node.js App** (for `api/`, starting via `api/app.js`)
- **Apache Static Subdomain + `.htaccess`** (for `client/dist/`)

---

## 1. Create MySQL Database & User in cPanel
1. Log in to **HostAfrica cPanel → MySQL® Databases**.
2. Create a database (e.g., `cpaneluser_loanaward`).
3. Create a database user with a strong password (avoid `@`, `#`, `:`, `/` in the password, or URL-encode them).
4. Under **Add User to Database**, add that user to your database and grant **ALL PRIVILEGES**.
5. Your connection string will be:
   ```text
   mysql://cpaneluser_dbuser:YOUR_PASSWORD@localhost:3306/cpaneluser_loanaward
   ```

---

## 2. Create Subdomains in cPanel
1. Go to **cPanel → Domains** and create two subdomains:
   - Frontend: e.g., `loanaward.yourdomain.com` (Document Root: `/home/cpaneluser/loanaward.yourdomain.com`)
   - Backend API: e.g., `api-loanaward.yourdomain.com`
2. Ensure **AutoSSL / Let's Encrypt** is active on both subdomains so both load over `https://`.

---

## 3. Deploy the Backend API (`api/`) on cPanel Node.js App
1. Upload the `api/` folder contents to a directory outside `public_html`, e.g., `/home/cpaneluser/loan-award-api` (exclude `node_modules/` when uploading).
2. In `/home/cpaneluser/loan-award-api`, create `.env` (or add these variables directly in the Node.js App UI):
   ```env
   DATABASE_URL="mysql://cpaneluser_dbuser:YOUR_PASSWORD@localhost:3306/cpaneluser_loanaward"
   JWT_SECRET="replace-with-a-random-32-plus-character-secret"
   CORS_ORIGIN="https://loanaward.yourdomain.com"
   UPLOAD_DIR="./uploads"
   ```
3. Open **cPanel → Setup Node.js App → Create Application**:
   - **Node.js version:** `20.x` (or `18.x`)
   - **Application mode:** `Development` initially (switch to `Production` after building)
   - **Application root:** `loan-award-api`
   - **Application URL:** `api-loanaward.yourdomain.com`
   - **Application startup file:** `app.js`
4. Click **Create**, then click **Run NPM Install** (or open **cPanel → Terminal** and activate the Node virtual environment shown at the top of the Setup Node.js App page).
5. In the Node.js virtual environment (via cPanel Terminal or SSH):
   ```bash
   cd ~/loan-award-api
   npx prisma generate
   npx prisma migrate deploy
   npx prisma db seed
   npm run build
   ```
   *(If `npx prisma migrate deploy` complains about an existing empty schema, run `npx prisma db push` instead.)*
6. Switch **Application mode** to `Production`, click **Save** and **Restart**, then open `https://api-loanaward.yourdomain.com/health` — it should return `{"status":"ok",...}`.

> **Tip if `npm install` or `npm run build` hits shared-hosting RAM limits:** Build locally on Linux (`cd api && npm install && npx prisma generate && npm run build`) and upload `api/dist/` + `api/node_modules/` (or run `npm run build` locally and only `npm install --omit=dev` + `npx prisma generate` on cPanel).

---

## 4. Build & Upload the Frontend (`client/`)
1. On your computer, build `client/` pointing to your API subdomain:
   ```bash
   cd client
   npm install
   VITE_API_URL=https://api-loanaward.yourdomain.com npm run build
   ```
2. Open **cPanel → File Manager**, click **Settings** (top-right) and enable **Show Hidden Files (dotfiles)** so `.htaccess` is visible.
3. Upload everything inside `client/dist/` (including `.htaccess` from `client/public/.htaccess`) into `/home/cpaneluser/loanaward.yourdomain.com/`.

---

## 5. Verify End-to-End
1. Visit `https://loanaward.yourdomain.com`.
2. Log in with the seeded Super Admin (`superadmin@loanaward.dev` / `password123`) and change passwords or create new staff accounts.
3. Test uploading a sample Loan Award Letter and running Clerk → Validator → 3rd Validator.
