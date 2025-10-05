# CloudChaser ☁️🌤️

> **Intelligent Weather-Based Event Planning Platform**  
> NASA Space Apps Challenge 2025 - Davao City Edition

[![Flutter](https://img.shields.io/badge/Flutter-3.8+-02569B?logo=flutter)](https://flutter.dev)
[![Laravel](https://img.shields.io/badge/Laravel-11-FF2D20?logo=laravel)](https://laravel.com)
[![PHP](https://img.shields.io/badge/PHP-8.2+-777BB4?logo=php)](https://php.net)
[![License](https://img.shields.io/badge/License-Private-red.svg)](LICENSE)

---

## 📋 Overview

**CloudChaser** is an AI-powered mobile application that revolutionizes outdoor event planning by leveraging real-time weather data, machine learning risk predictions, and intelligent date optimization. Designed specifically for **Davao City, Philippines** (7.1907°N, 125.4553°E), the platform helps users plan perfect outdoor events by analyzing weather patterns, comfort preferences, and activity-specific safety metrics.

### 🎯 Key Features

- **🤖 AI Date Suggestions** - ML-powered optimal date recommendations with confidence scoring (10-95%)
- **🌡️ Real-Time Weather Intelligence** - Dynamic weather monitoring with 9 distinct weather states
- **⚡ Activity Safety Analysis** - 3-tier risk assessment (Low/Moderate/High) for 6+ outdoor activities
- **📊 Confidence-Based Scoring** - Professional rating system (never claims 100% certainty)
- **📍 Location-Specific Forecasting** - Tailored for Davao City's tropical climate patterns
- **📅 Smart Calendar Integration** - Intelligent event scheduling with weather-aware suggestions
- **🌈 Dynamic UI** - Real-time weather visualization with context-aware icons

---

## 🏗️ Architecture

### Tech Stack

**Frontend (Mobile)**
- **Framework:** Flutter 3.8+
- **Language:** Dart 3.0+
- **State Management:** Provider pattern
- **HTTP Client:** http ^1.2.0
- **Platform:** Android, iOS, Web

**Backend (API)**
- **Framework:** Laravel 11
- **Language:** PHP 8.2+
- **Database:** MySQL / SQLite
- **Authentication:** Laravel Sanctum
- **API Architecture:** RESTful

**ML/AI Layer**
- **Risk Scoring:** Heuristic-based ML model
- **Weather Prediction:** Day-of-year climate simulation
- **Confidence Calculation:** `(1 - risk) × 85 + 10` (capped at 95%)

### System Design

```
┌─────────────────┐      HTTPS/REST      ┌──────────────────┐
│  Flutter App    │ ◄─────────────────► │  Laravel API     │
│  (Mobile/Web)   │      JSON + JWT       │  (PHP 8.2)       │
└─────────────────┘                       └──────────────────┘
        │                                          │
        │                                          │
        ▼                                          ▼
┌─────────────────┐                       ┌──────────────────┐
│  Weather UI     │                       │  ML Risk Engine  │
│  - 9 States     │                       │  - Confidence    │
│  - Dynamic Icons│                       │  - Suitability   │
│  - Hourly Data  │                       │  - Risk Levels   │
└─────────────────┘                       └──────────────────┘
                                                   │
                                                   ▼
                                          ┌──────────────────┐
                                          │  Climate Model   │
                                          │  - Davao Rainy   │
                                          │  - Dry Season    │
                                          │  - Hourly Vary   │
                                          └──────────────────┘
```

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK:** 3.8.0 or higher
- **Dart SDK:** 3.0.0 or higher
- **PHP:** 8.2 or higher
- **Composer:** 2.5+
- **MySQL:** 8.0+ (or SQLite for dev)
- **Git:** 2.30+

### Installation

#### 1. Clone the Repository

```bash
git clone https://github.com/LemuelAbellana/NASASpaceAppsChallenge.git
cd NASASpaceAppsChallenge
```

#### 2. Backend Setup (Laravel)

```bash
cd backend

# Install PHP dependencies
composer install

# Create environment file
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
# API will be available at http://localhost:8000
```

#### 3. Frontend Setup (Flutter)

```bash
cd ../frontend

# Install Flutter dependencies
flutter pub get

# Run code generation (if needed)
flutter pub run build_runner build

# Start the app
flutter run
# Or for web:
flutter run -d chrome
```

---

## 📱 Features Deep Dive

### 1. AI Date Suggestions

The intelligent date optimizer analyzes multiple factors:

- **Weather Patterns:** Temperature, humidity, precipitation, wind speed
- **Seasonal Trends:** Davao City rainy season (Jul-Oct) vs dry season
- **Activity Type:** Hiking, beach, sports, photography, picnics, concerts
- **Confidence Scoring:** 10-95% range (never claims 100% certainty)
- **Suitability Rating:** 0-9.5/10 scale (realistic achievable scores)

**Example Output:**
```
📅 Oct 08    [Recommended]
✓ Confidence: 88%  ⭐ Rating: 8.8/10
```

### 2. Dynamic Weather Display

9 distinct weather states with context-aware icons:

| State | Icon | Conditions |
|-------|------|------------|
| ☀️ Sunny | sun | Temp >28°C, Precip <10% |
| ⛅ Partly Cloudy | cloud_sun | Temp 24-28°C, Precip <20% |
| ☁️ Cloudy | cloud | Overcast, low precip |
| 🌧️ Rainy | cloud_rain | Precip >60% |
| 🌦️ Drizzle | cloud_drizzle | Precip 30-60% |
| ⛈️ Stormy | cloud_lightning | Heavy rain + wind >30km/h |
| 🌬️ Windy | wind | Wind >35km/h |
| ❄️ Cold | thermometer_low | Temp <22°C |
| 🌡️ Hot | thermometer_high | Temp >32°C |

### 3. Activity Safety Analysis

3-tier risk assessment for outdoor activities:

**🟢 Low Risk (Safe)**
- Confidence: 80-95%
- Conditions: Optimal weather parameters
- Recommendation: "Excellent conditions for your activity!"

**🟠 Moderate Risk (Caution)**
- Confidence: 50-79%
- Conditions: Some challenging factors
- Recommendation: "Acceptable with precautions..."

**🔴 High Risk (Unsafe)**
- Confidence: 10-49%
- Conditions: Hazardous weather
- Recommendation: "Not ideal - consider rescheduling"

### 4. Davao City Climate Model

Realistic weather simulation based on local patterns:

**Rainy Season (July - October)**
- Base Temperature: 27°C
- Humidity: 75-95%
- Precipitation: 30-80% probability
- Afternoon rain peaks (2-4 PM)

**Dry Season (November - June)**
- Base Temperature: 29°C
- Humidity: 60-80%
- Precipitation: 5-30% probability
- Consistent sunny conditions

**Hourly Variations**
- Dawn (6 AM): -2°C from base
- Morning (9 AM): Base temp
- Afternoon (2-4 PM): +3°C peak heat
- Evening (6 PM): +1°C
- Night (9 PM): -1°C

---

## 🔧 Configuration

### Environment Variables

**Backend (.env)**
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

# Sanctum API Authentication
SANCTUM_STATEFUL_DOMAINS=localhost,cloudchaser.app
SESSION_DRIVER=cookie
```

**Frontend (lib/config/api_config.dart)**
```dart
class ApiConfig {
  static const String baseUrl = 'https://api.cloudchaser.app/api';
  static const String weatherEndpoint = '/weather/optimize';
  static const Duration timeout = Duration(seconds: 30);
}
```

---

## 📊 API Documentation

### Base URL
```
https://api.cloudchaser.app/api
```

### Authentication
All protected endpoints require Bearer token:
```http
Authorization: Bearer {your_access_token}
```

### Key Endpoints

#### Get Optimized Dates
```http
POST /weather/optimize
Content-Type: application/json

{
  "activity_type": "hiking",
  "start_date": "2025-10-05",
  "end_date": "2025-10-20",
  "location": {
    "latitude": 7.1907,
    "longitude": 125.4553
  }
}
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "date": "2025-10-08",
      "confidence": 88,
      "suitability": "8.8",
      "risk_score": 0.12,
      "risk_level": "safe",
      "recommendation": "Excellent conditions for hiking!",
      "weather": {
        "temperature": 28.5,
        "humidity": 68,
        "wind_speed": 12,
        "precipitation": 15,
        "condition": "partly_cloudy"
      }
    }
  ]
}
```

For complete API documentation, see [API_DOCUMENTATION.md](API_DOCUMENTATION.md)

---

## 🧪 Testing

### Backend Tests
```bash
cd backend

# Run all tests
php artisan test

# Run specific test suite
php artisan test --testsuite=Feature

# With coverage
php artisan test --coverage
```

### Frontend Tests
```bash
cd frontend

# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run with coverage
flutter test --coverage
```

---

## 📦 Deployment

### Production Deployment

For detailed deployment instructions, see:
- [VPS_DEPLOYMENT_GUIDE.md](VPS_DEPLOYMENT_GUIDE.md) - Full VPS setup
- [CLOUDPANEL_DEPLOYMENT.md](CLOUDPANEL_DEPLOYMENT.md) - CloudPanel specific
- [DEPLOYMENT_CHECKLIST.md](DEPLOYMENT_CHECKLIST.md) - Pre-launch checklist

### Quick Deploy (Backend)
```bash
# Build optimized assets
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run migrations
php artisan migrate --force

# Set permissions
chmod -R 755 storage bootstrap/cache
```

### Quick Deploy (Frontend)
```bash
# Build for Android
flutter build apk --release

# Build for iOS
flutter build ios --release

# Build for Web
flutter build web --release
```

---

## 🤝 Contributing

This is a private repository. Contributions are limited to authorized team members.

### Development Workflow

1. Create feature branch: `git checkout -b feature/your-feature`
2. Make changes and test thoroughly
3. Commit with descriptive messages: `git commit -m "feat: add confidence scoring"`
4. Push to branch: `git push origin feature/your-feature`
5. Create Pull Request for review

### Commit Convention
```
feat: New feature
fix: Bug fix
docs: Documentation changes
style: Code style/formatting
refactor: Code refactoring
test: Test additions/changes
chore: Maintenance tasks
```

---

## 📄 Documentation

- **[START_HERE.md](START_HERE.md)** - Quick start guide
- **[TECHNICAL_DOCUMENTATION.md](TECHNICAL_DOCUMENTATION.md)** - Complete technical specs
- **[IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)** - Implementation details
- **[TESTING_GUIDE.md](TESTING_GUIDE.md)** - Testing procedures
- **[ML_INTEGRATION_GUIDE.md](ML_INTEGRATION_GUIDE.md)** - ML model documentation
- **[USER_FLOW_IMPROVEMENTS.md](USER_FLOW_IMPROVEMENTS.md)** - UX improvements log

---

## 🔒 Security

### Reporting Vulnerabilities

If you discover a security vulnerability, please email:
**security@cloudchaser.app**

Do not create public issues for security concerns.

### Security Features

- ✅ Laravel Sanctum token authentication
- ✅ CSRF protection on all forms
- ✅ SQL injection prevention (Eloquent ORM)
- ✅ XSS protection (escaped outputs)
- ✅ Rate limiting on API endpoints
- ✅ Secure password hashing (bcrypt)
- ✅ HTTPS enforcement in production

---

## 📈 Performance

### Optimization Strategies

**Backend:**
- Query optimization with eager loading
- Redis caching for weather data
- Database indexing on frequently queried fields
- API response compression

**Frontend:**
- Widget tree optimization
- Image lazy loading
- Local caching with SharedPreferences
- Debounced API calls

**Expected Metrics:**
- API Response Time: <200ms (avg)
- Weather Data Cache: 30 min TTL
- App Startup Time: <2s
- Confidence Calculation: <50ms

---

## 🌟 Project Status

**Current Version:** 1.0.0  
**Status:** ✅ Production Ready  
**Last Updated:** October 5, 2025

### Recent Updates

- ✅ Implemented confidence-based scoring (10-95% range)
- ✅ Added 9 dynamic weather states with context-aware icons
- ✅ Enhanced activity safety with 3-tier risk system
- ✅ Fixed AI date suggestions with realistic climate modeling
- ✅ Improved home screen with hourly weather variations
- ✅ Updated calendar UI with professional metric display

### Roadmap

- [ ] Integration with external weather APIs (OpenWeather, WeatherAPI)
- [ ] Push notifications for weather alerts
- [ ] Multi-city support beyond Davao
- [ ] Social event sharing features
- [ ] Historical weather data analysis
- [ ] Offline mode with cached predictions

---

## 👥 Team

**NASA Space Apps Challenge 2025 - Davao City**

- **Project Lead:** Lemuel Abellana
- **Backend Development:** Laravel + PHP Team
- **Frontend Development:** Flutter Team
- **ML/AI:** Risk Modeling Team
- **UX/UI Design:** Design Team

---

## 📞 Support

For questions or support:

- **Email:** support@cloudchaser.app
- **GitHub Issues:** (Private repository - team members only)
- **Documentation:** See `/docs` folder

---

## 📜 License

**Private & Confidential**

This project is proprietary software. All rights reserved.  
Unauthorized copying, distribution, or use is strictly prohibited.

© 2025 CloudChaser Team - NASA Space Apps Challenge Davao City

---

## 🙏 Acknowledgments

- **NASA Space Apps Challenge** - For the inspiring challenge
- **Davao City Community** - For local climate insights
- **Laravel Community** - For the robust backend framework
- **Flutter Community** - For the excellent mobile framework
- **Open Source Contributors** - For the amazing tools and libraries

---

<p align="center">
  <strong>Built with ❤️ in Davao City, Philippines 🇵🇭</strong>
</p>

<p align="center">
  <sub>Making outdoor event planning intelligent, one weather forecast at a time ☁️</sub>
</p>
