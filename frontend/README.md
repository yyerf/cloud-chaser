# CloudChaser Mobile App

> **Flutter Cross-Platform App for Intelligent Event Planning**

[![Flutter](https://img.shields.io/badge/Flutter-3.8+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)](https://dart.dev)
[![License](https://img.shields.io/badge/License-Private-red.svg)](../LICENSE)

---

## 📋 Overview

The CloudChaser mobile app is a Flutter-based cross-platform application that brings intelligent weather-based event planning to iOS, Android, and Web. With dynamic weather visualization, AI-powered date suggestions, and activity-specific safety analysis, it makes outdoor event planning effortless.

### 🎯 Key Features

- **🤖 AI Date Optimizer** - ML-powered suggestions with 10-95% confidence scoring
- **🌡️ Dynamic Weather Display** - 9 distinct weather states with context-aware icons
- **⚡ Activity Safety** - 3-tier risk assessment (Low/Moderate/High)
- **📊 Confidence Metrics** - Professional ratings that reflect real prediction uncertainty
- **📅 Smart Calendar** - Weather-aware event scheduling
- **🎨 Beautiful UI** - Modern gradient design with smooth animations
- **🔄 Real-time Updates** - Live weather data integration

---

## 🚀 Quick Start

### Prerequisites

- Flutter SDK 3.8.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / Xcode (for mobile development)
- VS Code or Android Studio (recommended IDEs)

### Installation

```bash
# Navigate to frontend directory
cd frontend

# Install dependencies
flutter pub get

# Run code generation (if needed)
flutter pub run build_runner build

# Check for issues
flutter doctor

# Run the app
flutter run

# Or specify a device
flutter run -d chrome          # Web
flutter run -d emulator-5554   # Android
flutter run -d iPhone          # iOS
```

---

## 📁 Project Structure

```
frontend/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── config/
│   │   └── api_config.dart         # API configuration
│   ├── models/
│   │   ├── user.dart               # User model
│   │   ├── event.dart              # Event model
│   │   └── weather.dart            # Weather model
│   ├── screens/
│   │   ├── home_screen.dart        # Landing page with weather
│   │   ├── calendar_screen.dart    # Event calendar with AI suggestions
│   │   ├── login_screen.dart       # Authentication
│   │   └── profile_screen.dart     # User profile
│   ├── services/
│   │   ├── api_service.dart        # HTTP client
│   │   ├── auth_service.dart       # Authentication logic
│   │   └── weather_service.dart    # Weather & ML integration
│   ├── widgets/
│   │   ├── weather_card.dart       # Weather display components
│   │   └── activity_card.dart      # Activity safety cards
│   └── utils/
│       ├── constants.dart          # App constants
│       └── helpers.dart            # Utility functions
├── assets/
│   └── Logo4.png                   # App logo
├── test/
│   └── widget_test.dart            # Unit tests
├── android/                        # Android native code
├── ios/                            # iOS native code
├── web/                            # Web assets
└── pubspec.yaml                    # Dependencies
```

---

## 🎨 UI/UX Features

### Dynamic Weather States

The app displays 9 distinct weather conditions with context-aware icons:

| Weather | Icon | Trigger Conditions |
|---------|------|-------------------|
| ☀️ Sunny | `Icons.wb_sunny` | Temp >28°C, Precip <10% |
| ⛅ Partly Cloudy | `Icons.wb_cloudy` | Temp 24-28°C, Precip <20% |
| ☁️ Cloudy | `Icons.cloud` | General overcast |
| 🌧️ Rainy | `Icons.umbrella` | Precip >60% |
| 🌦️ Drizzle | `Icons.grain` | Precip 30-60% |
| ⛈️ Stormy | `Icons.flash_on` | Heavy rain + wind >30km/h |
| 🌬️ Windy | `Icons.air` | Wind >35km/h |
| ❄️ Cold | `Icons.ac_unit` | Temp <22°C |
| 🌡️ Hot | `Icons.whatshot` | Temp >32°C |

### Activity Safety Cards

3-tier risk visualization:

**🟢 Low Risk (Safe)**
- Green accent with "Recommended" badge
- Confidence: 80-95%
- Clear for all activities

**🟠 Moderate Risk (Caution)**
- Orange accent with "Acceptable" badge
- Confidence: 50-79%
- Proceed with precautions

**🔴 High Risk (Unsafe)**
- Red accent with "Not Ideal" badge
- Confidence: 10-49%
- Consider rescheduling

### AI Suggestions Display

Professional metric cards showing:
```
📅 Oct 08    [Recommended]
✓ Confidence: 88%  ⭐ Rating: 8.8/10
```

---

## 🔧 Configuration

### API Configuration

Edit `lib/config/api_config.dart`:

```dart
class ApiConfig {
  static const String baseUrl = 'https://api.cloudchaser.app/api';
  static const Duration timeout = Duration(seconds: 30);
  
  // Endpoints
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String weatherOptimize = '/weather/optimize';
  static const String events = '/events';
}
```

### Theme Configuration

Customize app theme in `main.dart`:

```dart
ThemeData(
  primarySwatch: Colors.blue,
  scaffoldBackgroundColor: Color(0xFF0A0E27),
  brightness: Brightness.dark,
  fontFamily: 'Roboto',
)
```

---

## 📦 Dependencies

### Core Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # HTTP & Networking
  http: ^1.2.0
  
  # State Management
  provider: ^6.1.0
  
  # Local Storage
  shared_preferences: ^2.2.2
  
  # Date/Time
  intl: ^0.19.0
  
  # UI Components
  cupertino_icons: ^1.0.8
```

### Dev Dependencies

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  
  flutter_lints: ^3.0.0
  build_runner: ^2.4.6
```

---

## 🧪 Testing

### Run Tests

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/services/weather_service_test.dart

# Generate coverage report
genhtml coverage/lcov.info -o coverage/html
```

### Test Structure

```
test/
├── unit/
│   ├── services/
│   │   ├── weather_service_test.dart
│   │   └── auth_service_test.dart
│   └── models/
│       └── weather_test.dart
├── widget/
│   ├── home_screen_test.dart
│   └── calendar_screen_test.dart
└── integration/
    └── full_flow_test.dart
```

---

## 🏗️ Build & Deploy

### Android Build

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release

# Split APKs by ABI
flutter build apk --split-per-abi
```

### iOS Build

```bash
# Debug build
flutter build ios --debug

# Release build
flutter build ios --release

# Create archive for App Store
flutter build ipa --release
```

### Web Build

```bash
# Build for web
flutter build web --release

# Build with custom base href
flutter build web --base-href /cloudchaser/

# Serve locally
flutter run -d chrome
```

---

## 🎯 Key Features Implementation

### Weather Service Integration

The `WeatherService` class handles:

1. **ML Integration** - Fetches optimized dates from backend
2. **Fallback Logic** - Local risk calculation if API fails
3. **Climate Modeling** - Davao City-specific weather patterns
4. **Confidence Scoring** - `(1 - risk) × 85 + 10` formula

Example usage:
```dart
final weatherService = WeatherService();
final dates = await weatherService.getOptimizedDates(
  activityType: 'hiking',
  startDate: DateTime(2025, 10, 5),
  endDate: DateTime(2025, 10, 20),
);
```

### Dynamic Weather Icons

Icon selection logic in `home_screen.dart`:

```dart
IconData _getWeatherIcon(Weather weather) {
  if (weather.condition == 'stormy') return Icons.flash_on;
  if (weather.precipitation > 60) return Icons.umbrella;
  if (weather.precipitation > 30) return Icons.grain;
  if (weather.windSpeed > 35) return Icons.air;
  if (weather.temperature > 32) return Icons.whatshot;
  if (weather.temperature < 22) return Icons.ac_unit;
  if (weather.temperature > 28) return Icons.wb_sunny;
  if (weather.temperature > 24) return Icons.wb_cloudy;
  return Icons.cloud;
}
```

### Confidence-Based Scoring

Replaced unrealistic 0-100 scores with professional metrics:

```dart
final confidence = ((1.0 - risk) * 85 + 10).clamp(10.0, 95.0).round();
final suitability = ((1.0 - risk) * 10).clamp(0.0, 9.5).toStringAsFixed(1);
```

Never claims 100% certainty - reflects real-world prediction uncertainty.

---

## 🐛 Troubleshooting

### Common Issues

**Issue:** `Flutter SDK not found`
```bash
# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"
```

**Issue:** `Gradle build failed`
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
```

**Issue:** `CocoaPods not installed`
```bash
sudo gem install cocoapods
cd ios
pod install
```

**Issue:** `HTTP request timeout`
- Check API base URL in `api_config.dart`
- Verify backend server is running
- Increase timeout duration

---

## 📱 Platform-Specific Notes

### Android
- Minimum SDK: 21 (Android 5.0)
- Target SDK: 34 (Android 14)
- Permissions: Internet access only

### iOS
- Deployment Target: iOS 12.0+
- Requires valid Apple Developer account for release
- Info.plist configured for location services

### Web
- Tested on Chrome, Firefox, Safari
- Progressive Web App (PWA) ready
- Responsive design for all screen sizes

---

## 📈 Performance

### Optimization Techniques

- **Widget tree optimization** - Const constructors where possible
- **Image caching** - AssetImages cached automatically
- **State management** - Provider for efficient rebuilds
- **List virtualization** - ListView.builder for large lists
- **Debounced API calls** - Prevent excessive requests

### Expected Performance

- Cold start time: <2s
- Hot reload: <1s
- API response rendering: <100ms
- Smooth 60 FPS animations

---

## 🔐 Security

### Best Practices Implemented

- ✅ Secure token storage (encrypted SharedPreferences)
- ✅ HTTPS-only API communication
- ✅ Input validation on all forms
- ✅ No hardcoded secrets (use environment variables)
- ✅ Certificate pinning (planned for production)

---

## 📚 Resources

- [Flutter Documentation](https://docs.flutter.dev)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)
- [Material Design Guidelines](https://m3.material.io)
- [Main Project README](../README.md)

---

## 📞 Support

For frontend-specific issues:
- **Email:** frontend@cloudchaser.app
- **Documentation:** See `/docs` folder
- **Main README:** [../README.md](../README.md)

---

**Built with Flutter by the CloudChaser Team** 💙
