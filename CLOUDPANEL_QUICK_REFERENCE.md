# 🌩️ CloudPanel Quick Reference for CloudChaser

**CloudPanel-Specific Commands and Configuration**

---

## ✅ Your Current Setup

Based on your domain `api.diapana.dev`, CloudPanel has created:
- **Site User:** `diapana-api`
- **Site Path:** `/home/diapana-api/htdocs/api.diapana.dev`
- **Nginx Config:** `/etc/nginx/sites-enabled/api.diapana.dev.conf`

---

## 📂 Correct Directory Structure

```
/home/diapana-api/
├── htdocs/
│   └── api.diapana.dev/          # Your site root
│       ├── public/                # Nginx document root (Laravel public folder)
│       ├── app/
│       ├── config/
│       ├── database/
│       ├── routes/
│       ├── storage/
│       ├── .env
│       ├── artisan
│       └── composer.json
```

---

## 🔧 Corrected Commands for Your Setup

### 1. Navigate to Your Site
```bash
cd /home/diapana-api/htdocs/api.diapana.dev
```

### 2. Set Correct Permissions
```bash
# Use YOUR site user (diapana-api), not cloudchaser
chown -R diapana-api:diapana-api /home/diapana-api/htdocs/api.diapana.dev

# Set proper permissions for Laravel
chmod -R 775 storage bootstrap/cache
```

### 3. Clone Repository (if starting fresh)
```bash
cd /home/diapana-api/htdocs/api.diapana.dev

# Remove default files
rm -rf *

# Clone repository
git clone https://github.com/LemuelAbellana/NASASpaceAppsChallenge.git temp
mv temp/backend/* .
mv temp/backend/.* . 2>/dev/null || true
rm -rf temp
```

### 4. Install Dependencies
```bash
cd /home/diapana-api/htdocs/api.diapana.dev

# Install Composer dependencies
composer install --optimize-autoloader --no-dev

# Install Node dependencies
npm install

# Build assets
npm run build
```

### 5. Configure Environment
```bash
# Copy .env file
cp .env.example .env

# Edit .env
nano .env
```

**Update these values in .env:**
```bash
APP_NAME="CloudChaser"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://api.diapana.dev

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=cloudchaser_db      # Created in CloudPanel
DB_USERNAME=cloudchaser_user    # Created in CloudPanel
DB_PASSWORD=YOUR_DB_PASSWORD    # From CloudPanel

GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
WEATHER_API_KEY=YOUR_WEATHER_API_KEY
```

### 6. Generate Application Key
```bash
php artisan key:generate
```

### 7. Update Nginx Configuration

**Option A: Via CloudPanel Dashboard**
1. Login to CloudPanel: `https://YOUR_VPS_IP:8443`
2. Go to **Sites** → Click your site (`api.diapana.dev`)
3. Click **Vhost** tab
4. Find the line with `root`
5. Change from:
   ```nginx
   root /home/diapana-api/htdocs/api.diapana.dev;
   ```
   To:
   ```nginx
   root /home/diapana-api/htdocs/api.diapana.dev/public;
   ```
6. Click **Save**

**Option B: Via SSH (Manual Edit)**
```bash
# Find your Nginx config
sudo nano /etc/nginx/sites-enabled/api.diapana.dev.conf

# Change root directive to point to /public folder
# Find line:
root /home/diapana-api/htdocs/api.diapana.dev;

# Change to:
root /home/diapana-api/htdocs/api.diapana.dev/public;

# Save and test
sudo nginx -t

# Reload Nginx
sudo systemctl reload nginx
```

### 8. Create Database in CloudPanel
1. Login to CloudPanel
2. Go to **Databases** → **Add Database**
3. Fill in:
   - Database Name: `cloudchaser_db`
   - Database User: `cloudchaser_user`
   - Password: (generate strong password)
4. Click **Add Database**
5. **Important:** Copy the password and update your `.env` file

