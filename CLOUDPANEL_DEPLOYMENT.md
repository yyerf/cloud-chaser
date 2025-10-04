# ☁️ CloudChaser Deployment with CloudPanel

**Simplified deployment using CloudPanel control panel**

---

## 🎯 What is CloudPanel?

CloudPanel is a modern, free server control panel that makes deploying web applications much easier. Your VPS already has CloudPanel installed, which gives you:

- 🖥️ **Web-based GUI** - No need to memorize commands
- 🔐 **Automatic SSL** - One-click Let's Encrypt certificates
- 📁 **File Manager** - Upload/edit files via browser
- 🗄️ **Database Manager** - phpMyAdmin included
- ⚙️ **PHP Management** - Easy version switching
- 🔄 **Git Integration** - Deploy from repositories
- 📊 **Monitoring** - Resource usage dashboards

---

## 📋 Prerequisites

- ✅ VPS with CloudPanel installed
- ✅ CloudPanel admin credentials
- ✅ Domain name pointing to VPS IP
- ✅ GitHub repository access
- ✅ Google Maps API Key
- ✅ Weather API Key

---

## 🚀 Quick Deployment Guide

### Step 1: Access CloudPanel (2 minutes)

1. **Open CloudPanel in browser:**
   ```
   https://YOUR_VPS_IP:8443
   ```

2. **Login with admin credentials**
   - Username: (your CloudPanel admin username)
   - Password: (your CloudPanel admin password)

3. **You should see the dashboard**

---

### Step 2: Point Domain to VPS (5 minutes)

**Before creating the site, ensure DNS is configured:**

1. **Go to your domain registrar** (GoDaddy, Namecheap, etc.)

2. **Add A Record:**
   - Type: `A`
   - Name: `api` (or `@` for root domain)
   - Value: `YOUR_VPS_IP`
   - TTL: `3600` (or default)

3. **Wait 5-30 minutes** for DNS propagation

4. **Test DNS:**
   ```bash
   ping api.yourdomain.com
   # Should resolve to your VPS IP
   ```

---

### Step 3: Create Site in CloudPanel (3 minutes)

1. **Navigate to Sites:**
   - Click **Sites** in left sidebar
   - Click **Add Site** button

2. **Configure Site:**
   - **Domain Name:** `api.yourdomain.com`
   - **Site User:** `cloudchaser` (or auto-generated)
   - **PHP Version:** `8.2`
   - **Vhost Template:** `Generic PHP`
   - **Site Title:** `CloudChaser API`
   
3. **Click Create**

4. **CloudPanel will automatically:**
   - Create Nginx virtual host
   - Setup PHP-FPM pool
   - Create directory structure at `/home/cloudchaser/htdocs/api.yourdomain.com/`
   - Configure file permissions

---

### Step 4: Create Database (2 minutes)

1. **Navigate to Databases:**
   - Click **Databases** in left sidebar
   - Click **Add Database**

2. **Configure Database:**
   - **Database Name:** `cloudchaser_db`
   - **Database User Name:** `cloudchaser_user`
   - **Password:** Click "Generate" for strong password (SAVE THIS!)
   
3. **Click Create**

4. **Note down credentials:**
   ```
   DB_HOST: 127.0.0.1
   DB_PORT: 3306
   DB_DATABASE: cloudchaser_db
   DB_USERNAME: cloudchaser_user
   DB_PASSWORD: (the generated password)
   ```

---

### Step 5: Deploy Application via SSH (10 minutes)

1. **SSH into your VPS:**
   ```bash
   ssh root@YOUR_VPS_IP
   ```

2. **Navigate to site directory:**
   ```bash
   cd /home/cloudchaser/htdocs/api.yourdomain.com
   ```

3. **Remove default files:**
   ```bash
   rm -rf *
   rm -rf .* 2>/dev/null
   ```

4. **Clone repository:**
   ```bash
   git clone https://github.com/LemuelAbellana/NASASpaceAppsChallenge.git temp
   mv temp/backend/* .
   mv temp/backend/.* . 2>/dev/null
   rm -rf temp
   ```

