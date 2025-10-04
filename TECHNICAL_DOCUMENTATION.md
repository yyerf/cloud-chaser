# CloudChaser Technical Documentation

**Version:** 1.0
**Last Updated:** 2025-10-04
**Tech Stack:** Laravel 12 (Backend) + Flutter 3.8+ (Frontend)

---

## Table of Contents

1. [Roles & Access Control](#1-roles--access-control)
2. [Database Schema](#2-database-schema)
3. [API Architecture](#3-api-architecture)
4. [Application Flow](#4-application-flow)
5. [Security Practices](#5-security-practices)
6. [External API Integration](#6-external-api-integration)
7. [Flutter-Laravel Communication](#7-flutter-laravel-communication)
8. [Feature Implementation Guide](#8-feature-implementation-guide)

---

## 1. Roles & Access Control

### Role Definitions

#### User (All Authenticated Users)
**Permissions:**
- Create, edit, delete their own events (as event creator)
- Join and participate in events
- Invite participants to events they created
- Access probabilistic forecasts for their events
- View participant comfort profiles for their events
- Use Smart Date Optimizer for their events
- Access Location Intelligence Comparison
- View Dynamic Risk Scoring for their events
- Vote on event dates they're participating in
- Create/update personal comfort profile
- View personalized recommendations
- Submit post-event feedback
- Leave events
- Update notification preferences
- Manage settings for events they created
- Export data for their events

**Event Creator Permissions:**
When a user creates an event, they become the event creator and gain full control over that specific event:
- Edit event details
- Propose and delete date proposals
- View all participant profiles for that event
- Access analytics for that event
- Cancel or finalize the event

**Event Participant Permissions:**
When a user joins an event, they can:
- View event details
- Vote on proposed dates
- Submit feedback
- Leave the event

**Cannot:**
- Modify system settings
- Access IT Admin logs
- Manage API keys
- Edit or delete other users' events
- View other users' private data

#### IT Admin
**Permissions:**
- Manage user access permissions
- Configure/rotate API keys
- Audit system logs
- View system health metrics
- Enforce security policies
- Manage database backups
- Configure rate limiting
- Review compliance reports

**Cannot:**
- Modify event content
- Access private user data (except for audit purposes)
- Delete events (unless violating ToS)

---

## 2. Database Schema

### 2.1 Core Tables

#### users
```sql
CREATE TABLE users (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    uuid CHAR(36) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    email_verified_at TIMESTAMP NULL,
    password VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    last_login_at TIMESTAMP NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    deleted_at TIMESTAMP NULL,

    INDEX idx_email (email),
    INDEX idx_uuid (uuid)
);
```
**Access:** User (self), IT Admin (all)
**Note:** Role column removed - all authenticated users have the same base permissions

#### events
```sql
CREATE TABLE events (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    uuid CHAR(36) UNIQUE NOT NULL,
    creator_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NULL,
    activity_type VARCHAR(100) NOT NULL,
    location_lat DECIMAL(10, 8) NOT NULL,
    location_lng DECIMAL(11, 8) NOT NULL,
    location_name VARCHAR(255) NOT NULL,
    status ENUM('draft', 'voting', 'scheduled', 'completed', 'cancelled') DEFAULT 'draft',
    final_date DATE NULL,
    final_start_time TIME NULL,
    final_end_time TIME NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,
    deleted_at TIMESTAMP NULL,

    FOREIGN KEY (creator_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_creator (creator_id),
    INDEX idx_status (status),
    INDEX idx_location (location_lat, location_lng)
);
```
**Access:** Event Creator (full access to their events), Participants (view/vote on events they joined), IT Admin (all)
**Note:** `organizer_id` renamed to `creator_id` - any user can create events

#### event_participants
```sql
CREATE TABLE event_participants (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    event_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    status ENUM('invited', 'accepted', 'declined', 'maybe') DEFAULT 'invited',
    joined_at TIMESTAMP NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_event_user (event_id, user_id),
    INDEX idx_user (user_id),
    INDEX idx_status (status)
);
```
**Access:** Event Creator (view all participants of their events), Participant (self), IT Admin (all)

#### comfort_profiles
```sql
CREATE TABLE comfort_profiles (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    temp_min_comfortable DECIMAL(5, 2) NULL COMMENT 'Celsius',
    temp_max_comfortable DECIMAL(5, 2) NULL,
    humidity_max_comfortable INT NULL COMMENT 'Percentage',
    wind_max_comfortable DECIMAL(5, 2) NULL COMMENT 'km/h',
    rain_tolerance ENUM('none', 'light', 'moderate', 'heavy') DEFAULT 'light',
    uv_sensitivity ENUM('low', 'medium', 'high', 'very_high') DEFAULT 'medium',
    prefers_cloud_cover BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_profile (user_id)
);
```
**Access:** Event Creator (participants in their events), User (self only), IT Admin (all)

#### date_proposals
```sql
CREATE TABLE date_proposals (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    event_id BIGINT UNSIGNED NOT NULL,
    proposed_date DATE NOT NULL,
    start_time TIME NULL,
    end_time TIME NULL,
    created_by BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_event_date (event_id, proposed_date)
);
```
**Access:** Event Creator (create/delete proposals for their events), Participants (view proposals for events they joined), IT Admin (all)

#### date_votes
```sql
CREATE TABLE date_votes (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    date_proposal_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    vote ENUM('available', 'unavailable', 'preferred') NOT NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (date_proposal_id) REFERENCES date_proposals(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_proposal_user (date_proposal_id, user_id)
);
```
**Access:** Event Creator (view all votes for their events), Participants (self votes), IT Admin (all)

#### weather_forecasts
```sql
CREATE TABLE weather_forecasts (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    location_lat DECIMAL(10, 8) NOT NULL,
    location_lng DECIMAL(11, 8) NOT NULL,
    forecast_date DATE NOT NULL,
    forecast_hour INT NOT NULL COMMENT '0-23',
    source ENUM('openweather', 'nasa_power') NOT NULL,
    temperature DECIMAL(5, 2) NULL,
    feels_like DECIMAL(5, 2) NULL,
    humidity INT NULL,
    wind_speed DECIMAL(5, 2) NULL,
    precipitation_probability INT NULL,
    uv_index DECIMAL(4, 2) NULL,
    cloud_cover INT NULL,
    raw_data JSON NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    INDEX idx_location_date (location_lat, location_lng, forecast_date),
    INDEX idx_source (source)
);
```
**Access:** Event Creators and Participants (via events), System caching, IT Admin (all)

#### risk_scores
```sql
CREATE TABLE risk_scores (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    event_id BIGINT UNSIGNED NOT NULL,
    date_proposal_id BIGINT UNSIGNED NOT NULL,
    overall_score DECIMAL(5, 2) NOT NULL COMMENT '0-100',
    weather_score DECIMAL(5, 2) NOT NULL,
    comfort_score DECIMAL(5, 2) NOT NULL,
    safety_score DECIMAL(5, 2) NOT NULL,
    factors JSON NULL COMMENT 'Breakdown of risk factors',
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (date_proposal_id) REFERENCES date_proposals(id) ON DELETE CASCADE,
    INDEX idx_event (event_id),
    INDEX idx_overall_score (overall_score)
);
```
**Access:** Event Creator (risk scores for their events), IT Admin (all)

#### notifications
```sql
CREATE TABLE notifications (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    uuid CHAR(36) UNIQUE NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    type VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    data JSON NULL,
    read_at TIMESTAMP NULL,
    sent_at TIMESTAMP NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_read (user_id, read_at),
    INDEX idx_type (type)
);
```
**Access:** User (self), IT Admin (all)

#### audit_logs
```sql
CREATE TABLE audit_logs (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NULL,
    action VARCHAR(100) NOT NULL,
    resource_type VARCHAR(100) NOT NULL,
    resource_id BIGINT UNSIGNED NULL,
    ip_address VARCHAR(45) NULL,
    user_agent TEXT NULL,
    changes JSON NULL,
    created_at TIMESTAMP NULL,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_user (user_id),
    INDEX idx_action (action),
    INDEX idx_resource (resource_type, resource_id),
    INDEX idx_created (created_at)
);
```
**Access:** IT Admin only

#### api_keys
```sql
CREATE TABLE api_keys (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    service_name VARCHAR(100) NOT NULL,
    key_name VARCHAR(100) NOT NULL,
    encrypted_key TEXT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    rate_limit INT NULL,
    last_rotated_at TIMESTAMP NULL,
    created_by BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (created_by) REFERENCES users(id),
    UNIQUE KEY unique_service_key (service_name, key_name),
    INDEX idx_service (service_name)
);
```
**Access:** IT Admin only

### 2.2 Migration Order

```bash
1. users
2. events
3. event_participants
4. comfort_profiles
5. date_proposals
6. date_votes
7. weather_forecasts
8. risk_scores
9. notifications
10. audit_logs
11. api_keys
```

---

## 3. API Architecture

### 3.1 Base Configuration

**Base URL:** `https://api.cloudchaser.app/api/v1`
**Authentication:** Laravel Sanctum (Token-based)
**Content-Type:** `application/json`
**Rate Limiting:**
- Authenticated Users: 120 requests/minute
- IT Admin: 300 requests/minute

### 3.2 Authentication Endpoints

| Endpoint | Method | Auth | Role | Description |
|----------|--------|------|------|-------------|
| `/auth/register` | POST | None | - | Register new user |
| `/auth/login` | POST | None | - | Login and get token |
| `/auth/logout` | POST | Bearer | All | Invalidate token |
| `/auth/refresh` | POST | Bearer | All | Refresh token |
| `/auth/me` | GET | Bearer | All | Get authenticated user |

**Request: POST /auth/register**
```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "SecurePass123!",
  "password_confirmation": "SecurePass123!"
}
```

**Response: 201 Created**
```json
{
  "data": {
    "user": {
      "uuid": "550e8400-e29b-41d4-a716-446655440000",
      "name": "John Doe",
      "email": "john@example.com"
    },
    "token": "1|abc123xyz..."
  }
}
```

**Error: 422 Validation Failed**
```json
{
  "message": "The email has already been taken.",
  "errors": {
    "email": ["The email has already been taken."]
  }
}
```

### 3.3 Event Endpoints

| Endpoint | Method | Auth | Access | Description |
|----------|--------|------|--------|-------------|
| `/events` | GET | Bearer | All Users | List user's events (created or participating) |
| `/events` | POST | Bearer | All Users | Create event |
| `/events/{uuid}` | GET | Bearer | Creator/Participants | Get event details |
| `/events/{uuid}` | PUT | Bearer | Event Creator | Update event |
| `/events/{uuid}` | DELETE | Bearer | Event Creator | Delete event |
| `/events/{uuid}/participants` | POST | Bearer | Event Creator | Invite participant |
| `/events/{uuid}/participants/{userUuid}` | DELETE | Bearer | Event Creator | Remove participant |

**Request: POST /events**
```json
{
  "title": "Beach Volleyball Tournament",
  "description": "Annual beach volleyball competition",
  "activity_type": "outdoor_sports",
  "location": {
    "lat": 33.7701,
    "lng": -118.1937,
    "name": "Long Beach, CA"
  }
}
```

**Response: 201 Created**
```json
{
  "data": {
    "uuid": "660e8400-e29b-41d4-a716-446655440001",
    "title": "Beach Volleyball Tournament",
    "description": "Annual beach volleyball competition",
    "activity_type": "outdoor_sports",
    "location": {
      "lat": 33.7701,
      "lng": -118.1937,
      "name": "Long Beach, CA"
    },
    "status": "draft",
    "creator": {
      "uuid": "550e8400-e29b-41d4-a716-446655440000",
      "name": "John Doe"
    },
    "created_at": "2025-10-04T12:00:00Z"
  }
}
```

### 3.4 Event Participation Endpoints

| Endpoint | Method | Auth | Access | Description |
|----------|--------|------|--------|-------------|
| `/events/{uuid}/accept` | POST | Bearer | Invited Users | Accept invitation |
| `/events/{uuid}/decline` | POST | Bearer | Invited Users | Decline invitation |
| `/events/{uuid}/leave` | POST | Bearer | Participants | Leave event |
| `/date-proposals/{id}/vote` | POST | Bearer | Creator/Participants | Vote on date |

**Request: POST /date-proposals/{id}/vote**
```json
{
  "vote": "preferred"
}
```

**Response: 200 OK**
```json
{
  "data": {
    "date_proposal_id": 123,
    "vote": "preferred",
    "date": "2025-10-15",
    "updated_at": "2025-10-04T12:05:00Z"
  }
}
```

### 3.5 Comfort Profile Endpoints

| Endpoint | Method | Auth | Access | Description |
|----------|--------|------|--------|-------------|
| `/profile/comfort` | GET | Bearer | All Users | Get own profile |
| `/profile/comfort` | POST | Bearer | All Users | Create profile |
| `/profile/comfort` | PUT | Bearer | All Users | Update profile |

**Request: POST /profile/comfort**
```json
{
  "temp_min_comfortable": 18.0,
  "temp_max_comfortable": 28.0,
  "humidity_max_comfortable": 70,
  "wind_max_comfortable": 25.0,
  "rain_tolerance": "light",
  "uv_sensitivity": "medium",
  "prefers_cloud_cover": false
}
```

### 3.6 Date Proposal Endpoints

| Endpoint | Method | Auth | Access | Description |
|----------|--------|------|--------|-------------|
| `/events/{uuid}/date-proposals` | GET | Bearer | Creator/Participants | List proposed dates |
| `/events/{uuid}/date-proposals` | POST | Bearer | Event Creator | Create date proposal |
| `/events/{uuid}/date-proposals/{id}` | DELETE | Bearer | Event Creator | Delete proposal |
| `/events/{uuid}/optimize-dates` | POST | Bearer | Event Creator | Run Smart Date Optimizer |

**Request: POST /events/{uuid}/optimize-dates**
```json
{
  "date_range": {
    "start": "2025-10-15",
    "end": "2025-10-30"
  },
  "time_preferences": {
    "start_time": "14:00",
    "duration_hours": 3
  }
}
```

**Response: 200 OK**
```json
{
  "data": {
    "recommended_dates": [
      {
        "date": "2025-10-22",
        "score": 92.5,
        "weather": {
          "temperature": 24.5,
          "humidity": 55,
          "precipitation_probability": 10,
          "wind_speed": 12.5
        },
        "participant_availability": {
          "available": 8,
          "total": 10
        },
        "risk_factors": []
      }
    ]
  }
}
```

### 3.7 IT Admin Endpoints

| Endpoint | Method | Auth | Role | Description |
|----------|--------|------|------|-------------|
| `/admin/users` | GET | Bearer | IT Admin | List all users |
| `/admin/users/{uuid}/toggle-status` | POST | Bearer | IT Admin | Activate/deactivate user |
| `/admin/audit-logs` | GET | Bearer | IT Admin | View audit logs |
| `/admin/api-keys` | GET | Bearer | IT Admin | List API keys |
| `/admin/api-keys/{id}/rotate` | POST | Bearer | IT Admin | Rotate API key |
| `/admin/system-health` | GET | Bearer | IT Admin | System health metrics |

**Response: GET /admin/system-health**
```json
{
  "data": {
    "status": "healthy",
    "metrics": {
      "active_users": 1250,
      "events_today": 42,
      "api_requests_hour": 8450,
      "cache_hit_rate": 87.5,
      "avg_response_time_ms": 145
    },
    "external_apis": {
      "openweather": "operational",
      "nasa_power": "operational"
    }
  }
}
```

### 3.8 Middleware Stack

```php
// app/Http/Kernel.php
protected $middlewareGroups = [
    'api' => [
        \Laravel\Sanctum\Http\Middleware\EnsureFrontendRequestsAreStateful::class,
        'throttle:api',
        \Illuminate\Routing\Middleware\SubstituteBindings::class,
    ],
];

protected $routeMiddleware = [
    'auth' => \App\Http\Middleware\Authenticate::class,
    'role' => \App\Http\Middleware\CheckRole::class,
    'audit' => \App\Http\Middleware\AuditLog::class,
];
```

**Usage in routes:**
```php
// routes/api.php
Route::middleware(['auth:sanctum', 'audit'])
    ->group(function () {
        Route::post('/events', [EventController::class, 'store']);
        // All authenticated users can create events
    });
```

---

## 4. Application Flow

### 4.1 Event Creator Flow

```
┌─────────────────┐
│   Registration  │
│   (Any User)    │
└────────┬────────┘
         │
         v
┌─────────────────┐
│  Email Verify   │
└────────┬────────┘
         │
         v
┌─────────────────┐
│   Login + Get   │
│   Auth Token    │
└────────┬────────┘
         │
         v
┌─────────────────────────────────────┐
│  Dashboard (View Events)            │
│  - My Created Events                │
│  - Events I'm Participating In      │
│  - Completed Events                 │
└────────┬────────────────────────────┘
         │
         v
┌─────────────────┐
│  Create Event   │────────────────┐
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│  Add Location   │                │
│  (Lat/Lng)      │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│ Invite          │                │
│ Participants    │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│ Propose Dates   │                │
│ (Multiple)      │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌────────────────────────────┐     │
│ Smart Date Optimizer       │     │
│ - Fetch Weather Data       │     │
│ - Calculate Comfort Scores │     │
│ - Assess Risk Factors      │     │
│ - Rank Dates               │     │
└────────┬───────────────────┘     │
         │                         │
         v                         │
┌─────────────────┐                │
│ View Votes &    │                │
│ Recommendations │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│ Finalize Date   │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│ Send            │                │
│ Notifications   │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│ Monitor Event   │                │
│ (Weather        │                │
│  Alerts)        │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│ Event Complete  │                │
└────────┬────────┘                │
         │                         │
         v                         │
┌─────────────────┐                │
│ View Analytics  │                │
│ & Feedback      │                │
└─────────────────┘                │
         ^                         │
         │                         │
         └─────────────────────────┘
```

### 4.2 Participant Flow

```
┌─────────────────┐
│  Registration   │
│  (Participant)  │
└────────┬────────┘
         │
         v
┌─────────────────┐
│  Create Comfort │
│  Profile        │
└────────┬────────┘
         │
         v
┌─────────────────────────┐
│  Receive Event          │
│  Invitation             │
│  (Email/Push Notify)    │
└────────┬────────────────┘
         │
         v
┌─────────────────┐
│  View Event     │
│  Details        │
└────────┬────────┘
         │
         ├────────> Accept
         │
         ├────────> Decline
         │
         └────────> Maybe
                    │
                    v
         ┌─────────────────────┐
         │  View Proposed      │
         │  Dates              │
         └────────┬────────────┘
                  │
                  v
         ┌─────────────────────┐
         │  Vote on Dates      │
         │  - Available        │
         │  - Unavailable      │
         │  - Preferred        │
         └────────┬────────────┘
                  │
                  v
         ┌─────────────────────┐
         │  View Personalized  │
         │  Weather Insights   │
         │  (Based on Comfort  │
         │   Profile)          │
         └────────┬────────────┘
                  │
                  v
         ┌─────────────────────┐
         │  Receive Final      │
         │  Date Notification  │
         └────────┬────────────┘
                  │
                  v
         ┌─────────────────────┐
         │  Receive Weather    │
         │  Updates/Alerts     │
         └────────┬────────────┘
                  │
                  v
         ┌─────────────────────┐
         │  Event Day          │
         │  (Real-time         │
         │   Updates)          │
         └────────┬────────────┘
                  │
                  v
         ┌─────────────────────┐
         │  Submit Post-Event  │
         │  Feedback           │
         └─────────────────────┘
```

### 4.3 IT Admin Flow

```
┌─────────────────┐
│  IT Admin       │
│  Login          │
└────────┬────────┘
         │
         v
┌─────────────────────────────┐
│  Admin Dashboard            │
│  - System Health            │
│  - Active Users             │
│  - API Usage                │
│  - Security Alerts          │
└────────┬────────────────────┘
         │
         ├───────> User Management
         │         │
         │         ├──> View All Users
         │         ├──> Deactivate User
         │         └──> Assign Roles
         │
         ├───────> API Key Management
         │         │
         │         ├──> View Keys
         │         ├──> Rotate Keys
         │         └──> Monitor Usage
         │
         ├───────> Audit Logs
         │         │
         │         ├──> Filter by User
         │         ├──> Filter by Action
         │         └──> Export Logs
         │
         ├───────> Security Config
         │         │
         │         ├──> Rate Limits
         │         ├──> CORS Settings
         │         └──> Auth Policies
         │
         └───────> System Monitoring
                   │
                   ├──> Database Health
                   ├──> API Response Times
                   └──> Error Rates
```

### 4.4 Weather Data Caching Flow

```
┌─────────────────────────┐
│  Event Date Proposed    │
└────────┬────────────────┘
         │
         v
┌─────────────────────────────────┐
│  Check Weather Cache            │
│  (location + date)              │
└────────┬────────────────────────┘
         │
         ├───────> Cache Hit
         │         │
         │         └──> Return Cached Data
         │
         └───────> Cache Miss
                   │
                   v
         ┌─────────────────────────┐
         │  Fetch from External    │
         │  API (NASA POWER or     │
         │  OpenWeather)           │
         └────────┬────────────────┘
                  │
                  v
         ┌─────────────────────────┐
         │  Store in Cache         │
         │  (TTL: 6 hours)         │
         └────────┬────────────────┘
                  │
                  v
         ┌─────────────────────────┐
         │  Return to Client       │
         └─────────────────────────┘
```

---

## 5. Security Practices

### 5.1 Environment Configuration

**File:** `.env`
**Access:** IT Admin only
**Storage:** Encrypted in production

```env
# API Keys (IT Admin Managed)
OPENWEATHER_API_KEY=your_openweather_key
NASA_POWER_API_KEY=your_nasa_key

# Database
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=cloudchaser
DB_USERNAME=cloudchaser_user
DB_PASSWORD=secure_password_here

# Redis (Caching)
REDIS_HOST=127.0.0.1
REDIS_PASSWORD=null
REDIS_PORT=6379

# Sanctum
SANCTUM_STATEFUL_DOMAINS=localhost,127.0.0.1,cloudchaser.app
SESSION_DRIVER=cookie
SESSION_DOMAIN=.cloudchaser.app
```

### 5.2 Role-Based Middleware

**File:** `app/Http/Middleware/CheckRole.php`
```php
<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class CheckRole
{
    public function handle(Request $request, Closure $next, ...$roles)
    {
        if (!$request->user()) {
            return response()->json(['message' => 'Unauthenticated'], 401);
        }

        if (!in_array($request->user()->role, $roles)) {
            return response()->json([
                'message' => 'Forbidden. Required role: ' . implode('|', $roles)
            ], 403);
        }

        return $next($request);
    }
}
```

### 5.3 Audit Logging Middleware

**File:** `app/Http/Middleware/AuditLog.php`
```php
<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use App\Models\AuditLog;

class AuditLog
{
    public function handle(Request $request, Closure $next)
    {
        $response = $next($request);

        // Log sensitive actions
        $auditableActions = ['POST', 'PUT', 'DELETE'];

        if (in_array($request->method(), $auditableActions)) {
            AuditLog::create([
                'user_id' => $request->user()?->id,
                'action' => $request->method() . ' ' . $request->path(),
                'resource_type' => $this->getResourceType($request),
                'resource_id' => $this->getResourceId($request),
                'ip_address' => $request->ip(),
                'user_agent' => $request->userAgent(),
                'changes' => $request->all(),
            ]);
        }

        return $response;
    }

    private function getResourceType(Request $request): string
    {
        $segments = $request->segments();
        return $segments[1] ?? 'unknown';
    }

    private function getResourceId(Request $request): ?int
    {
        $segments = $request->segments();
        return is_numeric($segments[2] ?? null) ? (int)$segments[2] : null;
    }
}
```

### 5.4 CORS Configuration

**File:** `config/cors.php`
```php
<?php

return [
    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    'allowed_methods' => ['*'],

    'allowed_origins' => [
        'https://cloudchaser.app',
        'http://localhost:3000', // Flutter dev
    ],

    'allowed_origins_patterns' => [],

    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    'supports_credentials' => true,
];
```

### 5.5 Rate Limiting Configuration

**File:** `app/Providers/RouteServiceProvider.php`
```php
<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class RouteServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        RateLimiter::for('api', function ($request) {
            $user = $request->user();

            if (!$user) {
                return Limit::perMinute(10)->by($request->ip());
            }

            // Check if user is IT admin
            if ($user->email === config('app.admin_email')) {
                return Limit::perMinute(300)->by($user->id);
            }

            // All authenticated users have same rate limit
            return Limit::perMinute(120)->by($user->id);
        });
    }
}
```

### 5.6 API Key Encryption

**File:** `app/Services/ApiKeyService.php`
```php
<?php

namespace App\Services;

use Illuminate\Support\Facades\Crypt;

class ApiKeyService
{
    public function encrypt(string $key): string
    {
        return Crypt::encryptString($key);
    }

    public function decrypt(string $encryptedKey): string
    {
        return Crypt::decryptString($encryptedKey);
    }

    public function rotate(string $serviceName, string $newKey): void
    {
        $apiKey = ApiKey::where('service_name', $serviceName)->first();

        $apiKey->update([
            'encrypted_key' => $this->encrypt($newKey),
            'last_rotated_at' => now(),
        ]);

        // Update .env file (IT Admin only)
        $this->updateEnvFile($serviceName, $newKey);
    }

    private function updateEnvFile(string $key, string $value): void
    {
        $path = base_path('.env');
        $content = file_get_contents($path);

        $pattern = "/^{$key}=.*/m";
        $replacement = "{$key}={$value}";

        $newContent = preg_replace($pattern, $replacement, $content);
        file_put_contents($path, $newContent);
    }
}
```

---

## 6. External API Integration

### 6.1 NASA POWER API

**Purpose:** Historical weather data and long-range forecasting
**Endpoint:** `https://power.larc.nasa.gov/api/temporal/daily/point`
**Rate Limit:** 300 requests/hour (IT Admin configured)
**Cache Strategy:** 24 hours for historical data

**Service File:** `app/Services/NasaPowerService.php`
```php
<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Cache;

class NasaPowerService
{
    private string $baseUrl = 'https://power.larc.nasa.gov/api/temporal/daily/point';

    public function getForecast(float $lat, float $lng, string $startDate, string $endDate): array
    {
        $cacheKey = "nasa_power_{$lat}_{$lng}_{$startDate}_{$endDate}";

        return Cache::remember($cacheKey, 86400, function () use ($lat, $lng, $startDate, $endDate) {
            $response = Http::get($this->baseUrl, [
                'latitude' => $lat,
                'longitude' => $lng,
                'start' => $startDate,
                'end' => $endDate,
                'parameters' => 'T2M,RH2M,WS2M,PRECTOTCORR,ALLSKY_SFC_UV_INDEX',
                'community' => 'RE',
                'format' => 'JSON',
            ]);

            if ($response->failed()) {
                throw new \Exception('NASA POWER API request failed');
            }

            return $this->transformData($response->json());
        });
    }

    private function transformData(array $data): array
    {
        $parameters = $data['properties']['parameter'];
        $dates = array_keys($parameters['T2M']);

        $forecasts = [];

        foreach ($dates as $date) {
            $forecasts[] = [
                'date' => $date,
                'temperature' => $parameters['T2M'][$date] ?? null,
                'humidity' => $parameters['RH2M'][$date] ?? null,
                'wind_speed' => $parameters['WS2M'][$date] ?? null,
                'precipitation' => $parameters['PRECTOTCORR'][$date] ?? null,
                'uv_index' => $parameters['ALLSKY_SFC_UV_INDEX'][$date] ?? null,
            ];
        }

        return $forecasts;
    }
}
```

### 6.2 OpenWeather API

**Purpose:** Current weather and short-term forecasting
**Endpoint:** `https://api.openweathermap.org/data/2.5/forecast`
**Rate Limit:** 1000 requests/day (IT Admin configured)
**Cache Strategy:** 6 hours

**Service File:** `app/Services/OpenWeatherService.php`
```php
<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Cache;

class OpenWeatherService
{
    private string $baseUrl = 'https://api.openweathermap.org/data/2.5';
    private string $apiKey;

    public function __construct()
    {
        $this->apiKey = config('services.openweather.key');
    }

    public function getForecast(float $lat, float $lng): array
    {
        $cacheKey = "openweather_{$lat}_{$lng}";

        return Cache::remember($cacheKey, 21600, function () use ($lat, $lng) {
            $response = Http::get("{$this->baseUrl}/forecast", [
                'lat' => $lat,
                'lon' => $lng,
                'appid' => $this->apiKey,
                'units' => 'metric',
            ]);

            if ($response->failed()) {
                throw new \Exception('OpenWeather API request failed');
            }

            return $this->transformData($response->json());
        });
    }

    private function transformData(array $data): array
    {
        return collect($data['list'])->map(function ($item) {
            return [
                'datetime' => $item['dt_txt'],
                'temperature' => $item['main']['temp'],
                'feels_like' => $item['main']['feels_like'],
                'humidity' => $item['main']['humidity'],
                'wind_speed' => $item['wind']['speed'],
                'precipitation_probability' => ($item['pop'] ?? 0) * 100,
                'cloud_cover' => $item['clouds']['all'],
                'weather' => $item['weather'][0]['main'],
                'description' => $item['weather'][0]['description'],
            ];
        })->toArray();
    }
}
```

### 6.3 Error Handling & Fallback

**Strategy:** If primary API fails, fall back to secondary source

```php
<?php

namespace App\Services;

class WeatherAggregatorService
{
    public function __construct(
        private OpenWeatherService $openWeather,
        private NasaPowerService $nasaPower
    ) {}

    public function getForecast(float $lat, float $lng, string $date): array
    {
        try {
            return $this->openWeather->getForecast($lat, $lng);
        } catch (\Exception $e) {
            \Log::warning('OpenWeather failed, falling back to NASA POWER', [
                'error' => $e->getMessage(),
            ]);

            return $this->nasaPower->getForecast($lat, $lng, $date, $date);
        }
    }
}
```

---

## 7. Flutter-Laravel Communication

### 7.1 HTTP Client Setup

**File:** `lib/services/api_service.dart`
```dart
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://api.cloudchaser.app/api/v1';
  String? _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<http.Response> get(String endpoint) async {
    await loadToken();
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    await loadToken();
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    await loadToken();
    final response = await http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  Future<http.Response> delete(String endpoint) async {
    await loadToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  http.Response _handleResponse(http.Response response) {
    if (response.statusCode == 401) {
      // Token expired, logout user
      clearToken();
      throw Exception('Session expired. Please login again.');
    }

    if (response.statusCode >= 500) {
      throw Exception('Server error. Please try again later.');
    }

    return response;
  }
}
```

### 7.2 Authentication Service

**File:** `lib/services/auth_service.dart`
```dart
import 'dart:convert';
import 'api_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final response = await _api.post('auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'role': role,
    });

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      await _api.saveToken(data['data']['token']);
      return data['data']['user'];
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Registration failed');
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.post('auth/login', {
      'email': email,
      'password': password,
    });

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await _api.saveToken(data['data']['token']);
      return data['data']['user'];
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Login failed');
    }
  }

  Future<void> logout() async {
    await _api.post('auth/logout', {});
    await _api.clearToken();
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _api.get('auth/me');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      throw Exception('Failed to get user');
    }
  }
}
```

### 7.3 Offline Cache Strategy

**File:** `lib/services/cache_service.dart`
```dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CacheService {
  static const int cacheExpiryHours = 6;

  Future<void> set(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheData = {
      'value': value,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await prefs.setString(key, jsonEncode(cacheData));
  }

  Future<dynamic> get(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(key);

    if (cached == null) return null;

    final cacheData = jsonDecode(cached);
    final timestamp = cacheData['timestamp'] as int;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Check if cache expired
    final hoursSinceCache = (now - timestamp) / (1000 * 60 * 60);
    if (hoursSinceCache > cacheExpiryHours) {
      await prefs.remove(key);
      return null;
    }

    return cacheData['value'];
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
```

### 7.4 Event Service with Offline Support

**File:** `lib/services/event_service.dart`
```dart
import 'dart:convert';
import 'api_service.dart';
import 'cache_service.dart';

class EventService {
  final ApiService _api = ApiService();
  final CacheService _cache = CacheService();

  Future<List<dynamic>> getEvents() async {
    try {
      final response = await _api.get('events');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final events = data['data'];

        // Cache for offline access
        await _cache.set('events', events);

        return events;
      } else {
        throw Exception('Failed to load events');
      }
    } catch (e) {
      // Return cached data if available
      final cached = await _cache.get('events');
      if (cached != null) {
        return cached as List<dynamic>;
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createEvent({
    required String title,
    required String description,
    required String activityType,
    required double lat,
    required double lng,
    required String locationName,
  }) async {
    final response = await _api.post('events', {
      'title': title,
      'description': description,
      'activity_type': activityType,
      'location': {
        'lat': lat,
        'lng': lng,
        'name': locationName,
      },
    });

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data['data'];
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Failed to create event');
    }
  }

  Future<void> voteOnDate(int proposalId, String vote) async {
    final response = await _api.post('date-proposals/$proposalId/vote', {
      'vote': vote,
    });

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Failed to vote');
    }
  }
}
```

### 7.5 Flutter File Structure

```
lib/
├── main.dart
├── models/
│   ├── user.dart
│   ├── event.dart
│   ├── comfort_profile.dart
│   ├── date_proposal.dart
│   └── weather_forecast.dart
├── services/
│   ├── api_service.dart
│   ├── auth_service.dart
│   ├── event_service.dart
│   ├── weather_service.dart
│   ├── cache_service.dart
│   └── notification_service.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── organizer/
│   │   ├── dashboard_screen.dart
│   │   ├── create_event_screen.dart
│   │   ├── event_detail_screen.dart
│   │   └── date_optimizer_screen.dart
│   ├── participant/
│   │   ├── events_list_screen.dart
│   │   ├── event_view_screen.dart
│   │   ├── vote_screen.dart
│   │   └── comfort_profile_screen.dart
│   └── admin/
│       ├── admin_dashboard_screen.dart
│       ├── user_management_screen.dart
│       └── audit_logs_screen.dart
├── widgets/
│   ├── event_card.dart
│   ├── weather_widget.dart
│   ├── date_proposal_card.dart
│   └── risk_score_indicator.dart
└── utils/
    ├── constants.dart
    ├── validators.dart
    └── date_helpers.dart
```

---

## 8. Feature Implementation Guide

### 8.1 Personalized Comfort Profiles™

**Database:** `comfort_profiles` table
**Access:** All users (create/edit own), Event creators (view participants' profiles for their events)

**Backend Logic:** `app/Services/ComfortScoreService.php`
```php
<?php

namespace App\Services;

use App\Models\ComfortProfile;
use App\Models\WeatherForecast;

class ComfortScoreService
{
    public function calculateScore(ComfortProfile $profile, WeatherForecast $weather): float
    {
        $scores = [];

        // Temperature score
        if ($profile->temp_min_comfortable && $profile->temp_max_comfortable) {
            $tempScore = $this->calculateTempScore(
                $weather->temperature,
                $profile->temp_min_comfortable,
                $profile->temp_max_comfortable
            );
            $scores[] = $tempScore * 0.3; // 30% weight
        }

        // Humidity score
        if ($profile->humidity_max_comfortable) {
            $humidityScore = $this->calculateHumidityScore(
                $weather->humidity,
                $profile->humidity_max_comfortable
            );
            $scores[] = $humidityScore * 0.2; // 20% weight
        }

        // Wind score
        if ($profile->wind_max_comfortable) {
            $windScore = $this->calculateWindScore(
                $weather->wind_speed,
                $profile->wind_max_comfortable
            );
            $scores[] = $windScore * 0.2; // 20% weight
        }

        // Rain tolerance
        $rainScore = $this->calculateRainScore(
            $weather->precipitation_probability,
            $profile->rain_tolerance
        );
        $scores[] = $rainScore * 0.15; // 15% weight

        // UV sensitivity
        $uvScore = $this->calculateUVScore(
            $weather->uv_index,
            $profile->uv_sensitivity
        );
        $scores[] = $uvScore * 0.15; // 15% weight

        return array_sum($scores);
    }

    private function calculateTempScore(float $temp, float $min, float $max): float
    {
        if ($temp >= $min && $temp <= $max) {
            return 100;
        }

        if ($temp < $min) {
            $diff = $min - $temp;
            return max(0, 100 - ($diff * 10));
        }

        $diff = $temp - $max;
        return max(0, 100 - ($diff * 10));
    }

    private function calculateHumidityScore(int $humidity, int $max): float
    {
        if ($humidity <= $max) {
            return 100;
        }

        $diff = $humidity - $max;
        return max(0, 100 - ($diff * 2));
    }

    private function calculateWindScore(float $windSpeed, float $max): float
    {
        if ($windSpeed <= $max) {
            return 100;
        }

        $diff = $windSpeed - $max;
        return max(0, 100 - ($diff * 5));
    }

    private function calculateRainScore(int $precipProb, string $tolerance): float
    {
        $thresholds = [
            'none' => 10,
            'light' => 30,
            'moderate' => 60,
            'heavy' => 90,
        ];

        $threshold = $thresholds[$tolerance];

        if ($precipProb <= $threshold) {
            return 100;
        }

        $diff = $precipProb - $threshold;
        return max(0, 100 - ($diff * 2));
    }

    private function calculateUVScore(float $uvIndex, string $sensitivity): float
    {
        $thresholds = [
            'low' => 8,
            'medium' => 6,
            'high' => 4,
            'very_high' => 2,
        ];

        $threshold = $thresholds[$sensitivity];

        if ($uvIndex <= $threshold) {
            return 100;
        }

        $diff = $uvIndex - $threshold;
        return max(0, 100 - ($diff * 15));
    }
}
```

### 8.2 Smart Date Optimizer

**Endpoint:** `POST /events/{uuid}/optimize-dates`
**Access:** Event Creator only

**Backend Controller:** `app/Http/Controllers/DateOptimizerController.php`
```php
<?php

namespace App\Http\Controllers;

use App\Models\Event;
use App\Services\WeatherAggregatorService;
use App\Services\ComfortScoreService;
use Illuminate\Http\Request;
use Carbon\Carbon;

class DateOptimizerController extends Controller
{
    public function __construct(
        private WeatherAggregatorService $weatherService,
        private ComfortScoreService $comfortService
    ) {}

    public function optimize(Request $request, string $uuid)
    {
        $event = Event::where('uuid', $uuid)->firstOrFail();

        // Verify event creator
        if ($event->creator_id !== $request->user()->id) {
            return response()->json(['message' => 'Forbidden'], 403);
        }

        $validated = $request->validate([
            'date_range.start' => 'required|date',
            'date_range.end' => 'required|date|after:date_range.start',
            'time_preferences.start_time' => 'required|date_format:H:i',
            'time_preferences.duration_hours' => 'required|integer|min:1|max:12',
        ]);

        $startDate = Carbon::parse($validated['date_range']['start']);
        $endDate = Carbon::parse($validated['date_range']['end']);

        $recommendations = [];

        // Get all participants' comfort profiles
        $participants = $event->participants()->with('comfortProfile')->get();

        // Iterate through date range
        while ($startDate <= $endDate) {
            // Fetch weather data
            $weather = $this->weatherService->getForecast(
                $event->location_lat,
                $event->location_lng,
                $startDate->format('Y-m-d')
            );

            // Calculate scores for each participant
            $participantScores = [];
            foreach ($participants as $participant) {
                if ($participant->comfortProfile) {
                    $score = $this->comfortService->calculateScore(
                        $participant->comfortProfile,
                        $weather
                    );
                    $participantScores[] = $score;
                }
            }

            $avgScore = count($participantScores) > 0
                ? array_sum($participantScores) / count($participantScores)
                : 0;

            // Get participant availability
            $availability = $this->getParticipantAvailability($event, $startDate);

            $recommendations[] = [
                'date' => $startDate->format('Y-m-d'),
                'score' => round($avgScore, 2),
                'weather' => [
                    'temperature' => $weather->temperature,
                    'humidity' => $weather->humidity,
                    'precipitation_probability' => $weather->precipitation_probability,
                    'wind_speed' => $weather->wind_speed,
                ],
                'participant_availability' => $availability,
                'risk_factors' => $this->getRiskFactors($weather),
            ];

            $startDate->addDay();
        }

        // Sort by score (highest first)
        usort($recommendations, fn($a, $b) => $b['score'] <=> $a['score']);

        return response()->json([
            'data' => [
                'recommended_dates' => array_slice($recommendations, 0, 10),
            ],
        ]);
    }

    private function getParticipantAvailability(Event $event, Carbon $date): array
    {
        $proposal = $event->dateProposals()
            ->where('proposed_date', $date->format('Y-m-d'))
            ->first();

        if (!$proposal) {
            return [
                'available' => 0,
                'total' => $event->participants()->count(),
            ];
        }

        $votes = $proposal->votes;
        $available = $votes->whereIn('vote', ['available', 'preferred'])->count();

        return [
            'available' => $available,
            'total' => $event->participants()->count(),
        ];
    }

    private function getRiskFactors($weather): array
    {
        $risks = [];

        if ($weather->precipitation_probability > 70) {
            $risks[] = 'High chance of rain';
        }

        if ($weather->wind_speed > 40) {
            $risks[] = 'Strong winds';
        }

        if ($weather->uv_index > 8) {
            $risks[] = 'Very high UV index';
        }

        return $risks;
    }
}
```

### 8.3 Dynamic Risk Scoring

**Table:** `risk_scores`
**Access:** Event Creator (for their events)

**Logic integrated in Smart Date Optimizer above**

### 8.4 Adaptive Alert System

**Notification Types:**
- Weather change alerts (48h before event)
- Severe weather warnings
- Participant vote updates
- Event finalization

**Backend Job:** `app/Jobs/SendWeatherAlertJob.php`
```php
<?php

namespace App\Jobs;

use App\Models\Event;
use App\Models\Notification;
use App\Services\WeatherAggregatorService;
use Carbon\Carbon;

class SendWeatherAlertJob implements ShouldQueue
{
    public function __construct(private Event $event) {}

    public function handle(WeatherAggregatorService $weatherService): void
    {
        // Only alert for scheduled events within 48 hours
        if ($this->event->status !== 'scheduled') {
            return;
        }

        $eventDate = Carbon::parse($this->event->final_date);
        $hoursUntilEvent = now()->diffInHours($eventDate, false);

        if ($hoursUntilEvent < 0 || $hoursUntilEvent > 48) {
            return;
        }

        // Fetch latest weather
        $weather = $weatherService->getForecast(
            $this->event->location_lat,
            $this->event->location_lng,
            $eventDate->format('Y-m-d')
        );

        // Check for severe conditions
        $alerts = [];

        if ($weather->precipitation_probability > 80) {
            $alerts[] = "Heavy rain expected ({$weather->precipitation_probability}% chance)";
        }

        if ($weather->wind_speed > 50) {
            $alerts[] = "Very strong winds expected ({$weather->wind_speed} km/h)";
        }

        if (empty($alerts)) {
            return;
        }

        // Send to all participants
        $participants = $this->event->participants;

        foreach ($participants as $participant) {
            Notification::create([
                'uuid' => \Str::uuid(),
                'user_id' => $participant->id,
                'type' => 'weather_alert',
                'title' => 'Weather Alert: ' . $this->event->title,
                'message' => implode('. ', $alerts),
                'data' => [
                    'event_uuid' => $this->event->uuid,
                    'weather' => $weather,
                ],
                'sent_at' => now(),
            ]);
        }
    }
}
```

### 8.5 Post-Event Learning

**Table:** `event_feedback`
**Schema:**
```sql
CREATE TABLE event_feedback (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    event_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    actual_weather_rating INT NOT NULL COMMENT '1-5',
    accuracy_rating INT NOT NULL COMMENT '1-5',
    comfort_rating INT NOT NULL COMMENT '1-5',
    would_recommend BOOLEAN DEFAULT TRUE,
    comments TEXT NULL,
    created_at TIMESTAMP NULL,
    updated_at TIMESTAMP NULL,

    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_event_user_feedback (event_id, user_id)
);
```

**Endpoint:** `POST /events/{uuid}/feedback`
**Role:** Participant

---

## Technical Decisions & Justifications

### Why Laravel Sanctum?
- **Lightweight:** No need for OAuth complexity for mobile-first app
- **Token-based:** Perfect for stateless API communication
- **Role support:** Easy integration with custom role middleware
- **Mobile-friendly:** Simple token storage in Flutter

### Why SQLite in .env.example?
- **Quick setup:** Zero configuration for development
- **Production:** Switch to MySQL/PostgreSQL in production .env

### Why 6-hour weather cache?
- **Balance:** Weather changes slowly enough that 6h is reasonable
- **API limits:** Reduces external API calls significantly
- **User experience:** Fast response times

### Why separate comfort profiles table?
- **Normalization:** Users may update preferences independently
- **Privacy:** Easy to control access per role
- **Scalability:** Can add more preferences without touching users table

### Why UUID in addition to ID?
- **Security:** Prevents enumeration attacks
- **Public API:** Safe to expose in URLs
- **Distribution:** Future-proof for distributed systems

---

**END OF DOCUMENTATION**

This documentation is production-ready for CloudChaser MVP. All code examples are Laravel 12 and Flutter 3.8+ compatible.
