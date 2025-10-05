# Participant API Debugging Guide

## 🔍 Current Setup Analysis

### ✅ Backend (Working)
**Route exists:** `POST /api/events/{uuid}/participants`  
**Location:** `backend/routes/api.php` line 68  
**Controller:** `EventController@addParticipant` line 385  

**Requirements:**
- Authentication: ✅ Required (`auth:sanctum` middleware)
- Authorization: ✅ Only event creator can add participants
- Request body: `{"user_id": <number>}`

### ✅ Frontend (Working)
**Service method:** `EventService.addParticipant()`  
**Location:** `frontend/lib/services/event_service.dart` line 85  
**Call site:** `calendar_screen.dart` line 809  

**API URL:** `https://api.diapana.dev/api/events/{uuid}/participants`

---

## 🐛 Common Issues & Solutions

### Issue 1: Route Not Found (404)

**Symptoms:**
- Error message: "Route could not be found" or 404
- Happens when adding participants

**Possible Causes:**

#### A. API Base URL Missing `/api`
**Check:** `frontend/.env`
```properties
API_BASE_URL=https://api.diapana.dev/api  ← Must end with /api
```

**If wrong:**
```properties
# ❌ WRONG
API_BASE_URL=https://api.diapana.dev

# ✅ CORRECT
API_BASE_URL=https://api.diapana.dev/api
```

#### B. Frontend Not Using .env File
**Check:** `frontend/lib/main.dart` should load dotenv

**Fix if missing:**
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");  // ← This line is critical
  runApp(const CloudChaser());
}
```

#### C. Backend Route Not Registered
**Verify:** Route exists in `backend/routes/api.php`

Should have:
```php
Route::post('/events/{uuid}/participants', [EventController::class, 'addParticipant']);
```

### Issue 2: Authentication Error (401)

**Symptoms:**
- Error: "Unauthenticated" or "Session expired"

**Solution:**
Check token is being sent:
```dart
// In api_service.dart, check headers include:
'Authorization': 'Bearer $_token'
```

### Issue 3: Authorization Error (403)

**Symptoms:**
- Error: "Only creator can add participants"

**Cause:**
- User trying to add participants is NOT the event creator

**Solution:**
- Only the user who created the event can add participants
- Check `event.creator_id === current_user.id`

### Issue 4: Validation Error (422)

**Symptoms:**
- Error: "The user_id field is required" or "User not found"

**Causes:**
1. Missing `user_id` in request body
2. `user_id` doesn't exist in database

**Check API call:**
```dart
await _apiService.post(
  'events/$eventUuid/participants',
  {'user_id': userId},  // ← Must include this
);
```

---

## 🔧 Debugging Steps

### Step 1: Enable Debug Logging

**Backend - Add to `EventController.php` addParticipant method:**
```php
public function addParticipant(Request $request, string $uuid)
{
    Log::info('Add Participant Request', [
        'uuid' => $uuid,
        'user_id' => $request->input('user_id'),
        'auth_user' => $request->user()->id,
        'request_body' => $request->all(),
    ]);

    $event = Event::where('uuid', $uuid)->firstOrFail();
    // ... rest of code
}
```

**Frontend - Add to `event_service.dart`:**
```dart
Future<void> addParticipant(String eventUuid, int userId) async {
  print('🔵 Adding participant: eventUuid=$eventUuid, userId=$userId');
  print('🔵 URL: ${ApiService.baseUrl}/events/$eventUuid/participants');
  
  final response = await _apiService.post(
    'events/$eventUuid/participants',
    {'user_id': userId},
  );

  print('🔵 Response: ${response.statusCode} - ${response.body}');
  
  if (response.statusCode != 201) {
    throw Exception('Failed to add participant');
  }
}
```

### Step 2: Check Full Request URL

Run this in your Flutter app to verify the URL:
```dart
print('API Base URL: ${ApiService.baseUrl}');
print('Full URL: ${ApiService.baseUrl}/events/some-uuid/participants');
```

Expected output:
```
API Base URL: https://api.diapana.dev/api
Full URL: https://api.diapana.dev/api/events/some-uuid/participants
```

### Step 3: Test API Directly (Postman/cURL)

**Get your auth token from the app:**
```dart
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('auth_token');
print('Auth Token: $token');
```

**Test with cURL:**
```bash
curl -X POST https://api.diapana.dev/api/events/YOUR_EVENT_UUID/participants \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"user_id": 2}'
```

**Expected responses:**

✅ **Success (201):**
```json
{"message": "Participant added successfully"}
```

❌ **Not Found (404):**
```json
{"message": "Route not found"}
```
→ Check API URL and route registration

❌ **Unauthorized (401):**
```json
{"message": "Unauthenticated"}
```
→ Check token is valid

❌ **Forbidden (403):**
```json
{"message": "Only creator can add participants"}
```
→ Check you're the event creator

❌ **Validation Error (422):**
```json
{"message": "The user_id field is required", "errors": {...}}
```
→ Check request body

### Step 4: Check Backend Logs

**VPS:**
```bash
ssh diapana-api@vmi2785395
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge
tail -f storage/logs/laravel.log
```

Look for:
- Request details
- SQL queries
- Error messages

---

## 🎯 Quick Fix Checklist

Run through this checklist:

- [ ] `.env` file exists in `frontend/` directory
- [ ] `.env` contains `API_BASE_URL=https://api.diapana.dev/api`
- [ ] `main.dart` loads dotenv: `await dotenv.load(fileName: ".env");`
- [ ] Route exists in `backend/routes/api.php` line 68
- [ ] EventController has `addParticipant` method
- [ ] User is authenticated (has valid token)
- [ ] User is the event creator
- [ ] Request includes `user_id` in body

