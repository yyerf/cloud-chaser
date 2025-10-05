# Participant API Fix - Complete Summary

## ✅ What I Fixed

### 1. Added Debug Logging

**File:** `frontend/lib/services/event_service.dart`
- Added detailed logging for API calls
- Shows request URL, response status, and errors
- Prints success/failure messages

**File:** `frontend/lib/screens/calendar_screen.dart`  
- Added API base URL logging on app start
- Added participant addition progress tracking
- Shows success/failure count for each participant

### 2. Code Changes Made

#### event_service.dart (lines 85-103)
```dart
Future<void> addParticipant(String eventUuid, int userId) async {
  try {
    print('🔵 Adding participant: eventUuid=$eventUuid, userId=$userId');
    print('🔵 API URL: ${ApiService.baseUrl}/events/$eventUuid/participants');
    
    final response = await _apiService.post(
      'events/$eventUuid/participants',
      {'user_id': userId},
    );

    print('🔵 Response: ${response.statusCode} - ${response.body}');

    if (response.statusCode != 201) {
      throw Exception('Failed to add participant: ${response.body}');
    }
    
    print('✅ Participant added successfully');
  } catch (e) {
    print('❌ Error adding participant: $e');
    rethrow;
  }
}
```

#### calendar_screen.dart (initState)
```dart
@override
void initState() {
  super.initState();
  print('🌐 API Base URL: ${ApiService.baseUrl}');
  print('📍 Location: $_location ($_lat, $_lng)');
  _loadEvents();
  _loadWeatherData();
}
```

#### calendar_screen.dart (participant addition)
```dart
if (selectedUserIds.isNotEmpty) {
  int successCount = 0;
  int failCount = 0;
  
  for (final userId in selectedUserIds) {
    try {
      await _eventService.addParticipant(eventData['uuid'], userId);
      successCount++;
      print('✅ Added participant $userId ($successCount/${selectedUserIds.length})');
    } catch (e) {
      failCount++;
      print('❌ Failed to add participant $userId: $e');
      // Continue with other participants
    }
  }
  
  print('📊 Participants: $successCount added, $failCount failed');
}
```

## 🔧 How to Use

### Step 1: Run the App

```bash
cd frontend
flutter run
```

### Step 2: Watch Console Output

You should see on app start:
```
🌐 API Base URL: https://api.diapana.dev/api
📍 Location: Davao City (7.1907, 125.4553)
```

**If API Base URL is wrong or null:**
- Check `frontend/.env` exists
- Check it contains: `API_BASE_URL=https://api.diapana.dev/api`
- Check `main.dart` has: `await dotenv.load(fileName: ".env");`

### Step 3: Create Event with Participants

1. Click "Add Event" button
2. Fill in event details
3. Click "Add Participants"
4. Select users from the list
5. Click "Create Event"

### Step 4: Check Console for Detailed Logs

**Success output:**
```
✅ Event created: abc-123-def-456
📋 Adding 3 participants...
🔵 Adding participant: eventUuid=abc-123-def-456, userId=2
🔵 API URL: https://api.diapana.dev/api/events/abc-123-def-456/participants
🔵 Response: 201 - {"message":"Participant added successfully"}
✅ Participant added successfully
✅ Added participant 2 (1/3)
[... similar for other participants ...]
📊 Participants: 3 added, 0 failed
```

**Error output (404 - Route not found):**
```
🔵 Adding participant: eventUuid=abc-123-def-456, userId=2
🔵 API URL: https://api.diapana.dev/api/events/abc-123-def-456/participants
🔵 Response: 404 - {"message":"Route not found"}
❌ Error adding participant: Exception: Failed to add participant: {"message":"Route not found"}
❌ Failed to add participant 2: Exception: Failed to add participant: {"message":"Route not found"}
📊 Participants: 0 added, 1 failed
```

## 🔍 Troubleshooting

### Error: "Route could not be found" (404)

**Check 1: Frontend API URL**
```
Console should show: 🌐 API Base URL: https://api.diapana.dev/api
If wrong or null, fix .env file
```

**Check 2: Backend Route Exists**
```bash
# On VPS:
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge
php artisan route:list | grep participants

# Should show:
# POST api/events/{uuid}/participants ... EventController@addParticipant
```

**Check 3: nginx Configuration**
```bash
# On VPS:
cat /etc/nginx/sites-enabled/api.diapana.dev.conf

# Should have:
# location / {
#     try_files $uri $uri/ /index.php?$query_string;
# }
```

### Error: "Unauthenticated" (401)

**Solution:** Logout and login again to get fresh token

### Error: "Only creator can add participants" (403)

**Cause:** User trying to add participants is not the event creator  
**Solution:** Only the user who created the event can add participants

### Error: "The user_id field is required" (422)

**Cause:** Request body missing `user_id`  
**Solution:** This shouldn't happen with the current code, but check API service

## 📋 Backend Verification

### Check if participants were actually added:

```bash
# SSH to VPS
ssh diapana-api@vmi2785395

# Connect to database
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge

# Run artisan tinker
php artisan tinker

# Check event participants
>>> $event = App\Models\Event::where('uuid', 'YOUR_EVENT_UUID')->first();
>>> $event->participants;
# Should show array of user objects
```

### Check Laravel logs:

```bash
# On VPS:
tail -f storage/logs/laravel.log
```

## 📊 Expected Flow

1. **User creates event** → Gets `event_uuid`
2. **User selects participants** → Gets list of `user_id`s
3. **For each participant:**
   - Send POST request: `api/events/{uuid}/participants`
   - Body: `{"user_id": <id>}`
   - Backend validates: token, creator, user exists
   - Backend adds to `event_user` pivot table
   - Backend returns 201 response
4. **Frontend shows success message**

## 📁 Files Modified

1. `frontend/lib/services/event_service.dart` - Added debug logging
2. `frontend/lib/screens/calendar_screen.dart` - Added progress tracking & API URL logging
3. `frontend/lib/screens/calendar_screen.dart` - Added import for ApiService

## 📚 Documentation Created

1. `PARTICIPANT_API_DEBUG_GUIDE.md` - Comprehensive debugging guide
2. `TEST_PARTICIPANT_API.md` - Quick testing instructions
3. `PARTICIPANT_API_FIX_SUMMARY.md` - This file

## 🎯 Next Steps

1. **Run the app** (`flutter run`)
2. **Check console** for API Base URL
3. **Create an event** with participants
4. **Watch console output** for detailed logs
5. **Share the console output** if you see errors

The debug logging will show you **exactly** what's happening and where the issue is!

---

## 🚀 Quick Test

Add this temporarily to test the API:

```dart
// In calendar_screen.dart, add a test button:
ElevatedButton(
  onPressed: () async {
    try {
      print('🧪 Testing API connection...');
      print('🌐 API Base URL: ${ApiService.baseUrl}');
      
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      print('🔑 Token exists: ${token != null}');
      
      // Test API endpoint
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/test'),
        headers: {'Authorization': 'Bearer $token'},
      );
      
      print('📡 Test endpoint: ${response.statusCode}');
      print('📄 Response: ${response.body}');
    } catch (e) {
      print('❌ Test failed: $e');
    }
  },
  child: const Text('Test API Connection'),
)
```

This will verify:
- ✅ API URL is correct
- ✅ Token exists
- ✅ Backend is reachable
- ✅ Connection is working

---

**Need help?** The console logs will tell us exactly what's wrong! 🔍
