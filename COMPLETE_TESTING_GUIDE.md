# 🎯 Complete End-to-End Testing Guide

**Goal:** Test that your entire CloudChaser app works - Backend API + ML Model + Flutter App

---

## 📋 Quick Test Checklist

- [ ] Backend API is responding
- [ ] Can register/login users
- [ ] Can create events
- [ ] ML model makes predictions
- [ ] Flutter app connects to API
- [ ] Flutter app displays data correctly

---

## 🧪 Part 1: Test Backend API (10 minutes)

### Step 1.1: Test Basic API Health

**On your VPS (SSH):**

```bash
# SSH into VPS
ssh root@62.72.46.140

# Test basic endpoint
curl https://api.diapana.dev/api/test
```

**Expected Response:**
```json
{"message":"Backend is working!","timestamp":"2025-10-05T..."}
```

✅ **If you see this, your Laravel backend is working!**

---

### Step 1.2: Register a Test User

```bash
# Register a new user
curl -X POST https://api.diapana.dev/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123",
    "password_confirmation": "password123",
    "role": "organizer"
  }'
```

**Expected Response:**
```json
{
  "token": "1|xxxxxxxxxxxxxxxxxxxxx",
  "user": {
    "uuid": "...",
    "name": "Test User",
    "email": "test@example.com",
    "role": "organizer"
  }
}
```

**📝 Copy and save the token!** You'll need it for next steps.

---

### Step 1.3: Test Login

```bash
# Login with the user you just created
curl -X POST https://api.diapana.dev/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

**Expected Response:**
```json
{
  "token": "1|xxxxxxxxxxxxxxxxxxxxx",
  "user": {
    "uuid": "...",
    "name": "Test User",
    "email": "test@example.com"
  }
}
```

✅ **Authentication working!**

---

### Step 1.4: Test Creating an Event

```bash
# Replace YOUR_TOKEN with the token from login
curl -X POST https://api.diapana.dev/api/events \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "title": "Beach Volleyball",
    "description": "Fun beach volleyball game",
    "activity_type": "outdoor_sports",
    "location": {
      "lat": 7.1907,
      "lng": 125.4553,
      "name": "Davao City Beach"
    }
  }'
```

**Expected Response:**
```json
{
  "data": {
    "uuid": "...",
    "title": "Beach Volleyball",
    "description": "Fun beach volleyball game",
    "activity_type": "outdoor_sports",
    "location": {
      "lat": 7.1907,
      "lng": 125.4553,
      "name": "Davao City Beach"
    },
    "creator": {
      "name": "Test User",
      "email": "test@example.com"
    }
  }
}
```

✅ **Event creation working!**

---

### Step 1.5: Test ML Prediction (If model.pth uploaded)

```bash
# Test ML prediction endpoint
curl -X POST https://api.diapana.dev/api/ml/event-risk \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "temperature": 28.5,
    "humidity": 75.0,
    "wind_speed": 12.3
  }'
```

**Expected Response:**
```json
{
  "success": true,
  "risk_score": 0.45,
  "safety_level": "caution"
}
```

✅ **ML model working!**

**If you get an error:** ML model not set up yet (that's okay, continue to Flutter testing)

---

## 📱 Part 2: Test Flutter App (15 minutes)

### Step 2.1: Create Frontend .env File

**On your PC (in VS Code):**

1. **Create file:** `frontend/.env`

2. **Add this content:**
```env
API_BASE_URL=https://api.diapana.dev/api
GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
```

3. **Save the file**

---

### Step 2.2: Install Flutter Dependencies

**In VS Code Terminal (PowerShell):**

```powershell
cd C:\Users\Geff\Desktop\NASASpaceAppsChallenge\frontend

# Get dependencies
flutter pub get

# Check for errors
flutter doctor
```

**Expected:** No critical errors (warnings are okay)

---

### Step 2.3: Start Android Emulator

```powershell
# List available emulators
flutter emulators

# Launch Pixel 7 emulator
flutter emulators --launch Pixel_7
```

**Wait 1-2 minutes** for emulator to fully boot up.

---

### Step 2.4: Run the Flutter App

```powershell
# Run the app
flutter run
```

**Expected output:**
```
Launching lib/main.dart on Pixel 7 in debug mode...
Running Gradle task 'assembleDebug'...
✓ Built build/app/outputs/flutter-apk/app-debug.apk.
Installing build/app/outputs/flutter-apk/app.apk...
Syncing files to device Pixel 7...
Flutter run key commands.
```

**App should launch on emulator!** 🎉

---

### Step 2.5: Test User Registration in App

**On the emulator:**

1. **Open the app** (should show login screen)
2. **Tap "Register"** link
3. **Fill in:**
   - Name: Your Name
   - Email: yourname@example.com
   - Password: password123
   - Confirm Password: password123
   - Role: Organizer
4. **Tap "Register"** button

**Expected:**
- Loading indicator appears
- After 1-2 seconds, you're logged in
- You see the home/dashboard screen

✅ **Registration working!**

---

### Step 2.6: Test Creating an Event in App

**On the emulator:**

1. **Tap the "+" button** or "Create Event"
2. **Fill in event details:**
   - Title: Test Event
   - Description: Testing the app
   - Activity Type: Outdoor Sports
   - Select location on map
3. **Tap "Create Event"**

**Expected:**
- Event is created
- You see the event in your events list
- Event details show correctly

✅ **Event creation from app working!**

---

### Step 2.7: Test Map View

**On the emulator:**

1. **Go to Map tab** (navigation bar)
2. **Check:**
   - Map loads
   - Your created events show as markers
   - Can tap markers to see event details

**Expected:**
- Google Maps loads
- Event markers appear
- No errors in console

✅ **Map integration working!**

---

## 🎯 Part 3: Full Integration Test (5 minutes)

### Test Complete User Flow

**Do this entire flow without stopping:**

1. ✅ **Register** a new user (different email)
2. ✅ **Login** successfully
3. ✅ **Create an event** with location
4. ✅ **View event** in events list
5. ✅ **View event** on map
6. ✅ **Open event details**
7. ✅ **Join the event** (if participant role)
8. ✅ **Send a message** in event chat

**If all steps work:** Your app is fully functional! 🎉

---

## 🐛 Troubleshooting Common Issues

### Issue 1: "Failed to connect to API"

**In Flutter app console:**
```
SocketException: Failed host lookup: 'api.diapana.dev'
```

**Solution:**
```powershell
# Check .env file exists
ls frontend\.env

