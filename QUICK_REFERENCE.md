# CloudChaser Quick Reference Guide

**Version:** 1.0.0  
**Last Updated:** October 5, 2025

---

## 🚀 Quick Start

### Backend (Laravel)

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate
php artisan serve  # http://localhost:8000
```

### Frontend (Flutter)

```bash
cd frontend
flutter pub get
flutter run  # or flutter run -d chrome for web
```

---

## 📁 Important Files

| File | Purpose | Location |
|------|---------|----------|
| **Main README** | Project overview | `/README.md` |
| **API Docs** | API reference | `/API_DOCUMENTATION.md` |
| **Security** | Security policy | `/SECURITY.md` |
| **Contributing** | Dev guidelines | `/CONTRIBUTING.md` |
| **Changelog** | Version history | `/CHANGELOG.md` |
| **Roadmap** | Future plans | `/ROADMAP.md` |
| **Backend Docs** | Laravel setup | `/backend/README.md` |
| **Frontend Docs** | Flutter setup | `/frontend/README.md` |

---

## 🔑 Key Concepts

### Confidence-Based Scoring

```dart
// Old (unrealistic)
score = (1 - risk) * 100  // Could be 100%

// New (professional)
confidence = (1 - risk) * 85 + 10  // Capped at 95%
suitability = (1 - risk) * 10      // Capped at 9.5/10
```

### Risk Levels

- **🟢 Safe:** Risk < 0.3 → Confidence 80-95%
- **🟠 Caution:** Risk 0.3-0.6 → Confidence 50-79%
- **🔴 Unsafe:** Risk > 0.6 → Confidence 10-49%

### Weather States (9 Total)

1. ☀️ Sunny (temp >28°C, precip <10%)
2. ⛅ Partly Cloudy (temp 24-28°C)
3. ☁️ Cloudy (overcast)
4. 🌧️ Rainy (precip >60%)
5. 🌦️ Drizzle (precip 30-60%)
6. ⛈️ Stormy (heavy rain + wind)
7. 🌬️ Windy (wind >35km/h)
8. ❄️ Cold (temp <22°C)
9. 🌡️ Hot (temp >32°C)

---

## 🛠️ Common Commands

### Backend

```bash
# Testing
php artisan test
php artisan test --coverage

# Database
php artisan migrate
php artisan migrate:fresh --seed
php artisan db:seed

# Cache
php artisan cache:clear
php artisan config:clear
php artisan route:clear

# Production
php artisan config:cache
php artisan route:cache
php artisan optimize
```

### Frontend

```bash
# Testing
flutter test
flutter test --coverage

# Building
flutter build apk --release
flutter build ios --release
flutter build web --release

# Analysis
flutter analyze
flutter format lib/

# Clean
flutter clean
flutter pub get
```

---

## 🌐 API Endpoints

### Authentication
```
POST /api/auth/register
POST /api/auth/login
POST /api/auth/logout
GET  /api/auth/me
```

### Weather
```
POST /api/weather/optimize
GET  /api/weather/forecast
```

### Events
```
GET    /api/events
POST   /api/events
GET    /api/events/{id}
PUT    /api/events/{id}
DELETE /api/events/{id}
```

---

## 📊 Project Structure

```
NASASpaceAppsChallenge/
├── backend/              # Laravel API
│   ├── app/
│   │   ├── Http/Controllers/
│   │   ├── Models/
│   │   └── Services/MLModelService.php
│   ├── routes/api.php
│   └── database/migrations/
├── frontend/             # Flutter App
│   ├── lib/
│   │   ├── main.dart
│   │   ├── screens/
│   │   │   ├── home_screen.dart
│   │   │   └── calendar_screen.dart
│   │   ├── services/
│   │   │   └── weather_service.dart
│   │   └── models/
│   └── assets/
└── docs/                 # Documentation
```

---

## 🎯 Development Workflow

### 1. Create Feature Branch
```bash
git checkout develop
git pull origin develop
git checkout -b feature/your-feature
```

### 2. Make Changes & Test
```bash
# Backend
cd backend && php artisan test

# Frontend
cd frontend && flutter test
```

### 3. Commit with Convention
```bash
git add .
git commit -m "feat: add new feature"
```

**Commit Types:**
- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation
- `style:` Formatting
- `refactor:` Code refactor
- `test:` Add tests
- `chore:` Maintenance

### 4. Push & Create PR
```bash
git push origin feature/your-feature
# Create PR on GitHub
```

---

## 🔒 Environment Variables

### Backend (.env)
```env
APP_NAME=CloudChaser
APP_ENV=production
APP_DEBUG=false
APP_URL=https://api.cloudchaser.app