### 9. Run Migrations
```bash
cd /home/diapana-api/htdocs/api.diapana.dev

# Run migrations
php artisan migrate --force

# Cache configuration
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### 10. Setup SSL Certificate in CloudPanel
1. Login to CloudPanel
2. Go to **Sites** → Click your site
3. Click **SSL/TLS** tab
4. Click **New Let's Encrypt Certificate**
5. Domain: `api.diapana.dev`
6. Click **Create and Install**
7. Wait for certificate to be issued (1-2 minutes)

### 11. Setup Queue Workers (Manual - CloudPanel doesn't do this)

**Create Supervisor Configuration:**
```bash
sudo nano /etc/supervisor/conf.d/cloudchaser-worker.conf
```

**Paste this configuration (update paths for your user):**
```ini
[program:cloudchaser-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /home/diapana-api/htdocs/api.diapana.dev/artisan queue:work database --sleep=3 --tries=3 --max-time=3600
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=diapana-api
numprocs=2
redirect_stderr=true
stdout_logfile=/home/diapana-api/htdocs/api.diapana.dev/storage/logs/worker.log
stopwaitsecs=3600
```

**Start the workers:**
```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start cloudchaser-worker:*

# Check status
sudo supervisorctl status
```

### 12. Setup Laravel Scheduler

**Add to crontab:**
```bash
# Edit crontab for your site user
sudo crontab -e -u diapana-api

# Add this line:
* * * * * cd /home/diapana-api/htdocs/api.diapana.dev && php artisan schedule:run >> /dev/null 2>&1
```

---

## 🧪 Testing Your Deployment

### 1. Test API Endpoint
```bash
curl https://api.diapana.dev/api/test
```

**Expected response:**
```json
{"message":"Backend is working!","timestamp":"2025-10-05T..."}
```

### 2. Test User Registration
```bash
curl -X POST https://api.diapana.dev/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123",
    "password_confirmation": "password123"
  }'
```

### 3. Check SSL Certificate
```bash
# Visit in browser
https://api.diapana.dev

# Should show green lock icon
```

### 4. Check Logs
```bash
# Laravel logs
tail -f /home/diapana-api/htdocs/api.diapana.dev/storage/logs/laravel.log

# Nginx logs (via CloudPanel or SSH)
tail -f /home/diapana-api/logs/nginx/access.log
tail -f /home/diapana-api/logs/nginx/error.log
```

---

## 🔍 CloudPanel User Naming Convention

CloudPanel creates usernames based on your domain:

| Domain | CloudPanel User |
|--------|----------------|
| api.diapana.dev | diapana-api |
| api.cloudchaser.com | cloudchaser-api |
| backend.example.org | example-backend |
| test.mysite.io | mysite-test |

**Pattern:** `{domain_part}-{subdomain}`

**To find your user:**
```bash
# Check who you are
whoami

# List home directories
ls -la /home/

