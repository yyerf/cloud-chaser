# 🤖 ML Model Integration Setup Guide

## Overview

This guide provides complete instructions for setting up the PyTorch-based ML prediction system for CloudChaser. The system enables real-time weather-based event risk assessment using machine learning.

---

## 📋 Table of Contents

1. [System Architecture](#system-architecture)
2. [Prerequisites](#prerequisites)
3. [VPS Setup (Production)](#vps-setup-production)
4. [Local Development Setup](#local-development-setup)
5. [Testing the Integration](#testing-the-integration)
6. [Troubleshooting](#troubleshooting)
7. [API Usage](#api-usage)

---

## 🏗️ System Architecture

```
Flutter App (Frontend)
    ↓ HTTP Request
Laravel API (Backend)
    ↓ Calls MLModelService.php
Python Script (predict.py)
    ↓ Loads PyTorch Model
ML Model (model.pth)
    ↓ Returns Prediction
Laravel API → Flutter App
```

### Components:

- **Frontend**: Flutter mobile app with ML service integration
- **Backend**: Laravel API with MLModelService
- **ML Script**: Python 3 script (`predict.py`) for PyTorch predictions
- **Model**: Trained PyTorch model (`model.pth`)

---

## ✅ Prerequisites

### VPS/Production Server Requirements:

- Ubuntu 20.04+ or similar Linux distribution
- Python 3.8+
- pip3 (Python package manager)
- 512MB+ RAM minimum
- PHP 8.2+ with Laravel 11
- Composer

### Development Requirements:

- Python 3.8+ (Windows/Mac/Linux)
- pip (Python package manager)
- Laravel development environment

---

## 🚀 VPS Setup (Production)

### Step 1: Install Python and Dependencies

```bash
# SSH into your VPS
ssh user@your-vps-ip

# Update system packages
sudo apt update && sudo apt upgrade -y

# Install Python 3 and pip
sudo apt install python3 python3-pip python3-venv -y

# Verify installation
python3 --version  # Should show 3.8+
pip3 --version
```

### Step 2: Install PyTorch and Dependencies

For **CPU-only** servers (recommended for VPS):

```bash
# Install PyTorch CPU version (lighter and faster for VPS)
pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu

# Install NumPy
pip3 install numpy

# Verify installation
python3 -c "import torch; print(f'PyTorch {torch.__version__} installed successfully')"
python3 -c "import numpy; print(f'NumPy {numpy.__version__} installed successfully')"
```

**Alternative: Install via requirements.txt** (Recommended)

```bash
# Create requirements.txt in your project
cat > /home/diapana-api/htdocs/api.diapana.dev/requirements.txt << 'EOF'
torch>=2.0.0
numpy>=1.24.0
EOF

# Install from requirements.txt
pip3 install -r /home/diapana-api/htdocs/api.diapana.dev/requirements.txt
```

### Step 3: Upload Model File

Your model file should be placed at:
```
/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/model.pth
```

Or alternatively:
```
/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/model.pth
```

Upload via SCP:
```bash
# From your local machine
scp model.pth user@your-vps:/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/
```

Or use FileZilla/SFTP client.

### Step 4: Set Correct Permissions

```bash
# Navigate to Laravel storage directory
cd /home/diapana-api/htdocs/api.diapana.dev/storage/app

# Create directories if they don't exist
mkdir -p models scripts

# Set ownership (replace 'diapana-api' with your user)
sudo chown -R diapana-api:diapana-api models scripts

# Set permissions
chmod 755 scripts/predict.py
chmod 644 models/model.pth
```

### Step 5: Test Python Script Directly

```bash
# Navigate to scripts directory
cd /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts

# Make script executable
chmod +x predict.py

# Test the script
python3 predict.py '{"features": [25.0, 70.0, 15.0]}'
```

**Expected Output:**
```json
{
  "success": true,
  "prediction": [[0.245]],
  "risk_score": 0.245,
  "safety_level": "safe",
  "input_raw": [25.0, 70.0, 15.0],
  "input_normalized": [0.5, 0.7, 0.15],
  "normalization_method": "MinMaxScaler",
  "model_path": "/path/to/model.pth"
}
```

### Step 6: Configure Laravel Environment

Edit your `.env` file:

```bash
nano /home/diapana-api/htdocs/api.diapana.dev/.env
```

Ensure these settings:

```env
APP_ENV=production
APP_DEBUG=false
LOG_CHANNEL=daily
LOG_LEVEL=error

# ML Configuration
PYTHON_PATH=/usr/bin/python3  # Optional: Auto-detected
```

### Step 7: Test from Laravel

```bash
# SSH into VPS
cd /home/diapana-api/htdocs/api.diapana.dev

# Run artisan tinker
php artisan tinker

# Test ML service
$ml = new App\Services\MLModelService();
$result = $ml->predict([25.0, 70.0, 15.0]);
print_r($result);
```

---

## 💻 Local Development Setup

### Windows Setup:

```powershell
# Install Python from python.org (3.8+)

# Install PyTorch
pip install torch torchvision torchaudio

# Install NumPy
pip install numpy

# Test installation
python -c "import torch; print(torch.__version__)"
```

### Mac/Linux Setup:

```bash
# Install Python 3
brew install python3  # Mac
sudo apt install python3 python3-pip  # Linux

# Install dependencies
pip3 install torch numpy

# Verify
python3 -c "import torch; print(torch.__version__)"
```

### Place Model File:

```
backend/storage/app/models/model.pth
```

### Test Locally:

```bash
cd backend/storage/app/scripts
python predict.py '{"features": [25.0, 70.0, 15.0]}'
```

---

## 🧪 Testing the Integration

### 1. Test Python Script Directly

```bash
# On VPS
python3 /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/predict.py '{"features": [28.5, 75.0, 12.3]}'

# On Windows
python backend/storage/app/scripts/predict.py "{\"features\": [28.5, 75.0, 12.3]}"
```

### 2. Test via API Endpoint

Using cURL:

```bash
# Get auth token first
curl -X POST https://api.diapana.dev/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "test@example.com", "password": "password"}'

# Test ML prediction
curl -X POST https://api.diapana.dev/api/ml/event-risk \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "temperature": 28.5,
    "humidity": 75.0,
    "wind_speed": 12.3
  }'
```

Expected Response:
```json
{
  "success": true,
  "data": {
    "risk_score": 0.245,
    "safety_level": "safe",
    "recommendation": "Excellent conditions for outdoor events",
    "input": {
      "temperature": 28.5,
      "humidity": 75.0,
      "wind_speed": 12.3
    }
  }
}
```

### 3. Test from Flutter App

The ML service is already integrated in your Flutter app. Use the example screen:

```dart
import 'package:frontend/screens/ml_prediction_example.dart';

// Navigate to test screen
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => MLPredictionExample()),
);
```

---

## 🔧 Troubleshooting

### Issue 1: "Model file not found"

**Solution:**
```bash
# Check if file exists
ls -la /home/diapana-api/htdocs/api.diapana.dev/storage/app/models/model.pth

# Verify permissions
ls -l /home/diapana-api/htdocs/api.diapana.dev/storage/app/models/

# Re-upload if missing
scp model.pth user@vps:/home/diapana-api/htdocs/api.diapana.dev/storage/app/models/
```

### Issue 2: "python3: command not found"

**Solution:**
```bash
# Install Python 3
sudo apt install python3 python3-pip

# Verify
which python3
python3 --version
```

### Issue 3: "No module named 'torch'"

**Solution:**
```bash
# Install PyTorch
pip3 install torch --index-url https://download.pytorch.org/whl/cpu

# Verify
python3 -c "import torch"
```

### Issue 4: "Permission denied" when running script

**Solution:**
```bash
chmod +x /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/predict.py
chmod 755 /home/diapana-api/htdocs/api.diapana.dev/storage/app/scripts/
```

### Issue 5: API returns 503 "ML service unavailable"

**Check Laravel logs:**
```bash
tail -f /home/diapana-api/htdocs/api.diapana.dev/storage/logs/laravel.log
```

**Common causes:**
- Python not installed
- PyTorch not installed
- Model file missing
- Script permissions incorrect
- Wrong Python path

---

## 📚 API Usage

### Endpoint 1: Event Risk Score

```http
POST /api/ml/event-risk
Authorization: Bearer {token}
Content-Type: application/json

{
  "temperature": 28.5,
  "humidity": 75.0,
  "wind_speed": 12.3
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "risk_score": 0.245,
    "safety_level": "safe",
    "recommendation": "Excellent conditions for outdoor events",
    "input": { ... }
  }
}
```

### Endpoint 2: General Prediction

```http
POST /api/ml/predict
Authorization: Bearer {token}
Content-Type: application/json

{
  "features": [28.5, 75.0, 12.3]
}
```

### Endpoint 3: Optimize Dates

```http
POST /api/ml/optimize-dates
Authorization: Bearer {token}
Content-Type: application/json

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
```

---

## 🎯 Feature Normalization

The model expects normalized features using MinMaxScaler:

| Feature     | Min  | Max  | Example Raw | Normalized |
|-------------|------|------|-------------|------------|
| Temperature | 0°C  | 50°C | 25°C        | 0.5        |
| Humidity    | 0%   | 100% | 70%         | 0.7        |
| Wind Speed  | 0 km/h | 100 km/h | 15 km/h | 0.15    |

**Formula:** `normalized = (value - min) / (max - min)`

The `predict.py` script handles this automatically.

---

## 🔐 Security Best Practices

1. **Never expose Python errors to users** (handled via error catching)
2. **Validate all inputs** (implemented in API routes)
3. **Use environment-specific logging** (production logs less verbose)
4. **Restrict file permissions** (755 for scripts, 644 for models)
5. **Monitor API usage** (check Laravel logs regularly)

---

## 📊 Performance Optimization

### CPU Optimization:
- Use CPU-only PyTorch (smaller, faster on VPS)
- Set `torch.set_num_threads(1)` for single-core servers
- Cache model in memory (future enhancement)

### Response Time:
- First prediction: ~2-5 seconds (model loading)
- Subsequent predictions: ~100-500ms
- Consider keeping Python process alive for production

---

## 📞 Support

If you encounter issues:

1. Check Laravel logs: `storage/logs/laravel.log`
2. Test Python script directly
3. Verify file permissions and paths
4. Ensure all dependencies are installed

---

## ✅ Checklist

- [ ] Python 3.8+ installed on VPS
- [ ] PyTorch and NumPy installed
- [ ] Model file uploaded to correct path
- [ ] Script has execute permissions
- [ ] Python script tested directly
- [ ] API endpoints return successful responses
- [ ] Flutter app can communicate with API
- [ ] Error handling tested
- [ ] Logs are being written correctly

---

**Last Updated:** October 5, 2025  
**Version:** 2.0  
**Status:** Production Ready ✅
