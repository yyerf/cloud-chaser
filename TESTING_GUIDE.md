# 🧪 Complete ML Model Testing Guide

## 📋 Testing Phases

1. **VPS Setup** - Install Python & dependencies
2. **Upload Model** - Get model.pth to VPS
3. **Create Python Script** - Make prediction script
4. **Test Python Script** - Test model directly
5. **Pull Laravel Code** - Update backend code
6. **Test API Endpoint** - Test via curl/Postman
7. **Test Flutter App** - Test from mobile app

---

## Phase 1: VPS Setup & Python Installation

### Step 1.1: SSH into VPS
```bash
ssh root@62.72.46.140
```

### Step 1.2: Check Python Version
```bash
python3 --version
# Should show Python 3.x.x
# If not installed, continue to next step
```

### Step 1.3: Install Python (if needed)
```bash
apt update
apt install python3 python3-pip -y

# Verify installation
python3 --version
pip3 --version
```

### Step 1.4: Install PyTorch and scikit-learn (CPU version for VPS)
```bash
# This might take 5-10 minutes
pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu

# Install scikit-learn (required for models with MinMaxScaler)
pip3 install scikit-learn

# Verify PyTorch installation
python3 -c "import torch; print('PyTorch version:', torch.__version__)"
python3 -c "import sklearn; print('scikit-learn version:', sklearn.__version__)"
```

**Expected output:**
```
PyTorch version: 2.x.x+cpu
```

---

## Phase 2: Upload model.pth to VPS

### Step 2.1: Create directory for model on VPS
```bash
# Still on VPS
mkdir -p /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models
mkdir -p /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/scripts

# Check directories created
ls -la /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/
```

### Step 2.2: Upload model.pth from your PC

**Option A: Using SCP (From PowerShell on your PC)**
```powershell
# Open NEW PowerShell terminal (don't close SSH session)
# Navigate to where your model.pth is located
cd C:\path\to\your\model\folder

# Upload to VPS
scp model.pth root@62.72.46.140:/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/
```

**Option B: Using WinSCP (GUI tool)**
1. Download WinSCP: https://winscp.net/
2. Connect to: `62.72.46.140` (user: `root`)
3. Navigate to: `/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/`
4. Drag & drop `model.pth` file

**Option C: Using FileZilla**
1. Download FileZilla: https://filezilla-project.org/
2. Connect via SFTP to `62.72.46.140`
3. Upload `model.pth` to the models folder

### Step 2.3: Verify model uploaded
```bash
# Back on VPS SSH
ls -lh /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/

# Should show model.pth with file size
```

---

## Phase 3: Create Python Prediction Script

### Step 3.1: Create predict.py
```bash
# On VPS
nano /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/scripts/predict.py
```

### Step 3.2: Paste this content
```python
#!/usr/bin/env python3
import torch
import sys
import json
import traceback

def main():
    try:
        # Path to your model
        MODEL_PATH = '/home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/model.pth'
        
        # Load model with weights_only=False to support sklearn components
        model = torch.load(MODEL_PATH, map_location=torch.device('cpu'), weights_only=False)
        model.eval()
        
        # Get input from command line argument
        input_data = json.loads(sys.argv[1])
        features = input_data['features']
        
        # Convert to tensor
        # Adjust shape based on YOUR model's requirements
        input_tensor = torch.tensor([features], dtype=torch.float32)
        
        # Make prediction
        with torch.no_grad():
            output = model(input_tensor)
        
        # Convert output to list
        prediction = output.numpy().tolist()
        
        # Calculate risk score
        # Adjust this based on your model's output format
        if isinstance(prediction[0], list):
            risk_score = float(prediction[0][0])
        else:
            risk_score = float(prediction[0])
        
        # Return result as JSON
        result = {
            'prediction': prediction,
            'risk_score': risk_score
        }
        
        print(json.dumps(result))
        
    except Exception as e:
        # Return error as JSON
        error_result = {
            'error': str(e),
            'traceback': traceback.format_exc()
        }
        print(json.dumps(error_result))
        sys.exit(1)

if __name__ == '__main__':
    main()
```

### Step 3.3: Save and exit
- Press `Ctrl+X`
- Press `Y`
- Press `Enter`