DB_CONNECTION=mysql
DB_DATABASE=cloudchaser
DB_USERNAME=your_user
DB_PASSWORD=your_password

SANCTUM_STATEFUL_DOMAINS=cloudchaser.app
```

### Frontend (lib/config/api_config.dart)
```dart
static const String baseUrl = 
  'https://api.cloudchaser.app/api';
```

---

## 🐛 Common Issues & Solutions

### Issue: "Flutter SDK not found"
```bash
export PATH="$PATH:`pwd`/flutter/bin"
flutter doctor
```

### Issue: "Composer dependencies error"
```bash
cd backend
composer clear-cache
composer install --no-cache
```

### Issue: "Database connection failed"
```bash
# Check .env file
# Verify database exists
php artisan config:clear
php artisan migrate
```

### Issue: "API timeout"
- Check backend is running: `php artisan serve`
- Verify API URL in `api_config.dart`
- Check network connection

---

## 📈 Performance Tips

### Backend
- Use eager loading: `Event::with('participants')`
- Cache queries: `Cache::remember('key', 3600, fn() => ...)`
- Queue heavy tasks: `ProcessWeather::dispatch()`

### Frontend
- Use `const` constructors
- Implement ListView.builder for lists
- Cache images with CachedNetworkImage
- Debounce API calls

---

## 🧪 Testing

### Backend Test Example
```php
public function test_user_can_get_optimized_dates()
{
    $user = User::factory()->create();
    
    $response = $this->actingAs($user)
        ->postJson('/api/weather/optimize', [
            'activity_type' => 'hiking',
            'start_date' => '2025-10-05',
            'end_date' => '2025-10-20',
        ]);
    
    $response->assertOk()
        ->assertJsonStructure([
            'success',
            'data' => [
                '*' => ['date', 'confidence', 'suitability']
            ]
        ]);
}
```

### Frontend Test Example
```dart
testWidgets('Weather card displays correctly', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: WeatherCard(
        weather: Weather(
          temperature: 28.5,
          condition: 'sunny',
        ),
      ),
    ),
  );
  
  expect(find.text('28.5°C'), findsOneWidget);
  expect(find.byIcon(Icons.wb_sunny), findsOneWidget);
});
```

---

## 📞 Support Contacts

| Issue Type | Contact |
|------------|---------|
| **General** | dev@cloudchaser.app |
| **Security** | security@cloudchaser.app |
| **API** | api-support@cloudchaser.app |
| **Bugs** | GitHub Issues (Private) |

---

## 🔗 Useful Links

- **Main README:** [/README.md](/README.md)
- **API Docs:** [/API_DOCUMENTATION.md](/API_DOCUMENTATION.md)
- **Contributing:** [/CONTRIBUTING.md](/CONTRIBUTING.md)
- **Security:** [/SECURITY.md](/SECURITY.md)
- **Roadmap:** [/ROADMAP.md](/ROADMAP.md)
- **Laravel Docs:** https://laravel.com/docs/11.x
- **Flutter Docs:** https://docs.flutter.dev

---

## 🎓 Key Files to Know

### Backend
- `app/Services/MLModelService.php` - ML risk scoring
- `app/Http/Controllers/AuthController.php` - Authentication
- `routes/api.php` - API routes
- `.env` - Environment config

### Frontend
- `lib/services/weather_service.dart` - Weather & ML
- `lib/screens/home_screen.dart` - Main landing page
- `lib/screens/calendar_screen.dart` - Event calendar
- `lib/config/api_config.dart` - API configuration

---

## 🚀 Deployment

### Production Checklist
- [ ] Set `APP_DEBUG=false`
- [ ] Update API URLs
- [ ] Enable HTTPS
- [ ] Run migrations
- [ ] Cache configs
- [ ] Set up backups
- [ ] Configure monitoring

### Deploy Commands
```bash
# Backend
composer install --optimize-autoloader --no-dev
php artisan config:cache
php artisan route:cache
php artisan migrate --force

# Frontend
flutter build apk --release
flutter build web --release
```

---

## 📊 Version Info

- **Current Version:** 1.0.0
- **Laravel:** 11
- **Flutter:** 3.8+
- **PHP:** 8.2+
- **Dart:** 3.0+

---

## 🎯 Quick Tips

1. **Always test before commit**
2. **Use conventional commits**
3. **Keep PRs small and focused**
4. **Update docs with code changes**
5. **Follow coding standards**
6. **Run linters before push**
7. **Write meaningful commit messages**
8. **Ask for help when stuck**

---

**Last Updated:** October 5, 2025  
**For:** NASA Space Apps Challenge 2025 - Davao City

<p align="center">
  <strong>Happy Coding! 💻☁️</strong>
</p>
