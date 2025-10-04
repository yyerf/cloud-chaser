import 'dart:convert';
import 'api_service.dart';

class MLService {
  final ApiService _apiService = ApiService();

  /// Make a general prediction using the ML model
  /// 
  /// Example:
  /// ```dart
  /// final prediction = await mlService.getPrediction([28.5, 75.0, 12.3]);
  /// ```
  Future<Map<String, dynamic>> getPrediction(List<double> features) async {
    try {
      final response = await _apiService.post('ml/predict', {
        'features': features,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['prediction'];
        } else {
          throw Exception(data['error'] ?? 'Prediction failed');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('ML prediction failed: $e');
    }
  }

  /// Get event risk score based on weather conditions
  /// 
  /// Returns a risk score between 0 and 1:
  /// - 0.0 - 0.3: Safe
  /// - 0.3 - 0.6: Caution
  /// - 0.6 - 1.0: Unsafe
  /// 
  /// Example:
  /// ```dart
  /// final result = await mlService.getEventRiskScore(
  ///   temperature: 28.5,
  ///   humidity: 75.0,
  ///   windSpeed: 12.3,
  /// );
  /// print('Risk Score: ${result['risk_score']}');
  /// print('Safety Level: ${result['safety_level']}');
  /// ```
  Future<Map<String, dynamic>> getEventRiskScore({
    required double temperature,
    required double humidity,
    required double windSpeed,
  }) async {
    try {
      final response = await _apiService.post('ml/event-risk', {
        'temperature': temperature,
        'humidity': humidity,
        'wind_speed': windSpeed,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {
            'risk_score': data['risk_score'],
            'safety_level': data['safety_level'],
          };
        } else {
          throw Exception(data['error'] ?? 'Risk calculation failed');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Risk score calculation failed: $e');
    }
  }

  /// Get optimized dates for an event based on weather forecasts
  /// 
  /// Returns a list of dates sorted by safety (best dates first)
  /// 
  /// Example:
  /// ```dart
  /// final weatherData = [
  ///   {
  ///     'date': '2025-10-10',
  ///     'temperature': 28.5,
  ///     'humidity': 75.0,
  ///     'wind_speed': 12.3,
  ///   },
  ///   {
  ///     'date': '2025-10-11',
  ///     'temperature': 26.0,
  ///     'humidity': 65.0,
  ///     'wind_speed': 8.5,
  ///   },
  /// ];
  /// 
  /// final optimized = await mlService.getOptimizedDates(weatherData);
  /// // Returns dates sorted by safety score (safest first)
  /// ```
  Future<List<Map<String, dynamic>>> getOptimizedDates(
    List<Map<String, dynamic>> weatherData,
  ) async {
    try {
      final response = await _apiService.post('ml/optimize-dates', {
        'weather_data': weatherData,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['optimized_dates'] ?? []);
        } else {
          throw Exception(data['error'] ?? 'Date optimization failed');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Date optimization failed: $e');
    }
  }

  /// Get safety level text and color based on risk score
  /// 
  /// Returns a map with 'level' and 'color' keys
  Map<String, dynamic> getSafetyInfo(double riskScore) {
    if (riskScore < 0.3) {
      return {
        'level': 'Safe',
        'color': 'green',
        'description': 'Excellent conditions for outdoor events',
      };
    } else if (riskScore < 0.6) {
      return {
        'level': 'Caution',
        'color': 'orange',
        'description': 'Acceptable but monitor weather conditions',
      };
    } else {
      return {
        'level': 'Unsafe',
        'color': 'red',
        'description': 'Not recommended for outdoor events',
      };
    }
  }
}
