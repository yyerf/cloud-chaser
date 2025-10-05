# Quick Test: Add Participant API

## Test the backend API directly

```bash
# 1. Get your auth token from the app
# Add this to your Flutter app temporarily and run it:
```

```dart
import 'package:shared_preferences/shared_preferences.dart';

// Add to any button's onPressed:
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString('auth_token');
print('🔑 Auth Token: $token');
```

```bash
# 2. Replace TOKEN and UUID below with real values, then run:

curl -X POST https://api.diapana.dev/api/events/YOUR_EVENT_UUID/participants \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{"user_id": 2}' \
  -v

# 3. Check the response:
# ✅ 201 = Success
# ❌ 404 = Route not found (check VPS nginx/Laravel config)
# ❌ 401 = Invalid token (login again)
# ❌ 403 = Not authorized (not the event creator)
# ❌ 422 = Validation error (user_id doesn't exist)
```

## Test from Flutter console

When you run the app (`flutter run`), you should now see:

```
🌐 API Base URL: https://api.diapana.dev/api
📍 Location: Davao City (7.1907, 125.4553)
```

When creating an event with participants:

```
✅ Event created: abc-123-def-456
📋 Adding 3 participants...
🔵 Adding participant: eventUuid=abc-123-def-456, userId=2
🔵 API URL: https://api.diapana.dev/api/events/abc-123-def-456/participants
🔵 Response: 201 - {"message":"Participant added successfully"}
✅ Participant added successfully
✅ Added participant 2 (1/3)
🔵 Adding participant: eventUuid=abc-123-def-456, userId=3
🔵 API URL: https://api.diapana.dev/api/events/abc-123-def-456/participants
🔵 Response: 201 - {"message":"Participant added successfully"}
✅ Participant added successfully
✅ Added participant 3 (2/3)
🔵 Adding participant: eventUuid=abc-123-def-456, userId=4
🔵 API URL: https://api.diapana.dev/api/events/abc-123-def-456/participants
🔵 Response: 404 - {"message":"Route not found"}
❌ Error adding participant: Exception: Failed to add participant: {"message":"Route not found"}
❌ Failed to add participant 4: Exception: Failed to add participant: {"message":"Route not found"}
📊 Participants: 2 added, 1 failed
```

## Common Error Messages

### "Route could not be found" or 404

**Causes:**
1. API URL is wrong (missing `/api`)
2. Route not registered in backend
3. nginx not routing correctly on VPS

**Check VPS nginx config:**
```bash
ssh diapana-api@vmi2785395
cat /etc/nginx/sites-enabled/api.diapana.dev.conf
```

Should have:
```nginx
location / {
    try_files $uri $uri/ /index.php?$query_string;
}
```

**Check Laravel route list:**
```bash
cd ~/htdocs/api.diapana.dev/NASASpaceAppsChallenge
php artisan route:list | grep participants
```

Should show:
```
POST api/events/{uuid}/participants ... EventController@addParticipant
```

### "Unauthenticated" or 401

**Solution:** Login again to get fresh token

### "Only creator can add participants" or 403

**Solution:** Only the user who created the event can add participants

### "The user_id field is required" or 422

**Solution:** Check request body includes `{"user_id": <number>}`

## Next Steps

1. **Run the app** with debug logging enabled
2. **Create a new event** with participants
3. **Check console output** for debug messages
4. **Share the output** if you see errors

The debug messages will show exactly what's happening!
