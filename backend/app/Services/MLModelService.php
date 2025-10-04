<?php

namespace App\Services;

use Symfony\Component\Process\Process;
use Symfony\Component\Process\Exception\ProcessFailedException;

class MLModelService
{
    /**
     * Make a prediction using the trained ML model
     *
     * @param array $features Input features for the model
     * @return array Prediction results from the model
     * @throws ProcessFailedException
     */
    public function predict(array $features): array
    {
        $scriptPath = storage_path('app/scripts/predict.py');
        
        // Prepare input data for Python script
        $inputData = [
            'features' => $features
        ];
        
        // Create process to run Python script
        $process = new Process([
            'python3',
            $scriptPath,
            json_encode($inputData)
        ]);
        
        // Set timeout (30 seconds)
        $process->setTimeout(30);
        
        // Run the process
        $process->run();
        
        // Check if process was successful
        if (!$process->isSuccessful()) {
            throw new ProcessFailedException($process);
        }
        
        // Get output from Python script
        $output = $process->getOutput();
        
        // Decode JSON response
        $result = json_decode($output, true);
        
        if (json_last_error() !== JSON_ERROR_NONE) {
            throw new \RuntimeException('Failed to decode Python script output: ' . json_last_error_msg());
        }
        
        return $result;
    }

    /**
     * Get event risk score prediction
     *
     * @param float $temperature Temperature in Celsius
     * @param float $humidity Humidity percentage
     * @param float $windSpeed Wind speed in km/h
     * @return float Risk score (0-1)
     */
    public function getEventRiskScore(float $temperature, float $humidity, float $windSpeed): float
    {
        $features = [$temperature, $humidity, $windSpeed];
        
        $prediction = $this->predict($features);
        
        return $prediction['risk_score'] ?? 0.0;
    }

    /**
     * Get optimized dates for an event
     *
     * @param array $weatherData Array of weather forecasts
     * @return array Array of dates with scores
     */
    public function getOptimizedDates(array $weatherData): array
    {
        $results = [];
        
        foreach ($weatherData as $date => $weather) {
            $riskScore = $this->getEventRiskScore(
                $weather['temperature'],
                $weather['humidity'],
                $weather['wind_speed']
            );
            
            $results[] = [
                'date' => $date,
                'risk_score' => $riskScore,
                'safety_level' => $this->getSafetyLevel($riskScore),
            ];
        }
        
        // Sort by risk score (lower is better)
        usort($results, fn($a, $b) => $a['risk_score'] <=> $b['risk_score']);
        
        return $results;
    }

    /**
     * Convert risk score to safety level
     *
     * @param float $riskScore Risk score (0-1)
     * @return string Safety level
     */
    private function getSafetyLevel(float $riskScore): string
    {
        if ($riskScore < 0.3) {
            return 'safe';
        } elseif ($riskScore < 0.6) {
            return 'caution';
        } else {
            return 'unsafe';
        }
    }
}
