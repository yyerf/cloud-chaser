import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  GenerativeModel? _model;

  GeminiService() {
    try {
      final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
      if (apiKey.isNotEmpty) {
        _model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: apiKey,
        );
      }
    } catch (e) {
      print('Gemini initialization error: $e');
    }
  }

  Future<String> getEventPrecautionaryAdvice({
    required String activityType,
    required Map<String, dynamic> weather,
    required String location,
    String? eventTitle,
    String? eventDescription,
  }) async {
    final temp = weather['temperature'] ?? 0;
    final precipitation = weather['precipitation_probability'] ?? 0;
    final humidity = weather['humidity'] ?? 0;
    final windSpeed = weather['wind_speed'] ?? 0;
    final weatherCondition = weather['condition'] ?? weather['weather_condition'] ?? 'unknown';

    // Fallback if Gemini is not available
    if (_model == null) {
      return _generateFallbackAdvice(temp, precipitation, humidity, windSpeed, weatherCondition, activityType);
    }

    final prompt = '''
Analyze this weather for outdoor activities and provide safety advice:

Weather: ${temp}°C, ${precipitation}% rain chance, ${humidity}% humidity, ${windSpeed} km/h wind, ${weatherCondition}
Location: $location
Activity: $activityType

Provide brief safety advice in 3-4 bullet points. Start with safety level (✅ SAFE / ⚠️ MODERATE / ❌ UNSAFE).
''';

    try {
      final content = [Content.text(prompt)];
      final response = await _model!.generateContent(content);
      final advice = response.text?.trim() ?? '';

      if (advice.isEmpty) {
        return _generateFallbackAdvice(temp, precipitation, humidity, windSpeed, weatherCondition, activityType);
      }

      return advice;
    } catch (e) {
      print('Gemini API Error: $e');
      return _generateFallbackAdvice(temp, precipitation, humidity, windSpeed, weatherCondition, activityType);
    }
  }

  String _generateFallbackAdvice(
    num temp,
    num precipitation,
    num humidity,
    num windSpeed,
    String condition,
    String activityType,
  ) {
    String safetyLevel;
    List<String> advice = [];

    // Determine safety level
    if (precipitation > 60 || windSpeed > 30 || temp > 35 || temp < 10) {
      safetyLevel = '❌ UNSAFE';
      advice.add('Weather conditions are not ideal for outdoor activities');
    } else if (precipitation > 30 || windSpeed > 20 || temp > 32 || temp < 15) {
      safetyLevel = '⚠️ MODERATE';
      advice.add('Proceed with caution - weather conditions are acceptable but not ideal');
    } else {
      safetyLevel = '✅ SAFE';
      advice.add('Weather conditions are good for outdoor activities');
    }

    // Temperature advice
    if (temp > 30) {
      advice.add('🌡️ Stay hydrated - bring plenty of water');
      advice.add('☀️ Wear sunscreen and light clothing');
    } else if (temp < 15) {
      advice.add('🧥 Dress warmly in layers');
    }

    // Precipitation advice
    if (precipitation > 30) {
      advice.add('☔ Bring rain gear and waterproof clothing');
      advice.add('⚠️ Watch for slippery surfaces');
    }

    // Wind advice
    if (windSpeed > 20) {
      advice.add('💨 Strong winds expected - secure loose items');
    }

    // Humidity advice
    if (humidity > 70) {
      advice.add('💧 High humidity - take frequent breaks');
    }

    return '$safetyLevel\n\n${advice.join('\n')}';
  }
}
