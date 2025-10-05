<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class WeatherService
{
    private string $apiKey;
    private string $baseUrl = 'https://api.weatherapi.com/v1';

    public function __construct()
    {
        $this->apiKey = config('services.weatherapi.api_key', env('WEATHERAPI_KEY'));
    }

    /**
     * Get current weather for a location
     *
     * @param float $lat Latitude
     * @param float $lon Longitude
     * @return array Current weather data
     */
    public function getCurrentWeather(float $lat, float $lon): array
    {
        try {
            $response = Http::get("{$this->baseUrl}/current.json", [
                'key' => $this->apiKey,
                'q' => "{$lat},{$lon}",
                'aqi' => 'no',
            ]);

            if ($response->failed()) {
                throw new \RuntimeException('Failed to fetch weather data: ' . $response->body());
            }

            $data = $response->json();
            $current = $data['current'] ?? [];
            $location = $data['location'] ?? [];

            return [
                'temperature' => $current['temp_c'] ?? 0,
                'feels_like' => $current['feelslike_c'] ?? 0,
                'humidity' => $current['humidity'] ?? 0,
                'wind_speed' => $current['wind_kph'] ?? 0,
                'weather' => $current['condition']['text'] ?? 'Unknown',
                'description' => $current['condition']['text'] ?? 'No description',
                'location' => $location['name'] ?? 'Unknown',
                'country' => $location['country'] ?? 'Unknown',
                'uv_index' => $current['uv'] ?? 0,
                'cloud_cover' => $current['cloud'] ?? 0,
                'pressure' => $current['pressure_mb'] ?? 0,
                'visibility' => $current['vis_km'] ?? 0,
                'timestamp' => now()->toISOString(),
            ];
        } catch (\Exception $e) {
            Log::error('Weather API error: ' . $e->getMessage());
            throw $e;
        }
    }

    /**
     * Get weather forecast for a location
     *
     * @param float $lat Latitude
     * @param float $lon Longitude
     * @param int $days Number of days (max 10 for free tier)
     * @return array Weather forecast data
     */
    public function getForecast(float $lat, float $lon, int $days = 5): array
    {
        try {
            // WeatherAPI free tier supports up to 3 days, paid supports up to 14 days
            $days = min($days, 3);

            $response = Http::get("{$this->baseUrl}/forecast.json", [
                'key' => $this->apiKey,
                'q' => "{$lat},{$lon}",
                'days' => $days,
                'aqi' => 'no',
                'alerts' => 'no',
            ]);

            if ($response->failed()) {
                throw new \RuntimeException('Failed to fetch forecast data: ' . $response->body());
            }

            $data = $response->json();
            $forecasts = [];

            foreach ($data['forecast']['forecastday'] ?? [] as $day) {
                foreach ($day['hour'] ?? [] as $hour) {
                    $forecasts[] = [
                        'date' => $hour['time'] ?? null,
                        'temperature' => $hour['temp_c'] ?? 0,
                        'feels_like' => $hour['feelslike_c'] ?? 0,
                        'humidity' => $hour['humidity'] ?? 0,
                        'wind_speed' => $hour['wind_kph'] ?? 0,
                        'weather' => $hour['condition']['text'] ?? 'Unknown',
                        'description' => $hour['condition']['text'] ?? 'No description',
                        'chance_of_rain' => $hour['chance_of_rain'] ?? 0,
                        'uv_index' => $hour['uv'] ?? 0,
                        'cloud_cover' => $hour['cloud'] ?? 0,
                    ];
                }
            }

            return $forecasts;
        } catch (\Exception $e) {
            Log::error('Forecast API error: ' . $e->getMessage());
            throw $e;
        }
    }
}
