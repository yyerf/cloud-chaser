# 🚀 CloudChaser VPS Quick Start Checklist

**Use this checklist to deploy CloudChaser step-by-step on your VPS**

**🌩️ NOTE: Your VPS has CloudPanel installed!**  
You can use CloudPanel's web interface for easier deployment or follow manual SSH steps below.

---

## ✅ Pre-Deployment Checklist

### Before You Start:

- [ ] VPS server provisioned (Ubuntu 22.04/24.04 LTS)
- [ ] **CloudPanel installed and accessible** (https://YOUR_VPS_IP:8443)
- [ ] Root or sudo access to VPS
- [ ] Domain name registered (optional but recommended)
- [ ] SSH access configured
- [ ] Google Maps API Key obtained
- [ ] Weather API Key obtained (OpenWeatherMap, WeatherAPI.com, etc.)
- [ ] Project cloned/pulled from GitHub locally

---

## 🌩️ CloudPanel Quick Path (Recommended)

**If you want to use CloudPanel's web interface:**

- [ ] **Access CloudPanel:** https://YOUR_VPS_IP:8443
- [ ] **Create new site** with domain `api.yourdomain.com`
- [ ] **Select PHP 8.2** as version
- [ ] **Follow CloudPanel-specific steps** in VPS_DEPLOYMENT_GUIDE.md
- [ ] **Use CloudPanel's SSL wizard** for automatic HTTPS
- [ ] **Create database** via CloudPanel interface

**Or continue with manual deployment below:**

---

## 📝 VPS Information Sheet

**Fill this out before starting:**

```
VPS IP Address: _________________
VPS Username: root (or _________)
VPS Password/SSH Key: ___________

CloudPanel URL: https://VPS_IP:8443
CloudPanel Username: ___________
CloudPanel Password: ___________

Domain Name: ____________________
  └─ API Subdomain: api.__________.com

Database Name: cloudchaser_db
Database Username: cloudchaser_user
Database Password: _________________ (generate strong password)

Google Maps API Key: AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
Weather API Key: _________________
```

---

## 🔧 Deployment Steps

### Phase 1: Initial Server Setup (30 minutes)

- [ ] **1.1** Connect to VPS via SSH
  ```bash
  ssh root@YOUR_VPS_IP
  ```

- [ ] **1.2** Update system packages
  ```bash
  sudo apt update && sudo apt upgrade -y
  ```

- [ ] **1.3** Install basic utilities
  ```bash
  sudo apt install -y curl git unzip wget software-properties-common
  ```

- [ ] **1.4** Install PHP 8.2+
  ```bash
  sudo add-apt-repository ppa:ondrej/php -y
  sudo apt update
  sudo apt install -y php8.2 php8.2-fpm php8.2-cli php8.2-common php8.2-mysql php8.2-zip php8.2-gd php8.2-mbstring php8.2-curl php8.2-xml php8.2-bcmath php8.2-intl php8.2-sqlite3
  ```
  - [ ] Verify: `php -v` should show PHP 8.2.x

- [ ] **1.5** Install Composer
  ```bash
  curl -sS https://getcomposer.org/installer | php
  sudo mv composer.phar /usr/local/bin/composer
  sudo chmod +x /usr/local/bin/composer
  ```
  - [ ] Verify: `composer --version`

- [ ] **1.6** Install Nginx
  ```bash
  sudo apt install -y nginx
  sudo systemctl start nginx
  sudo systemctl enable nginx
  ```
  - [ ] Verify: Visit `http://YOUR_VPS_IP` in browser (should see Nginx welcome page)

- [ ] **1.7** Install MySQL
  ```bash
  sudo apt install -y mysql-server
  sudo mysql_secure_installation
  ```
  - [ ] Set root password: **YES**
  - [ ] Remove anonymous users: **YES**
  - [ ] Disallow root login remotely: **YES**
  - [ ] Remove test database: **YES**
  - [ ] Reload privilege tables: **YES**

- [ ] **1.8** Install Node.js
  ```bash
  curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
  sudo apt install -y nodejs
  ```
  - [ ] Verify: `node -v` and `npm -v`

- [ ] **1.9** Install Supervisor
  ```bash
  sudo apt install -y supervisor
  sudo systemctl start supervisor
  sudo systemctl enable supervisor
  ```

---

### Phase 2: Application Setup (20 minutes)

- [ ] **2.1** Create application user
  ```bash
  sudo adduser cloudchaser
  sudo usermod -aG www-data cloudchaser
  ```

- [ ] **2.2** Clone repository
  ```bash
  cd /var/www
  sudo git clone https://github.com/LemuelAbellana/NASASpaceAppsChallenge.git cloudchaser
  sudo chown -R cloudchaser:www-data /var/www/cloudchaser
  ```

- [ ] **2.3** Install backend dependencies
  ```bash
  cd /var/www/cloudchaser/backend
  sudo -u cloudchaser composer install --optimize-autoloader --no-dev
  sudo -u cloudchaser npm install
  sudo -u cloudchaser npm run build
  ```

- [ ] **2.4** Copy and configure .env file
  ```bash
  cd /var/www/cloudchaser/backend
  cp .env.example .env
  nano .env
  ```
  - [ ] Update `APP_ENV=production`
  - [ ] Update `APP_DEBUG=false`
  - [ ] Update `APP_URL=https://api.yourdomain.com`
  - [ ] Update `DB_CONNECTION=mysql`
  - [ ] Update `DB_DATABASE=cloudchaser_db`
  - [ ] Update `DB_USERNAME=cloudchaser_user`
  - [ ] Update `DB_PASSWORD=YOUR_SECURE_PASSWORD`
  - [ ] Update `GOOGLE_MAPS_API_KEY=your_key`
  - [ ] Update `WEATHER_API_KEY=your_key`
  - [ ] Save and exit (Ctrl+X, Y, Enter)

- [ ] **2.5** Generate application key
  ```bash
  php artisan key:generate
  ```

- [ ] **2.6** Set proper permissions
  ```bash
  sudo chown -R cloudchaser:www-data /var/www/cloudchaser
  sudo chmod -R 775 /var/www/cloudchaser/backend/storage
  sudo chmod -R 775 /var/www/cloudchaser/backend/bootstrap/cache
  ```

---

### Phase 3: Database Setup (10 minutes)

- [ ] **3.1** Create database and user
  ```bash
  sudo mysql -u root -p
  ```
  
  ```sql
  CREATE DATABASE cloudchaser_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE USER 'cloudchaser_user'@'localhost' IDENTIFIED BY 'YOUR_SECURE_PASSWORD';
  GRANT ALL PRIVILEGES ON cloudchaser_db.* TO 'cloudchaser_user'@'localhost';
  FLUSH PRIVILEGES;
  EXIT;
  ```

- [ ] **3.2** Run migrations
  ```bash
  cd /var/www/cloudchaser/backend
  php artisan migrate --force
  ```
  - [ ] Verify: Should see 17 migrations executed successfully

- [ ] **3.3** (Optional) Seed database
  ```bash
  php artisan db:seed --force
  ```

---

### Phase 4: Web Server Configuration (15 minutes)

- [ ] **4.1** Create Nginx configuration
  ```bash
  sudo nano /etc/nginx/sites-available/cloudchaser
  ```
  - [ ] Copy configuration from `ENV_CONFIG_TEMPLATES.md`
  - [ ] Replace `api.yourdomain.com` with your actual domain
  - [ ] Save and exit

- [ ] **4.2** Enable site
  ```bash
  sudo ln -s /etc/nginx/sites-available/cloudchaser /etc/nginx/sites-enabled/
  sudo rm /etc/nginx/sites-enabled/default
  ```

- [ ] **4.3** Test Nginx configuration
  ```bash
  sudo nginx -t
  ```
  - [ ] Should see "syntax is ok" and "test is successful"

- [ ] **4.4** Reload Nginx
  ```bash
  sudo systemctl reload nginx
  ```

---

### Phase 5: Domain & SSL Setup (10 minutes)

- [ ] **5.1** Point domain to VPS
  - [ ] Go to your domain registrar (GoDaddy, Namecheap, etc.)
  - [ ] Add A record: `api` → `YOUR_VPS_IP`
  - [ ] Wait 5-30 minutes for DNS propagation
  - [ ] Verify: `ping api.yourdomain.com` should resolve to VPS IP

- [ ] **5.2** Install Certbot
  ```bash
  sudo apt install -y certbot python3-certbot-nginx
  ```

- [ ] **5.3** Obtain SSL certificate
  ```bash
  sudo certbot --nginx -d api.yourdomain.com
  ```
  - [ ] Enter email address
  - [ ] Agree to Terms of Service
  - [ ] Choose to redirect HTTP to HTTPS: **Yes**

- [ ] **5.4** Test SSL auto-renewal
  ```bash
  sudo certbot renew --dry-run
  ```
  - [ ] Should complete without errors

---

### Phase 6: Queue Workers & Scheduler (10 minutes)

- [ ] **6.1** Configure Supervisor for queue workers
  ```bash
  sudo nano /etc/supervisor/conf.d/cloudchaser-worker.conf
  ```
  - [ ] Copy configuration from `ENV_CONFIG_TEMPLATES.md`
  - [ ] Save and exit

- [ ] **6.2** Start queue workers
  ```bash
  sudo supervisorctl reread
  sudo supervisorctl update
  sudo supervisorctl start cloudchaser-worker:*
  ```

- [ ] **6.3** Verify workers are running
  ```bash
  sudo supervisorctl status
  ```
  - [ ] Should show workers in RUNNING state

- [ ] **6.4** Setup Laravel scheduler
  ```bash
  sudo crontab -e -u cloudchaser
  ```
  - [ ] Add line: `* * * * * cd /var/www/cloudchaser/backend && php artisan schedule:run >> /dev/null 2>&1`
  - [ ] Save and exit

---

### Phase 7: Security Configuration (15 minutes)

- [ ] **7.1** Configure firewall
  ```bash
  sudo apt install -y ufw
  sudo ufw allow 22/tcp
  sudo ufw allow 80/tcp
  sudo ufw allow 443/tcp
  sudo ufw enable
  ```

- [ ] **7.2** Install Fail2Ban
  ```bash
  sudo apt install -y fail2ban
  sudo systemctl start fail2ban
  sudo systemctl enable fail2ban
  ```

- [ ] **7.3** Cache Laravel configuration
  ```bash
  cd /var/www/cloudchaser/backend
  php artisan config:cache
  php artisan route:cache
  php artisan view:cache
  ```

- [ ] **7.4** Verify .env security settings
  - [ ] `APP_DEBUG=false`
  - [ ] `APP_ENV=production`
  - [ ] `LOG_LEVEL=error`

---

### Phase 8: Testing & Verification (10 minutes)

- [ ] **8.1** Test API endpoint
  ```bash
  curl https://api.yourdomain.com/api/test
  ```
  - [ ] Should return JSON: `{"message":"Backend is working!","timestamp":"..."}`

- [ ] **8.2** Test HTTPS
  - [ ] Visit `https://api.yourdomain.com` in browser
  - [ ] Check SSL certificate (should show green lock icon)

- [ ] **8.3** Test database connection
  ```bash
  cd /var/www/cloudchaser/backend
  php artisan tinker
  # Run: \App\Models\User::count()
  # Should not error
  ```

- [ ] **8.4** Check logs for errors
  ```bash
  tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log
  tail -f /var/log/nginx/cloudchaser-error.log
  ```
  - [ ] No critical errors

- [ ] **8.5** Test user registration via API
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
  - [ ] Should return user data with token

---

### Phase 9: Frontend Configuration (15 minutes)

**On your local machine:**

- [ ] **9.1** Update frontend .env file
  ```bash
  # In frontend/.env
  API_BASE_URL=https://api.yourdomain.com/api
  GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
  ```

- [ ] **9.2** Update API service
  ```dart
  // In frontend/lib/services/api_service.dart
  static const String baseUrl = 'https://api.yourdomain.com/api';
  ```

- [ ] **9.3** Build Flutter app (Android)
  ```bash
  cd frontend
  flutter pub get
  flutter build apk --release
  ```
  - [ ] APK location: `build/app/outputs/flutter-apk/app-release.apk`

- [ ] **9.4** Test app on device
  - [ ] Install APK on Android device
  - [ ] Open app
  - [ ] Try registering a new user
  - [ ] Verify connection to VPS API

---

### Phase 10: Backup & Monitoring Setup (10 minutes)

- [ ] **10.1** Create backup script
  ```bash
  sudo nano /usr/local/bin/backup-cloudchaser.sh
  ```
  - [ ] Copy script from `ENV_CONFIG_TEMPLATES.md`
  - [ ] Update database password
  - [ ] Make executable: `sudo chmod +x /usr/local/bin/backup-cloudchaser.sh`

- [ ] **10.2** Schedule daily backups
  ```bash
  sudo crontab -e
  # Add: 0 2 * * * /usr/local/bin/backup-cloudchaser.sh >> /var/log/cloudchaser-backup.log 2>&1
  ```

- [ ] **10.3** Test backup script
  ```bash
  sudo /usr/local/bin/backup-cloudchaser.sh
  ```
  - [ ] Check backups: `ls -lh /var/backups/cloudchaser/`

---

## 🎉 Post-Deployment Verification

### Final Checks:

- [ ] API is accessible via HTTPS
- [ ] SSL certificate is valid
- [ ] User registration works
- [ ] User login works
- [ ] Database is populated
- [ ] Queue workers are running
- [ ] Logs are being written
- [ ] Backups are scheduled
- [ ] Firewall is active
- [ ] Flutter app connects successfully

---

## 📊 Useful Commands Reference

### Service Management:
```bash
# Restart all services
sudo systemctl restart nginx
sudo systemctl restart php8.2-fpm
sudo systemctl restart mysql
sudo supervisorctl restart cloudchaser-worker:*

# Check service status
sudo systemctl status nginx
sudo systemctl status php8.2-fpm
sudo systemctl status mysql
sudo supervisorctl status
```

### Laravel Commands:
```bash
cd /var/www/cloudchaser/backend

# Clear caches
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear

# Rebuild caches
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run migrations
php artisan migrate --force

# Check queue
php artisan queue:work --once
```

### Log Monitoring:
```bash
# Laravel logs
tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log

# Nginx error logs
tail -f /var/log/nginx/cloudchaser-error.log

# Nginx access logs
tail -f /var/log/nginx/cloudchaser-access.log

# Worker logs
tail -f /var/www/cloudchaser/backend/storage/logs/worker.log
```

### Troubleshooting:
```bash
# Check disk space
df -h

# Check memory usage
free -m

# Check CPU usage
top

# Check process list
ps aux | grep php
ps aux | grep nginx

# Test database connection
mysql -u cloudchaser_user -p cloudchaser_db -e "SELECT 1"

# Test Nginx config
sudo nginx -t

# Check SSL certificate
sudo certbot certificates
```

---

## 🚨 Common Issues & Solutions

### Issue: 500 Internal Server Error
**Solution:**
```bash
# Check Laravel logs
tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log

# Fix permissions
sudo chown -R cloudchaser:www-data /var/www/cloudchaser
sudo chmod -R 775 /var/www/cloudchaser/backend/storage
```

### Issue: Database connection failed
**Solution:**
```bash
# Verify MySQL is running
sudo systemctl status mysql

# Check .env database credentials
cat /var/www/cloudchaser/backend/.env | grep DB_

# Test connection manually
mysql -u cloudchaser_user -p cloudchaser_db
```

### Issue: SSL certificate error
**Solution:**
```bash
# Renew certificate
sudo certbot renew

# Check certificate status
sudo certbot certificates

# Force renewal
sudo certbot renew --force-renewal
```

### Issue: Queue workers not running
**Solution:**
```bash
# Check supervisor status
sudo supervisorctl status

# Restart workers
sudo supervisorctl restart cloudchaser-worker:*

# Check worker logs
tail -f /var/www/cloudchaser/backend/storage/logs/worker.log
```

---

## 📞 Emergency Contacts

**VPS Provider Support:** ___________________  
**Domain Registrar Support:** ___________________  
**Your Team Lead:** ___________________  

---

## ✅ Completion Checklist

- [ ] All deployment phases completed
- [ ] All tests passed
- [ ] SSL certificate installed and valid
- [ ] Backups configured and tested
- [ ] Monitoring setup complete
- [ ] Documentation reviewed
- [ ] Team notified of deployment
- [ ] Flutter app distributed to testers

---

**🎊 Congratulations! CloudChaser is now live on your VPS!**

**API Endpoint:** `https://api.yourdomain.com/api`  
**Test URL:** `https://api.yourdomain.com/api/test`

**Deployment Date:** ___________________  
**Deployed By:** ___________________  
**Version:** 1.0.0

---

**Next Steps:**
1. Monitor logs for first 24 hours
2. Gather user feedback
3. Plan feature iterations
4. Submit to NASA Space Apps Challenge! 🚀
