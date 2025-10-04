# 🔧 Fix Database Password Error

## ❌ Problem
```
Access denied for user 'cloudchaser_user'@'localhost' (using password: YES)
```

**Root Cause:** The password in your `.env` file doesn't match the actual MySQL user password.

---

## ✅ Solution: Reset Database Password

### Step 1: SSH into VPS

```bash
ssh root@62.72.46.140
```

---

### Step 2: Check Current .env Database Config

```bash
cd /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge
cat .env | grep DB_
```

**You should see:**
```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=cloudchaser_db
DB_USERNAME=cloudchaser_user
DB_PASSWORD=rQ3fEuhnXHcWbWRmqKv9
```

---

### Step 3: Reset MySQL User Password

**Option A: Reset to Match .env Password** (Recommended)

```bash
# Login to MySQL as root
mysql -u root -p
# Enter your MySQL root password when prompted
```

**Then in MySQL console:**
```sql
-- Reset the password to match .env
ALTER USER 'cloudchaser_user'@'localhost' IDENTIFIED BY 'rQ3fEuhnXHcWbWRmqKv9';
FLUSH PRIVILEGES;

-- Verify it worked
SELECT user, host FROM mysql.user WHERE user = 'cloudchaser_user';

-- Exit MySQL
EXIT;
```

---

**Option B: Generate New Password via CloudPanel** (If Option A fails)

1. **Login to CloudPanel:** https://62.72.46.140:8443
2. **Go to:** Databases → cloudchaser_db
3. **Click:** Users tab
4. **Find:** cloudchaser_user
5. **Click:** Reset Password button
6. **Copy the new password**
7. **Update .env file** (see Step 4)

---

### Step 4: Update .env with Correct Password (If using Option B)

```bash
cd /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge

# Edit .env file
nano .env
```

**Update this line with your new password:**
```
DB_PASSWORD=YOUR_NEW_PASSWORD_HERE
```

**Save:** Press `Ctrl+X`, then `Y`, then `Enter`

---

### Step 5: Clear Laravel Cache

```bash
cd /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge

php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear
```

---

### Step 6: Test Database Connection

```bash
# Test MySQL connection directly
mysql -u cloudchaser_user -p cloudchaser_db
# Enter password: rQ3fEuhnXHcWbWRmqKv9 (or your new password)
```

**If successful, you'll see:**
```
MySQL [(cloudchaser_db)]>
```

**Type:** `EXIT;` to exit MySQL

---

### Step 7: Test API Endpoint Again

```bash
# Test registration endpoint
curl -X POST https://api.diapana.dev/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test2@example.com",
    "password": "password123",
    "password_confirmation": "password123",
    "role": "organizer"
  }'
```

**Expected Response:**
```json
{
  "token": "1|xxxxx...",
  "user": {
    "uuid": "...",
    "name": "Test User",
    "email": "test2@example.com"
  }
}
```

✅ **If you see this, the database is now working!**

---

## 🔍 Alternative: Check CloudPanel Database Settings

**If you're not sure of the password:**

1. **Login to CloudPanel:** https://62.72.46.140:8443
2. **Go to:** Databases
3. **Find:** cloudchaser_db
4. **Click:** Show Details
5. **You'll see:**
   - Database Name: `cloudchaser_db`
   - User: `cloudchaser_user`
   - **Click "Show Password"** to reveal current password
6. **Copy this password** and use it in .env

---

## 🐛 Troubleshooting

### Error: "Access denied for user 'root'@'localhost'"

**You need the MySQL root password. Find it in CloudPanel:**

```bash
# If you forgot root password, reset it via CloudPanel
# CloudPanel → Settings → Database → MySQL Root Password → Reset
```

---

### Error: "Database 'cloudchaser_db' doesn't exist"

**Create the database via CloudPanel:**

1. CloudPanel → Databases
2. Click "Add Database"
3. Name: `cloudchaser_db`
4. User: `cloudchaser_user`
5. Password: Generate or use `rQ3fEuhnXHcWbWRmqKv9`
6. Click Create

**Then run migrations:**
```bash
cd /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge
php artisan migrate
```

---

### Error: Still getting 500 after password fix

**Check logs again:**
```bash
tail -n 50 storage/logs/laravel.log
```

**Common fixes:**
```bash
# Ensure correct permissions
chown -R diapana-api:diapana-api /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge
chmod -R 755 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge
chmod -R 775 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage
chmod -R 775 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/bootstrap/cache
```

---

## ✅ Success Checklist

- [ ] MySQL user password reset to match .env
- [ ] Can login to MySQL with: `mysql -u cloudchaser_user -p cloudchaser_db`
- [ ] Laravel cache cleared
- [ ] API returns JSON response (not 500 error)
- [ ] Registration endpoint works
- [ ] Login endpoint works

---

## 🎯 Quick Fix Commands (All-in-One)

**Run these commands in order:**

```bash
# 1. SSH to VPS
ssh root@62.72.46.140

# 2. Go to project directory
cd /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge

# 3. Reset MySQL password
mysql -u root -p -e "ALTER USER 'cloudchaser_user'@'localhost' IDENTIFIED BY 'rQ3fEuhnXHcWbWRmqKv9'; FLUSH PRIVILEGES;"

# 4. Clear Laravel cache
php artisan config:clear
php artisan cache:clear

# 5. Test database connection
mysql -u cloudchaser_user -prQ3fEuhnXHcWbWRmqKv9 -e "SELECT 'Database connection successful!' AS status;"

# 6. Test API
curl -X POST https://api.diapana.dev/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test3@example.com","password":"password123","password_confirmation":"password123","role":"organizer"}'
```

---

**After running these commands, your API should work!** 🚀
