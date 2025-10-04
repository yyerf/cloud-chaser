# 🔧 CloudChaser Environment Configuration Templates

This document contains all environment configuration templates needed for deploying CloudChaser.

**🌩️ CloudPanel Users:** If using CloudPanel, some paths and configurations may differ:
- Default site path: `/home/cloudchaser/htdocs/api.yourdomain.com/`
- Nginx configs: Managed via CloudPanel interface
- PHP-FPM: Automatically configured by CloudPanel
- SSL: Use CloudPanel's built-in Let's Encrypt integration

---

## 📋 Table of Contents

1. [Backend .env (Production)](#backend-env-production)
2. [Backend .env (Development)](#backend-env-development)
3. [Frontend .env (Production)](#frontend-env-production)
4. [Frontend .env (Development)](#frontend-env-development)
5. [Nginx Configuration](#nginx-configuration)
6. [Supervisor Configuration](#supervisor-configuration)
7. [MySQL Configuration](#mysql-configuration)

---

## Backend .env (Production)

**Location:** `backend/.env`

```bash
# Application Settings
APP_NAME="CloudChaser"
APP_ENV=production
APP_KEY=base64:GENERATE_THIS_WITH_php_artisan_key:generate
APP_DEBUG=false
APP_URL=https://api.yourdomain.com

APP_LOCALE=en
APP_FALLBACK_LOCALE=en
APP_FAKER_LOCALE=en_US

APP_MAINTENANCE_DRIVER=file
PHP_CLI_SERVER_WORKERS=4
BCRYPT_ROUNDS=12

# Logging Configuration
LOG_CHANNEL=daily
LOG_STACK=single
LOG_DEPRECATIONS_CHANNEL=null
LOG_LEVEL=error

# Database Configuration - MySQL Production
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=cloudchaser_db
DB_USERNAME=cloudchaser_user
DB_PASSWORD=YOUR_SECURE_PASSWORD_HERE_32_CHARACTERS_MIN

# Session & Cache Configuration
SESSION_DRIVER=database
SESSION_LIFETIME=120
SESSION_ENCRYPT=false
SESSION_PATH=/
SESSION_DOMAIN=null

# Queue & Broadcasting
BROADCAST_CONNECTION=log
QUEUE_CONNECTION=database

# Cache Configuration
CACHE_STORE=database
CACHE_PREFIX=cloudchaser_

# Filesystem
FILESYSTEM_DISK=local

# Redis (Optional - for better performance)
# REDIS_CLIENT=phpredis
# REDIS_HOST=127.0.0.1
# REDIS_PASSWORD=null
# REDIS_PORT=6379

# Mail Configuration (Production)
MAIL_MAILER=smtp
MAIL_HOST=smtp.gmail.com
MAIL_PORT=587
MAIL_USERNAME=your-email@gmail.com
MAIL_PASSWORD=your-app-specific-password
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS=noreply@cloudchaser.app
MAIL_FROM_NAME="${APP_NAME}"

# API Keys - CRITICAL
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
WEATHER_API_KEY=YOUR_OPENWEATHER_API_KEY_HERE
NASA_API_KEY=YOUR_NASA_API_KEY_HERE

# Sanctum Configuration
SANCTUM_STATEFUL_DOMAINS=yourdomain.com,api.yourdomain.com,localhost:3000

# Frontend Configuration (for CORS)
FRONTEND_URL=https://yourdomain.com
FRONTEND_APP_URL=https://app.yourdomain.com

# AWS S3 Configuration (Optional - for file uploads)
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
AWS_DEFAULT_REGION=us-east-1
AWS_BUCKET=
AWS_USE_PATH_STYLE_ENDPOINT=false

# Vite
VITE_APP_NAME="${APP_NAME}"
VITE_PUSHER_APP_KEY="${PUSHER_APP_KEY}"
VITE_PUSHER_HOST="${PUSHER_HOST}"
VITE_PUSHER_PORT="${PUSHER_PORT}"
VITE_PUSHER_SCHEME="${PUSHER_SCHEME}"
VITE_PUSHER_APP_CLUSTER="${PUSHER_APP_CLUSTER}"

# Security
RATE_LIMIT_PER_MINUTE=60
API_RATE_LIMIT=100

# Feature Flags
ENABLE_WEATHER_CACHING=true
ENABLE_EMAIL_NOTIFICATIONS=true
ENABLE_AUDIT_LOGGING=true

# Third-party Services
SENTRY_LARAVEL_DSN=
GOOGLE_ANALYTICS_ID=
```

---

## Backend .env (Development)

**Location:** `backend/.env`

```bash
# Application Settings
APP_NAME="CloudChaser Dev"
APP_ENV=local
APP_KEY=base64:GENERATE_THIS_WITH_php_artisan_key:generate
APP_DEBUG=true
APP_URL=http://localhost:8000

APP_LOCALE=en
APP_FALLBACK_LOCALE=en
APP_FAKER_LOCALE=en_US

PHP_CLI_SERVER_WORKERS=4
BCRYPT_ROUNDS=12

# Logging
LOG_CHANNEL=stack
LOG_STACK=single
LOG_DEPRECATIONS_CHANNEL=null
LOG_LEVEL=debug

# Database - SQLite for Development
DB_CONNECTION=sqlite
# DB_HOST=127.0.0.1
# DB_PORT=3306
# DB_DATABASE=cloudchaser_db
# DB_USERNAME=root
# DB_PASSWORD=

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

# Mail - Log driver for development
MAIL_MAILER=log
MAIL_HOST=127.0.0.1
MAIL_PORT=2525
MAIL_USERNAME=null
MAIL_PASSWORD=null
MAIL_FROM_ADDRESS="hello@cloudchaser.test"
MAIL_FROM_NAME="${APP_NAME}"

# API Keys
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
WEATHER_API_KEY=your-dev-api-key
NASA_API_KEY=DEMO_KEY

# Sanctum
SANCTUM_STATEFUL_DOMAINS=localhost,localhost:3000,127.0.0.1,127.0.0.1:8000

# Frontend
FRONTEND_URL=http://localhost:3000

VITE_APP_NAME="${APP_NAME}"
```

---

## Frontend .env (Production)

**Location:** `frontend/.env`

```bash
# API Configuration
API_BASE_URL=https://api.yourdomain.com/api

# Google Maps API Key
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo

# App Configuration
APP_NAME=CloudChaser
APP_VERSION=1.0.0

# Feature Flags
ENABLE_ANALYTICS=true
ENABLE_CRASHLYTICS=true

# Analytics
GOOGLE_ANALYTICS_ID=G-XXXXXXXXXX

# Environment
ENVIRONMENT=production
```

---

## Frontend .env (Development)

**Location:** `frontend/.env`

```bash
# API Configuration - Use your computer's IP for physical devices
# For Android Emulator: use 10.0.2.2:8000
# For iOS Simulator: use localhost:8000
# For Physical Device: use your computer's local IP (e.g., 192.168.1.100:8000)
API_BASE_URL=http://localhost:8000/api

# Google Maps API Key
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo

# App Configuration
APP_NAME=CloudChaser Dev
APP_VERSION=1.0.0-dev

# Feature Flags
ENABLE_ANALYTICS=false
ENABLE_CRASHLYTICS=false

# Environment
ENVIRONMENT=development
```

---

## Nginx Configuration

**Location:** `/etc/nginx/sites-available/cloudchaser`

```nginx
# HTTP Server Block (will redirect to HTTPS)
server {
    listen 80;
    listen [::]:80;
    
    server_name api.yourdomain.com;
    
    # Redirect all HTTP to HTTPS
    return 301 https://$server_name$request_uri;
}

# HTTPS Server Block
server {
    listen 443 ssl http2;
    listen [::]:443 ssl http2;
    
    server_name api.yourdomain.com;
    
    # SSL Configuration (managed by Certbot)
    ssl_certificate /etc/letsencrypt/live/api.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.yourdomain.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;
    
    # Root directory
    root /var/www/cloudchaser/backend/public;
    index index.php index.html;

    # Logging
    access_log /var/log/nginx/cloudchaser-access.log;
    error_log /var/log/nginx/cloudchaser-error.log;

    # Security Headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
    add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;
    
    # CORS Headers (if needed)
    add_header Access-Control-Allow-Origin "https://yourdomain.com" always;
    add_header Access-Control-Allow-Methods "GET, POST, PUT, DELETE, OPTIONS" always;
    add_header Access-Control-Allow-Headers "Authorization, Content-Type, Accept" always;

    # Gzip Compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1000;
    gzip_comp_level 6;
    gzip_types text/plain text/css text/xml text/javascript application/json application/javascript application/xml+rss application/rss+xml;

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
        
        # PHP settings
        fastcgi_read_timeout 300;
        fastcgi_buffer_size 128k;
        fastcgi_buffers 4 256k;
        fastcgi_busy_buffers_size 256k;
    }

    # Deny access to hidden files
    location ~ /\.(?!well-known).* {
        deny all;
    }

    # Deny access to sensitive files
    location ~ /\.(env|git|svn|htaccess) {
        deny all;
    }

    # Static file caching
    location ~* \.(jpg|jpeg|gif|png|css|js|ico|xml|svg|woff|woff2|ttf|eot)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
    }

    # File upload size limit
    client_max_body_size 20M;
    client_body_buffer_size 128k;

    # Timeouts
    client_body_timeout 12;
    client_header_timeout 12;
    keepalive_timeout 15;
    send_timeout 10;
}
```

---

## Supervisor Configuration

**Location:** `/etc/supervisor/conf.d/cloudchaser-worker.conf`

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
stdout_logfile_maxbytes=10MB
stdout_logfile_backups=5
stopwaitsecs=3600
startsecs=10
priority=999
```

**Commands to manage workers:**

```bash
# Reload configuration
sudo supervisorctl reread
sudo supervisorctl update

# Start workers
sudo supervisorctl start cloudchaser-worker:*

# Stop workers
sudo supervisorctl stop cloudchaser-worker:*

# Restart workers
sudo supervisorctl restart cloudchaser-worker:*

# Check status
sudo supervisorctl status

# View logs
sudo supervisorctl tail cloudchaser-worker:cloudchaser-worker_00 stdout
```

---

## MySQL Configuration

**Location:** `/etc/mysql/mysql.conf.d/cloudchaser.cnf`

```ini
[mysqld]
# Performance tuning for CloudChaser
max_connections = 200
connect_timeout = 10
wait_timeout = 600
max_allowed_packet = 64M
thread_cache_size = 128
sort_buffer_size = 4M
bulk_insert_buffer_size = 16M
tmp_table_size = 32M
max_heap_table_size = 32M

# Query cache (disabled in MySQL 8.0+)
# query_cache_limit = 128K
# query_cache_size = 64M

# InnoDB settings
innodb_buffer_pool_size = 1G
innodb_log_file_size = 256M
innodb_flush_log_at_trx_commit = 1
innodb_flush_method = O_DIRECT
innodb_file_per_table = 1

# Logging
slow_query_log = 1
slow_query_log_file = /var/log/mysql/slow-query.log
long_query_time = 2

# Character set
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

[client]
default-character-set = utf8mb4
```

**Apply changes:**

```bash
sudo systemctl restart mysql
```

---

## PHP-FPM Configuration

**Location:** `/etc/php/8.2/fpm/pool.d/cloudchaser.conf`

```ini
[cloudchaser]
user = cloudchaser
group = www-data
listen = /var/run/php/php8.2-fpm-cloudchaser.sock
listen.owner = www-data
listen.group = www-data
listen.mode = 0660

pm = dynamic
pm.max_children = 50
pm.start_servers = 5
pm.min_spare_servers = 5
pm.max_spare_servers = 35
pm.max_requests = 500

; PHP settings
php_admin_value[error_log] = /var/log/php8.2-fpm-cloudchaser.log
php_admin_flag[log_errors] = on
php_value[session.save_handler] = files
php_value[session.save_path] = /var/lib/php/sessions
php_value[upload_max_filesize] = 20M
php_value[post_max_size] = 20M
php_value[max_execution_time] = 300
php_value[memory_limit] = 256M

; OPcache settings
php_value[opcache.enable] = 1
php_value[opcache.memory_consumption] = 128
php_value[opcache.interned_strings_buffer] = 8
php_value[opcache.max_accelerated_files] = 10000
php_value[opcache.revalidate_freq] = 2
php_value[opcache.fast_shutdown] = 1
```

**Update Nginx to use this pool:**

```nginx
# In Nginx config, change:
fastcgi_pass unix:/var/run/php/php8.2-fpm-cloudchaser.sock;
```

---

## Backup Script

**Location:** `/usr/local/bin/backup-cloudchaser.sh`

```bash
#!/bin/bash

# CloudChaser Backup Script
# Run daily via cron: 0 2 * * * /usr/local/bin/backup-cloudchaser.sh

# Configuration
BACKUP_DIR="/var/backups/cloudchaser"
APP_DIR="/var/www/cloudchaser"
DB_NAME="cloudchaser_db"
DB_USER="cloudchaser_user"
DB_PASS="YOUR_DB_PASSWORD"
DATE=$(date +%Y%m%d_%H%M%S)
RETENTION_DAYS=7

# Create backup directory
mkdir -p $BACKUP_DIR

# Database backup
echo "Backing up database..."
mysqldump -u $DB_USER -p$DB_PASS $DB_NAME | gzip > $BACKUP_DIR/db_$DATE.sql.gz

# Application files backup
echo "Backing up application files..."
tar -czf $BACKUP_DIR/app_$DATE.tar.gz \
    --exclude='node_modules' \
    --exclude='vendor' \
    --exclude='storage/logs' \
    --exclude='storage/framework/cache' \
    $APP_DIR

# Storage directory backup
echo "Backing up storage directory..."
tar -czf $BACKUP_DIR/storage_$DATE.tar.gz $APP_DIR/backend/storage

# Environment file backup
echo "Backing up .env file..."
cp $APP_DIR/backend/.env $BACKUP_DIR/env_$DATE.bak

# Remove old backups
echo "Cleaning up old backups..."
find $BACKUP_DIR -type f -name "*.gz" -mtime +$RETENTION_DAYS -delete
find $BACKUP_DIR -type f -name "*.bak" -mtime +$RETENTION_DAYS -delete

# Calculate backup size
BACKUP_SIZE=$(du -sh $BACKUP_DIR | cut -f1)

echo "Backup completed: $DATE"
echo "Total backup size: $BACKUP_SIZE"
echo "Location: $BACKUP_DIR"

# Optional: Upload to S3 or remote server
# aws s3 sync $BACKUP_DIR s3://your-bucket/cloudchaser-backups/

exit 0
```

**Make executable and add to cron:**

```bash
sudo chmod +x /usr/local/bin/backup-cloudchaser.sh

# Add to crontab (daily at 2 AM)
sudo crontab -e
# Add: 0 2 * * * /usr/local/bin/backup-cloudchaser.sh >> /var/log/cloudchaser-backup.log 2>&1
```

---

## Environment Variables Checklist

### Required for Backend:
- ✅ `APP_KEY` - Generated via `php artisan key:generate`
- ✅ `APP_URL` - Your production domain
- ✅ `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD` - MySQL credentials
- ✅ `GOOGLE_MAPS_API_KEY` - For location services
- ✅ `WEATHER_API_KEY` - For weather data

### Required for Frontend:
- ✅ `API_BASE_URL` - Backend API URL
- ✅ `GOOGLE_MAPS_API_KEY` - Same as backend

### Optional but Recommended:
- 📧 Mail configuration (for notifications)
- 🔐 AWS S3 credentials (for file uploads)
- 📊 Analytics IDs (Google Analytics, etc.)
- 🐛 Sentry DSN (for error tracking)

---

## Quick Reference

### Generate Strong Passwords:

```bash
# Generate 32-character password
openssl rand -base64 32

# Generate API key
openssl rand -hex 32
```

### Check Configuration:

```bash
# Test Nginx config
sudo nginx -t

# Check PHP-FPM config
sudo php-fpm8.2 -t

# Verify MySQL connection
mysql -u cloudchaser_user -p cloudchaser_db -e "SELECT 1"

# Test Laravel config
cd /var/www/cloudchaser/backend
php artisan config:clear
php artisan config:cache
```

---

**🎉 All configuration templates complete!**

Remember to:
1. **Never commit `.env` files** to version control
2. **Use strong passwords** (32+ characters)
3. **Rotate API keys** regularly
4. **Keep backups** in multiple locations
5. **Test configurations** before deploying
