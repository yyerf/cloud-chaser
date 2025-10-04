# 📚 CloudChaser VPS Deployment Documentation

**Complete deployment package for CloudChaser on production VPS**

---

## 📁 Files in This Package

This deployment package contains everything you need to deploy CloudChaser to a production VPS:

### 🚀 Main Deployment Guide
**`VPS_DEPLOYMENT_GUIDE.md`** - Complete step-by-step deployment instructions
- Server provisioning and setup
- Backend deployment (Laravel)
- Database configuration
- SSL certificate installation
- Frontend configuration (Flutter)
- Security hardening
- Monitoring and maintenance
- Troubleshooting guide

### ☁️ CloudPanel Deployment Guide (NEW!)
**`CLOUDPANEL_DEPLOYMENT.md`** - Simplified deployment using CloudPanel
- **Your VPS has CloudPanel!** Use this for easier deployment
- Web-based GUI management
- One-click SSL certificates
- Automatic site setup
- Built-in database manager
- File manager included
- **Deployment time: 45 minutes** (vs 2-3 hours manual)

### ✅ Quick Start Checklist
**`DEPLOYMENT_CHECKLIST.md`** - Interactive checklist for deployment
- Phase-by-phase deployment steps
- Verification points at each stage
- Common issues and solutions
- Useful commands reference
- Emergency contacts section

### 🔧 Configuration Templates
**`ENV_CONFIG_TEMPLATES.md`** - All configuration file templates

### 🌩️ CloudPanel Quick Reference
**`CLOUDPANEL_QUICK_REFERENCE.md`** - CloudPanel-specific deployment guide (if your VPS has CloudPanel)
- Backend `.env` (production & development)
- Frontend `.env` (production & development)
- Nginx configuration
- Supervisor configuration
- MySQL optimization
- PHP-FPM tuning
- Backup scripts

### ⚡ Automated Deployment Script
**`deploy.sh`** - Bash script for automated deployment
- One-command deployment option
- Installs all dependencies
- Configures all services
- Sets up database
- Configures Nginx
- Starts queue workers

---

## 🎯 Quick Start

### Option 1: CloudPanel Deployment (⚡ FASTEST - Recommended!)

**Your VPS has CloudPanel installed - use this for easiest deployment!**

1. **Open CloudPanel guide:**
   ```bash
   # Read this first:
   CLOUDPANEL_DEPLOYMENT.md
   ```

2. **Access CloudPanel:**
   ```
   https://YOUR_VPS_IP:8443
   ```

3. **Follow the CloudPanel guide:**
   - Create site via web interface
   - Deploy application
   - Configure SSL with one click
   - Done in ~45 minutes!

**Estimated Time:** 45 minutes

---

### Option 2: Manual Deployment (For Full Control)

1. **Read the full guide first:**
   ```bash
   # Open and read:
   VPS_DEPLOYMENT_GUIDE.md
   ```

2. **Follow the checklist:**
   ```bash
   # Print or open:
   DEPLOYMENT_CHECKLIST.md
   ```

3. **Use configuration templates:**
   ```bash
   # Reference when needed:
   ENV_CONFIG_TEMPLATES.md
   ```

**Estimated Time:** 2-3 hours for complete setup

### Option 3: Automated Deployment (For Experienced Users)

1. **Copy deployment script to VPS:**
   ```bash
   scp deploy.sh root@YOUR_VPS_IP:/root/
   ```

2. **SSH into VPS:**
   ```bash
   ssh root@YOUR_VPS_IP
   ```

3. **Edit configuration in script:**
   ```bash
   nano deploy.sh
   # Update: DOMAIN, DB_PASSWORD, GIT_REPO
   ```

4. **Run deployment script:**
   ```bash
   chmod +x deploy.sh
   ./deploy.sh
   ```

**Estimated Time:** 30-45 minutes (automated)

---

## 📋 Prerequisites

Before starting deployment, ensure you have:

### Infrastructure
- [ ] **VPS Server** (Ubuntu 22.04 or 24.04 LTS)
  - Minimum: 2 CPU cores, 4GB RAM, 40GB SSD
  - Recommended: 4 CPU cores, 8GB RAM, 80GB SSD
  - **Your VPS has CloudPanel installed** - easier deployment option available!
