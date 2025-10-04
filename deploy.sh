#!/bin/bash

###############################################################################
# CloudChaser VPS Quick Deployment Script
# This script automates the deployment process for Ubuntu 22.04/24.04
###############################################################################

set -e  # Exit on error

echo "========================================="
echo "CloudChaser VPS Deployment Script"
echo "========================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration variables (CUSTOMIZE THESE)
DOMAIN="api.yourdomain.com"  # Your domain
DB_NAME="cloudchaser_db"
DB_USER="cloudchaser_user"
DB_PASSWORD=""  # Will prompt if empty
APP_DIR="/var/www/cloudchaser"
GIT_REPO="https://github.com/LemuelAbellana/NASASpaceAppsChallenge.git"

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}→ $1${NC}"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    print_error "Please run as root (use sudo)"
    exit 1
fi

print_info "Starting deployment process..."

# Prompt for database password if not set
if [ -z "$DB_PASSWORD" ]; then
    read -sp "Enter MySQL database password: " DB_PASSWORD
    echo ""
fi

# Step 1: Update system
print_info "Updating system packages..."
apt update && apt upgrade -y
print_success "System updated"

# Step 2: Install basic utilities
print_info "Installing basic utilities..."
apt install -y curl git unzip wget software-properties-common
print_success "Basic utilities installed"

# Step 3: Install PHP 8.2
print_info "Installing PHP 8.2 and extensions..."
add-apt-repository ppa:ondrej/php -y
apt update
apt install -y php8.2 php8.2-fpm php8.2-cli php8.2-common php8.2-mysql \
    php8.2-zip php8.2-gd php8.2-mbstring php8.2-curl php8.2-xml \
    php8.2-bcmath php8.2-intl php8.2-sqlite3
print_success "PHP 8.2 installed"

# Step 4: Install Composer
print_info "Installing Composer..."
curl -sS https://getcomposer.org/installer | php
mv composer.phar /usr/local/bin/composer
chmod +x /usr/local/bin/composer
print_success "Composer installed"

# Step 5: Install Nginx
print_info "Installing Nginx..."
apt install -y nginx
systemctl start nginx
systemctl enable nginx
print_success "Nginx installed and started"

# Step 6: Install MySQL
print_info "Installing MySQL..."
apt install -y mysql-server
print_success "MySQL installed"

# Step 7: Configure MySQL
print_info "Configuring MySQL database..."
mysql -e "CREATE DATABASE ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -e "CREATE USER '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASSWORD}';"
mysql -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"
print_success "MySQL database configured"

# Step 8: Install Node.js
print_info "Installing Node.js..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs
print_success "Node.js installed"

# Step 9: Install Supervisor
print_info "Installing Supervisor..."
apt install -y supervisor
systemctl start supervisor
systemctl enable supervisor
print_success "Supervisor installed"

# Step 10: Create application user
print_info "Creating application user..."
if ! id -u cloudchaser > /dev/null 2>&1; then
    useradd -m -s /bin/bash cloudchaser
    usermod -aG www-data cloudchaser
    print_success "User 'cloudchaser' created"
else
    print_info "User 'cloudchaser' already exists"
fi

# Step 11: Clone repository
print_info "Cloning repository..."
if [ -d "$APP_DIR" ]; then
    print_info "Application directory exists, updating..."
    cd $APP_DIR
    sudo -u cloudchaser git pull
else
    mkdir -p /var/www
    cd /var/www
    sudo -u cloudchaser git clone $GIT_REPO cloudchaser
fi
print_success "Repository cloned/updated"

# Step 12: Install backend dependencies
print_info "Installing backend dependencies..."
cd ${APP_DIR}/backend
sudo -u cloudchaser composer install --optimize-autoloader --no-dev
sudo -u cloudchaser npm install
sudo -u cloudchaser npm run build
print_success "Backend dependencies installed"

# Step 13: Configure environment
print_info "Configuring environment..."
if [ ! -f "${APP_DIR}/backend/.env" ]; then
    cp ${APP_DIR}/backend/.env.example ${APP_DIR}/backend/.env
    
    # Update .env file
    sed -i "s|APP_ENV=.*|APP_ENV=production|" ${APP_DIR}/backend/.env
    sed -i "s|APP_DEBUG=.*|APP_DEBUG=false|" ${APP_DIR}/backend/.env
    sed -i "s|APP_URL=.*|APP_URL=https://${DOMAIN}|" ${APP_DIR}/backend/.env
    sed -i "s|DB_CONNECTION=.*|DB_CONNECTION=mysql|" ${APP_DIR}/backend/.env
    sed -i "s|DB_DATABASE=.*|DB_DATABASE=${DB_NAME}|" ${APP_DIR}/backend/.env
    sed -i "s|DB_USERNAME=.*|DB_USERNAME=${DB_USER}|" ${APP_DIR}/backend/.env
    sed -i "s|DB_PASSWORD=.*|DB_PASSWORD=${DB_PASSWORD}|" ${APP_DIR}/backend/.env
    
    print_success "Environment file configured"
