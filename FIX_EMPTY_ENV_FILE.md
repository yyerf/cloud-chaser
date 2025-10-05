# Fix Empty .env File on VPS

## The Problem
The `.env` file on VPS is empty, which is why the backend isn't working.

## Solution: Create .env File on VPS

### Step 1: Create .env File

On your VPS, run:

```bash
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Create .env file from this template
cat > .env << 'EOF'
APP_NAME="CloudChaser API"
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://api.diapana.dev

APP_LOCALE=en
APP_FALLBACK_LOCALE=en

BCRYPT_ROUNDS=12

LOG_CHANNEL=stack
LOG_LEVEL=error

# SQLite Database (Simple Setup)
DB_CONNECTION=sqlite

SESSION_DRIVER=database
SESSION_LIFETIME=120

BROADCAST_CONNECTION=log
FILESYSTEM_DISK=local
QUEUE_CONNECTION=database

CACHE_STORE=database

MAIL_MAILER=log

SANCTUM_STATEFUL_DOMAINS=localhost,127.0.0.1,api.diapana.dev
SESSION_DOMAIN=.diapana.dev
EOF
```

### Step 2: Generate Application Key

```bash
php artisan key:generate
```

This will add a secure APP_KEY to your .env file.

### Step 3: Set Up Database

```bash
# Create SQLite database
touch database/database.sqlite
chmod 664 database/database.sqlite
chmod 775 database

# Run migrations
php artisan migrate --force
```

### Step 4: Create Admin User

```bash
php artisan tinker
```

**In tinker, paste this:**
```php
$user = new App\Models\User;
$user->name = 'Admin User';
$user->email = 'geff@example.com';
$user->password = bcrypt('password');
$user->save();
echo "User created: " . $user->email;
exit
```

### Step 5: Clear Caches and Restart

```bash
# Clear all caches
php artisan config:clear
php artisan cache:clear
php artisan route:clear

# Restart PHP-FPM
sudo systemctl restart php8.2-fpm

# Test the API
curl https://api.diapana.dev/api/test
```

You should see:
```json
{"message":"Backend is working!","timestamp":"..."}
```

### Step 6: Test Login

Try logging in to your Flutter app with:
- **Email:** `geff@example.com`
- **Password:** `password`

---

## All-in-One Setup Script

Copy and paste this entire block on VPS:

```bash
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Create .env file
cat > .env << 'ENVEOF'
APP_NAME="CloudChaser API"
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://api.diapana.dev
APP_LOCALE=en
APP_FALLBACK_LOCALE=en
BCRYPT_ROUNDS=12
LOG_CHANNEL=stack
LOG_LEVEL=error
DB_CONNECTION=sqlite
SESSION_DRIVER=database
SESSION_LIFETIME=120
BROADCAST_CONNECTION=log
FILESYSTEM_DISK=local
QUEUE_CONNECTION=database
CACHE_STORE=database
MAIL_MAILER=log
SANCTUM_STATEFUL_DOMAINS=localhost,127.0.0.1,api.diapana.dev
SESSION_DOMAIN=.diapana.dev
ENVEOF

# Generate app key
php artisan key:generate

# Setup database
touch database/database.sqlite
chmod 664 database/database.sqlite
chmod 775 database

# Run migrations
php artisan migrate --force

# Clear caches
php artisan config:clear
php artisan cache:clear
php artisan route:clear

# Restart services
sudo systemctl restart php8.2-fpm

echo ""
echo "✅ Backend setup complete!"
echo ""
echo "Now create a user with:"
echo "php artisan tinker"
```

---

## After Running the Script

You need to create a user. Run:

```bash
php artisan tinker
```

Then paste:
```php
$user = new App\Models\User;
$user->name = 'Geff';
$user->email = 'geff@example.com';
$user->password = bcrypt('password');
$user->save();
echo "✅ User created! Email: " . $user->email . "\n";
exit
```

---

## Alternative: MySQL Setup (For Production)

If you want to use MySQL instead of SQLite:

1. **Get MySQL credentials from CloudPanel**
2. **Edit .env:**
   ```bash
   nano .env
   ```
3. **Change these lines:**
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=your_database_name
   DB_USERNAME=your_database_user
   DB_PASSWORD=your_database_password
   ```
4. **Run migrations:**
   ```bash
   php artisan config:clear
   php artisan migrate --force
   ```

---

**The all-in-one script should fix everything!** Run it and then create the user. 🚀
