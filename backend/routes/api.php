<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\ComfortProfileController;
use App\Http\Controllers\DateProposalController;
use App\Http\Controllers\EventController;
use App\Http\Controllers\UserController;
use App\Services\MLModelService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// Public routes - No authentication required
Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
});

// Test endpoint - no auth required
Route::get('/test', function () {
    return response()->json(['message' => 'Backend is working!', 'timestamp' => now()]);
});

// Authenticated routes - Require valid token
Route::middleware('auth:sanctum')->group(function () {

    // Auth routes
    Route::prefix('auth')->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/me', [AuthController::class, 'me']);
    });

    // Comfort Profile routes (All authenticated users)
    Route::prefix('profile/comfort')->group(function () {
        Route::get('/', [ComfortProfileController::class, 'show']);
        Route::post('/', [ComfortProfileController::class, 'store']);
        Route::put('/', [ComfortProfileController::class, 'update']);
    });

    // Event routes (All authenticated users)
    Route::get('/events', [EventController::class, 'index']);
    Route::get('/events/{uuid}', [EventController::class, 'show']);
    Route::post('/events', [EventController::class, 'store']);
    Route::put('/events/{uuid}', [EventController::class, 'update']);
    Route::delete('/events/{uuid}', [EventController::class, 'destroy']);
    Route::post('/events/{uuid}/join', [EventController::class, 'join']);

    // Event chat and participants
    Route::get('/events/{uuid}/messages', [EventController::class, 'messages']);
    Route::post('/events/{uuid}/messages', [EventController::class, 'sendMessage']);
    Route::get('/events/{uuid}/available-users', [EventController::class, 'availableUsers']);
    Route::post('/events/{uuid}/participants', [EventController::class, 'addParticipant']);
    Route::delete('/events/{uuid}/participants/{userId}', [EventController::class, 'removeParticipant']);

    // Users
    Route::get('/users', [UserController::class, 'index']);

    // Date Proposal routes
    Route::prefix('events/{eventUuid}/date-proposals')->group(function () {
        // All authenticated users can view proposals
        Route::get('/', [DateProposalController::class, 'index']);

        // Event creators can create and delete proposals (checked in controller)
        Route::post('/', [DateProposalController::class, 'store'])->middleware('audit');
        Route::delete('/{proposalId}', [DateProposalController::class, 'destroy'])->middleware('audit');
    });

    // Voting on date proposals (all authenticated users can vote)
    Route::post('/date-proposals/{proposalId}/vote', [DateProposalController::class, 'vote'])->middleware('audit');

    // ML Model Prediction routes
    Route::prefix('ml')->group(function () {
        // General prediction endpoint
        Route::post('/predict', function (Request $request) {
            $validated = $request->validate([
                'features' => 'required|array',
                'features.*' => 'required|numeric',
            ]);

            try {
                $mlService = new MLModelService();
                $prediction = $mlService->predict($validated['features']);

                return response()->json([
                    'success' => true,
                    'prediction' => $prediction,
                ]);
            } catch (\Exception $e) {
                return response()->json([
                    'success' => false,
                    'error' => 'Prediction failed: ' . $e->getMessage(),
                ], 500);
            }
        });

        // Event risk score endpoint
        Route::post('/event-risk', function (Request $request) {
            $validated = $request->validate([
                'temperature' => 'required|numeric',
                'humidity' => 'required|numeric|min:0|max:100',
                'wind_speed' => 'required|numeric|min:0',
            ]);

            try {
                $mlService = new MLModelService();
                $riskScore = $mlService->getEventRiskScore(
                    $validated['temperature'],
                    $validated['humidity'],
                    $validated['wind_speed']
                );

                return response()->json([
                    'success' => true,
                    'risk_score' => $riskScore,
                    'safety_level' => $riskScore < 0.3 ? 'safe' : ($riskScore < 0.6 ? 'caution' : 'unsafe'),
                ]);
            } catch (\Exception $e) {
                return response()->json([
                    'success' => false,
                    'error' => 'Risk calculation failed: ' . $e->getMessage(),
                ], 500);
            }
        });

        // Optimized dates endpoint
        Route::post('/optimize-dates', function (Request $request) {
            $validated = $request->validate([
                'weather_data' => 'required|array',
                'weather_data.*.date' => 'required|date',
                'weather_data.*.temperature' => 'required|numeric',
                'weather_data.*.humidity' => 'required|numeric|min:0|max:100',
                'weather_data.*.wind_speed' => 'required|numeric|min:0',
            ]);

            try {
                $mlService = new MLModelService();
                
                // Transform weather data for processing
                $weatherData = [];
                foreach ($validated['weather_data'] as $weather) {
                    $weatherData[$weather['date']] = [
                        'temperature' => $weather['temperature'],
                        'humidity' => $weather['humidity'],
                        'wind_speed' => $weather['wind_speed'],
                    ];
                }

                $optimizedDates = $mlService->getOptimizedDates($weatherData);

                return response()->json([
                    'success' => true,
                    'optimized_dates' => $optimizedDates,
                ]);
            } catch (\Exception $e) {
                return response()->json([
                    'success' => false,
                    'error' => 'Date optimization failed: ' . $e->getMessage(),
                ], 500);
            }
        });
    });
});