else
    print_info ".env file already exists, skipping"
fi

# Step 14: Generate application key
print_info "Generating application key..."
cd ${APP_DIR}/backend
sudo -u cloudchaser php artisan key:generate --force
print_success "Application key generated"

# Step 15: Set permissions
print_info "Setting file permissions..."
chown -R cloudchaser:www-data ${APP_DIR}
chmod -R 775 ${APP_DIR}/backend/storage
chmod -R 775 ${APP_DIR}/backend/bootstrap/cache
print_success "Permissions set"

# Step 16: Run migrations
print_info "Running database migrations..."
cd ${APP_DIR}/backend
sudo -u cloudchaser php artisan migrate --force
print_success "Migrations completed"

# Step 17: Configure Nginx
print_info "Configuring Nginx..."
cat > /etc/nginx/sites-available/cloudchaser <<EOF
server {
    listen 80;
    listen [::]:80;
    
    server_name ${DOMAIN};
    
    root ${APP_DIR}/backend/public;
    index index.php index.html;

    access_log /var/log/nginx/cloudchaser-access.log;
    error_log /var/log/nginx/cloudchaser-error.log;

    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/var/run/php/php8.2-fpm.sock;
        fastcgi_param SCRIPT_FILENAME \$realpath_root\$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }

    client_max_body_size 20M;
}
EOF

ln -sf /etc/nginx/sites-available/cloudchaser /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx
print_success "Nginx configured"

# Step 18: Configure Supervisor for queue workers
print_info "Configuring queue workers..."
cat > /etc/supervisor/conf.d/cloudchaser-worker.conf <<EOF
[program:cloudchaser-worker]
process_name=%(program_name)s_%(process_num)02d
command=php ${APP_DIR}/backend/artisan queue:work database --sleep=3 --tries=3 --max-time=3600
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
user=cloudchaser
numprocs=2
redirect_stderr=true
stdout_logfile=${APP_DIR}/backend/storage/logs/worker.log
stopwaitsecs=3600
EOF

supervisorctl reread
supervisorctl update
supervisorctl start cloudchaser-worker:*
print_success "Queue workers configured"

# Step 19: Configure firewall
print_info "Configuring firewall..."
apt install -y ufw
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
echo "y" | ufw enable
print_success "Firewall configured"

# Step 20: Install Certbot (for SSL)
print_info "Installing Certbot..."
apt install -y certbot python3-certbot-nginx
print_success "Certbot installed"

# Step 21: Cache configuration
print_info "Caching configuration..."
cd ${APP_DIR}/backend
sudo -u cloudchaser php artisan config:cache
sudo -u cloudchaser php artisan route:cache
sudo -u cloudchaser php artisan view:cache
print_success "Configuration cached"

# Step 22: Setup Laravel scheduler
print_info "Setting up Laravel scheduler..."
(crontab -u cloudchaser -l 2>/dev/null; echo "* * * * * cd ${APP_DIR}/backend && php artisan schedule:run >> /dev/null 2>&1") | crontab -u cloudchaser -
print_success "Laravel scheduler configured"

echo ""
echo "========================================="
echo -e "${GREEN}Deployment Complete!${NC}"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Point your domain ${DOMAIN} to this server's IP"
echo "2. Run: sudo certbot --nginx -d ${DOMAIN}"
echo "3. Test API: curl http://${DOMAIN}/api/test"
echo ""
echo "Important files:"
echo "- App directory: ${APP_DIR}"
echo "- Nginx config: /etc/nginx/sites-available/cloudchaser"
echo "- Laravel logs: ${APP_DIR}/backend/storage/logs/laravel.log"
echo ""
echo "Useful commands:"
echo "- Restart Nginx: sudo systemctl restart nginx"
echo "- Restart workers: sudo supervisorctl restart cloudchaser-worker:*"
echo "- View logs: tail -f ${APP_DIR}/backend/storage/logs/laravel.log"
echo ""
print_success "Deployment script finished!"
