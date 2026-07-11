# Linux Mint Installation Runbook

This is the step-by-step deployment guide for moving Phil's Realty migration set onto a standard Linux Mint machine.

## 0. What You Are Installing

The migration has three pieces:

1. React front end  
   Browser app built from `react-migration`.

2. Web API back end  
   New service layer that replaces the old ASP.NET Web Forms code-behind and SQL Server stored procedure calls.

3. Progress OpenEdge database  
   Target database that receives the existing Realty data exported from SQL Server.

The old SQL Server stored procedures should not be copied as stored procedures into Progress. Their behavior should become standard web API service methods.

## 1. Files Already Prepared

Important project files:

- `database/schema-summary.md`: SQL Server schema summary
- `database/schema-export/07-object-definitions.sql`: old stored procedure definitions
- `database/progress-openedge-ddl.sql`: first-pass Progress SQL DDL draft
- `database/progress-import-manifest.md`: table import order and row counts
- `database/data-export/*.csv`: exported Realty data, local/private only
- `docs/api-contract.md`: React-to-API route map
- `docs/progress-openedge-migration.md`: Progress migration notes

Private files not to push publicly:

- `database-intake/`
- `*.mdf`
- `*.ldf`
- `database/data-export/`

## 2. Prepare Linux Mint

Open Terminal on Linux Mint.

```bash
sudo apt update
sudo apt upgrade -y
sudo apt install -y git curl ca-certificates build-essential nginx unzip
```

Install Node.js 20 LTS:

```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
node --version
npm --version
```

Install .NET SDK for the API:

```bash
sudo apt install -y dotnet-sdk-8.0
dotnet --info
```

If Linux Mint cannot find `dotnet-sdk-8.0`, install it using Microsoft's Ubuntu package feed that matches your Mint base version.

## 3. Pull The Git Repository

Choose an install folder:

```bash
mkdir -p ~/apps
cd ~/apps
```

Clone the repository:

```bash
git clone <YOUR_GITHUB_REPO_URL> realty
cd realty/react-migration
```

If the repo already exists:

```bash
cd ~/apps/realty
git pull
cd react-migration
```

## 4. Restore Private Migration Data

The CSV data export is intentionally ignored by Git. Copy it separately from the Windows migration machine to:

```text
~/apps/realty/react-migration/database/data-export/
```

Verify:

```bash
ls -lh database/data-export
cat database/data-export/manifest.csv
```

Expected total table rows:

- `Tenant`: 117
- `Location`: 12
- `Contract`: 402
- `RentPayment`: 3,534
- `Transaction`: 3,670
- `Note`: 7,843

## 5. Install Progress OpenEdge

Progress OpenEdge is commercial software, so install it using your licensed Progress installer and documentation.

Typical target:

```text
/usr/dlc
```

After installation, set environment variables. Add this to `~/.bashrc` if your installer does not do it:

```bash
export DLC=/usr/dlc
export PATH="$DLC/bin:$PATH"
```

Reload:

```bash
source ~/.bashrc
```

Check tools:

```bash
which proenv || true
which proserve || true
which sqlexp || true
```

## 6. Create The Progress Database

Create a secure database folder:

```bash
sudo mkdir -p /var/lib/realty-progress
sudo chown "$USER":"$USER" /var/lib/realty-progress
cd /var/lib/realty-progress
```

Create a new OpenEdge database. Exact command can vary by OpenEdge version and install profile:

```bash
prodb realty empty
```

Start the database server on a known port:

```bash
proserve realty -S 2500 -H localhost
```

Confirm it is running:

```bash
ps aux | grep realty
```

## 7. Create Schema In Progress

Copy the generated DDL to the Linux box if it is not already there:

```bash
cp ~/apps/realty/react-migration/database/progress-openedge-ddl.sql /tmp/realty-progress-ddl.sql
```

Open Progress SQL Explorer:

```bash
sqlexp -db realty -S 2500 -H localhost
```

Then run the DDL from `/tmp/realty-progress-ddl.sql`.

Important review points before production import:

- `User` and `Transaction` are quoted because they can be reserved words.
- SQL Server `bit` was mapped to `SMALLINT`; confirm whether you prefer a Progress logical/boolean equivalent.
- SQL Server identity columns are marked with comments; create Progress sequences or identity strategy before live writes.
- There are no foreign keys in the source database, so do not invent constraints until after the app behavior is verified.

## 8. Import Existing Data

Use `database/progress-import-manifest.md` for table order.

Recommended order:

1. Lookup tables: `Role`, `LocationStatus`, `ContractStatus`, `PaymentMethod`, `PaymentInterval`, `TransactionType`, `Parameter`
2. Menu/admin tables: `HMenuItems`, `VMenuItems`, `Directive`, `ManifestCategory`, `ManifestVersion`, `Manifest`
3. Core data: `Location`, `Tenant`, `User`
4. Financial data: `Contract`, `RentPayment`, `Transaction`
5. Supporting data: `Note`, `File`, `RentReceiptBuffer`, `AddressBuffer`

The CSV files are in:

```text
~/apps/realty/react-migration/database/data-export/
```

Use your Progress import tool, SQL Explorer import workflow, or a small API/import utility using the Progress OpenEdge driver.

After import, validate row counts against:

```bash
cat ~/apps/realty/react-migration/database/data-export/manifest.csv
```

## 9. Build The Web API

