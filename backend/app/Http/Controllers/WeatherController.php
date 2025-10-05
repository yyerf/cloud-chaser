<?php

namespace App\Http\Controllers;

use App\Services\MLModelService;
use App\Services\WeatherService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class WeatherController extends Controller
{
    private WeatherService $weatherService;
    private MLModelService $mlService;

    public function __construct(WeatherService $weatherService, MLModelService $mlService)
    {
        $this->weatherService = $weatherService;
        $this->mlService = $mlService;
    }

    /**
     * Get current weather with ML risk prediction
     */
    public function getCurrentWeatherWithPrediction(Request $request)
    {
        $validated = $request->validate([
            'lat' => 'required|numeric|between:-90,90',
            'lon' => 'required|numeric|between:-180,180',
        ]);

        try {
            // Get current weather
            $weather = $this->weatherService->getCurrentWeather(
                $validated['lat'],
                $validated['lon']
            );

            // Run ML prediction
            $riskScore = $this->mlService->getEventRiskScore(
                $weather['temperature'],
                $weather['humidity'],
                $weather['wind_speed']
            );

            // Determine safety level
            if ($riskScore < 0.3) {
                $safetyLevel = 'safe';
            } elseif ($riskScore < 0.6) {
                $safetyLevel = 'caution';
            } else {
                $safetyLevel = 'unsafe';
            }

            return response()->json([
                'success' => true,
                'data' => [
                    'weather' => $weather,
                    'ml_prediction' => [
                        'risk_score' => round($riskScore, 3),
                        'safety_level' => $safetyLevel,
                    ],
                ],
            ]);
        } catch (\Exception $e) {
            Log::error('Weather prediction error: ' . $e->getMessage());

            return response()->json([
                'success' => false,
                'error' => 'Failed to get weather prediction: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Get weather forecast with ML predictions
     */
    public function getForecastWithPredictions(Request $request)
    {
        $validated = $request->validate([
            'lat' => 'required|numeric|between:-90,90',
            'lon' => 'required|numeric|between:-180,180',
            'days' => 'sometimes|integer|min:1|max:5',
        ]);

        try {
            $days = $validated['days'] ?? 5;

            // Get forecast
            $forecasts = $this->weatherService->getForecast(
                $validated['lat'],
                $validated['lon'],
                $days
            );

            // Add ML predictions to each forecast
            $forecastsWithPredictions = array_map(function ($forecast) {
                $riskScore = $this->mlService->getEventRiskScore(
                    $forecast['temperature'],
                    $forecast['humidity'],
                    $forecast['wind_speed']
                );

                if ($riskScore < 0.3) {
                    $safetyLevel = 'safe';
                } elseif ($riskScore < 0.6) {
                    $safetyLevel = 'caution';
                } else {
                    $safetyLevel = 'unsafe';
                }

                return array_merge($forecast, [
                    'ml_prediction' => [
                        'risk_score' => round($riskScore, 3),
                        'safety_level' => $safetyLevel,
                    ],
                ]);
            }, $forecasts);

            return response()->json([
                'success' => true,
                'data' => $forecastsWithPredictions,
            ]);
        } catch (\Exception $e) {
            Log::error('Forecast prediction error: ' . $e->getMessage());

            return response()->json([
                'success' => false,
                'error' => 'Failed to get forecast predictions: ' . $e->getMessage(),
            ], 500);
        }
    }
}