# Check site ownership
ls -la /home/*/htdocs/
```

---

## 📁 Important File Locations (CloudPanel)

```bash
# Your site files
/home/diapana-api/htdocs/api.diapana.dev/

# Nginx configuration
/etc/nginx/sites-enabled/api.diapana.dev.conf

# Nginx logs
/home/diapana-api/logs/nginx/access.log
/home/diapana-api/logs/nginx/error.log

# PHP-FPM pool (CloudPanel manages this)
/etc/php/8.2/fpm/pool.d/diapana-api.conf

# Laravel logs
/home/diapana-api/htdocs/api.diapana.dev/storage/logs/laravel.log

# Queue worker logs
/home/diapana-api/htdocs/api.diapana.dev/storage/logs/worker.log
```

---

## 🚨 Common CloudPanel Issues & Fixes

### Issue 1: Permission Denied
```bash
# Wrong:
chown -R cloudchaser:cloudchaser /home/cloudchaser/htdocs/api.yourdomain.com

# Correct (use YOUR CloudPanel user):
chown -R diapana-api:diapana-api /home/diapana-api/htdocs/api.diapana.dev
```

### Issue 2: 404 Not Found
**Problem:** Nginx is not pointing to Laravel's `public` folder

**Solution:**
1. Edit Nginx config in CloudPanel
2. Change root from `/htdocs/api.diapana.dev` to `/htdocs/api.diapana.dev/public`
3. Reload Nginx

### Issue 3: 500 Internal Server Error
```bash
# Check Laravel logs
tail -f /home/diapana-api/htdocs/api.diapana.dev/storage/logs/laravel.log

# Check Nginx error logs
tail -f /home/diapana-api/logs/nginx/error.log

# Fix permissions
cd /home/diapana-api/htdocs/api.diapana.dev
chmod -R 775 storage bootstrap/cache
chown -R diapana-api:diapana-api .
```

### Issue 4: Database Connection Failed
1. Go to CloudPanel → Databases
2. Verify database name, user, and password
3. Update `.env` file with correct credentials
4. Test connection:
   ```bash
   php artisan tinker
   DB::connection()->getPdo();
   ```

### Issue 5: Queue Workers Not Running
```bash
# Check supervisor status
sudo supervisorctl status

# Restart workers
sudo supervisorctl restart cloudchaser-worker:*

# Check logs
tail -f /home/diapana-api/htdocs/api.diapana.dev/storage/logs/worker.log
```

---

## 🔄 Update/Deploy New Code

```bash
# Navigate to site
cd /home/diapana-api/htdocs/api.diapana.dev

# Pull latest code
git pull origin main

# Update dependencies
composer install --no-dev --optimize-autoloader

# Run migrations
php artisan migrate --force

# Clear and rebuild cache
php artisan config:clear
php artisan cache:clear
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Restart queue workers
sudo supervisorctl restart cloudchaser-worker:*

# Reload Nginx (if needed)
sudo systemctl reload nginx
```

---

## ✅ Quick Checklist for CloudPanel Deployment

- [ ] Site created in CloudPanel (`api.diapana.dev`)
- [ ] PHP 8.2 selected
- [ ] Repository cloned to `/home/diapana-api/htdocs/api.diapana.dev`
- [ ] Composer dependencies installed
- [ ] `.env` file configured with correct database credentials
- [ ] `APP_KEY` generated
- [ ] Database created in CloudPanel
- [ ] Migrations run successfully
- [ ] Nginx root updated to `/public` folder
- [ ] SSL certificate installed via CloudPanel
- [ ] Queue workers configured with Supervisor
- [ ] Laravel scheduler added to cron
- [ ] Permissions set correctly (`diapana-api:diapana-api`)
- [ ] API test endpoint working
- [ ] User registration tested
- [ ] Logs are being written

---

## 📞 Useful CloudPanel Commands

```bash
# Restart PHP-FPM for your site
sudo systemctl restart php8.2-fpm

# Restart Nginx
sudo systemctl restart nginx

# Check PHP-FPM pool status
sudo systemctl status php8.2-fpm

# View all CloudPanel sites
ls -la /home/*/htdocs/

# Check disk usage per site
du -sh /home/*/htdocs/*

# Monitor real-time logs
tail -f /home/diapana-api/logs/nginx/access.log
tail -f /home/diapana-api/htdocs/api.diapana.dev/storage/logs/laravel.log
```

---

## 🎯 Your Specific Setup Summary

**Domain:** `api.diapana.dev`  
**CloudPanel User:** `diapana-api`  
**Site Path:** `/home/diapana-api/htdocs/api.diapana.dev`  
**Public Path:** `/home/diapana-api/htdocs/api.diapana.dev/public` ← Nginx root  
**Database:** `cloudchaser_db` (create in CloudPanel)  
**DB User:** `cloudchaser_user` (create in CloudPanel)  

**API Endpoint:** `https://api.diapana.dev/api/test`

---

## 🚀 Next Steps

1. **Update your Flutter app** `.env`:
   ```bash
   API_BASE_URL=https://api.diapana.dev/api
   GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
   ```

2. **Update Flutter API service**:
   ```dart
   static const String baseUrl = 'https://api.diapana.dev/api';
   ```

3. **Build and test** your Flutter app with the production API

4. **Monitor logs** for the first 24 hours after deployment

---

**🎉 CloudPanel deployment complete!**

Your CloudChaser API is now live at: `https://api.diapana.dev`
