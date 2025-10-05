# URGENT: Fix VPS Database Configuration

## The Problem

We just ran `php artisan migrate --force` which created SQLite database tables, but your VPS production environment should be using **MySQL**, not SQLite.

This is causing the login error: "Server error. Please try again later"

## Solution: Switch Back to MySQL

### Step 1: Check Current Database Configuration

```bash
# On VPS
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Check what database is configured
cat .env | grep -E "DB_CONNECTION|DB_DATABASE"
```

### Step 2: Update .env to Use MySQL

```bash
# Edit the .env file
nano .env
```

**Find and change these lines:**

```env
# CHANGE FROM:
DB_CONNECTION=sqlite

# CHANGE TO:
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=diapana_db
DB_USERNAME=diapana_user
DB_PASSWORD=your_mysql_password
```

**Note:** Replace `diapana_db`, `diapana_user`, and `your_mysql_password` with your actual MySQL credentials.

If you don't know your MySQL credentials, check your CloudPanel database settings.

### Step 3: Clear Config Cache

```bash
php artisan config:clear
php artisan cache:clear
```

### Step 4: Run Migrations on MySQL

```bash
php artisan migrate --force
```

This will create all the necessary tables in your MySQL database.

### Step 5: Restart Services

```bash
sudo systemctl restart php8.2-fpm
sudo systemctl restart nginx
```

### Step 6: Test Login

Try logging in to your Flutter app again.

---

## Alternative: If You Don't Have MySQL Set Up

If you don't have MySQL configured and want to use SQLite for now:

### Option A: Keep SQLite (Quick Fix)

```bash
# On VPS backend directory
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Ensure .env uses SQLite
echo "DB_CONNECTION=sqlite" >> .env

# Make sure database file exists with proper permissions
touch database/database.sqlite
chmod 664 database/database.sqlite

# Run migrations
php artisan migrate:fresh --force --seed

# Clear caches
php artisan config:clear
php artisan cache:clear
php artisan route:clear

# Restart PHP
sudo systemctl restart php8.2-fpm
```

**Then you need to create a user:**

```bash
php artisan tinker

# In tinker:
$user = new App\Models\User;
$user->name = 'Test User';
$user->email = 'geff@example.com';
$user->password = bcrypt('password');
$user->save();
exit
```

### Option B: Use MySQL (Recommended for Production)

Contact your VPS provider or check CloudPanel to get your MySQL database credentials, then follow Step 2 above.

---

## How to Find MySQL Credentials

### If using CloudPanel:

1. Login to CloudPanel: `https://your-vps-ip:8443`
2. Go to "Databases"
3. Look for your database (might be called `diapana_db` or similar)
4. Click to view credentials

### If configured manually:

Check these locations:
```bash
# CloudPanel config
cat /home/diapana-api/htdocs/api.diapana.dev/.clpctl/config.yml

# Or check if there's a backup .env
cat /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend/.env.backup
```

---

## Quick Diagnostic

Run this to see what's wrong:

```bash
# On VPS backend directory
echo "Current DB Connection:"
cat .env | grep DB_CONNECTION

echo ""
echo "Testing API:"
curl -s https://api.diapana.dev/api/test

echo ""
echo "Last 20 lines of Laravel log:"
tail -20 storage/logs/laravel.log
```

---

## Most Likely Fix (90% of cases)

**You probably have MySQL set up but the .env is pointing to SQLite.**

1. Edit `.env`
2. Change `DB_CONNECTION=sqlite` to `DB_CONNECTION=mysql`
3. Add your MySQL credentials
4. Run `php artisan config:clear`
5. Run `php artisan migrate --force`
6. Restart PHP-FPM
7. Test login

---

**Please share:**
1. Output of `cat .env | grep DB_`
2. Whether you have MySQL credentials
3. Last lines of `storage/logs/laravel.log`

This will tell us exactly what needs to be fixed! 🔧