5. **Install Composer dependencies:**
   ```bash
   composer install --optimize-autoloader --no-dev
   ```

6. **Install Node dependencies:**
   ```bash
   npm install
   npm run build
   ```

---

### Step 6: Configure Environment (5 minutes)

1. **Copy environment file:**
   ```bash
   cp .env.example .env
   ```

2. **Edit .env file:**
   ```bash
   nano .env
   ```

3. **Update these values:**
   ```bash
   APP_NAME="CloudChaser"
   APP_ENV=production
   APP_DEBUG=false
   APP_URL=https://api.yourdomain.com
   
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=cloudchaser_db
   DB_USERNAME=cloudchaser_user
   DB_PASSWORD=YOUR_GENERATED_PASSWORD_FROM_STEP4
   
   GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
   WEATHER_API_KEY=YOUR_WEATHER_API_KEY
   
   SESSION_DRIVER=database
   CACHE_STORE=database
   QUEUE_CONNECTION=database
   ```

4. **Save and exit:** `Ctrl+X`, then `Y`, then `Enter`

5. **Generate application key:**
   ```bash
   php artisan key:generate
   ```

---

### Step 7: Update Nginx Configuration (3 minutes)

**Option A: Via CloudPanel Interface (Easier)**

1. Go to **Sites** → Click your site → **Vhost**
2. Find the line with `root /home/cloudchaser/htdocs/api.yourdomain.com;`
3. Change to: `root /home/cloudchaser/htdocs/api.yourdomain.com/public;`
4. Click **Save**

**Option B: Via SSH**

```bash
nano /etc/nginx/sites-enabled/api.yourdomain.com.conf
```

Find and update:
```nginx
# Change this:
root /home/cloudchaser/htdocs/api.yourdomain.com;

# To this:
root /home/cloudchaser/htdocs/api.yourdomain.com/public;
```

Add Laravel-specific configuration inside the `server` block:
```nginx
# Add these lines after the root directive
index index.php index.html;

location / {
    try_files $uri $uri/ /index.php?$query_string;
}

location ~ \.php$ {
    include fastcgi_params;
    fastcgi_pass unix:/var/run/php/php8.2-fpm-cloudchaser.sock;
    fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
}

location ~ /\.(?!well-known).* {
    deny all;
}

client_max_body_size 20M;
```

**Test and reload Nginx:**
```bash
nginx -t
systemctl reload nginx
```

---

### Step 8: Set Permissions (2 minutes)

```bash
cd /home/cloudchaser/htdocs/api.yourdomain.com

# Set ownership
chown -R cloudchaser:cloudchaser .

# Set directory permissions
find . -type d -exec chmod 755 {} \;

# Set file permissions
find . -type f -exec chmod 644 {} \;

# Make storage and cache writable
chmod -R 775 storage bootstrap/cache
```

---

### Step 9: Run Database Migrations (2 minutes)

```bash
cd /home/cloudchaser/htdocs/api.yourdomain.com

# Run migrations
php artisan migrate --force

# Expected output: 17 migrations should run successfully
```

---

### Step 10: Enable SSL Certificate (2 minutes)

**Via CloudPanel Interface (Easiest):**

1. Go to **Sites** → Click your site
2. Click **SSL/TLS** tab
3. Click **New Let's Encrypt Certificate**
4. **Domain:** `api.yourdomain.com`
5. Click **Create and Install**
6. CloudPanel will automatically:
   - Request certificate from Let's Encrypt
   - Install certificate
   - Update Nginx configuration
   - Setup auto-renewal

**Certificate should be active immediately!**

---

### Step 11: Setup Queue Workers (5 minutes)

**CloudPanel doesn't manage queue workers, so use Supervisor manually:**

1. **Create Supervisor config:**
   ```bash
   nano /etc/supervisor/conf.d/cloudchaser-worker.conf
   ```