- [ ] **Root or sudo access** to VPS
- [ ] **SSH access** configured
- [ ] **CloudPanel access** (https://YOUR_VPS_IP:8443) - optional but recommended

### Domain & DNS
- [ ] **Domain name** registered (optional but recommended)
- [ ] **DNS access** to configure A records

### API Keys
- [ ] **Google Maps API Key**
  - You have: `AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo`
  - Enable: Maps SDK for Android, Maps SDK for iOS, Places API
- [ ] **Weather API Key**
  - Get from: OpenWeatherMap.org or WeatherAPI.com
  - Free tier available

### Local Setup
- [ ] **Flutter SDK** installed (for building mobile app)
- [ ] **Git** configured
- [ ] **Repository access** (https://github.com/LemuelAbellana/NASASpaceAppsChallenge)

---

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                   Mobile App (Flutter)              │
│                                                     │
│  - Login/Register                                  │
│  - Event Management                                │
│  - Date Proposals & Voting                         │
│  - Weather Forecasts                               │
└──────────────────┬──────────────────────────────────┘
                   │ HTTPS
                   │ (SSL/TLS)
                   ▼
┌─────────────────────────────────────────────────────┐
│              Nginx Web Server (Port 443)            │
│                                                     │
│  - SSL Termination (Let's Encrypt)                 │
│  - Reverse Proxy                                   │
│  - Static File Serving                             │
│  - Request Routing                                 │
└──────────────────┬──────────────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────────────┐
│            Laravel Backend (PHP 8.2)                │
│                                                     │
│  - RESTful API                                     │
│  - Sanctum Authentication                          │
│  - Business Logic                                  │
│  - Queue Processing                                │
└──────┬────────────────────┬─────────────────────────┘
       │                    │
       ▼                    ▼
┌──────────────┐    ┌──────────────────┐
│  MySQL DB    │    │  Supervisor      │
│              │    │  (Queue Workers) │
│  - Users     │    │                  │
│  - Events    │    │  - Weather API   │
│  - Proposals │    │  - Notifications │
│  - Votes     │    │  - Background    │
└──────────────┘    └──────────────────┘
```

---

## 🔐 Security Features Implemented

- ✅ **HTTPS/SSL** - Let's Encrypt SSL certificates
- ✅ **Firewall** - UFW configured (SSH, HTTP, HTTPS only)
- ✅ **Fail2Ban** - Automatic IP blocking for failed logins
- ✅ **Laravel Sanctum** - Token-based API authentication
- ✅ **Password Hashing** - Bcrypt with 12 rounds
- ✅ **CORS Protection** - Configured allowed origins
- ✅ **SQL Injection Protection** - Laravel ORM/Eloquent
- ✅ **XSS Protection** - Security headers configured
- ✅ **Rate Limiting** - API throttling enabled
- ✅ **Audit Logging** - Security events tracked
- ✅ **Environment Isolation** - .env files not committed
- ✅ **Database Backups** - Daily automated backups

---

## 📊 What Gets Deployed

### Backend (Laravel 12)
- **12 Models** with full relationships
- **17 Database migrations**
- **4 Controllers** (Auth, Event, ComfortProfile, DateProposal)
- **16 API endpoints** (authenticated + public)
- **2 Middleware** (Role-based access, Audit logging)
- **Queue workers** for background jobs
- **Laravel Scheduler** for cron tasks

### Frontend (Flutter 3.8+)
- **4 Services** (API, Auth, Event, Weather)
- **Multiple screens** (Login, Dashboard, Events, etc.)
- **Material Design 3** UI
- **Google Maps integration**
- **Real-time updates**

### Infrastructure
- **Nginx** - Web server and reverse proxy
- **MySQL** - Production database
- **Supervisor** - Queue worker management
- **Certbot** - SSL certificate automation
- **UFW** - Firewall configuration
- **Fail2Ban** - Intrusion prevention

---

## 📈 Performance Optimizations

### PHP/Laravel
- ✅ OPcache enabled (10,000 files cached)
- ✅ Config/Route/View caching
- ✅ Composer autoloader optimization
- ✅ Database connection pooling
- ✅ Query result caching

### Nginx
- ✅ Gzip compression enabled
- ✅ Static file caching (30 days)
- ✅ FastCGI caching
- ✅ HTTP/2 enabled
- ✅ Buffer sizes optimized

### Database
- ✅ InnoDB buffer pool (1GB)
- ✅ Query cache configured
- ✅ Slow query logging
- ✅ Index optimization
- ✅ Connection limits set

### Queue System
- ✅ 2 worker processes
- ✅ Auto-restart on failure
- ✅ Max execution time limits
- ✅ Failed job handling

---

## 🔍 Monitoring & Logging

### Log Locations
```bash
# Laravel application logs
/var/www/cloudchaser/backend/storage/logs/laravel.log

# Nginx access logs
/var/log/nginx/cloudchaser-access.log

# Nginx error logs
/var/log/nginx/cloudchaser-error.log

# Queue worker logs
/var/www/cloudchaser/backend/storage/logs/worker.log

# MySQL slow query log
/var/log/mysql/slow-query.log

# PHP-FPM logs
/var/log/php8.2-fpm.log

# Backup logs
/var/log/cloudchaser-backup.log
```

### Monitoring Commands
```bash
# Real-time log monitoring
tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log

# Check all services status
sudo systemctl status nginx php8.2-fpm mysql
sudo supervisorctl status

# Monitor server resources
htop      # CPU/Memory usage
df -h     # Disk space
free -m   # Memory usage

# Check database connections
mysql -u cloudchaser_user -p -e "SHOW PROCESSLIST"

# Monitor queue jobs
cd /var/www/cloudchaser/backend
php artisan queue:monitor
```

---

## 🛠️ Maintenance Tasks

### Daily
- [ ] Check error logs for critical issues
- [ ] Monitor server resources (CPU, RAM, Disk)
- [ ] Verify backups completed successfully

### Weekly
- [ ] Review slow query logs
- [ ] Check SSL certificate expiration
- [ ] Update packages if security patches available
- [ ] Review audit logs for suspicious activity

### Monthly
- [ ] Test backup restoration
- [ ] Review and rotate logs
- [ ] Update Laravel dependencies
- [ ] Performance tuning based on metrics
- [ ] Security audit

### As Needed
- [ ] Scale server resources if needed
- [ ] Add more queue workers if backlog grows
- [ ] Implement caching strategies
- [ ] Database optimization and indexing

---

## 🆘 Getting Help

### Documentation Resources
1. **Laravel Documentation:** https://laravel.com/docs
2. **Flutter Documentation:** https://docs.flutter.dev
3. **Nginx Documentation:** https://nginx.org/en/docs/
4. **Ubuntu Server Guide:** https://ubuntu.com/server/docs

### Common Issues
- Check `VPS_DEPLOYMENT_GUIDE.md` - Troubleshooting section
- Check `DEPLOYMENT_CHECKLIST.md` - Common Issues & Solutions
- Review logs in `/var/www/cloudchaser/backend/storage/logs/`

### Support Channels
- **GitHub Issues:** https://github.com/LemuelAbellana/NASASpaceAppsChallenge/issues
- **Laravel Community:** https://laracasts.com/discuss
- **Flutter Community:** https://flutter.dev/community

---

## 📝 Post-Deployment Tasks

After successful deployment:

1. **Test all API endpoints**
   - User registration/login
   - Event creation
   - Date proposals
   - Voting system
   
2. **Build and distribute Flutter app**
   - Android APK/Bundle
   - iOS IPA (if applicable)
   - Test on physical devices

3. **Configure monitoring**
   - Setup error tracking (Sentry, Bugsnag)
   - Configure uptime monitoring
   - Setup performance monitoring

4. **Document credentials**
   - Store all passwords securely
   - Document API keys and their purposes
   - Save SSL certificate details

5. **Create runbook**
   - Deployment procedures
   - Rollback procedures
   - Incident response plan

---

## 🎯 Deployment Timeline

**Total Time: 2-3 hours (manual) or 30-45 minutes (automated)**

| Phase | Task | Time |
|-------|------|------|
| 1 | Initial Server Setup | 30 min |
| 2 | Application Setup | 20 min |
| 3 | Database Setup | 10 min |
| 4 | Web Server Configuration | 15 min |
| 5 | Domain & SSL Setup | 10 min |
| 6 | Queue Workers & Scheduler | 10 min |
| 7 | Security Configuration | 15 min |
| 8 | Testing & Verification | 10 min |
| 9 | Frontend Configuration | 15 min |
| 10 | Backup & Monitoring | 10 min |

---

## ✅ Success Criteria

Your deployment is successful when:

- ✅ API endpoint responds: `https://api.yourdomain.com/api/test`
- ✅ SSL certificate is valid (green lock in browser)
- ✅ User registration works via API
- ✅ User login works and returns token
- ✅ Database has all 17 tables created
- ✅ Queue workers are running (check with `supervisorctl status`)
- ✅ Logs are being written (no critical errors)
- ✅ Backups are scheduled and working
- ✅ Flutter app connects and authenticates successfully
- ✅ All services restart automatically after reboot

---

## 🚀 Ready to Deploy?

1. **Start here:** Open `DEPLOYMENT_CHECKLIST.md`
2. **Reference:** Keep `VPS_DEPLOYMENT_GUIDE.md` open
3. **Copy configs:** Use templates from `ENV_CONFIG_TEMPLATES.md`
4. **Or automate:** Run `deploy.sh` for quick setup

---

## 📞 Emergency Procedures

### If Something Goes Wrong:

1. **Check logs immediately:**
   ```bash
   tail -f /var/www/cloudchaser/backend/storage/logs/laravel.log
   tail -f /var/log/nginx/cloudchaser-error.log
   ```

2. **Restart services:**
   ```bash
   sudo systemctl restart nginx php8.2-fpm mysql
   sudo supervisorctl restart cloudchaser-worker:*
   ```

3. **Restore from backup (if needed):**
   ```bash
   # Database restore
   gunzip < /var/backups/cloudchaser/db_YYYYMMDD_HHMMSS.sql.gz | mysql -u cloudchaser_user -p cloudchaser_db
   
   # Application restore
   cd /var/www
   tar -xzf /var/backups/cloudchaser/app_YYYYMMDD_HHMMSS.tar.gz
   ```

4. **Roll back to previous version:**
   ```bash
   cd /var/www/cloudchaser
   git log --oneline
   git reset --hard <previous-commit-hash>
   ```

---

## 🎉 Final Notes

**CloudChaser** is now ready for production deployment! This package contains everything you need to:

- ✅ Deploy to a VPS in under 3 hours
- ✅ Configure production-grade security
- ✅ Set up automated backups
- ✅ Monitor and maintain the application
- ✅ Build and distribute the mobile app

**Good luck with your NASA Space Apps Challenge submission! 🚀🌍**

---

**Package Version:** 1.0  
**Last Updated:** October 5, 2025  
**Maintained By:** CloudChaser Team  
**License:** MIT