---

## 🚀 Complete Working Flow

1. **User creates event:**
   ```dart
   final eventData = await _eventService.createEvent(...);
   final eventUuid = eventData['uuid'];  // Get UUID
   ```

2. **User selects participants:**
   ```dart
   List<int> selectedUserIds = [2, 3, 4];  // User IDs
   ```

3. **Add each participant:**
   ```dart
   for (final userId in selectedUserIds) {
     try {
       await _eventService.addParticipant(eventUuid, userId);
       print('✅ Added user $userId');
     } catch (e) {
       print('❌ Failed to add user $userId: $e');
     }
   }
   ```

4. **Backend processes:**
   - Validates token
   - Checks event exists
   - Checks user is creator
   - Validates user_id exists
   - Adds to `event_user` pivot table
   - Returns 201 response

---

## 📱 Testing Instructions

1. **Start fresh:**
   - Clear app data: `flutter run` then hot restart
   - Or: Uninstall and reinstall app

2. **Create new event:**
   - Fill in event details
   - Select participants from list
   - Click "Create Event"

3. **Watch for errors:**
   - Check console output
   - Check error messages in app

4. **Check database:**
   ```sql
   -- On VPS
   SELECT * FROM event_user WHERE event_id = <your_event_id>;
   ```

---

## 🔍 Expected Database Structure

**Table:** `event_user` (pivot table)

| Column | Type | Description |
|--------|------|-------------|
| event_id | bigint | Foreign key to events.id |
| user_id | bigint | Foreign key to users.id |
| status | varchar | 'pending', 'accepted', 'declined' |
| joined_at | timestamp | When user joined |

**Sample data:**
```
event_id | user_id | status   | joined_at
---------|---------|----------|-------------------
1        | 2       | accepted | 2025-10-05 10:30:00
1        | 3       | accepted | 2025-10-05 10:30:01
1        | 4       | accepted | 2025-10-05 10:30:02
```

---

## 💡 Next Steps

1. **Enable debug logging** (Step 1 above)
2. **Run the app** and try to add participants
3. **Check console output** for the debug messages
4. **Share the exact error message** you see

**Most likely issue:** `.env` file not loaded or API URL wrong

**Quick test:**
```dart
// Add this to your calendar_screen.dart initState:
@override
void initState() {
  super.initState();
  print('🔍 API Base URL: ${ApiService.baseUrl}');
}
```

If it prints `null` or wrong URL → `.env` not loading  
If it prints correct URL → issue is elsewhere

---

**Need help?** Share:
1. The exact error message
2. Console output with debug logs
3. Response from backend logs

