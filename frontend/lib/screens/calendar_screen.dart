import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/api_service.dart';
import '../services/event_service.dart';
import '../services/weather_service.dart';
import '../services/gemini_service.dart';

class CalendarScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const CalendarScreen({super.key, required this.user});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _eventService = EventService();
  final _weatherService = WeatherService();
  final _geminiService = GeminiService();
  List<Map<String, dynamic>> _events = [];
  Map<DateTime, Map<String, dynamic>> _weatherData = {};
  List<Map<String, dynamic>> _aiSuggestions = [];
  bool _isLoadingEvents = false;
  bool _isLoadingWeather = false;
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  final double _lat = 7.1907;
  final double _lng = 125.4553;
  String _location = 'Davao City';

  @override
  void initState() {
    super.initState();
    print('🌐 API Base URL: ${ApiService.baseUrl}');
    print('📍 Location: $_location ($_lat, $_lng)');
    _loadEvents();
    _loadWeatherData();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoadingEvents = true);
    try {
      final events = await _eventService.getEvents();
      if (mounted) {
        setState(() {
          _events = events;
          _isLoadingEvents = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingEvents = false);
      }
    }
  }

  Future<void> _loadWeatherData() async {
    setState(() => _isLoadingWeather = true);
    try {
      final startDate = DateTime.now();
      final endDate = DateTime.now().add(const Duration(days: 14));

      final weatherData = await _weatherService.getWeatherForRange(
        lat: _lat,
        lng: _lng,
        startDate: startDate,
        endDate: endDate,
      );

      if (mounted) {
        setState(() {
          // Normalize all dates to midnight
          _weatherData = {};
          weatherData.forEach((key, value) {
            final normalizedKey = DateTime(key.year, key.month, key.day);
            _weatherData[normalizedKey] = value;
          });
          _isLoadingWeather = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingWeather = false);
      }
    }
  }

  Future<void> _joinEvent(String eventUuid) async {
    try {
      await _eventService.joinEvent(eventUuid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Successfully joined event!'),
            backgroundColor: Colors.green,
          ),
        );
        _loadEvents();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join event: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _calculateSafetyLevel(
    Map<String, dynamic> weather,
    String activityType,
  ) {
    final temp = weather['temperature'] ?? 25;
    final rain = weather['precipitation_probability'] ?? 0;
    final wind = weather['wind_speed'] ?? 0;

    if (activityType == 'outdoor') {
      if (rain > 60 || wind > 30) return 'Unsafe';
      if (rain > 30 || wind > 20 || temp > 35 || temp < 15) return 'Moderate';
      return 'Safe';
    } else {
      if (rain > 80) return 'Moderate';
      return 'Safe';
    }
  }

  Color _getSafetyColor(String level) {
    switch (level) {
      case 'Safe':
        return Colors.green;
      case 'Moderate':
        return Colors.orange;
      case 'Unsafe':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getWeatherIcon(Map<String, dynamic>? weather) {
    if (weather == null) return Icons.cloud;

    final condition =
        (weather['condition'] ?? weather['weather_condition'] ?? '')
            .toString()
            .toLowerCase();
    final rain = weather['precipitation_probability'] ?? 0;
    final windSpeed = weather['wind_speed'] ?? 0;

    if (rain > 60) return Icons.umbrella;
    if (windSpeed > 30) return Icons.air;
    if (condition.contains('clear') || condition.contains('sunny'))
      return Icons.wb_sunny;
    if (condition.contains('rain')) return Icons.umbrella;
    if (condition.contains('cloud')) return Icons.cloud;
    if (condition.contains('storm')) return Icons.thunderstorm;
    return Icons.wb_cloudy;
  }

  void _showWeatherDetailsDialog(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final weather = _weatherData[normalizedDate];

    if (weather == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No weather data for ${DateFormat('MMM dd').format(date)}',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final temp = weather['temperature'] ?? 0;
    final humidity = weather['humidity'] ?? 0;
    final precipitation = weather['precipitation_probability'] ?? 0;
    final windSpeed = weather['wind_speed'] ?? 0;
    final condition =
        weather['condition'] ?? weather['weather_condition'] ?? 'Unknown';

    String aiAdvice = '';
    bool isLoadingAdvice = true;

    showDialog(
      context: context,
      builder: (context) => Theme(
        data: _getDialogTheme(context),
        child: StatefulBuilder(
          builder: (context, setState) {
            // Auto-fetch AI advice when dialog opens
            if (isLoadingAdvice && aiAdvice.isEmpty) {
              _geminiService
                  .getEventPrecautionaryAdvice(
                    activityType: 'outdoor',
                    weather: weather,
                    location: _location,
                    eventTitle: 'Event on ${DateFormat('MMM dd').format(date)}',
                    eventDescription: 'Weather forecast analysis',
                  )
                  .then((advice) {
                    setState(() {
                      aiAdvice = advice;
                      isLoadingAdvice = false;
                    });
                  })
                  .catchError((e) {
                    setState(() {
                      aiAdvice = '⚠️ Unable to generate advice';
                      isLoadingAdvice = false;
                    });
                  });
            }

            return AlertDialog(
              title: Row(
                children: [
                  Icon(_getWeatherIcon(weather), color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Weather Forecast',
                          style: TextStyle(fontSize: 18),
                        ),
                        Text(
                          DateFormat('MMM dd, yyyy').format(date),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _getWeatherIcon(weather),
                            color: Colors.white70,
                            size: 40,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              condition.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildWeatherRow(
                      Icons.thermostat,
                      'Temperature',
                      '${temp.toStringAsFixed(1)}°C',
                    ),
                    const SizedBox(height: 12),
                    _buildWeatherRow(
                      Icons.water_drop,
                      'Humidity',
                      '${humidity.toStringAsFixed(0)}%',
                    ),
                    const SizedBox(height: 12),
                    _buildWeatherRow(
                      Icons.umbrella,
                      'Precipitation',
                      '${precipitation.toStringAsFixed(0)}%',
                    ),
                    const SizedBox(height: 12),
                    _buildWeatherRow(
                      Icons.air,
                      'Wind Speed',
                      '${windSpeed.toStringAsFixed(1)} km/h',
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.psychology,
                          color: Colors.purpleAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'AI Safety Advice',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.purpleAccent,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (isLoadingAdvice)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(
                            color: Colors.purpleAccent,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purple.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.purple.withOpacity(0.5),
                          ),
                        ),
                        child: Text(
                          aiAdvice,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWeatherRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(width: 12),
        Text(
          '$label: ',
          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  ThemeData _getDialogTheme(BuildContext context) {
    final baseTheme = ThemeData.dark();
    return baseTheme.copyWith(
      primaryColor: const Color(0xFF8FC998),
      scaffoldBackgroundColor: Colors.transparent,
      dialogBackgroundColor: const Color(0xFF2B5876).withOpacity(0.95),
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: const Color(0xFF8FC998),
        secondary: const Color(0xFF4E7A8C),
        surface: const Color(0xFF3E6C84),
        onSurface: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF8FC998)),
        ),
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        fillColor: Colors.white.withOpacity(0.1),
        filled: true,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: Colors.white70),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF8FC998),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withOpacity(0.5)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF2B5876).withOpacity(0.95),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
      ),
    );
  }

  void _showCreateEventDialog() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final locationController = TextEditingController(text: _location);
    DateTime? selectedDate;
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    String activityType = 'outdoor';
    String safetyLevel = '';
    bool showSuggestions = false;
    String aiAdvice = '';
    bool isLoadingAdvice = false;
    List<Map<String, dynamic>> availableUsers = [];
    List<int> selectedUserIds = [];

    showDialog(
      context: context,
      builder: (context) => Theme(
        data: _getDialogTheme(context),
        child: StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Create Event'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: activityType,
                    decoration: const InputDecoration(
                      labelText: 'Activity Type',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'outdoor',
                        child: Text('Outdoor'),
                      ),
                      DropdownMenuItem(value: 'indoor', child: Text('Indoor')),
                      DropdownMenuItem(value: 'sports', child: Text('Sports')),
                      DropdownMenuItem(value: 'social', child: Text('Social')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => activityType = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: locationController,
                    decoration: InputDecoration(
                      labelText: 'Location',
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.my_location),
                        onPressed: () {
                          locationController.text = _location;
                        },
                      ),
                    ),
                    onChanged: (value) {
                      _location = value;
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: dialogContext,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        builder: (context, child) => Theme(
                          data: _getDialogTheme(context),
                          child: child!,
                        ),
                      );
                      if (date != null) {
                        setDialogState(() {
                          selectedDate = date;
                          final weather =
                              _weatherData[DateTime(
                                date.year,
                                date.month,
                                date.day,
                              )];
                          if (weather != null) {
                            safetyLevel = _calculateSafetyLevel(
                              weather,
                              activityType,
                            );
                          }
                        });
                      }
                    },
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      selectedDate != null
                          ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                          : 'Select Date',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  if (safetyLevel.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getSafetyColor(safetyLevel).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _getSafetyColor(safetyLevel)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            safetyLevel == 'Safe'
                                ? Icons.check_circle
                                : safetyLevel == 'Moderate'
                                ? Icons.warning
                                : Icons.cancel,
                            color: _getSafetyColor(safetyLevel),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Safety Level: $safetyLevel',
                              style: TextStyle(
                                color: _getSafetyColor(safetyLevel),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: selectedDate != null
                        ? () async {
                            final weather =
                                _weatherData[DateTime(
                                  selectedDate!.year,
                                  selectedDate!.month,
                                  selectedDate!.day,
                                )];
                            if (weather == null) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                const SnackBar(
                                  content: Text('No weather data available'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                              return;
                            }

                            setDialogState(() => isLoadingAdvice = true);
                            try {
                              final advice = await _geminiService
                                  .getEventPrecautionaryAdvice(
                                    activityType: activityType,
                                    weather: weather,
                                    location: locationController.text,
                                    eventTitle: titleController.text,
                                    eventDescription:
                                        descriptionController.text,
                                  );
                              setDialogState(() {
                                aiAdvice = advice;
                                isLoadingAdvice = false;
                              });
                            } catch (e) {
                              setDialogState(() => isLoadingAdvice = false);
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(
                                  content: Text('Failed to get advice: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        : null,
                    icon: isLoadingAdvice
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.psychology),
                    label: const Text('Get AI Safety Advice'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  if (aiAdvice.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.purple.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.purple.withOpacity(0.5),
                        ),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.psychology,
                                color: Colors.purpleAccent,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'AI Safety Advice',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purpleAccent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            aiAdvice,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      setDialogState(() => showSuggestions = true);
                      try {
                        final startDate = DateTime.now();
                        final endDate = DateTime.now().add(
                          const Duration(days: 14),
                        );

                        final suggestions = await _weatherService
                            .getOptimizedDates(
                              eventUuid:
                                  'temp-${DateTime.now().millisecondsSinceEpoch}',
                              startDate: startDate,
                              endDate: endDate,
                              startTime: '14:00',
                              durationHours: 3,
                              lat: _lat,
                              lng: _lng,
                            );

                        setDialogState(() {
                          _aiSuggestions = suggestions.take(3).toList();
                        });
                      } catch (e) {
                        setDialogState(() => showSuggestions = false);
                      }
                    },
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Get AI Date Suggestions'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  if (showSuggestions && _aiSuggestions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.lightbulb,
                                color: Colors.lightBlueAccent,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'AI Recommendations',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.lightBlueAccent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ..._aiSuggestions.map((suggestion) {
                            final date = DateTime.parse(suggestion['date']);
                            final confidence = suggestion['confidence'] ?? 85;
                            final suitability =
                                suggestion['suitability'] ?? '8.5';
                            final riskLevel =
                                suggestion['risk_level'] ?? 'safe';

                            // Determine color based on risk level
                            Color cardColor;
                            Color badgeColor;
                            String badgeText;

                            if (riskLevel == 'safe') {
                              cardColor = Colors.green.withOpacity(0.2);
                              badgeColor = Colors.greenAccent;
                              badgeText = 'Recommended';
                            } else if (riskLevel == 'caution') {
                              cardColor = Colors.orange.withOpacity(0.2);
                              badgeColor = Colors.orangeAccent;
                              badgeText = 'Acceptable';
                            } else {
                              cardColor = Colors.red.withOpacity(0.2);
                              badgeColor = Colors.redAccent;
                              badgeText = 'Not Ideal';
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: InkWell(
                                onTap: () {
                                  setDialogState(() {
                                    selectedDate = date;
                                    final weather =
                                        _weatherData[DateTime(
                                          date.year,
                                          date.month,
                                          date.day,
                                        )];
                                    if (weather != null) {
                                      safetyLevel = _calculateSafetyLevel(
                                        weather,
                                        activityType,
                                      );
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: cardColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: selectedDate == date
                                          ? badgeColor
                                          : Colors.white.withOpacity(0.2),
                                      width: 2,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            DateFormat('MMM dd').format(date),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: badgeColor.withOpacity(
                                                0.3,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              badgeText,
                                              style: TextStyle(
                                                color: badgeColor,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle_outline,
                                            size: 14,
                                            color: Colors.white70,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Confidence: $confidence%',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.9,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Icon(
                                            Icons.star_outline,
                                            size: 14,
                                            color: Colors.white70,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Rating: $suitability/10',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.9,
                                              ),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: dialogContext,
                              initialTime: TimeOfDay.now(),
                              builder: (context, child) => Theme(
                                data: _getDialogTheme(context),
                                child: child!,
                              ),
                            );
                            if (time != null) {
                              setDialogState(() => startTime = time);
                            }
                          },
                          icon: const Icon(Icons.access_time),
                          label: Text(
                            startTime != null
                                ? startTime!.format(context)
                                : 'Start Time',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final time = await showTimePicker(
                              context: dialogContext,
                              initialTime: TimeOfDay.now(),
                              builder: (context, child) => Theme(
                                data: _getDialogTheme(context),
                                child: child!,
                              ),
                            );
                            if (time != null) {
                              setDialogState(() => endTime = time);
                            }
                          },
                          icon: const Icon(Icons.access_time),
                          label: Text(
                            endTime != null
                                ? endTime!.format(context)
                                : 'End Time',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final response = await _eventService
                            .getAvailableUsers();
                        setDialogState(() {
                          availableUsers = response;
                        });
                        if (response.isEmpty) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(
                              content: Text('No users available to add'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Failed to load users: ${e.toString()}',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.person_add),
                    label: const Text('Add Participants'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                  if (availableUsers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Participants:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...availableUsers.map((user) {
                            final isSelected = selectedUserIds.contains(
                              user['id'],
                            );
                            return CheckboxListTile(
                              title: Text(
                                user['name'] ?? 'User',
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                user['email'] ?? '',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                              value: isSelected,
                              activeColor: const Color(0xFF8FC998),
                              checkColor: Colors.black,
                              dense: true,
                              onChanged: (value) {
                                setDialogState(() {
                                  if (value == true) {
                                    selectedUserIds.add(user['id']);
                                  } else {
                                    selectedUserIds.remove(user['id']);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (titleController.text.isEmpty) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a title'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  try {
                    final eventData = await _eventService.createEvent(
                      title: titleController.text,
                      description: descriptionController.text,
                      activityType: activityType,
                      lat: _lat,
                      lng: _lng,
                      locationName: locationController.text,
                      finalDate: selectedDate,
                      startTime: startTime,
                      endTime: endTime,
                    );

                    print('✅ Event created: ${eventData['uuid']}');
                    print(
                      '📋 Adding ${selectedUserIds.length} participants...',
                    );

                    if (selectedUserIds.isNotEmpty) {
                      int successCount = 0;
                      int failCount = 0;

                      for (final userId in selectedUserIds) {
                        try {
                          await _eventService.addParticipant(
                            eventData['uuid'],
                            userId,
                          );
                          successCount++;
                          print(
                            '✅ Added participant $userId ($successCount/${selectedUserIds.length})',
                          );
                        } catch (e) {
                          failCount++;
                          print('❌ Failed to add participant $userId: $e');
                          // Continue with other participants
                        }
                      }

                      print(
                        '📊 Participants: $successCount added, $failCount failed',
                      );
                    }

                    Navigator.pop(dialogContext);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Event created successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                      _loadEvents();
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Failed: ${e.toString().replaceAll('Exception: ', '')}',
                        ),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 5),
                      ),
                    );
                  }
                },
                child: const Text('Create'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditEventDialog(Map<String, dynamic> event) {
    final titleController = TextEditingController(text: event['title']);
    final descriptionController = TextEditingController(
      text: event['description'],
    );
    final locationController = TextEditingController(
      text: event['location']?['name'],
    );
    List<Map<String, dynamic>> participants = [];
    List<Map<String, dynamic>> availableUsers = [];
    bool isLoadingParticipants = false;

    showDialog(
      context: context,
      builder: (context) => Theme(
        data: _getDialogTheme(context),
        child: StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: const Text('Edit Event'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: locationController,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text(
                    'Manage Participants',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      setDialogState(() => isLoadingParticipants = true);
                      try {
                        final eventData = await _eventService.getEvent(
                          event['uuid'],
                        );
                        final users = await _eventService.getAvailableUsers();

                        setDialogState(() {
                          participants = List<Map<String, dynamic>>.from(
                            eventData['participants'] ?? [],
                          );
                          availableUsers = users;
                          isLoadingParticipants = false;
                        });
                      } catch (e) {
                        setDialogState(() => isLoadingParticipants = false);
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(
                            content: Text('Error: ${e.toString()}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.people),
                    label: const Text('Load Participants'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 45),
                    ),
                  ),
                  if (isLoadingParticipants)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  if (participants.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Current Participants:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...participants.map((participant) {
                            return ListTile(
                              dense: true,
                              title: Text(
                                participant['name'] ?? 'User',
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                participant['email'] ?? '',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () async {
                                  try {
                                    final participantId = participant['id'];
                                    if (participantId != null) {
                                      await _eventService.removeParticipant(
                                        event['uuid'],
                                        participantId,
                                      );
                                      setDialogState(() {
                                        participants.removeWhere(
                                          (p) => p['id'] == participantId,
                                        );
                                      });
                                      ScaffoldMessenger.of(
                                        dialogContext,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Participant removed'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    ScaffoldMessenger.of(
                                      dialogContext,
                                    ).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: ${e.toString()}'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                  if (availableUsers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Add New Participants:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...availableUsers.map((user) {
                            final isAlreadyParticipant = participants.any(
                              (p) => p['email'] == user['email'],
                            );
                            return ListTile(
                              dense: true,
                              title: Text(
                                user['name'] ?? 'User',
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                user['email'] ?? '',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                              trailing: isAlreadyParticipant
                                  ? const Icon(Icons.check, color: Colors.green)
                                  : IconButton(
                                      icon: const Icon(
                                        Icons.add_circle,
                                        color: Colors.green,
                                      ),
                                      onPressed: () async {
                                        try {
                                          await _eventService.addParticipant(
                                            event['uuid'],
                                            user['id'],
                                          );
                                          final eventData = await _eventService
                                              .getEvent(event['uuid']);
                                          setDialogState(() {
                                            participants =
                                                List<Map<String, dynamic>>.from(
                                                  eventData['participants'] ??
                                                      [],
                                                );
                                          });
                                          ScaffoldMessenger.of(
                                            dialogContext,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Participant added',
                                              ),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        } catch (e) {
                                          ScaffoldMessenger.of(
                                            dialogContext,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Error: ${e.toString()}',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    await _eventService.updateEvent(
                      eventUuid: event['uuid'],
                      title: titleController.text,
                      description: descriptionController.text,
                      locationName: locationController.text,
                      lat: event['location']?['lat'] ?? _lat,
                      lng: event['location']?['lng'] ?? _lng,
                    );

                    Navigator.pop(context);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Event updated successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                      _loadEvents();
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getEventsForDay(DateTime day) {
    return _events.where((event) {
      if (event['final_date'] == null) return false;
      try {
        final eventDate = DateTime.parse(event['final_date']);
        return isSameDay(eventDate, day);
      } catch (e) {
        return false;
      }
    }).toList();
  }

  Widget _buildCalendarCell(
    DateTime day,
    Map<String, dynamic>? weather,
    bool isSelected,
    bool isToday,
  ) {
    final hasEvents = _getEventsForDay(day).isNotEmpty;
    final weatherIcon = weather != null ? _getWeatherIcon(weather) : null;

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF4A90A4)
            : isToday
            ? const Color(0xFF4A90A4).withOpacity(0.5)
            : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (hasEvents)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Color(0xFF66FFB2),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
          if (weatherIcon != null)
            Positioned(
              top: 2,
              right: 2,
              child: Icon(
                weatherIcon,
                color: Colors.white.withOpacity(0.8),
                size: 14,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2B5876), Color(0xFF4E7A8C), Color(0xFF8FC998)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Events Calendar',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle, color: Colors.white),
              onPressed: _showCreateEventDialog,
              tooltip: 'Create Event',
            ),
            IconButton(
              tooltip: 'Toggle Calendar View',
              icon: Icon(
                _calendarFormat == CalendarFormat.month
                    ? Icons.calendar_view_week_outlined
                    : Icons.calendar_view_month_outlined,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _calendarFormat = _calendarFormat == CalendarFormat.month
                      ? CalendarFormat.week
                      : CalendarFormat.month;
                });
              },
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _buildCalendar(),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.event, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Events on ${DateFormat.yMMMd().format(_selectedDate)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(child: _buildEventList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: TableCalendar<Map<String, dynamic>>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
              calendarFormat: _calendarFormat,
              eventLoader: _getEventsForDay,
              startingDayOfWeek: StartingDayOfWeek.monday,
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDate = selectedDay;
                  _focusedDay = focusedDay;
                });
                _showWeatherDetailsDialog(selectedDay);
              },
              onFormatChanged: (format) {
                if (_calendarFormat != format) {
                  setState(() => _calendarFormat = format);
                }
              },
              onPageChanged: (focusedDay) => _focusedDay = focusedDay,
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  final normalizedDay = DateTime(day.year, day.month, day.day);
                  final weather = _weatherData[normalizedDay];
                  return _buildCalendarCell(day, weather, false, false);
                },
                selectedBuilder: (context, day, focusedDay) {
                  final normalizedDay = DateTime(day.year, day.month, day.day);
                  final weather = _weatherData[normalizedDay];
                  return _buildCalendarCell(day, weather, true, false);
                },
                todayBuilder: (context, day, focusedDay) {
                  final normalizedDay = DateTime(day.year, day.month, day.day);
                  final weather = _weatherData[normalizedDay];
                  return _buildCalendarCell(day, weather, false, true);
                },
              ),
              daysOfWeekHeight: 30,
              rowHeight: 48,
              calendarStyle: CalendarStyle(
                cellMargin: const EdgeInsets.all(4),
                defaultTextStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
                weekendTextStyle: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
                outsideTextStyle: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 13,
                ),
                todayDecoration: BoxDecoration(
                  color: const Color(0xFF4A90A4).withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: Color(0xFF4A90A4),
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: Color(0xFF66FFB2),
                  shape: BoxShape.circle,
                ),
                markerSize: 5,
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: Colors.white,
                  size: 20,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: Colors.white,
                  size: 20,
                ),
                headerPadding: EdgeInsets.symmetric(vertical: 8),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                weekendStyle: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEventList() {
    final eventsForDay = _getEventsForDay(_selectedDate);

    if (_isLoadingEvents) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (eventsForDay.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy_outlined,
              color: Colors.white.withOpacity(0.7),
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'No Events on this Day',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _showCreateEventDialog,
              icon: const Icon(Icons.add),
              label: const Text('Create Event'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8FC998),
                foregroundColor: Colors.black,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
      itemCount: eventsForDay.length,
      itemBuilder: (context, index) => _buildEventCard(eventsForDay[index]),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final isCreator = event['is_creator'] ?? false;
    final title = event['title'] ?? 'Untitled Event';
    final description = event['description'] ?? '';
    final activityType = event['activity_type'] ?? 'outdoor';
    final status = event['status'] ?? 'draft';
    final participantsCount = event['participants_count'] ?? 0;
    final locationName = event['location']?['name'] ?? 'Unknown Location';
    // final finalDate = event['final_date']; // TODO: Use for finalized event display

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      activityType == 'outdoor'
                          ? Icons.park
                          : Icons.sports_basketball,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            if (isCreator)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.purple,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'ORGANIZER',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: Colors.white70),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      locationName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                  Icon(Icons.people, size: 14, color: Colors.white70),
                  const SizedBox(width: 4),
                  Text(
                    '$participantsCount',
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (isCreator)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showEditEventDialog(event),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit Event'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _joinEvent(event['uuid']),
                    icon: const Icon(Icons.person_add, size: 16),
                    label: const Text('Join Event'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8FC998),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'draft':
        return Colors.grey;
      case 'voting':
        return Colors.orange;
      case 'scheduled':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