Recommended standard: ASP.NET Core Web API.

Suggested Linux folder:

```text
~/apps/realty/api/
```

Create the API project if it does not exist yet:

```bash
cd ~/apps/realty
dotnet new webapi -n Realty.Api
```

Recommended API layers:

```text
Realty.Api/
  Controllers/
  Services/
  Repositories/
  Models/
  Dtos/
```

API responsibilities:

- Controllers expose HTTP endpoints.
- Services replace the SQL Server stored procedure behavior.
- Repositories query Progress.
- DTOs return stable JSON to React.

Route map:

```text
POST /api/auth/login
POST /api/auth/password
GET  /api/me/navigation
GET  /api/locations
POST /api/locations
GET  /api/tenants
POST /api/tenants
GET  /api/contracts
POST /api/contracts
GET  /api/contracts/{id}/payments
POST /api/rent-collection/post
GET  /api/receipts/{id}
GET  /api/users
POST /api/users
GET  /api/lookups/{name}
```

Use these source files while implementing services:

- `database/schema-export/07-object-definitions.sql`
- `database/schema-export/05-programmable-objects.csv`
- `docs/api-contract.md`

Example service mappings:

| Old SQL Server procedure | New API method |
| --- | --- |
| `Login`, `UpdateLastLogin` | `AuthService.LoginAsync` |
| `InsertUpdateLocation` | `LocationService.SaveAsync` |
| `InsertUpdateTenant` | `TenantService.SaveAsync` |
| `InsertContract`, `InsertRentPayment`, `PostDepositToTransaction` | `ContractService.CreateAsync` |
| `PostRentPaymentToTransaction` | `RentCollectionService.PostAsync` |

## 10. Configure API Environment

Create an API environment file or systemd environment values:

```bash
cat > ~/apps/realty/api.env <<'EOF'
ASPNETCORE_ENVIRONMENT=Production
PROGRESS_HOST=localhost
PROGRESS_PORT=2500
PROGRESS_DATABASE=realty
PROGRESS_USER=<progress-user>
PROGRESS_PASSWORD=<progress-password>
JWT_SECRET=<long-random-secret>
UPLOAD_ROOT=/var/lib/realty/uploads
EOF
```

Create upload folder:

```bash
sudo mkdir -p /var/lib/realty/uploads
sudo chown -R "$USER":"$USER" /var/lib/realty
```

## 11. Run API Locally

```bash
cd ~/apps/realty/Realty.Api
dotnet restore
dotnet run --urls http://localhost:5000
```

Test:

```bash
curl http://localhost:5000/api/locations
```

## 12. Build React Front End

Create React environment file:

```bash
cd ~/apps/realty/react-migration
cat > .env.production <<'EOF'
VITE_API_BASE_URL=/api
EOF
```

Install and build:

```bash
npm install
npm run build
```

The built site is:

```text
~/apps/realty/react-migration/dist/
```

## 13. Serve React With Nginx

Copy the build:

```bash
sudo mkdir -p /var/www/realty
sudo rsync -a --delete dist/ /var/www/realty/
```

Create Nginx config:

```bash
sudo tee /etc/nginx/sites-available/realty <<'EOF'
server {
    listen 80;
    server_name _;

    root /var/www/realty;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://127.0.0.1:5000/api/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF
```

Enable:

```bash
sudo ln -sf /etc/nginx/sites-available/realty /etc/nginx/sites-enabled/realty
sudo nginx -t
sudo systemctl reload nginx
```

Open:

```text
http://<linux-mint-machine-ip>/
```

## 14. Run API As A Service

Publish:

```bash
cd ~/apps/realty/Realty.Api
dotnet publish -c Release -o /var/www/realty-api
```

Create systemd service:

```bash
sudo tee /etc/systemd/system/realty-api.service <<'EOF'
[Unit]
Description=Realty Migration API
After=network.target

[Service]
WorkingDirectory=/var/www/realty-api
ExecStart=/usr/bin/dotnet /var/www/realty-api/Realty.Api.dll
Restart=always
RestartSec=10
EnvironmentFile=/home/YOUR_LINUX_USER/apps/realty/api.env
Environment=ASPNETCORE_URLS=http://127.0.0.1:5000

[Install]
WantedBy=multi-user.target
EOF
```

Replace `YOUR_LINUX_USER`.

Enable:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now realty-api
sudo systemctl status realty-api
```

## 15. Validation Checklist

Database:

```text
Progress database starts on port 2500.
All tables exist.
CSV row counts match progress-import-manifest.md.
```

API:

```bash
curl http://localhost:5000/api/locations
curl http://localhost:5000/api/tenants
curl http://localhost:5000/api/contracts
```

React:

```text
Login page loads.
Dashboard loads.
Locations, tenants, contracts, rent collection, users, and admin sections load.
Browser network tab shows /api calls.
```

Business checks:

```text
Existing users can log in with legacy hash compatibility.
Location count is 12.
Tenant count is 117.
Contract count is 402.
RentPayment count is 3,534.
Transaction count is 3,670.
Note count is 7,843.
```

## 16. Important Warnings

- Do not commit `database/data-export`; it contains private data.
- Do not expose Progress directly to the browser.
- Do not keep SHA1 password hashing for new passwords.
- Do not add foreign keys until the migrated API behavior matches the old system.
- Keep the original MDF/LDF and CSV export as migration evidence until final sign-off.
