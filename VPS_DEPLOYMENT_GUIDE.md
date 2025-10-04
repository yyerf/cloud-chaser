# 🚀 CloudChaser VPS Deployment Guide

**Complete Step-by-Step Production Deployment**  
**Project:** CloudChaser - NASA Space Apps Challenge 2025  
**Stack:** Laravel 12 Backend + Flutter 3.8+ Mobile App  

---

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [VPS Server Setup](#vps-server-setup)
3. [Backend Deployment (Laravel)](#backend-deployment-laravel)
4. [Database Setup](#database-setup)
5. [SSL Certificate (HTTPS)](#ssl-certificate-https)
6. [Frontend Configuration (Flutter)](#frontend-configuration-flutter)
7. [Domain Configuration](#domain-configuration)
8. [Security Hardening](#security-hardening)
9. [Monitoring & Maintenance](#monitoring--maintenance)
10. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### What You Need Before Starting:

- ✅ **VPS Server** (Minimum specs)
  - 2 CPU cores
  - 4GB RAM (minimum) / 8GB RAM (recommended)
  - 40GB SSD storage
  - Ubuntu 22.04 LTS or Ubuntu 24.04 LTS
  - **Note:** Your VPS has CloudPanel installed - see CloudPanel-specific instructions below
  
- ✅ **Domain Name** (optional but recommended)
  - Example: `api.cloudchaser.app` for backend
  
- ✅ **API Keys**
  - Google Maps API Key (you have: `AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo`)
  - Weather API key (OpenWeatherMap, WeatherAPI, etc.)
  
- ✅ **Local Project Files**
  - Your complete GitHub repository
  - SSL certificate (Let's Encrypt - free)

---

## 🌩️ CloudPanel Deployment Option

**Your VPS has CloudPanel installed!** This is a modern server control panel that simplifies many deployment tasks.

### CloudPanel Advantages:
- ✅ **Easy Site Management** - Create sites via web interface
- ✅ **Automatic SSL** - One-click Let's Encrypt certificates
- ✅ **Nginx Pre-configured** - Optimized server blocks
- ✅ **PHP-FPM Management** - Multiple PHP versions
- ✅ **Database GUI** - phpMyAdmin included
- ✅ **File Manager** - Web-based file management
- ✅ **Automatic Backups** - Scheduled backup options

### CloudPanel Access:
```
URL: https://YOUR_VPS_IP:8443
Username: (your CloudPanel admin username)
Password: (your CloudPanel admin password)
```

### Two Deployment Methods:

#### Method A: CloudPanel Web Interface (Recommended for CloudPanel Users)
1. Login to CloudPanel: `https://YOUR_VPS_IP:8443`
2. Go to **Sites** → **Add Site**
3. Configure:
   - Site Name: `cloudchaser`
   - Domain: `api.yourdomain.com`
   - PHP Version: `8.2`
   - Site Type: `Generic PHP`
4. CloudPanel will automatically:
   - Create Nginx configuration
   - Set up PHP-FPM pool
   - Configure directory structure
   - Setup SSL certificate
5. Then follow **CloudPanel-Specific Steps** below

#### Method B: Manual SSH Deployment (Full Control)
- Use the standard deployment steps below
- Note: Some services (Nginx, PHP-FPM) are already installed by CloudPanel
- You can skip those installation steps

---

## 📝 CloudPanel-Specific Deployment Steps

**If using CloudPanel, follow these steps instead of the standard setup:**

### 1. Create Site in CloudPanel
- Login to CloudPanel web interface
- Sites → Add Site
- Domain: `api.yourdomain.com`
- PHP Version: 8.2
- Vhost Template: Generic PHP

### 2. SSH into VPS and Navigate to Site Directory
```bash
ssh root@YOUR_VPS_IP

# Find your CloudPanel site user (it's based on your domain)
# For example: api.diapana.dev creates user "diapana-api"
# Check current user with: whoami
cd /home/YOUR_SITE_USER/htdocs/api.yourdomain.com

# Example for api.diapana.dev:
# cd /home/diapana-api/htdocs/api.diapana.dev
```

### 3. Clone Repository
```bash
# Remove default files
rm -rf *

# Clone your project
git clone https://github.com/LemuelAbellana/NASASpaceAppsChallenge.git .
mv backend/* .
rm -rf backend frontend
```

### 4. Install Dependencies
```bash
composer install --optimize-autoloader --no-dev
npm install
npm run build
```

### 5. Configure Environment
```bash
cp .env.example .env
nano .env
# Configure as shown in standard deployment guide
php artisan key:generate
```

### 6. Update Nginx Root in CloudPanel
- In CloudPanel: Sites → Edit Site
- Change **Root Directory** from `/htdocs` to `/htdocs/public`
- Or manually edit the Nginx config file
- **Important:** CloudPanel user is based on domain name (e.g., `diapana-api` for `api.diapana.dev`)
  ```nginx
  # Example for api.diapana.dev:
  root /home/diapana-api/htdocs/api.diapana.dev/public;
  
  # General format:
  root /home/YOUR_SITE_USER/htdocs/api.yourdomain.com/public;
  ```

### 7. Set Permissions
```bash
# CloudPanel creates users based on site name (e.g., diapana-api for api.diapana.dev)
# Use the actual user created by CloudPanel (check with: whoami)
chown -R diapana-api:diapana-api /home/diapana-api/htdocs/api.diapana.dev
# Or use your actual CloudPanel site user:
# chown -R YOUR_SITE_USER:YOUR_SITE_USER /home/YOUR_SITE_USER/htdocs/api.yourdomain.com

chmod -R 775 storage bootstrap/cache
```

### 8. Create Database in CloudPanel
- Databases → Add Database
- Database Name: `cloudchaser_db`
- Database User: `cloudchaser_user`
- Password: (generate secure password)

### 9. Run Migrations
```bash
php artisan migrate --force
php artisan config:cache
php artisan route:cache
```

### 10. SSL Certificate (Automatic in CloudPanel)
- In CloudPanel: Sites → SSL/TLS
- Click **New Let's Encrypt Certificate**
- Domain: `api.yourdomain.com`
- Click **Create and Install**

### 11. Setup Queue Workers (Manual - Not in CloudPanel)
- Follow the Supervisor configuration from standard guide
- CloudPanel doesn't manage queue workers automatically

**✅ CloudPanel deployment complete!**

---

## VPS Server Setup

```bash
# Connect via SSH (replace with your VPS IP)
ssh root@YOUR_VPS_IP

# If you have a specific user:
ssh your_username@YOUR_VPS_IP
```

### Step 2: Update System

```bash
# Update package lists
sudo apt update

# Upgrade all packages
sudo apt upgrade -y

# Install basic utilities
sudo apt install -y curl git unzip wget software-properties-common
```

### Step 3: Install PHP 8.2+

```bash
# Add PHP repository
sudo add-apt-repository ppa:ondrej/php -y
sudo apt update

# Install PHP 8.2 and required extensions
sudo apt install -y php8.2 php8.2-fpm php8.2-cli php8.2-common \
    php8.2-mysql php8.2-zip php8.2-gd php8.2-mbstring php8.2-curl \
    php8.2-xml php8.2-bcmath php8.2-intl php8.2-sqlite3

# Verify PHP installation
php -v
```

### Step 4: Install Composer

```bash
# Download and install Composer
curl -sS https://getcomposer.org/installer | php
sudo mv composer.phar /usr/local/bin/composer
sudo chmod +x /usr/local/bin/composer

# Verify installation
composer --version
```

### Step 5: Install Nginx Web Server

```bash
# Install Nginx
sudo apt install -y nginx

# Start and enable Nginx
sudo systemctl start nginx
sudo systemctl enable nginx

# Check status
sudo systemctl status nginx
```

### Step 6: Install MySQL Database

```bash
# Install MySQL Server
sudo apt install -y mysql-server

# Secure MySQL installation
sudo mysql_secure_installation

# Follow prompts:
# - Set root password: YES (choose a strong password)
# - Remove anonymous users: YES
# - Disallow root login remotely: YES
# - Remove test database: YES
# - Reload privilege tables: YES
```

### Step 7: Install Node.js (for Vite/asset compilation)

```bash
# Install Node.js 20.x LTS
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# Verify installation
node -v
npm -v
```

### Step 8: Install Supervisor (for Queue Workers)

```bash
# Install Supervisor
sudo apt install -y supervisor

# Start and enable Supervisor
sudo systemctl start supervisor
sudo systemctl enable supervisor
```

---

## Backend Deployment (Laravel)

### Step 1: Create Application User

```bash
# Create a dedicated user for the application
sudo adduser cloudchaser

# Add user to www-data group
sudo usermod -aG www-data cloudchaser
```

### Step 2: Clone Your Repository

```bash
# Switch to application user
sudo su - cloudchaser

# Navigate to web directory
cd /var/www

# Clone your repository (replace with your repo URL)
git clone https://github.com/LemuelAbellana/NASASpaceAppsChallenge.git cloudchaser
cd cloudchaser/backend

# Set proper permissions
sudo chown -R cloudchaser:www-data /var/www/cloudchaser
sudo chmod -R 755 /var/www/cloudchaser
```

### Step 3: Install Backend Dependencies

```bash
# Still in /var/www/cloudchaser/backend
cd /var/www/cloudchaser/backend

# Install PHP dependencies
composer install --optimize-autoloader --no-dev

# Install Node dependencies (for Vite)
npm install

# Build assets
npm run build
```

### Step 4: Configure Environment File

```bash
# Copy example env file
cp .env.example .env

# Edit the .env file
nano .env
```

**Paste this configuration (CRITICAL - CUSTOMIZE VALUES):**

```bash
# Application Settings
APP_NAME="CloudChaser"
APP_ENV=production
APP_KEY=                        # Will generate in next step
APP_DEBUG=false                 # NEVER true in production
APP_URL=https://api.yourdomain.com    # Your actual domain

APP_LOCALE=en
APP_FALLBACK_LOCALE=en
APP_FAKER_LOCALE=en_US

PHP_CLI_SERVER_WORKERS=4
BCRYPT_ROUNDS=12

# Logging
LOG_CHANNEL=daily
LOG_LEVEL=error
LOG_DEPRECATIONS_CHANNEL=null

# Database Configuration
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=cloudchaser_db
DB_USERNAME=cloudchaser_user
DB_PASSWORD=YOUR_SECURE_DB_PASSWORD_HERE    # Generate strong password

# Session & Cache
SESSION_DRIVER=database
SESSION_LIFETIME=120
SESSION_ENCRYPT=false
SESSION_PATH=/
SESSION_DOMAIN=null

BROADCAST_CONNECTION=log
FILESYSTEM_DISK=local
QUEUE_CONNECTION=database
CACHE_STORE=database

# Mail Configuration (Optional - configure if sending emails)
MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=null
MAIL_PASSWORD=null
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS="noreply@cloudchaser.app"
MAIL_FROM_NAME="${APP_NAME}"

# API Keys
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
WEATHER_API_KEY=YOUR_WEATHER_API_KEY_HERE

# Sanctum (API Authentication)
SANCTUM_STATEFUL_DOMAINS=yourdomain.com,api.yourdomain.com

# AWS (if using S3 for storage)
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_DEFAULT_REGION=us-east-1
AWS_BUCKET=
AWS_USE_PATH_STYLE_ENDPOINT=false

# Frontend URL (for CORS)
FRONTEND_URL=https://yourdomain.com

VITE_APP_NAME="${APP_NAME}"
```

**Save file:** `Ctrl + X`, then `Y`, then `Enter`

### Step 5: Generate Application Key

```bash
# Generate unique APP_KEY
php artisan key:generate

# This will automatically update .env file
```

### Step 6: Set Proper Permissions

```bash
# Set ownership
sudo chown -R cloudchaser:www-data /var/www/cloudchaser
sudo chmod -R 775 /var/www/cloudchaser/backend/storage
sudo chmod -R 775 /var/www/cloudchaser/backend/bootstrap/cache

# Set SELinux context (if applicable)
# sudo semanage fcontext -a -t httpd_sys_rw_content_t "/var/www/cloudchaser/backend/storage(/.*)?"
# sudo restorecon -Rv /var/www/cloudchaser/backend/storage
```

---

## Database Setup

### Step 1: Create Database and User

```bash
# Login to MySQL as root
sudo mysql -u root -p
```

**In MySQL prompt, run:**

```sql
-- Create database
CREATE DATABASE cloudchaser_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Create user (replace password with strong password)
CREATE USER 'cloudchaser_user'@'localhost' IDENTIFIED BY 'YOUR_SECURE_DB_PASSWORD_HERE';

-- Grant privileges
GRANT ALL PRIVILEGES ON cloudchaser_db.* TO 'cloudchaser_user'@'localhost';

-- Flush privileges
FLUSH PRIVILEGES;

-- Exit MySQL
EXIT;
```

### Step 2: Run Migrations

```bash
# Navigate to backend directory
cd /var/www/cloudchaser/backend

# Run migrations
php artisan migrate --force

# Expected output: All 17 migrations should run successfully
```

### Step 3: (Optional) Seed Database

```bash
# If you have seeders, run:
php artisan db:seed --force
```

### Step 4: Test Database Connection

```bash
# Test connection
php artisan tinker

# In tinker, try:
# \App\Models\User::count()
# exit
```

---

## SSL Certificate (HTTPS)

### Step 1: Install Certbot

```bash
# Install Certbot for Let's Encrypt
sudo apt install -y certbot python3-certbot-nginx
```

### Step 2: Configure Nginx Before SSL

```bash
# Create Nginx configuration
sudo nano /etc/nginx/sites-available/cloudchaser
```

**Paste this configuration (REPLACE `api.yourdomain.com` with your actual domain):**

```nginx
server {
    listen 80;
    listen [::]:80;
    
    server_name api.yourdomain.com;  # REPLACE with your domain
    
    root /var/www/cloudchaser/backend/public;
    index index.php index.html;

    # Logging
    access_log /var/log/nginx/cloudchaser-access.log;
    error_log /var/log/nginx/cloudchaser-error.log;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Handle requests
    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    # PHP-FPM configuration
    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/var/run/php/php8.2-fpm.sock;
        fastcgi_param SCRIPT_FILENAME $realpath_root$fastcgi_script_name;
        include fastcgi_params;
    }

    # Deny access to hidden files
    location ~ /\.(?!well-known).* {
        deny all;
    }

    # Increase upload size
    client_max_body_size 20M;
}
```

**Save file:** `Ctrl + X`, then `Y`, then `Enter`

### Step 3: Enable Site and Test

```bash
# Create symbolic link
sudo ln -s /etc/nginx/sites-available/cloudchaser /etc/nginx/sites-enabled/

# Remove default site
sudo rm /etc/nginx/sites-enabled/default

# Test Nginx configuration
sudo nginx -t

# Reload Nginx
sudo systemctl reload nginx
```

### Step 4: Obtain SSL Certificate

```bash
# Get SSL certificate (replace with your domain)
sudo certbot --nginx -d api.yourdomain.com

# Follow prompts:
# - Enter email address
# - Agree to Terms of Service: Yes
# - Redirect HTTP to HTTPS: Yes (recommended)
```

### Step 5: Auto-Renewal Test

```bash
# Test auto-renewal
sudo certbot renew --dry-run

# Certbot will automatically renew certificates
```

**After SSL installation, Nginx will be updated automatically with HTTPS configuration.**

---

## Queue Worker Configuration

### Step 1: Create Supervisor Config

```bash
# Create supervisor configuration
sudo nano /etc/supervisor/conf.d/cloudchaser-worker.conf
```

**Paste this configuration:**

```ini
[program:cloudchaser-worker]
process_name=%(program_name)s_%(process_num)02d
command=php /var/www/cloudchaser/backend/artisan queue:work database --sleep=3 --tries=3 --max-time=3600
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=cloudchaser
numprocs=2
redirect_stderr=true
stdout_logfile=/var/www/cloudchaser/backend/storage/logs/worker.log
stopwaitsecs=3600
```

**Save file:** `Ctrl + X`, then `Y`, then `Enter`

### Step 2: Start Queue Worker

```bash
# Reload Supervisor
sudo supervisorctl reread
sudo supervisorctl update

# Start worker
sudo supervisorctl start cloudchaser-worker:*

# Check status
sudo supervisorctl status
```

---

## Frontend Configuration (Flutter)

### Step 1: Update Frontend .env File

**On your local machine, edit `frontend/.env`:**

```bash
# Update with your VPS domain
API_BASE_URL=https://api.yourdomain.com/api
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
```

### Step 2: Update API Service

**Edit `frontend/lib/services/api_service.dart`:**

```dart
class ApiService {
  // Production API URL
  static const String baseUrl = 'https://api.yourdomain.com/api';
  
  // ... rest of the code
}
```

### Step 3: Build Flutter App

**For Android:**

```bash
# Navigate to frontend directory
cd frontend

# Build APK
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release
```

**For iOS:**

```bash
# Build iOS app
flutter build ios --release
```

**Output locations:**
- Android APK: `build/app/outputs/flutter-apk/app-release.apk`
- Android Bundle: `build/app/outputs/bundle/release/app-release.aab`
- iOS: `build/ios/archive/Runner.xcarchive`

### Step 4: Test API Connection

After building, test the app:
1. Install APK on device
2. Open app
3. Try registering a new user
4. Check if it connects to your VPS API

---

## Domain Configuration

### DNS Records (At Your Domain Registrar)

**Add these DNS records:**

```
Type    Name    Value               TTL
A       api     YOUR_VPS_IP         3600
AAAA    api     YOUR_VPS_IPv6       3600  (if available)
```

**Example:**
- Domain: `cloudchaser.app`
- API subdomain: `api.cloudchaser.app` → points to VPS IP

**Wait 5-30 minutes for DNS propagation**

---

## Security Hardening

### Step 1: Configure Firewall (UFW)

```bash
# Install UFW
sudo apt install -y ufw

# Allow SSH (IMPORTANT - do this first!)
sudo ufw allow 22/tcp

# Allow HTTP and HTTPS
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Enable firewall
sudo ufw enable

# Check status
sudo ufw status
```

### Step 2: Disable Root Login

```bash
# Edit SSH config
sudo nano /etc/ssh/sshd_config

# Find and change:
PermitRootLogin no
PasswordAuthentication no  # If using SSH keys

# Restart SSH
sudo systemctl restart sshd
```

### Step 3: Install Fail2Ban

```bash
# Install Fail2Ban
sudo apt install -y fail2ban

# Create local config
sudo cp /etc/fail2ban/jail.conf /etc/fail2ban/jail.local

# Edit config
sudo nano /etc/fail2ban/jail.local

# Enable SSH jail:
[sshd]
enabled = true
port = 22
maxretry = 3
bantime = 3600

# Restart Fail2Ban
sudo systemctl restart fail2ban
sudo systemctl enable fail2ban
```

### Step 4: Configure Laravel Security

```bash
# In .env, ensure:
APP_DEBUG=false
APP_ENV=production

# Clear all caches
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### Step 5: Setup Automatic Backups

```bash
# Create backup script
sudo nano /usr/local/bin/backup-cloudchaser.sh
```

**Paste this script:**

```bash
#!/bin/bash

# Backup directory
BACKUP_DIR="/var/backups/cloudchaser"
DATE=$(date +%Y%m%d_%H%M%S)

# Create backup directory
mkdir -p $BACKUP_DIR

# Database backup
mysqldump -u cloudchaser_user -pYOUR_SECURE_DB_PASSWORD_HERE cloudchaser_db | gzip > $BACKUP_DIR/db_$DATE.sql.gz

# Application files backup
tar -czf $BACKUP_DIR/app_$DATE.tar.gz /var/www/cloudchaser/backend

# Keep only last 7 days of backups
find $BACKUP_DIR -type f -mtime +7 -delete

echo "Backup completed: $DATE"
```

**Make executable:**

```bash
sudo chmod +x /usr/local/bin/backup-cloudchaser.sh
```

**Add to crontab:**

```bash
# Edit crontab
sudo crontab -e

# Add this line (daily backup at 2 AM):
0 2 * * * /usr/local/bin/backup-cloudchaser.sh
```

---

## Monitoring & Maintenance

### Step 1: Laravel Scheduler (Cron)

```bash
# Edit crontab for application user
sudo crontab -e -u cloudchaser

# Add Laravel scheduler:
* * * * * cd /var/www/cloudchaser/backend && php artisan schedule:run >> /dev/null 2>&1
```

### Step 2: Monitor Logs

```bash
# Laravel logs
tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log

# Nginx access logs
tail -f /var/log/nginx/cloudchaser-access.log

# Nginx error logs
tail -f /var/log/nginx/cloudchaser-error.log

# PHP-FPM logs
tail -f /var/log/php8.2-fpm.log

# Supervisor logs
tail -f /var/www/cloudchaser/backend/storage/logs/worker.log
```

### Step 3: Health Check Endpoint

**Test your API:**

```bash
# Test endpoint
curl https://api.yourdomain.com/api/test

# Expected response:
# {"message":"Backend is working!","timestamp":"2025-10-05T..."}
```

### Step 4: Performance Optimization

```bash
# Enable OPcache
sudo nano /etc/php/8.2/fpm/php.ini

# Add/uncomment:
opcache.enable=1
opcache.memory_consumption=128
opcache.interned_strings_buffer=8
opcache.max_accelerated_files=10000
opcache.revalidate_freq=2

# Restart PHP-FPM
sudo systemctl restart php8.2-fpm
```

---

## Troubleshooting

### Issue 1: 500 Internal Server Error

```bash
# Check Laravel logs
tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log

# Check Nginx error logs
tail -f /var/log/nginx/cloudchaser-error.log

# Check permissions
sudo chown -R cloudchaser:www-data /var/www/cloudchaser
sudo chmod -R 775 /var/www/cloudchaser/backend/storage
```

### Issue 2: Database Connection Failed

```bash
# Test database connection
cd /var/www/cloudchaser/backend
php artisan tinker

# Try:
DB::connection()->getPdo();

# Check .env database credentials
# Verify MySQL is running:
sudo systemctl status mysql
```

### Issue 3: CORS Issues

**Edit `config/cors.php`:**

```php
'allowed_origins' => [
    env('FRONTEND_URL', 'http://localhost'),
    'https://yourdomain.com',
],
```

**Clear config cache:**

```bash
php artisan config:clear
php artisan config:cache
```

### Issue 4: Queue Workers Not Running

```bash
# Check supervisor status
sudo supervisorctl status

# Restart workers
sudo supervisorctl restart cloudchaser-worker:*

# Check worker logs
tail -f /var/www/cloudchaser/backend/storage/logs/worker.log
```

### Issue 5: SSL Certificate Issues

```bash
# Check certificate status
sudo certbot certificates

# Renew certificate manually
sudo certbot renew

# Check Nginx config
sudo nginx -t
```

---

## 🎯 Deployment Checklist

### Before Going Live:

- [ ] VPS server provisioned and accessible
- [ ] Domain name configured with DNS records
- [ ] PHP 8.2+ installed and configured
- [ ] Nginx installed and configured
- [ ] MySQL installed with secure password
- [ ] Database created and migrated
- [ ] SSL certificate obtained and configured
- [ ] Environment variables configured in .env
- [ ] APP_DEBUG=false in production
- [ ] Firewall (UFW) configured
- [ ] Fail2Ban installed and configured
- [ ] Queue workers running via Supervisor
- [ ] Laravel scheduler configured in cron
- [ ] Backup script configured
- [ ] Logs monitored and rotating
- [ ] Frontend built with production API URL
- [ ] API tested and responding
- [ ] User registration/login tested
- [ ] Mobile app tested on device

### After Deployment:

- [ ] Monitor error logs daily
- [ ] Test all API endpoints
- [ ] Verify queue workers processing
- [ ] Check SSL certificate expiration
- [ ] Monitor server resources (CPU, RAM, Disk)
- [ ] Test backup restoration
- [ ] Update dependencies regularly
- [ ] Review security logs

---

## 📞 Quick Commands Reference

```bash
# Restart all services
sudo systemctl restart nginx
sudo systemctl restart php8.2-fpm
sudo systemctl restart mysql
sudo supervisorctl restart cloudchaser-worker:*

# Clear Laravel caches
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear

# Rebuild caches
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Check logs
tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log
tail -f /var/log/nginx/cloudchaser-error.log

# Update application
cd /var/www/cloudchaser
git pull
cd backend
composer install --no-dev
php artisan migrate --force
php artisan config:cache
sudo systemctl reload nginx
```

---

## 🔐 Security Best Practices

1. **Never commit `.env` files to Git**
2. **Use strong passwords** (20+ characters with symbols)
3. **Keep system updated:** `sudo apt update && sudo apt upgrade`
4. **Monitor logs regularly** for suspicious activity
5. **Enable 2FA** on your VPS provider account
6. **Use SSH keys** instead of passwords
7. **Limit failed login attempts** with Fail2Ban
8. **Regular backups** - test restoration monthly
9. **Keep Laravel and dependencies updated**
10. **Use HTTPS everywhere** - no HTTP API calls

---

## 📊 Performance Tips

1. **Enable OPcache** for PHP performance boost
2. **Use Redis** for caching (optional upgrade)
3. **Configure Nginx caching** for static assets
4. **Optimize database** with indexes
5. **Use CDN** for static assets (optional)
6. **Monitor with Laravel Telescope** (dev only)
7. **Queue long-running tasks** (weather API calls, etc.)
8. **Compress responses** with gzip in Nginx
9. **Limit API rate** to prevent abuse
10. **Database connection pooling**

---

## 🎉 You're Done!

Your CloudChaser application is now deployed and running on a production VPS!

**API URL:** `https://api.yourdomain.com`  
**Test Endpoint:** `https://api.yourdomain.com/api/test`

**Next Steps:**
1. Build and distribute your Flutter mobile app
2. Monitor logs and performance
3. Gather user feedback
4. Iterate and improve!

---

**Need Help?**
- Check logs: `/var/www/cloudchaser/backend/storage/logs/laravel.log`
- Laravel Docs: https://laravel.com/docs
- Nginx Docs: https://nginx.org/en/docs/
- Flutter Docs: https://docs.flutter.dev/

**Good luck with your NASA Space Apps Challenge submission! 🚀**