2. **Paste configuration:**
   ```ini
   [program:cloudchaser-worker]
   process_name=%(program_name)s_%(process_num)02d
   command=php /home/cloudchaser/htdocs/api.yourdomain.com/artisan queue:work database --sleep=3 --tries=3 --max-time=3600
   autostart=true
   autorestart=true
   stopasgroup=true
   killasgroup=true
   user=cloudchaser
   numprocs=2
   redirect_stderr=true
   stdout_logfile=/home/cloudchaser/htdocs/api.yourdomain.com/storage/logs/worker.log
   stopwaitsecs=3600
   ```

3. **Start workers:**
   ```bash
   supervisorctl reread
   supervisorctl update
   supervisorctl start cloudchaser-worker:*
   ```

4. **Verify workers:**
   ```bash
   supervisorctl status
   # Should show: cloudchaser-worker:cloudchaser-worker_00  RUNNING
   ```

---

### Step 12: Setup Laravel Scheduler (2 minutes)

```bash
# Edit crontab for cloudchaser user
crontab -e -u cloudchaser

# Add this line:
* * * * * cd /home/cloudchaser/htdocs/api.yourdomain.com && php artisan schedule:run >> /dev/null 2>&1

# Save and exit
```

---

### Step 13: Cache Configuration (1 minute)

```bash
cd /home/cloudchaser/htdocs/api.yourdomain.com

php artisan config:cache
php artisan route:cache
php artisan view:cache
```

---

### Step 14: Test API (2 minutes)

1. **Test API endpoint:**
   ```bash
   curl https://api.yourdomain.com/api/test
   ```
   
   **Expected response:**
   ```json
   {"message":"Backend is working!","timestamp":"2025-10-05T..."}
   ```

2. **Test in browser:**
   - Open: `https://api.yourdomain.com/api/test`
   - Should see JSON response
   - Check SSL certificate (green lock icon)

3. **Test user registration:**
   ```bash
   curl -X POST https://api.yourdomain.com/api/auth/register \
     -H "Content-Type: application/json" \
     -d '{
       "name": "Test User",
       "email": "test@example.com",
       "password": "password123",
       "password_confirmation": "password123"
     }'
   ```
   
   **Should return user data with auth token**

---

## 🎉 Deployment Complete!

Your CloudChaser API is now live at: `https://api.yourdomain.com`

---

## 📊 CloudPanel Management Tasks

### View Logs via CloudPanel

1. **Access File Manager:**
   - Sites → Your Site → File Manager
   - Navigate to `storage/logs/laravel.log`

2. **Or via SSH:**
   ```bash
   tail -f /home/cloudchaser/htdocs/api.yourdomain.com/storage/logs/laravel.log
   ```

### Manage Database

1. **Access phpMyAdmin:**
   - Databases → Click database → phpMyAdmin button
   - Login with database credentials

2. **View tables, run queries, export data**

### Monitor Resources

1. **Dashboard:**
   - See CPU, RAM, Disk usage
   - Network traffic
   - Service status

### Update Application

```bash
# SSH into VPS
cd /home/cloudchaser/htdocs/api.yourdomain.com

# Pull latest changes
git pull

# Update dependencies
composer install --no-dev
npm install
npm run build

# Run migrations
php artisan migrate --force

# Clear and rebuild cache
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Restart workers
supervisorctl restart cloudchaser-worker:*
```

---

## 🔧 CloudPanel Advantages for CloudChaser

| Task | Without CloudPanel | With CloudPanel |
|------|-------------------|----------------|
| Create Site | Manual Nginx config | Click "Add Site" |
| SSL Certificate | Run certbot commands | Click "Enable SSL" |
| Database Creation | MySQL commands | Web interface |
| File Management | SSH + nano/vim | File Manager GUI |
| PHP Version | Manual switching | Dropdown selection |
| Logs Viewing | SSH + tail command | File Manager |
| Backups | Custom scripts | Built-in scheduler |

---

## 🛠️ Troubleshooting

### Issue: 502 Bad Gateway

**Solution:**
```bash
# Check PHP-FPM status
systemctl status php8.2-fpm

# Restart PHP-FPM
systemctl restart php8.2-fpm

# Check Nginx error logs in CloudPanel
Sites → Your Site → Logs → Nginx Error Log
```