### Step 3.4: Make script executable
```bash
chmod +x /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/scripts/predict.py
```

---

## Phase 4: Test Python Script Directly

### Step 4.1: Test with sample data
```bash
# On VPS
python3 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/scripts/predict.py '{"features": [28.5, 75.0, 12.3]}'
```

**Expected successful output:**
```json
{"prediction": [[0.45]], "risk_score": 0.45}
```

**If you get an error:**
```json
{"error": "...", "traceback": "..."}
```

### Step 4.2: Common Issues & Solutions

**Error: "No module named 'torch'"**
```bash
pip3 install torch --index-url https://download.pytorch.org/whl/cpu
```

**Error: "model.pth not found"**
```bash
# Check if file exists
ls -la /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/models/model.pth

# Re-upload if missing
```

**Error: "RuntimeError: PytorchStreamReader failed"**
- Your model.pth file is corrupted during upload
- Re-upload the file

**Error: "Expected input shape..."**
- Your model expects different input format
- Check how many features your model was trained with
- Adjust the input in predict.py

**Error: "Weights only load failed" or "MinMaxScaler not allowed"**
```bash
# Install scikit-learn
pip3 install scikit-learn

# Make sure predict.py has weights_only=False in torch.load()
# This is already included in the script above
```

### Step 4.3: Test with different values
```bash
# Test with different weather conditions
python3 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/scripts/predict.py '{"features": [30.0, 80.0, 15.0]}'

python3 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/app/scripts/predict.py '{"features": [25.0, 60.0, 8.0]}'
```

---

## Phase 5: Pull Latest Laravel Code

### Step 5.1: Navigate to project directory
```bash
cd /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge
```

### Step 5.2: Pull latest code from GitHub
```bash
git pull origin main
```

**Expected output:**
```
Updating xxxxx..yyyyy
Fast-forward
 backend/app/Services/MLModelService.php    | xxx +++
 backend/routes/api.php                     | xxx +++
 ...
```

### Step 5.3: Install Symfony Process package
```bash
composer require symfony/process
```

**Expected output:**
```
Using version ^7.x for symfony/process
...
Package operations: 1 install, 0 updates, 0 removals
  - Installing symfony/process (v7.x.x): Extracting archive
...
```

### Step 5.4: Clear Laravel cache
```bash
php artisan config:clear
php artisan cache:clear
php artisan route:clear
```

### Step 5.5: Verify new routes exist
```bash
php artisan route:list | grep ml
```

**Expected output:**
```
POST   api/ml/predict ..................
POST   api/ml/event-risk ...............
POST   api/ml/optimize-dates ...........
```

---

## Phase 6: Test API Endpoints

### Step 6.1: Get Authentication Token

**First, login to get a token:**
```bash
curl -X POST https://api.diapana.dev/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "your@email.com",
    "password": "yourpassword"
  }'
```

**Expected response:**
```json
{
  "token": "1|abcdefghijklmnopqrstuvwxyz1234567890",
  "user": {
    "uuid": "...",
    "name": "Your Name",
    "email": "your@email.com"
  }
}
```

**Copy the token value!** You'll need it for next steps.

### Step 6.2: Test Event Risk Endpoint
```bash
# Replace YOUR_TOKEN_HERE with actual token
curl -X POST https://api.diapana.dev/api/ml/event-risk \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d '{
    "temperature": 28.5,
    "humidity": 75.0,
    "wind_speed": 12.3
  }'
```

**Expected successful response:**
```json
{
  "success": true,
  "risk_score": 0.45,
  "safety_level": "caution"
}
```

**If you get error:**
```json
{
  "success": false,
  "error": "Prediction failed: ..."
}
```

### Step 6.3: Test Optimize Dates Endpoint
```bash
curl -X POST https://api.diapana.dev/api/ml/optimize-dates \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -d '{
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
      },
      {
        "date": "2025-10-12",
        "temperature": 30.0,
        "humidity": 85.0,
        "wind_speed": 15.0
      }
    ]
  }'
```

**Expected response:**
```json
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
    },
    {
      "date": "2025-10-12",
      "risk_score": 0.65,
      "safety_level": "unsafe"
    }
  ]
}
```

