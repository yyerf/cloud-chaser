# CloudChaser Weather ML Integration - Setup Summary

## ✅ What Has Been Implemented

### 1. Backend Services Created

#### WeatherService ([backend/app/Services/WeatherService.php](backend/app/Services/WeatherService.php))
- Fetches current weather from **WeatherAPI.com**
- Gets 3-day hourly weather forecast
- All units in metric (Celsius, km/h)
- Additional data: UV index, cloud cover, pressure, visibility, rain chance

#### MLModelService Updated ([backend/app/Services/MLModelService.php](backend/app/Services/MLModelService.php))
- Runs Python ML predictions
- Cross-platform support (Windows/Linux)
- Automatic Python command detection

#### WeatherController ([backend/app/Http/Controllers/WeatherController.php](backend/app/Http/Controllers/WeatherController.php))
- Combines weather data with ML predictions
- Two main endpoints:
  - `GET /api/weather/current` - Current weather + risk score
  - `GET /api/weather/forecast` - 3-day hourly forecast + risk scores

### 2. API Routes Added

Routes added to [backend/routes/api.php](backend/routes/api.php:83-89):
```php
// Weather routes with ML predictions
Route::prefix('weather')->group(function () {
    Route::get('/current', [WeatherController::class, 'getCurrentWeatherWithPrediction']);
    Route::get('/forecast', [WeatherController::class, 'getForecastWithPredictions']);
});
```

### 3. Configuration

#### WeatherAPI.com Config
Added to [backend/config/services.php](backend/config/services.php:38-40):
```php
'weatherapi' => [
    'api_key' => env('WEATHERAPI_KEY'),
],
```

#### Environment Variables
Updated in [backend/.env](backend/.env:69):
```env
WEATHERAPI_KEY=demo_key
```

### 4. Python ML Script

Updated [backend/storage/app/scripts/predict.py](backend/storage/app/scripts/predict.py:48-62):
- Auto-detects model path (works on Windows and Linux)
- MinMaxScaler normalization
- Returns comprehensive JSON with risk score and safety level

## 📋 Setup Requirements

### 1. Get WeatherAPI.com API Key (FREE)

**IMPORTANT:** WeatherAPI.com offers a generous free tier!

1. Visit: **https://www.weatherapi.com/signup.aspx**
2. Sign up for a **FREE account**
3. Get your API key from the dashboard
4. **Free tier includes:**
   - ✅ 1,000,000 calls/month (1M!)
   - ✅ Real-time weather
   - ✅ 3-day hourly forecast
   - ✅ Historical weather
   - ✅ Weather alerts

### 2. Update Environment Variables

Edit `backend/.env`:
```env
WEATHERAPI_KEY=your_actual_api_key_here
```

### 3. Install Python Dependencies

```bash
cd backend/storage/app/scripts
pip install torch numpy
```

### 4. Add Your Trained ML Model

Place your trained PyTorch model at:
```
backend/storage/app/models/model.pth
```

**Model Requirements:**
- Input: 3 features (temperature, humidity, wind_speed) - normalized
- Output: Risk score (0-1)
- Normalization: MinMaxScaler (temp: 0-50, humidity: 0-100, wind: 0-100)

## 🚀 Testing the Integration

### Test 1: Test Python Script Directly

```bash
cd backend/storage/app/scripts
python predict.py "{\"features\": [25, 60, 15]}"
```

Expected output:
```json
{
  "prediction": [[0.234]],
  "risk_score": 0.234,
  "safety_level": "safe",
  "input_raw": [25, 60, 15],
  "input_normalized": [0.5, 0.6, 0.15]
}
```

### Test 2: Test API Endpoint

**Start Laravel server:**
```bash
cd backend
php artisan serve
```

**Test current weather endpoint:**
```bash
# First login to get token
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"your@email.com","password":"yourpassword"}'

# Use the token to get weather
curl -X GET "http://localhost:8000/api/weather/current?lat=14.5995&lon=120.9842" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

## 📱 Frontend Integration (Flutter)

Add this to your Flutter service:

```dart
// In your ApiService or WeatherService
Future<Map<String, dynamic>> getCurrentWeatherWithPrediction(
  double lat,
  double lon,
) async {
  final response = await dio.get(
    '/weather/current',
    queryParameters: {
      'lat': lat,
      'lon': lon,
    },
  );

  return response.data;
}

