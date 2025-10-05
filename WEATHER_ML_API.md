# Weather ML API Documentation

## Overview
The CloudChaser backend integrates **WeatherAPI.com** with ML risk prediction to forecast weather conditions and assess event safety.

## API Endpoints

All endpoints require authentication via Sanctum token.

### 1. Get Current Weather with ML Prediction

**Endpoint:** `GET /api/weather/current`

**Parameters:**
- `lat` (required): Latitude (-90 to 90)
- `lon` (required): Longitude (-180 to 180)

**Example Request:**
```bash
curl -X GET "http://localhost:8000/api/weather/current?lat=14.5995&lon=120.9842" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Example Response:**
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

### 2. Get Weather Forecast with ML Predictions

**Endpoint:** `GET /api/weather/forecast`

**Parameters:**
- `lat` (required): Latitude (-90 to 90)
- `lon` (required): Longitude (-180 to 180)
- `days` (optional): Number of days (1-3, default: 3) - Free tier limit

**Example Request:**
```bash
curl -X GET "http://localhost:8000/api/weather/forecast?lat=14.5995&lon=120.9842&days=3" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**Example Response:**
```json
{
  "success": true,
  "data": [
    {
      "date": "2025-10-05 12:00",
      "temperature": 29.0,
      "feels_like": 32.5,
      "humidity": 70,
      "wind_speed": 10.8,
      "weather": "Clear",
      "description": "Clear",
      "chance_of_rain": 10,
      "uv_index": 7,
      "cloud_cover": 20,
      "ml_prediction": {
        "risk_score": 0.210,
        "safety_level": "safe"
      }
    },
    {
      "date": "2025-10-05 15:00",
      "temperature": 30.5,
      "feels_like": 34.0,
      "humidity": 68,
      "wind_speed": 14.4,
      "weather": "Partly cloudy",
      "description": "Partly cloudy",
      "chance_of_rain": 25,
      "uv_index": 8,
      "cloud_cover": 35,
      "ml_prediction": {
        "risk_score": 0.320,
        "safety_level": "caution"
      }
    }
  ]
}
```

## Safety Levels

The ML model classifies conditions into three safety levels:

- **safe**: Risk score < 0.3 - Excellent conditions for outdoor activities
- **caution**: Risk score 0.3-0.6 - Moderate risk, take precautions
- **unsafe**: Risk score > 0.6 - High risk, consider rescheduling

## Setup Instructions

### 1. Get WeatherAPI.com API Key

1. Visit https://www.weatherapi.com/signup.aspx
2. Sign up for a **FREE account** (1M calls/month)
3. Copy your API key from the dashboard

### 2. Update Environment Variables

Edit `backend/.env` and add your WeatherAPI key:

```env
WEATHERAPI_KEY=your_actual_api_key_here
```

### 3. Install Python Dependencies

```bash
cd backend/storage/app/scripts
pip install torch numpy
```

### 4. Ensure ML Model Exists

Make sure the trained model file exists at:
```
backend/storage/app/models/model.pth
```

### 5. Test the Python Script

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

## Usage in Frontend

### Flutter Example

```dart
import 'package:cloudchaser/services/api_service.dart';

// Get current weather with ML prediction
final response = await ApiService.get('/weather/current', {
  'lat': '14.5995',
  'lon': '120.9842',
});

if (response['success']) {
  final weather = response['data']['weather'];
  final prediction = response['data']['ml_prediction'];

  print('Temperature: ${weather['temperature']}°C');
  print('Humidity: ${weather['humidity']}%');
  print('Wind Speed: ${weather['wind_speed']} km/h');
  print('Risk Score: ${prediction['risk_score']}');
  print('Safety Level: ${prediction['safety_level']}');

  // Additional WeatherAPI.com data
  print('UV Index: ${weather['uv_index']}');
  print('Cloud Cover: ${weather['cloud_cover']}%');
  print('Visibility: ${weather['visibility']} km');
}
```

## Error Handling

All endpoints return consistent error responses:

```json
{
  "success": false,
  "error": "Error message description"
}
```

Common errors:
- Missing or invalid coordinates
- WeatherAPI.com failure (check API key and quota)
- ML model prediction failure (check Python setup)
- Missing authentication token

## WeatherAPI.com Features

### Free Tier Benefits:
- ✅ **1,000,000 calls/month**
- ✅ Real-time weather data
- ✅ 3-day hourly forecast
- ✅ Location search
- ✅ Historical weather (last 7 days)
- ✅ Weather alerts
- ✅ Air quality index (optional)

### Paid Tier Benefits (if needed):
- 14-day forecast
- Marine weather
- Skiing weather
- Astronomy data

## Technical Details

- **Weather Data Source**: WeatherAPI.com (Free tier)
- **ML Model**: PyTorch-based risk prediction model
- **Temperature Unit**: Celsius
- **Wind Speed Unit**: km/h
- **Humidity**: Percentage (0-100)
- **Forecast**: Hourly data for 3 days (free tier)

## API Rate Limits

**Free Tier:**
- 1,000,000 calls per month
- ~33,333 calls per day
- ~1,389 calls per hour

This is more than sufficient for most applications!

## Notes

- Weather forecast provides hourly data for 3 days (free tier)
- Paid tier extends forecast to 14 days
- ML predictions are cached briefly to reduce Python script calls
- The model uses MinMaxScaler normalization matching training data
- WeatherAPI.com provides more detailed data than OpenWeather API