# Verify content
cat frontend\.env

# Should show:
# API_BASE_URL=https://api.diapana.dev/api
```

**Then restart app:**
```powershell
# Press 'r' in terminal to hot reload
# Or 'R' to hot restart
```

---

### Issue 2: "401 Unauthorized"

**Solution:** Token expired or invalid

```dart
// In the app, logout and login again
// Or clear app data in emulator
```

---

### Issue 3: Map doesn't load

**Check console for:**
```
API key not valid
```

**Solution:**
```powershell
# Verify API key in .env
cat frontend\.env

# Should have:
# GOOGLE_MAPS_API_KEY=AIzaSyBbqMSso3LBao5F3v9NZtclFxddK7SFEdo
```

---

### Issue 4: App crashes on startup

**In terminal run:**
```powershell
flutter clean
flutter pub get
flutter run
```

---

### Issue 5: Backend returns 500 error

**On VPS check logs:**
```bash
tail -f /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/logs/laravel.log
```

**Common fixes:**
```bash
# Clear Laravel cache
cd /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge
php artisan config:clear
php artisan cache:clear
php artisan route:clear
```

---

## ✅ Success Checklist

### Backend Working ✓
- [x] `/api/test` returns success
- [x] Can register users
- [x] Can login users
- [x] Can create events
- [x] Events stored in database
- [x] ML predictions working (optional)

### Frontend Working ✓
- [x] App builds without errors
- [x] App runs on emulator
- [x] Can register from app
- [x] Can login from app
- [x] Can create events from app
- [x] Map shows events
- [x] Event details display
- [x] Chat/messages work

### Integration Working ✓
- [x] App connects to production API
- [x] Data syncs between app and backend
- [x] Real-time updates work
- [x] No CORS errors
- [x] No SSL errors
- [x] Images/media upload (if applicable)

---

## 🎬 Quick Video Test Script

**Record yourself doing this (30 seconds):**

1. Open app on emulator
2. Register a new user
3. Create an event with a title "NASA Space Apps Test"
4. View event on map
5. Open event details
6. Show chat working

**This proves your app is production-ready!** 🚀

---

## 📊 Performance Checks

### Speed Test

**Measure these times:**
- Register: < 3 seconds ✓
- Login: < 2 seconds ✓
- Create event: < 3 seconds ✓
- Load map: < 5 seconds ✓
- Load events list: < 2 seconds ✓

**If slower:** Check VPS performance and database optimization

---

## 🔐 Security Checks

**Verify these:**
- [ ] Can't access API without token
- [ ] Can't see other users' private events
- [ ] Can't edit others' events
- [ ] Password is hidden in input fields
- [ ] HTTPS (green lock) in browser

---

## 📱 Final User Acceptance Test

**Have someone else test the app:**

Give them these tasks (don't help):
1. Register an account
2. Create an event for tomorrow
3. Find the event on the map
4. Join someone else's event
5. Send a message in event chat

**If they can do all 5:** Your app is ready! ✅

---

## 🎉 You're Done When...

✅ Backend API responds correctly
✅ Users can register/login
✅ Events can be created
✅ Events show on map
✅ Chat/messaging works
✅ App doesn't crash
✅ No console errors
✅ SSL certificate valid
✅ ML predictions working (bonus)

---

## 🚀 Next Steps After Testing

1. **Test on real Android device:**
   ```powershell
   flutter build apk --release
   # Install APK on physical phone
   ```

2. **Add more test users:**
   - Create organizer account
   - Create participant accounts
   - Test interactions

3. **Stress test:**
   - Create 10+ events
   - Join multiple events
   - Send many messages

4. **Polish UI:**
   - Fix any visual bugs
   - Improve loading states
   - Add error messages

5. **Prepare for demo:**
   - Clean test data
   - Create demo accounts
   - Prepare example events

---

## 📞 Need Help?

**Backend issues:** Check Laravel logs
```bash
tail -f /home/diapana-api/htdocs/api.diapana.dev/NASASpaceAppsChallenge/storage/logs/laravel.log
```

**Frontend issues:** Check Flutter console output

**Network issues:** Check browser network tab (F12)

---

**🎯 Start testing now! Follow Part 1 → Part 2 → Part 3**

**Good luck!** 🚀