### Issue: Permission Denied

**Solution:**
```bash
cd /home/cloudchaser/htdocs/api.yourdomain.com
chown -R cloudchaser:cloudchaser .
chmod -R 775 storage bootstrap/cache
```

### Issue: Database Connection Failed

**Solution:**
- Check database credentials in `.env`
- Verify database exists in CloudPanel → Databases
- Test connection: `mysql -u cloudchaser_user -p cloudchaser_db`

### Issue: SSL Certificate Not Working

**Solution:**
- In CloudPanel: Sites → SSL/TLS → Delete certificate
- Try creating again
- Ensure DNS is properly configured
- Wait for DNS propagation (up to 30 minutes)

---

## 📱 Update Frontend Configuration

**On your local machine:**

1. **Edit frontend .env:**
   ```bash
   # frontend/.env
   API_BASE_URL=https://api.yourdomain.com/api
   GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
   ```

2. **Build Flutter app:**
   ```bash
   cd frontend
   flutter build apk --release
   ```

3. **Test on device:**
   - Install APK
   - Register/login
   - Verify API connection

---

## 🔄 CloudPanel Backup Configuration

1. **Navigate to:** Sites → Your Site → Backups

2. **Enable Automatic Backups:**
   - Backup Frequency: Daily
   - Backup Time: 02:00 (2 AM)
   - Retention: 7 days

3. **Backup includes:**
   - All application files
   - Database dump
   - Configuration files

4. **Manual backup:**
   - Click "Create Backup Now"
   - Download backup file

---

## 📝 CloudPanel vs Manual Deployment

**Use CloudPanel if:**
- ✅ You prefer GUI over command line
- ✅ You want automatic SSL management
- ✅ You need easy database management
- ✅ You want built-in backups
- ✅ You manage multiple sites

**Use Manual Deployment if:**
- ✅ You need full control
- ✅ You have custom server requirements
- ✅ You're comfortable with Linux CLI
- ✅ You want to learn server administration

**For CloudChaser: CloudPanel is recommended** for faster deployment!

---

## ✅ CloudPanel Deployment Checklist

- [ ] CloudPanel accessible at https://VPS_IP:8443
- [ ] Domain DNS configured (A record)
- [ ] Site created in CloudPanel
- [ ] Database created in CloudPanel
- [ ] Application deployed via Git
- [ ] .env file configured
- [ ] Nginx root updated to `/public`
- [ ] Database migrations completed
- [ ] SSL certificate installed
- [ ] Queue workers running
- [ ] Laravel scheduler configured
- [ ] API endpoint tested
- [ ] Frontend app configured and built
- [ ] Backups enabled

---

## 🎯 Quick Reference

### Important Paths (CloudPanel)
```
Application: /home/cloudchaser/htdocs/api.yourdomain.com/
Logs: /home/cloudchaser/htdocs/api.yourdomain.com/storage/logs/
Nginx Config: /etc/nginx/sites-enabled/api.yourdomain.com.conf
PHP-FPM Socket: /var/run/php/php8.2-fpm-cloudchaser.sock
```

### CloudPanel URLs
```
Panel: https://YOUR_VPS_IP:8443
phpMyAdmin: https://YOUR_VPS_IP:8443/pma (via Databases)
File Manager: Sites → Your Site → File Manager
```

### Useful Commands
```bash
# Restart services
systemctl restart nginx
systemctl restart php8.2-fpm
supervisorctl restart cloudchaser-worker:*

# View logs
tail -f /home/cloudchaser/htdocs/api.yourdomain.com/storage/logs/laravel.log

# Update application
cd /home/cloudchaser/htdocs/api.yourdomain.com
git pull
composer install --no-dev
php artisan migrate --force
php artisan config:cache
```

---

**🎊 Your CloudChaser API is deployed with CloudPanel!**

**Total Time:** ~45 minutes (vs 2-3 hours manual deployment)

**API Endpoint:** https://api.yourdomain.com/api/test

**CloudPanel Dashboard:** https://YOUR_VPS_IP:8443
