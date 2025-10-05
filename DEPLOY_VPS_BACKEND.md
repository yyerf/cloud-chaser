# Deploy Backend Changes to VPS

## The Issue
The error "The route api/users could not be found" means your VPS doesn't have the latest backend code.

## Solution: Update VPS Backend

### Step 1: SSH to VPS
```bash
ssh diapana-api@vmi2785395
```

### Step 2: Navigate to Project
```bash
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge
```

### Step 3: Pull Latest Code
```bash
git pull origin main
```

### Step 4: Update Composer Dependencies (if needed)
```bash
composer install --no-dev --optimize-autoloader
```

### Step 5: Clear Laravel Cache

**First, create the SQLite database file if it doesn't exist:**
```bash
# Create database file
touch database/database.sqlite

# Set permissions
chmod 664 database/database.sqlite
chmod 775 database

# Run migrations to create cache table
php artisan migrate --force
```

**Then clear the caches:**
```bash
php artisan config:clear
php artisan route:clear
php artisan cache:clear
```

**All-in-one command:**
```bash
touch database/database.sqlite && chmod 664 database/database.sqlite && chmod 775 database && php artisan migrate --force && php artisan config:clear && php artisan route:clear && php artisan cache:clear
```

### Step 6: Verify Routes Exist
```bash
php artisan route:list | grep users
```

You should see:
```
GET|HEAD  api/users .................... UserController@index
```

### Step 7: Test the Endpoint
```bash
# Replace YOUR_TOKEN with your actual auth token
curl -X GET https://api.diapana.dev/api/users \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Accept: application/json"
```

Expected response:
```json
{
  "data": [
    {"id": 2, "name": "User 2", "email": "user2@example.com"},
    {"id": 3, "name": "User 3", "email": "user3@example.com"}
  ]
}
```

## Alternative: If Git Pull Fails

If you get git conflicts or issues, you can manually update the files:

### Option A: Force Pull (Careful!)
```bash
git fetch origin
git reset --hard origin/main
```

### Option B: Manual File Update
```bash
# Backup current files
cp routes/api.php routes/api.php.backup
cp app/Http/Controllers/UserController.php app/Http/Controllers/UserController.php.backup

# Then manually edit the files or copy from your local machine
```

## What Files Need to Be Updated on VPS

1. **`routes/api.php`** - Must have:
   ```php
   Route::get('/users', [UserController::class, 'index']);
   ```

2. **`app/Http/Controllers/UserController.php`** - Must exist with `index()` method

3. **`backend/storage/app/scripts/predict.py`** - Updated ML prediction script (from our earlier work)

## Quick Check: Does Route Exist?

```bash
# On VPS
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge

# Check if UserController exists
ls -la app/Http/Controllers/UserController.php

# Check if route is registered
grep "Route::get('/users'" routes/api.php

# List all API routes
php artisan route:list | grep api/users
```

## After Deployment

Test in your Flutter app:
1. Restart the app
2. Try to add participants again
3. It should now load the users list successfully!

---

**Do you want me to help you create a deployment script to automate this?**