### Step 6.4: Check Laravel Logs (if errors occur)
```bash
# View latest logs
tail -f /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/logs/laravel.log

# Or view last 50 lines
tail -n 50 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/logs/laravel.log
```

---

## Phase 7: Test from Flutter App

### Step 7.1: Update Flutter .env file
```bash
# On your PC (in VS Code)
# Edit: frontend/.env
API_BASE_URL=https://api.diapana.dev/api
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
```

### Step 7.2: Create a test screen (already created!)

The file `frontend/lib/screens/ml_prediction_example.dart` is ready to use!

### Step 7.3: Add route to test screen

**Edit: `frontend/lib/main.dart`**

Find the home screen navigation and add a button to test ML:

```dart
// In any screen, add a button like this:
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MLPredictionExample(),
      ),
    );
  },
  child: const Text('Test ML Predictions'),
)
```

### Step 7.4: Run Flutter app
```bash
# On your PC
cd C:\Users\Geff\Desktop\NASASpaceAppsChallenge\frontend

# Make sure emulator is running
flutter emulators --launch Pixel_7

# Run app
flutter run
```

### Step 7.5: Test in the app

1. **Login** to the app with your credentials
2. **Navigate** to ML Prediction Example screen
3. **Click** "Get Event Risk Score" button
4. **Verify** you see the risk score and safety level
5. **Click** "Get Optimized Dates" button
6. **Verify** you see sorted dates

---

## 🎯 Complete Test Checklist

### VPS Setup
- [ ] SSH into VPS successful
- [ ] Python 3 installed
- [ ] PyTorch installed
- [ ] Model.pth uploaded
- [ ] predict.py created
- [ ] Python script test successful

### Laravel Backend
- [ ] Code pulled from GitHub
- [ ] Symfony Process installed
- [ ] Routes visible in route:list
- [ ] Auth token obtained
- [ ] /ml/event-risk endpoint works
- [ ] /ml/optimize-dates endpoint works

### Flutter App
- [ ] .env file updated
- [ ] App runs on emulator
- [ ] Login successful
- [ ] ML predictions work
- [ ] Risk scores display correctly
- [ ] Optimized dates display correctly

---

## 🐛 Common Issues & Solutions

### Issue: "401 Unauthorized" from API
**Solution:**
```bash
# Get a fresh token
curl -X POST https://api.diapana.dev/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"your@email.com","password":"yourpassword"}'
```

### Issue: "500 Internal Server Error"
**Solution:**
```bash
# Check Laravel logs
tail -n 50 /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/logs/laravel.log

# Check PHP-FPM logs
journalctl -u php8.2-fpm -n 50
```

### Issue: Python script timeout
**Solution:**
```bash
# Increase timeout in MLModelService.php
# Change: $process->setTimeout(30);
# To: $process->setTimeout(60);
```

### Issue: Model predictions seem wrong
**Solution:**
- Verify input features are in correct order
- Check if model expects normalized/scaled inputs
- Verify model output format matches expectations

---

## 📊 Expected Results Summary

### Python Script Test
```json
{"prediction": [[0.45]], "risk_score": 0.45}
```

### API Event Risk Test
```json
{
  "success": true,
  "risk_score": 0.45,
  "safety_level": "caution"
}
```

### API Optimize Dates Test
```json
{
  "success": true,
  "optimized_dates": [
    {"date": "2025-10-11", "risk_score": 0.25, "safety_level": "safe"},
    {"date": "2025-10-10", "risk_score": 0.45, "safety_level": "caution"},
    {"date": "2025-10-12", "risk_score": 0.65, "safety_level": "unsafe"}
  ]
}
```

---

## ✅ Success Criteria

Your ML model integration is working if:
1. ✅ Python script returns predictions
2. ✅ API endpoints return JSON with predictions
3. ✅ Flutter app displays risk scores
4. ✅ Dates are sorted by safety level
5. ✅ No errors in Laravel logs

---

## 🚀 Next Steps After Testing

Once everything works:
1. Remove test/example screens
2. Integrate ML predictions into real event creation flow
3. Show AI recommendations to users
4. Add loading states and error handling
5. Optimize for production

---

**Ready to start testing? Begin with Phase 1!** 🎯
