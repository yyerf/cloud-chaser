import 'dart:convert';
import 'api_service.dart';

class WeatherService {
  final ApiService _api = ApiService();

  /// Get weather forecast for a specific date and location
  Future<Map<String, dynamic>> getWeatherForecast({
    required double lat,
    required double lng,
    required DateTime date,
  }) async {
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final response = await _api.get(
        'weather/forecast?lat=$lat&lng=$lng&date=$dateStr',
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load weather forecast');
      }
    } catch (e) {
      // Return mock data for development if API fails
      return _getMockWeatherData(date);
    }
  }

  /// Get weather forecasts for multiple dates (date range)
  Future<Map<DateTime, Map<String, dynamic>>> getWeatherForRange({
    required double lat,
    required double lng,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final Map<DateTime, Map<String, dynamic>> weatherData = {};

    DateTime current = startDate;
    while (current.isBefore(endDate) || current.isAtSameMomentAs(endDate)) {
      try {
        final weather = await getWeatherForecast(
          lat: lat,
          lng: lng,
          date: current,
        );
        weatherData[current] = weather;
      } catch (e) {
        weatherData[current] = _getMockWeatherData(current);
      }
      current = current.add(const Duration(days: 1));
    }

    return weatherData;
  }

  /// Get optimized dates for an event (Smart Date Optimizer)
  Future<List<Map<String, dynamic>>> getOptimizedDates({
    required String eventUuid,
    required DateTime startDate,
    required DateTime endDate,
    required String startTime,
    required int durationHours,
  }) async {
    try {
      final response = await _api.post(
        'events/$eventUuid/optimize-dates',
        {
          'date_range': {
            'start': startDate.toIso8601String().split('T')[0],
            'end': endDate.toIso8601String().split('T')[0],
          },
          'time_preferences': {
            'start_time': startTime,
            'duration_hours': durationHours,
          },
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['data']['recommended_dates']);
      } else {
        throw Exception('Failed to optimize dates');
      }
    } catch (e) {
      return _getMockOptimizedDates(startDate, endDate);
    }
  }

  /// Mock weather data for development
  Map<String, dynamic> _getMockWeatherData(DateTime date) {
    final random = date.day % 5;
    final weatherConditions = [
      {'condition': 'Sunny', 'temp': 25.0, 'icon': '☀️'},
      {'condition': 'Partly Cloudy', 'temp': 22.0, 'icon': '⛅'},
      {'condition': 'Cloudy', 'temp': 20.0, 'icon': '☁️'},
      {'condition': 'Rainy', 'temp': 18.0, 'icon': '🌧️'},
      {'condition': 'Stormy', 'temp': 16.0, 'icon': '⛈️'},
    ];

    final selectedCondition = weatherConditions[random];

    return {
      'date': date.toIso8601String().split('T')[0],
      'temperature': selectedCondition['temp'],
      'feels_like': (selectedCondition['temp'] as double) - 2,
      'humidity': 55 + random * 5,
      'wind_speed': 10.0 + random * 5,
      'precipitation_probability': random * 20,
      'uv_index': 6.0 - random * 0.5,
      'cloud_cover': random * 20,
      'condition': selectedCondition['condition'],
      'icon': selectedCondition['icon'],
      'description': '${selectedCondition['condition']} weather expected',
    };
  }

  /// Mock optimized dates for development
  List<Map<String, dynamic>> _getMockOptimizedDates(
    DateTime startDate,
    DateTime endDate,
  ) {
    final List<Map<String, dynamic>> recommendations = [];
    DateTime current = startDate;

    while (current.isBefore(endDate) || current.isAtSameMomentAs(endDate)) {
      final weather = _getMockWeatherData(current);
      final score = 100 - (weather['precipitation_probability'] as int).toDouble();

      recommendations.add({
        'date': current.toIso8601String().split('T')[0],
        'score': score,
        'weather': weather,
        'participant_availability': {
          'available': 8,
          'total': 10,
        },
        'risk_factors': weather['precipitation_probability'] > 50
            ? ['High chance of rain']
            : [],
      });

      current = current.add(const Duration(days: 1));
    }

    recommendations.sort((a, b) => (b['score'] as double).compareTo(a['score'] as double));
    return recommendations.take(10).toList();
  }

  /// Get weather icon based on condition
  String getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
      case 'clear':
        return '☀️';
      case 'partly cloudy':
      case 'partly sunny':
        return '⛅';
      case 'cloudy':
      case 'overcast':
        return '☁️';
      case 'rainy':
      case 'rain':
        return '🌧️';
      case 'stormy':
      case 'thunderstorm':
        return '⛈️';
      case 'snowy':
      case 'snow':
        return '❄️';
      case 'foggy':
      case 'fog':
        return '🌫️';
      default:
        return '🌤️';
    }
  }

  /// Get weather color based on condition
  String getWeatherColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
      case 'clear':
        return '#FFD700';
      case 'partly cloudy':
      case 'partly sunny':
        return '#87CEEB';
      case 'cloudy':
      case 'overcast':
        return '#B0C4DE';
      case 'rainy':
      case 'rain':
        return '#4682B4';
      case 'stormy':
      case 'thunderstorm':
        return '#708090';
      default:
        return '#87CEEB';
    }
  }
}
