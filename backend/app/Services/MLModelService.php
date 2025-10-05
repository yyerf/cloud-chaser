<?php

namespace App\Services;

use Symfony\Component\Process\Process;
use Symfony\Component\Process\Exception\ProcessFailedException;
use Illuminate\Support\Facades\Log;

class MLModelService
{
    /**
     * Make a prediction using the trained ML model
     *
     * @param array $features Input features for the model
     * @return array Prediction results from the model
     * @throws ProcessFailedException
     * @throws \RuntimeException
     */
    public function predict(array $features): array
    {
        $scriptPath = $this->getScriptPath();
        $pythonCmd = $this->getPythonCommand();

        // Prepare input data for Python script
        $inputData = [
            'features' => $features
        ];

        // Log prediction attempt
        Log::info('ML Prediction Request', [
            'features' => $features,
            'python_cmd' => $pythonCmd,
            'script_path' => $scriptPath
        ]);

        // Create process to run Python script
        $process = new Process([
            $pythonCmd,
            $scriptPath,
            json_encode($inputData)
        ]);

        // Set timeout (30 seconds) and working directory
        $process->setTimeout(30);
        $process->setWorkingDirectory(storage_path());

        try {
            // Run the process
            $process->run();

            // Check if process was successful
            if (!$process->isSuccessful()) {
                $errorOutput = $process->getErrorOutput();
                $output = $process->getOutput();
                
                Log::error('ML Prediction Failed', [
                    'error' => $errorOutput,
                    'output' => $output,
                    'exit_code' => $process->getExitCode()
                ]);
                
                throw new ProcessFailedException($process);
            }

            // Get output from Python script
            $output = $process->getOutput();

            // Decode JSON response
            $result = json_decode($output, true);

            if (json_last_error() !== JSON_ERROR_NONE) {
                Log::error('Failed to decode Python output', [
                    'output' => $output,
                    'json_error' => json_last_error_msg()
                ]);
                throw new \RuntimeException('Failed to decode Python script output: ' . json_last_error_msg());
            }

            // Check if prediction was successful
            if (isset($result['success']) && $result['success'] === false) {
                Log::error('Python script returned error', ['result' => $result]);
                throw new \RuntimeException($result['message'] ?? $result['error'] ?? 'Prediction failed');
            }

            // Log successful prediction
            Log::info('ML Prediction Success', [
                'risk_score' => $result['risk_score'] ?? null,
                'safety_level' => $result['safety_level'] ?? null
            ]);

            return $result;

        } catch (ProcessFailedException $e) {
            // Log the failure
            Log::error('Process execution failed', [
                'exception' => $e->getMessage(),
                'process_output' => $process->getOutput(),
                'process_error' => $process->getErrorOutput()
            ]);
            throw $e;
        }
    }

    /**
     * Get the path to the Python prediction script
     *
     * @return string Path to predict.py
     * @throws \RuntimeException
     */
    private function getScriptPath(): string
    {
        $scriptPath = storage_path('app/scripts/predict.py');
        
        if (!file_exists($scriptPath)) {
            Log::error('Python script not found', ['path' => $scriptPath]);
            throw new \RuntimeException("Python script not found at: {$scriptPath}");
        }
        
        return $scriptPath;
    }

    /**
     * Get the appropriate Python command for the current OS and environment
     *
     * @return string Python command
     */
    private function getPythonCommand(): string
    {
        // Check if we're on VPS (production environment)
        $isProduction = app()->environment('production');
        
        // On production/VPS, use python3
        if ($isProduction || PHP_OS_FAMILY !== 'Windows') {
            // Try to find python3
            $pythonPaths = [
                '/usr/bin/python3',
                '/usr/local/bin/python3',
                'python3'
            ];
            
            foreach ($pythonPaths as $path) {
                if ($this->commandExists($path)) {
                    return $path;
                }
            }
        }

        // On Windows development, use python
        if (PHP_OS_FAMILY === 'Windows') {
            return 'python';
        }

        // Fallback
        return 'python3';
    }

    /**
     * Check if a command exists
     *
     * @param string $command Command to check
     * @return bool
     */
    private function commandExists(string $command): bool
    {
        if (PHP_OS_FAMILY === 'Windows') {
            $output = shell_exec("where {$command} 2>nul");
        } else {
            $output = shell_exec("which {$command} 2>/dev/null");
        }
        
        return !empty($output);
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
        // Check if ML model exists
        try {
            $scriptPath = $this->getScriptPath();
            
            // If model exists, use ML prediction
            $features = [$temperature, $humidity, $windSpeed];
            $prediction = $this->predict($features);
            return $prediction['risk_score'] ?? 0.0;
            
        } catch (\RuntimeException $e) {
            // Model not found - use heuristic calculation
            Log::info('Using heuristic risk calculation (model not available)', [
                'temperature' => $temperature,
                'humidity' => $humidity,
                'wind_speed' => $windSpeed
            ]);
            
            return $this->calculateHeuristicRisk($temperature, $humidity, $windSpeed);
        }
    }

    /**
     * Calculate risk score using weather-based heuristics
     * This is used as a fallback when ML model is not available
     *
     * @param float $temperature Temperature in Celsius
     * @param float $humidity Humidity percentage
     * @param float $windSpeed Wind speed in km/h
     * @return float Risk score (0-1)
     */
    private function calculateHeuristicRisk(float $temperature, float $humidity, float $windSpeed): float
    {
        $risk = 0.0;
        
        // High temperature increases event risk (heat stress, equipment issues)
        if ($temperature > 35) {
            $risk += 0.4;
        } elseif ($temperature > 30) {
            $risk += 0.2;
        } elseif ($temperature < 10) {
            // Very cold also increases risk
            $risk += 0.15;
        }
        
        // Low humidity increases risk (fire danger, respiratory issues)
        if ($humidity < 30) {
            $risk += 0.3;
        } elseif ($humidity < 50) {
            $risk += 0.15;
        } elseif ($humidity > 85) {
            // Very high humidity also uncomfortable
            $risk += 0.1;
        }
        
        // High wind increases risk (structure safety, outdoor event issues)
        if ($windSpeed > 40) {
            $risk += 0.3;
        } elseif ($windSpeed > 25) {
            $risk += 0.15;
        }
        
        // Ensure risk is in valid range
        return min($risk, 1.0);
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
