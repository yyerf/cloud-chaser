import 'package:flutter/material.dart';
import '../services/ml_service.dart';

/// Example screen showing how to use the ML Service
/// 
/// This demonstrates all three ML prediction endpoints:
/// 1. General prediction
/// 2. Event risk score
/// 3. Optimized dates
class MLPredictionExample extends StatefulWidget {
  const MLPredictionExample({super.key});

  @override
  State<MLPredictionExample> createState() => _MLPredictionExampleState();
}

class _MLPredictionExampleState extends State<MLPredictionExample> {
  final MLService _mlService = MLService();
  
  bool _isLoading = false;
  String _result = '';
  double? _riskScore;
  String? _safetyLevel;
  List<Map<String, dynamic>> _optimizedDates = [];

  /// Example 1: Get event risk score
  Future<void> _getEventRiskScore() async {
    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      // Example weather data
      final result = await _mlService.getEventRiskScore(
        temperature: 28.5,  // 28.5°C
        humidity: 75.0,     // 75%
        windSpeed: 12.3,    // 12.3 km/h
      );

      setState(() {
        _riskScore = result['risk_score'];
        _safetyLevel = result['safety_level'];
        _result = 'Risk Score: ${_riskScore}\nSafety Level: ${_safetyLevel}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  /// Example 2: Get optimized dates
  Future<void> _getOptimizedDates() async {
    setState(() {
      _isLoading = true;
      _result = '';
      _optimizedDates = [];
    });

    try {
      // Example: Multiple dates with weather data
      final weatherData = [
        {
          'date': '2025-10-10',
          'temperature': 28.5,
          'humidity': 75.0,
          'wind_speed': 12.3,
        },
        {
          'date': '2025-10-11',
          'temperature': 26.0,
          'humidity': 65.0,
          'wind_speed': 8.5,
        },
        {
          'date': '2025-10-12',
          'temperature': 30.0,
          'humidity': 85.0,
          'wind_speed': 15.0,
        },
      ];

      final optimized = await _mlService.getOptimizedDates(weatherData);

      setState(() {
        _optimizedDates = optimized;
        _result = 'Found ${optimized.length} optimized dates (sorted by safety)';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  /// Example 3: General prediction with custom features
  Future<void> _getGeneralPrediction() async {
    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      // Example: Custom feature array
      final prediction = await _mlService.getPrediction([28.5, 75.0, 12.3]);

      setState(() {
        _result = 'Prediction: ${prediction.toString()}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ML Prediction Example'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'ML Model Examples',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Button 1: Event Risk Score
            ElevatedButton(
              onPressed: _isLoading ? null : _getEventRiskScore,
              child: const Text('Get Event Risk Score'),
            ),
            const SizedBox(height: 12),

            // Button 2: Optimized Dates
            ElevatedButton(
              onPressed: _isLoading ? null : _getOptimizedDates,
              child: const Text('Get Optimized Dates'),
            ),
            const SizedBox(height: 12),

            // Button 3: General Prediction
            ElevatedButton(
              onPressed: _isLoading ? null : _getGeneralPrediction,
              child: const Text('General Prediction'),
            ),
            const SizedBox(height: 20),

            // Loading indicator
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              // Result text
              if (_result.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_result),
                ),

              // Risk score display
              if (_riskScore != null)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _safetyLevel == 'safe'
                        ? Colors.green[100]
                        : _safetyLevel == 'caution'
                            ? Colors.orange[100]
                            : Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Risk Score: ${(_riskScore! * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Safety: ${_safetyLevel?.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 16,
                          color: _safetyLevel == 'safe'
                              ? Colors.green[900]
                              : _safetyLevel == 'caution'
                                  ? Colors.orange[900]
                                  : Colors.red[900],
                        ),
                      ),
                    ],
                  ),
                ),

              // Optimized dates list
              if (_optimizedDates.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: _optimizedDates.length,
                    itemBuilder: (context, index) {
                      final date = _optimizedDates[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: date['safety_level'] == 'safe'
                                ? Colors.green
                                : date['safety_level'] == 'caution'
                                    ? Colors.orange
                                    : Colors.red,
                            child: Text('${index + 1}'),
                          ),
                          title: Text(date['date']),
                          subtitle: Text(
                            'Risk: ${(date['risk_score'] * 100).toStringAsFixed(1)}%',
                          ),
                          trailing: Text(
                            date['safety_level'].toString().toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: date['safety_level'] == 'safe'
                                  ? Colors.green
                                  : date['safety_level'] == 'caution'
                                      ? Colors.orange
                                      : Colors.red,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
