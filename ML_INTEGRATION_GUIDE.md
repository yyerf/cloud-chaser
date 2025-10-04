# 🤖 ML Model Integration Guide

## ✅ What We've Created

### **Step 5: Backend API Endpoints** ✅
**File:** `backend/routes/api.php`

Added 3 ML prediction endpoints:

1. **`POST /api/ml/predict`** - General prediction
2. **`POST /api/ml/event-risk`** - Get event risk score
3. **`POST /api/ml/optimize-dates`** - Get optimized dates

---

### **Step 6: Flutter ML Service** ✅
**File:** `frontend/lib/services/ml_service.dart`

Created service with 3 methods:
- `getPrediction()` - Call model with custom features
- `getEventRiskScore()` - Get risk score for weather
- `getOptimizedDates()` - Get best dates for events

---

## 📋 Complete Integration Checklist

### ✅ Already Done (In VS Code)
- [x] Created `backend/app/Services/MLModelService.php`
- [x] Added API endpoints in `backend/routes/api.php`
- [x] Created `frontend/lib/services/ml_service.dart`
- [x] Created example screen `frontend/lib/screens/ml_prediction_example.dart`

### ⏳ Still Need To Do (On VPS)

#### **Step 1: Upload model.pth to VPS**
```bash
# From your local machine
scp model.pth root@62.72.46.140:/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/
```

#### **Step 2: Install Python on VPS**
```bash
# SSH into VPS
ssh root@62.72.46.140

# Install Python and pip
apt update
apt install python3 python3-pip -y

# Install PyTorch (CPU version)
pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
```

#### **Step 3: Create prediction script on VPS**
```bash
# Create directory
mkdir -p /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts

# Create predict.py (see content below)
nano /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/predict.py
```

**predict.py content:**
```python
#!/usr/bin/env python3
import torch
import sys
import json

# Load your trained model
MODEL_PATH = '/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/model.pth'
model = torch.load(MODEL_PATH, map_location=torch.device('cpu'))
model.eval()

# Get input from Laravel
input_data = json.loads(sys.argv[1])

# Make prediction
with torch.no_grad():
    # Adjust based on YOUR model's input format
    features = torch.tensor([input_data['features']], dtype=torch.float32)
    prediction = model(features)

# Return result as JSON
result = {
    'prediction': prediction.tolist(),
    'risk_score': float(prediction[0]) if len(prediction[0]) == 1 else float(prediction[0][0])
}

print(json.dumps(result))
```

Make it executable:
```bash
chmod +x /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/predict.py
```

#### **Step 4: Push code to VPS**
```bash
# From your local machine (in VS Code terminal)
cd C:\Users\Geff\Desktop\NASASpaceAppsChallenge
git add .
git commit -m "Add ML model integration"
git push origin main

# On VPS
cd /home/diapana-api/htdocs/api.diapana.dev
git pull origin main
```

#### **Step 5: Install Symfony Process package**
```bash
# On VPS
cd /home/diapana-api/htdocs/api.diapana.dev
composer require symfony/process
```

#### **Step 6: Test the integration**
```bash
# Test Python script directly
python3 /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/predict.py '{"features": [28.5, 75.0, 12.3]}'

# Should output JSON like:
# {"prediction": [[0.45]], "risk_score": 0.45}
```

#### **Step 7: Test API endpoint**
```bash
# Get auth token first
curl -X POST https://api.diapana.dev/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"your@email.com","password":"yourpassword"}'

# Use the token to test ML endpoint
curl -X POST https://api.diapana.dev/api/ml/event-risk \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d '{
    "temperature": 28.5,
    "humidity": 75.0,
    "wind_speed": 12.3
  }'

# Expected response:
# {
#   "success": true,
#   "risk_score": 0.45,
#   "safety_level": "caution"
# }
```

---

## 🎯 How to Use in Your Flutter App

### **Method 1: Get Risk Score for Current Weather**

```dart
import '../services/ml_service.dart';

final mlService = MLService();

// Get risk score
try {
  final result = await mlService.getEventRiskScore(
    temperature: 28.5,
    humidity: 75.0,
    windSpeed: 12.3,
  );

  print('Risk Score: ${result['risk_score']}');
  print('Safety Level: ${result['safety_level']}');
  
  // Display to user
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Event Safety'),
      content: Text(
        'Risk: ${(result['risk_score'] * 100).toStringAsFixed(1)}%\n'
        'Level: ${result['safety_level']}'
      ),
    ),
  );
} catch (e) {
  print('Error: $e');
}
```

### **Method 2: Get Optimized Dates**

