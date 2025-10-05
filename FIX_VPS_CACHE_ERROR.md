# Fix VPS Cache Error - SQLite Database Missing

## The Error
```
Database file at path [/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/backend/database/database.sqlite] does not exist.
```

## Quick Fix: Run These Commands on VPS

```bash
# You're already in the backend directory, so:

# 1. Create the SQLite database file
touch database/database.sqlite

# 2. Set proper permissions
chmod 664 database/database.sqlite
chmod 775 database

# 3. Run migrations to create tables (including cache table)
php artisan migrate --force

# 4. Now clear the cache (should work now)
php artisan cache:clear

# 5. Clear route cache
php artisan route:clear

# 6. Clear config cache
php artisan config:clear

# 7. Verify routes exist
php artisan route:list | grep users
```

## Expected Output

After step 5, you should see:
```
GET|HEAD  api/users .................... UserController@index
```

## Test the API

```bash
# Test the users endpoint (replace YOUR_TOKEN with actual token)
curl -X GET https://api.diapana.dev/api/users \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Accept: application/json"
```

## All-in-One Command

Copy and paste this entire block:

```bash
# Fix database, run migrations, and clear caches
touch database/database.sqlite && \
chmod 664 database/database.sqlite && \
chmod 775 database && \
php artisan migrate --force && \
php artisan config:clear && \
php artisan route:clear && \
php artisan cache:clear && \
echo "✅ All caches cleared successfully!" && \
echo "📋 Checking routes:" && \
php artisan route:list | grep users
```

---

**After running these commands, your /users route should be available!** 🎉

Then test in your Flutter app by adding participants again.
