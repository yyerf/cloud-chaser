# Fix Login Server Error

## The Error
"Server error. Please try again later" when trying to login

This means the backend is returning a 500 error.

## Possible Causes

1. Database migration created issues
2. Backend configuration problem
3. Laravel application error

## Debugging Steps

### Step 1: Check Laravel Logs on VPS

```bash
# SSH to VPS
ssh diapana-api@vmi2785395

# Navigate to project
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Check the latest errors
tail -50 storage/logs/laravel.log
```

### Step 2: Check If Backend is Working

```bash
# Test the basic API endpoint
curl https://api.diapana.dev/api/test

# Expected response:
# {"message":"Backend is working!","timestamp":"..."}
```

### Step 3: Test Login Endpoint Directly

```bash
curl -X POST https://api.diapana.dev/api/auth/login \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"email":"geff@example.com","password":"password"}' \
  -v
```

Look for the response status code:
- 200 = Success (login working)
- 422 = Validation error (wrong credentials)
- 500 = Server error (backend issue)

### Step 4: Common Fixes

#### Fix 1: Wrong Database in .env

The migration might have caused issues. Check if backend is using MySQL or SQLite:

```bash
# On VPS
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Check database configuration
cat .env | grep DB_
```

**Expected for MySQL (production):**
```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=your_database
DB_USERNAME=your_username
DB_PASSWORD=your_password
```

**If it shows SQLite:**
```
DB_CONNECTION=sqlite
```

**Fix:** Change to MySQL if you have a MySQL database set up:
```bash
nano .env
# Change DB_CONNECTION=sqlite to DB_CONNECTION=mysql
# Add MySQL credentials
```

#### Fix 2: Clear Everything and Restart

```bash
# On VPS backend directory
php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear

# If using PHP-FPM, restart it
sudo systemctl restart php8.2-fpm

# If using nginx, restart it
sudo systemctl restart nginx
```

#### Fix 3: Check User Table Exists

```bash
# On VPS
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Run migrations again
php artisan migrate --force

# Check if users table exists
php artisan tinker
>>> \DB::table('users')->count();
# Should return a number, not an error
```

### Step 5: Create Test User (if needed)

```bash
# On VPS
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

php artisan tinker

# Create a test user
>>> $user = new App\Models\User;
>>> $user->name = 'Test User';
>>> $user->email = 'geff@example.com';
>>> $user->password = bcrypt('password');
>>> $user->save();
>>> exit
```

## Quick Diagnostic Script

Run this on VPS to check everything:

```bash
#!/bin/bash
echo "🔍 Checking Backend Status..."
echo ""

echo "1. Database Connection:"
cat .env | grep DB_CONNECTION

echo ""
echo "2. Testing API:"
curl -s https://api.diapana.dev/api/test | head -c 100

echo ""
echo "3. Checking Laravel Logs (last 10 lines):"
tail -10 storage/logs/laravel.log

echo ""
echo "4. Checking if users table exists:"
php artisan tinker --execute="echo \DB::table('users')->count() . ' users in database';"

echo ""
echo "✅ Diagnostic complete!"
```

Save this as `check_backend.sh` and run:
```bash
chmod +x check_backend.sh
./check_backend.sh
```

## Most Likely Issue

Based on the timing (right after migration), the issue is probably:

1. **Wrong database configuration** - Backend using SQLite but login needs MySQL
2. **Users table not migrated** - Need to run migrations
3. **PHP-FPM needs restart** - Cached old configuration

## Quick Fix to Try First

```bash
# On VPS backend directory
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend

# Clear all caches
php artisan config:clear
php artisan cache:clear
php artisan route:clear

# Restart PHP-FPM
sudo systemctl restart php8.2-fpm

# Test the backend
curl https://api.diapana.dev/api/test
```

---

**Please run the diagnostic commands and share the output, especially:**
1. Laravel log errors
2. Database connection type
3. Result of testing the API endpoint

This will help me pinpoint the exact issue! 🔍