```dart
// When user wants to find best date for event
final weatherData = [
  {
    'date': '2025-10-10',
    'temperature': 28.5,
    'humidity': 75.0,
    'wind_speed': 12.3,
  },
  {
    'date': '2025-10-11',
    'temperature': 26.0,
    'humidity': 65.0,
    'wind_speed': 8.5,
  },
];

final optimized = await mlService.getOptimizedDates(weatherData);

// Display sorted by safety
for (var date in optimized) {
  print('Date: ${date['date']}');
  print('Risk: ${date['risk_score']}');
  print('Safety: ${date['safety_level']}');
  print('---');
}
```

### **Method 3: Integrate with Event Creation**

```dart
// In calendar_screen.dart when creating event
Future<void> _createEventWithAI() async {
  // Get weather forecast for next 7 days
  final weatherData = await _weatherService.getWeatherForRange(...);
  
  // Transform to ML format
  final mlWeatherData = weatherData.entries.map((entry) => {
    'date': entry.key.toIso8601String(),
    'temperature': entry.value['temperature'],
    'humidity': entry.value['humidity'],
    'wind_speed': entry.value['wind_speed'],
  }).toList();
  
  // Get AI recommendations
  final mlService = MLService();
  final optimized = await mlService.getOptimizedDates(mlWeatherData);
  
  // Show top 3 recommendations to user
  setState(() {
    _aiSuggestions = optimized.take(3).toList();
  });
}
```

---

## 🧪 Testing Locally (Before VPS)

You can't test the ML model locally because model.pth needs to be on the VPS, but you can:

1. **Test API structure:**
```bash
# Run Laravel backend locally
cd backend
php artisan serve

# Backend will be at http://localhost:8000
```

2. **Mock ML Service for development:**
```dart
// Create mock_ml_service.dart for testing
class MockMLService extends MLService {
  @override
  Future<Map<String, dynamic>> getEventRiskScore({
    required double temperature,
    required double humidity,
    required double windSpeed,
  }) async {
    // Return fake data for testing
    await Future.delayed(Duration(seconds: 1));
    return {
      'risk_score': 0.35,
      'safety_level': 'caution',
    };
  }
}
```

---

## 📊 API Endpoints Reference

### **1. General Prediction**
```
POST /api/ml/predict
Authorization: Bearer {token}

Request:
{
  "features": [28.5, 75.0, 12.3]
}

Response:
{
  "success": true,
  "prediction": {
    "prediction": [[0.45]],
    "risk_score": 0.45
  }
}
```

### **2. Event Risk Score**
```
POST /api/ml/event-risk
Authorization: Bearer {token}

Request:
{
  "temperature": 28.5,
  "humidity": 75.0,
  "wind_speed": 12.3
}

Response:
{
  "success": true,
  "risk_score": 0.45,
  "safety_level": "caution"
}
```

### **3. Optimize Dates**
```
POST /api/ml/optimize-dates
Authorization: Bearer {token}

Request:
{
  "weather_data": [
    {
      "date": "2025-10-10",
      "temperature": 28.5,
      "humidity": 75.0,
      "wind_speed": 12.3
    },
    {
      "date": "2025-10-11",
      "temperature": 26.0,
      "humidity": 65.0,
      "wind_speed": 8.5
    }
  ]
}

Response:
{
  "success": true,
  "optimized_dates": [
    {
      "date": "2025-10-11",
      "risk_score": 0.25,
      "safety_level": "safe"
    },
    {
      "date": "2025-10-10",
      "risk_score": 0.45,
      "safety_level": "caution"
    }
  ]
}
```

---

## 🐛 Troubleshooting

### **Error: "python3: command not found"**
```bash
# Install Python on VPS
apt install python3 python3-pip -y
```

### **Error: "No module named 'torch'"**
```bash
# Install PyTorch
pip3 install torch --index-url https://download.pytorch.org/whl/cpu
```

### **Error: "model.pth not found"**
```bash
# Check if file exists
ls -la /home/diapana-api/htdocs/api.diapana.dev/storage/app/models/

# Re-upload if missing
scp model.pth root@62.72.46.140:/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/
```

### **Error: "Prediction failed"**
```bash
# Test Python script directly
python3 /path/to/predict.py '{"features": [28.5, 75.0, 12.3]}'

# Check Python errors
journalctl -u php8.2-fpm -n 50
```

---

## ✅ Summary

**What's Done:**
✅ Laravel ML service created
✅ API endpoints added
✅ Flutter ML service created
✅ Example screen created

**What's Next:**
1. Upload model.pth to VPS
2. Install Python on VPS
3. Create predict.py script
4. Push code to VPS
5. Test API endpoints
6. Use in Flutter app

**Your ML model is now ready to use via API!** 🚀
