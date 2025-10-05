# CloudChaser API Documentation

**Version:** 1.0.0  
**Base URL:** `https://api.cloudchaser.app/api`  
**Authentication:** Bearer Token (Laravel Sanctum)

---

## Table of Contents

1. [Authentication](#authentication)
2. [Weather Endpoints](#weather-endpoints)
3. [Event Endpoints](#event-endpoints)
4. [User Endpoints](#user-endpoints)
5. [Error Handling](#error-handling)
6. [Rate Limiting](#rate-limiting)

---

## Authentication

### Register User

```http
POST /auth/register
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "SecurePass123!",
  "password_confirmation": "SecurePass123!"
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid-here",
      "name": "John Doe",
      "email": "john@example.com",
      "created_at": "2025-10-05T10:30:00Z"
    },
    "token": "1|laravel_sanctum_token_here"
  }
}
```

### Login

```http
POST /auth/login
Content-Type: application/json
```

**Request Body:**
```json
{
  "email": "john@example.com",
  "password": "SecurePass123!"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid-here",
      "name": "John Doe",
      "email": "john@example.com"
    },
    "token": "2|different_sanctum_token"
  }
}
```

### Logout

```http
POST /auth/logout
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Logged out successfully"
}
```

### Get Current User

```http
GET /auth/me
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "uuid-here",
    "name": "John Doe",
    "email": "john@example.com",
    "email_verified_at": "2025-10-05T10:35:00Z",
    "created_at": "2025-10-05T10:30:00Z"
  }
}
```

---

## Weather Endpoints

### Get Optimized Dates

Get AI-powered date recommendations based on weather conditions and activity type.

```http
POST /weather/optimize
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "activity_type": "hiking",
  "start_date": "2025-10-05",
  "end_date": "2025-10-20",
  "location": {
    "latitude": 7.1907,
    "longitude": 125.4553
  },
  "preferences": {
    "max_temp": 32,
    "max_humidity": 80,
    "max_wind": 25
  }
}
```

**Parameters:**

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| activity_type | string | Yes | Activity type: `hiking`, `beach`, `sports`, `photography`, `picnic`, `concert` |
| start_date | string (YYYY-MM-DD) | Yes | Search start date |
| end_date | string (YYYY-MM-DD) | Yes | Search end date |
| location.latitude | float | Yes | Location latitude |
| location.longitude | float | Yes | Location longitude |
| preferences.max_temp | int | No | Max acceptable temperature (°C) |
| preferences.max_humidity | int | No | Max acceptable humidity (%) |
| preferences.max_wind | int | No | Max acceptable wind speed (km/h) |

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "date": "2025-10-08",
      "confidence": 88,
      "suitability": "8.8",
      "risk_score": 0.12,
      "risk_level": "safe",
      "recommendation": "Excellent conditions for hiking! Low risk with favorable weather.",
      "weather": {
        "temperature": 28.5,
        "humidity": 68,
        "wind_speed": 12,
        "precipitation": 15,
        "condition": "partly_cloudy",
        "feels_like": 30.2
      },
      "hourly_forecast": [
        {
          "time": "06:00",
          "temperature": 26.5,
          "precipitation": 10
        },
        {
          "time": "12:00",
          "temperature": 30.5,
          "precipitation": 20
        },
        {
          "time": "18:00",
          "temperature": 27.5,
          "precipitation": 25
        }
      ]
    },
    {
      "date": "2025-10-12",
      "confidence": 76,
      "suitability": "7.6",
      "risk_score": 0.24,
      "risk_level": "safe",
      "recommendation": "Good conditions with minor precautions needed.",
      "weather": {
        "temperature": 29.2,
        "humidity": 72,
        "wind_speed": 15,
        "precipitation": 25,
        "condition": "cloudy"
      }
    },
    {
      "date": "2025-10-15",
      "confidence": 62,
      "suitability": "6.2",
      "risk_score": 0.38,
      "risk_level": "caution",
      "recommendation": "Acceptable with precautions. Monitor weather updates.",
      "weather": {
        "temperature": 27.8,
        "humidity": 78,
        "wind_speed": 22,
        "precipitation": 45,
        "condition": "rainy"
      }
    }
  ],
  "metadata": {
    "total_dates_analyzed": 16,
    "top_recommendations": 3,
    "activity_type": "hiking",
    "location": "Davao City",
    "generated_at": "2025-10-05T12:00:00Z"
  }
}
```

### Get Weather Forecast

Get detailed weather forecast for specific date.

```http
GET /weather/forecast?date=2025-10-08&lat=7.1907&lng=125.4553
Authorization: Bearer {token}
```

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| date | string (YYYY-MM-DD) | Yes | Forecast date |
| lat | float | Yes | Latitude |
| lng | float | Yes | Longitude |

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "date": "2025-10-08",
    "location": {
      "latitude": 7.1907,
      "longitude": 125.4553,
      "city": "Davao City"
    },
    "current": {
      "temperature": 28.5,
      "feels_like": 30.2,
      "humidity": 68,
      "wind_speed": 12,
      "wind_direction": "NE",
      "precipitation": 15,
      "condition": "partly_cloudy",
      "uv_index": 7
    },
    "hourly": [
      {
        "time": "00:00",
        "temperature": 25.0,
        "precipitation": 5,
        "humidity": 75
      }
      // ... 23 more hours
    ],
    "daily_summary": {
      "min_temp": 24.5,
      "max_temp": 31.2,
      "avg_humidity": 70,
      "total_precipitation": 8.5,
      "sunrise": "05:42",
      "sunset": "17:48"
    }
  }
}
```

---

## Event Endpoints

### Create Event

```http
POST /events
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "title": "Hiking Trip to Mt. Apo",
  "description": "Group hiking adventure",
  "activity_type": "hiking",
  "location": "Mt. Apo, Davao",
  "latitude": 7.0028,
  "longitude": 125.2731,
  "proposed_dates": [
    "2025-10-08",
    "2025-10-12",
    "2025-10-15"
  ]
}
```

**Response (201 Created):**
```json
{
  "success": true,
  "data": {
    "id": "event-uuid",
    "title": "Hiking Trip to Mt. Apo",
    "description": "Group hiking adventure",
    "activity_type": "hiking",
    "location": "Mt. Apo, Davao",
    "latitude": 7.0028,
    "longitude": 125.2731,
    "status": "planning",
    "organizer": {
      "id": "user-uuid",
      "name": "John Doe"
    },
    "proposed_dates": [
      {
        "date": "2025-10-08",
        "confidence": 88,
        "votes": 0
      }
    ],
    "participants_count": 1,
    "created_at": "2025-10-05T12:00:00Z"
  }
}
```

### Get Events

```http
GET /events?status=planning&activity_type=hiking
Authorization: Bearer {token}
```

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| status | string | No | Filter by status: `planning`, `confirmed`, `completed`, `cancelled` |
| activity_type | string | No | Filter by activity type |
| page | int | No | Page number (default: 1) |
| per_page | int | No | Items per page (default: 15, max: 100) |

**Response (200 OK):**
```json
{
  "success": true,
  "data": [
    {
      "id": "event-uuid",
      "title": "Hiking Trip to Mt. Apo",
      "activity_type": "hiking",
      "location": "Mt. Apo, Davao",
      "status": "planning",
      "participants_count": 5,
      "final_date": null,
      "created_at": "2025-10-05T12:00:00Z"
    }
  ],
  "meta": {
    "current_page": 1,
    "total": 25,
    "per_page": 15,
    "last_page": 2
  }
}
```

### Get Event Details

```http
GET /events/{event_id}
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "event-uuid",
    "title": "Hiking Trip to Mt. Apo",
    "description": "Group hiking adventure",
    "activity_type": "hiking",
    "location": "Mt. Apo, Davao",
    "latitude": 7.0028,
    "longitude": 125.2731,
    "status": "planning",
    "organizer": {
      "id": "user-uuid",
      "name": "John Doe",
      "email": "john@example.com"
    },
    "participants": [
      {
        "id": "user-uuid-2",
        "name": "Jane Smith",
        "status": "accepted"
      }
    ],
    "proposed_dates": [
      {
        "id": "proposal-uuid",
        "date": "2025-10-08",
        "confidence": 88,
        "suitability": "8.8",
        "votes": 3,
        "weather": {
          "temperature": 28.5,
          "condition": "partly_cloudy"
        }
      }
    ],
    "final_date": null,
    "created_at": "2025-10-05T12:00:00Z",
    "updated_at": "2025-10-05T14:30:00Z"
  }
}
```

### Update Event

```http
PUT /events/{event_id}
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "title": "Updated Hiking Trip",
  "description": "Updated description",
  "status": "confirmed",
  "final_date": "2025-10-08"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "event-uuid",
    "title": "Updated Hiking Trip",
    "status": "confirmed",
    "final_date": "2025-10-08",
    "updated_at": "2025-10-05T15:00:00Z"
  }
}
```

### Delete Event

```http
DELETE /events/{event_id}
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "Event deleted successfully"
}
```

---

## User Endpoints

### Get User Profile

```http
GET /profile
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "user-uuid",
    "name": "John Doe",
    "email": "john@example.com",
    "comfort_preferences": {
      "preferred_temp_min": 22,
      "preferred_temp_max": 30,
      "preferred_humidity_max": 75,
      "preferred_wind_max": 20,
      "rain_tolerance": "low"
    },
    "events_created": 12,
    "events_participated": 25,
    "created_at": "2025-09-01T10:00:00Z"
  }
}
```

### Update Comfort Preferences

```http
PUT /profile/comfort
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "preferred_temp_min": 24,
  "preferred_temp_max": 32,
  "preferred_humidity_max": 80,
  "preferred_wind_max": 25,
  "rain_tolerance": "medium"
}
```

**Response (200 OK):**
```json
{
  "success": true,
  "data": {
    "id": "preference-uuid",
    "user_id": "user-uuid",
    "preferred_temp_min": 24,
    "preferred_temp_max": 32,
    "preferred_humidity_max": 80,
    "preferred_wind_max": 25,
    "rain_tolerance": "medium",
    "updated_at": "2025-10-05T16:00:00Z"
  }
}
```

---

## Error Handling

### Error Response Format

All errors follow this structure:

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The given data was invalid.",
    "details": {
      "email": ["The email field is required."],
      "password": ["The password must be at least 8 characters."]
    }
  }
}
```

### HTTP Status Codes

| Code | Meaning | Description |
|------|---------|-------------|
| 200 | OK | Request successful |
| 201 | Created | Resource created successfully |
| 400 | Bad Request | Invalid request parameters |
| 401 | Unauthorized | Missing or invalid authentication token |
| 403 | Forbidden | Insufficient permissions |
| 404 | Not Found | Resource not found |
| 422 | Unprocessable Entity | Validation error |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Server error |
| 503 | Service Unavailable | Service temporarily unavailable |

### Error Codes

| Code | Description |
|------|-------------|
| `VALIDATION_ERROR` | Request validation failed |
| `AUTHENTICATION_FAILED` | Invalid credentials |
| `UNAUTHORIZED` | Missing authentication token |
| `FORBIDDEN` | Insufficient permissions |
| `NOT_FOUND` | Resource not found |
| `RATE_LIMIT_EXCEEDED` | Too many requests |
| `SERVER_ERROR` | Internal server error |
| `SERVICE_UNAVAILABLE` | External service unavailable |

---

## Rate Limiting

### Limits

| Endpoint Type | Limit | Window |
|---------------|-------|--------|
| Authentication | 5 requests | 1 minute |
| Weather API | 60 requests | 1 minute |
| Event Operations | 100 requests | 1 minute |
| General API | 1000 requests | 1 hour |

### Rate Limit Headers

All responses include rate limit information:

```http
X-RateLimit-Limit: 60
X-RateLimit-Remaining: 45
X-RateLimit-Reset: 1696512000
```

### Rate Limit Exceeded Response

```json
{
  "success": false,
  "error": {
    "code": "RATE_LIMIT_EXCEEDED",
    "message": "Too many requests. Please try again later.",
    "retry_after": 60
  }
}
```

---

## Webhooks (Future)

Webhook support is planned for future releases to notify about:
- Weather alerts for confirmed events
- Event date confirmations
- Participant updates
- Risk level changes

---

## Versioning

The API uses URL versioning. Current version is `v1`.

Future versions will be accessible at:
```
https://api.cloudchaser.app/api/v2/...
```

---

## Support

For API support or questions:
- **Email:** api-support@cloudchaser.app
- **Documentation:** https://docs.cloudchaser.app
- **Status Page:** https://status.cloudchaser.app

---

**Last Updated:** October 5, 2025  
**API Version:** 1.0.0
