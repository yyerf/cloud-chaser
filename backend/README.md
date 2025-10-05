# CloudChaser Backend API

> **Laravel 11 RESTful API for Weather-Based Event Planning**

[![Laravel](https://img.shields.io/badge/Laravel-11-FF2D20?logo=laravel)](https://laravel.com)
[![PHP](https://img.shields.io/badge/PHP-8.2+-777BB4?logo=php)](https://php.net)
[![License](https://img.shields.io/badge/License-Private-red.svg)](../LICENSE)

---

## 📋 Overview

The CloudChaser backend is a robust Laravel 11 API that powers intelligent weather-based event planning. It features ML-powered risk scoring, real-time weather analysis, and RESTful endpoints for mobile and web clients.

### 🎯 Key Features

- **🔐 Authentication** - Laravel Sanctum token-based auth
- **🤖 ML Risk Engine** - Heuristic-based weather risk calculation
- **🌡️ Weather Intelligence** - Real-time weather data processing
- **📊 Confidence Scoring** - Professional 10-95% confidence ratings
- **🗄️ Database ORM** - Eloquent with optimized queries
- **🔒 Security** - CSRF, XSS protection, encrypted API keys
- **📈 Performance** - Query caching, eager loading, response compression

---

## 🚀 Quick Start

### Prerequisites

- PHP 8.2 or higher
- Composer 2.5+
- MySQL 8.0+ or SQLite 3.35+
- Node.js 18+ (for assets)

### Installation

```bash
# Install dependencies
composer install

# Copy environment file
cp .env.example .env

# Generate application key
php artisan key:generate

# Configure database in .env
# DB_CONNECTION=mysql
# DB_DATABASE=cloudchaser
# DB_USERNAME=your_username
# DB_PASSWORD=your_password

# Run migrations
php artisan migrate

# Seed database (optional)
php artisan db:seed

# Start development server
php artisan serve
```

The API will be available at `http://localhost:8000`

---

## 📁 Project Structure

```
backend/
├── app/
│   ├── Http/
│   │   ├── Controllers/     # API controllers
│   │   └── Middleware/      # Custom middleware
│   ├── Models/              # Eloquent models
│   ├── Services/            # Business logic
│   │   └── MLModelService.php  # ML risk scoring
│   └── Providers/           # Service providers
├── config/                  # Configuration files
├── database/
│   ├── migrations/          # Database migrations
│   └── seeders/            # Database seeders
├── routes/
│   └── api.php             # API routes
├── storage/                # Logs, cache, uploads
├── tests/                  # PHPUnit tests
└── .env                    # Environment config
```

---

## 🔧 Configuration

### Environment Variables

```env
APP_NAME=CloudChaser
APP_ENV=production
APP_DEBUG=false
APP_URL=https://api.cloudchaser.app

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=cloudchaser
DB_USERNAME=your_username
DB_PASSWORD=your_secure_password

# Sanctum Configuration
SANCTUM_STATEFUL_DOMAINS=localhost,cloudchaser.app
SESSION_DRIVER=cookie

# Cache Configuration
CACHE_DRIVER=redis
REDIS_HOST=127.0.0.1
REDIS_PORT=6379
```

### Key Services

**ML Model Service** (`app/Services/MLModelService.php`)
- Heuristic risk calculation based on weather parameters
- Confidence scoring: `(1 - risk) × 85 + 10` (capped at 95%)
- Activity-specific safety thresholds

**Weather Service** (Planned)
- Integration with OpenWeatherAPI
- Real-time weather data fetching
- Forecast caching (30-minute TTL)

---

## 🛣️ API Routes

### Authentication
```
POST   /api/auth/register      Register new user
POST   /api/auth/login         Login user
POST   /api/auth/logout        Logout user
GET    /api/auth/me            Get current user
```

### Weather
```
POST   /api/weather/optimize   Get optimized dates
GET    /api/weather/forecast   Get weather forecast
```

### Events
```
GET    /api/events            List all events
POST   /api/events            Create event
GET    /api/events/{id}       Get event details
PUT    /api/events/{id}       Update event
DELETE /api/events/{id}       Delete event
```

### User Profile
```
GET    /api/profile                Get user profile
PUT    /api/profile                Update profile
GET    /api/profile/comfort        Get comfort preferences
PUT    /api/profile/comfort        Update comfort preferences
```

For complete API documentation, see [API_DOCUMENTATION.md](../API_DOCUMENTATION.md)

---

## 🧪 Testing

### Run Tests

```bash
# Run all tests
php artisan test

# Run specific test suite
php artisan test --testsuite=Feature

# Run with coverage
php artisan test --coverage

# Run specific test file
php artisan test tests/Feature/AuthTest.php
```

### Test Structure

```
tests/
├── Feature/              # Feature tests (API endpoints)
│   ├── AuthTest.php
│   ├── EventTest.php
│   └── WeatherTest.php
├── Unit/                 # Unit tests (services, models)
│   └── MLModelServiceTest.php
└── TestCase.php         # Base test case
```

---

## 📊 Database

### Migrations

```bash
# Run migrations
php artisan migrate

# Rollback last migration
php artisan migrate:rollback

# Reset and re-run all migrations
php artisan migrate:fresh

# Run with seeding
php artisan migrate:fresh --seed
```

### Key Tables

- `users` - User accounts with Sanctum tokens
- `events` - Event management
- `event_participants` - Event participation tracking
- `comfort_profiles` - User weather preferences
- `date_proposals` - Event date suggestions
- `weather_forecasts` - Cached weather data
- `risk_scores` - ML risk calculations

---

## 🔒 Security

### Security Features

- ✅ Laravel Sanctum authentication
- ✅ CSRF protection
- ✅ SQL injection prevention (Eloquent ORM)
- ✅ XSS protection (escaped outputs)
- ✅ Rate limiting on API endpoints
- ✅ Bcrypt password hashing
- ✅ Encrypted API keys
- ✅ Audit logging

### Rate Limiting

Configured in `app/Http/Kernel.php`:
```php
'api' => [
    'throttle:api',  // 60 requests/minute
    'auth:sanctum',
],
```

---

## 🚀 Deployment

### Production Optimization

```bash
# Install production dependencies
composer install --optimize-autoloader --no-dev

# Cache configuration
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run migrations
php artisan migrate --force

# Set permissions
chmod -R 755 storage bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache
```

### Server Requirements

- PHP >= 8.2
- BCMath PHP Extension
- Ctype PHP Extension
- cURL PHP Extension
- DOM PHP Extension
- Fileinfo PHP Extension
- JSON PHP Extension
- Mbstring PHP Extension
- OpenSSL PHP Extension
- PCRE PHP Extension
- PDO PHP Extension
- Tokenizer PHP Extension
- XML PHP Extension

---

## 📈 Performance

### Optimization Strategies

**Database:**
- Query caching with Redis
- Eager loading relationships
- Database indexing on frequently queried fields
- Connection pooling

**API:**
- Response compression (gzip)
- ETags for conditional requests
- Query result pagination
- API response caching (30 min TTL)

**Expected Metrics:**
- API Response Time: <200ms (avg)
- Weather Query: <100ms (cached)
- ML Risk Calculation: <50ms
- Database Queries: <5 per request

---

## 🛠️ Development

### Useful Commands

```bash
# Clear all caches
php artisan optimize:clear

# Generate model
php artisan make:model ModelName -m

# Generate controller
php artisan make:controller ControllerName

# Generate migration
php artisan make:migration create_table_name

# Generate seeder
php artisan make:seeder SeederName

# List routes
php artisan route:list

# Tinker (REPL)
php artisan tinker
```

---

## 📚 Resources

- [Laravel Documentation](https://laravel.com/docs/11.x)
- [Laravel Sanctum](https://laravel.com/docs/11.x/sanctum)
- [Eloquent ORM](https://laravel.com/docs/11.x/eloquent)
- [API Resources](https://laravel.com/docs/11.x/eloquent-resources)
- [Testing](https://laravel.com/docs/11.x/testing)

---

## 📞 Support

For backend-specific issues:
- **Email:** backend@cloudchaser.app
- **Documentation:** See `/docs` folder
- **Main README:** [../README.md](../README.md)

---

**Built with Laravel 11 by the CloudChaser Team**

## Code of Conduct

In order to ensure that the Laravel community is welcoming to all, please review and abide by the [Code of Conduct](https://laravel.com/docs/contributions#code-of-conduct).

## Security Vulnerabilities

If you discover a security vulnerability within Laravel, please send an e-mail to Taylor Otwell via [taylor@laravel.com](mailto:taylor@laravel.com). All security vulnerabilities will be promptly addressed.

## License

The Laravel framework is open-sourced software licensed under the [MIT license](https://opensource.org/licenses/MIT).