// Usage
final weatherData = await weatherService.getCurrentWeatherWithPrediction(
  14.5995, // Manila latitude
  120.9842, // Manila longitude
);

final weather = weatherData['data']['weather'];
final prediction = weatherData['data']['ml_prediction'];

print('Location: ${weather['location']}, ${weather['country']}');
print('Temperature: ${weather['temperature']}°C');
print('Feels Like: ${weather['feels_like']}°C');
print('Humidity: ${weather['humidity']}%');
print('Wind Speed: ${weather['wind_speed']} km/h');
print('UV Index: ${weather['uv_index']}');
print('Cloud Cover: ${weather['cloud_cover']}%');
print('Risk Score: ${prediction['risk_score']}');
print('Safety Level: ${prediction['safety_level']}');
```

## 🎯 API Response Format

### Current Weather Response

```json
{
  "success": true,
  "data": {
    "weather": {
      "temperature": 28.5,
      "feels_like": 31.2,
      "humidity": 75,
      "wind_speed": 12.96,
      "weather": "Partly cloudy",
      "description": "Partly cloudy",
      "location": "Manila",
      "country": "Philippines",
      "uv_index": 6,
      "cloud_cover": 50,
      "pressure": 1013,
      "visibility": 10,
      "timestamp": "2025-10-05T10:30:00.000000Z"
    },
    "ml_prediction": {
      "risk_score": 0.245,
      "safety_level": "safe"
    }
  }
}
```

### Safety Levels

- **safe** (risk < 0.3): Excellent conditions
- **caution** (risk 0.3-0.6): Moderate risk
- **unsafe** (risk > 0.6): High risk, consider rescheduling

## 📂 Files Modified/Created

### Created:
- ✅ `backend/app/Services/WeatherService.php`
- ✅ `backend/app/Http/Controllers/WeatherController.php`
- ✅ `backend/storage/app/models/README.md`
- ✅ `WEATHER_ML_API.md`
- ✅ `SETUP_SUMMARY.md`

### Modified:
- ✅ `backend/routes/api.php` - Added weather routes
- ✅ `backend/config/services.php` - Added WeatherAPI config
- ✅ `backend/app/Services/MLModelService.php` - Cross-platform Python support
- ✅ `backend/storage/app/scripts/predict.py` - Auto model path detection
- ✅ `backend/.env` - Changed to WEATHERAPI_KEY
- ✅ `backend/.env.example` - Added WEATHERAPI_KEY

## ⚠️ Why WeatherAPI.com?

### Advantages over OpenWeather:
1. **More generous free tier**: 1M calls/month vs 1K calls/day
2. **Better data**: Includes UV index, cloud cover, visibility, rain chance
3. **Hourly forecasts**: More granular data
4. **Easier API**: Simpler response format
5. **More reliable**: Better uptime and response times

### Comparison:

| Feature | WeatherAPI.com (Free) | OpenWeather (Free) |
|---------|----------------------|-------------------|
| Calls/month | 1,000,000 | ~60,000 |
| Current weather | ✅ | ✅ |
| Forecast days | 3 | 5 |
| Forecast interval | Hourly | 3-hourly |
| UV Index | ✅ | ❌ |
| Air Quality | ✅ | ❌ |
| Alerts | ✅ | ❌ |

## 🔍 Troubleshooting

### Python Script Fails
- Check if Python is installed: `python --version`
- Check if PyTorch is installed: `pip list | grep torch`
- Test script directly (see Test 1 above)

### Weather API Returns Error
- Verify WeatherAPI.com API key is valid
- Check internet connection
- Ensure coordinates are valid (-90 to 90 for lat, -180 to 180 for lon)
- Check free tier quota (1M calls/month)

### ML Prediction Fails
- Ensure `model.pth` exists in `backend/storage/app/models/`
- Check Python script can load the model
- Verify model output format matches expected (single risk score 0-1)

## 📖 Documentation

See [WEATHER_ML_API.md](WEATHER_ML_API.md) for detailed API documentation.

## 🎉 Quick Start Checklist

- [ ] Sign up at https://www.weatherapi.com/signup.aspx
- [ ] Copy API key to `backend/.env` as `WEATHERAPI_KEY`
- [ ] Install Python dependencies: `pip install torch numpy`
- [ ] Add trained model to `backend/storage/app/models/model.pth`
- [ ] Start Laravel: `php artisan serve`
- [ ] Test endpoint with curl or Postman
- [ ] Integrate with Flutter frontend

You're all set! 🚀
