import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/weather_service.dart';
import '../widgets/weather_calendar_widget.dart';

class EventCalendarScreen extends StatefulWidget {
  final Map<String, dynamic> user;

  const EventCalendarScreen({super.key, required this.user});

  @override
  State<EventCalendarScreen> createState() => _EventCalendarScreenState();
}

class _EventCalendarScreenState extends State<EventCalendarScreen> {
  final WeatherService _weatherService = WeatherService();
  DateTime? _selectedDate;
  Map<DateTime, Map<String, dynamic>> _weatherData = {};
  bool _isLoading = false;
  List<Map<String, dynamic>> _optimizedDates = [];
  bool _showOptimizer = false;

  // Mock location - In production, this would come from event data
  final double _lat = 33.7701;
  final double _lng = -118.1937;

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final startDate = DateTime.now();
      final endDate = DateTime.now().add(const Duration(days: 30));

      final weatherData = await _weatherService.getWeatherForRange(
        lat: _lat,
        lng: _lng,
        startDate: startDate,
        endDate: endDate,
      );

      setState(() {
        _weatherData = weatherData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load weather data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _runDateOptimizer() async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a start date first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _showOptimizer = true;
    });

    try {
      final endDate = _selectedDate!.add(const Duration(days: 14));

      final optimizedDates = await _weatherService.getOptimizedDates(
        eventUuid: 'mock-event-uuid', // In production, use actual event UUID
        startDate: _selectedDate!,
        endDate: endDate,
        startTime: '14:00',
        durationHours: 3,
      );

      setState(() {
        _optimizedDates = optimizedDates;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to optimize dates: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Calendar'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWeatherData,
            tooltip: 'Refresh Weather Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.event, color: Colors.purple, size: 28),
                        const SizedBox(width: 8),
                        const Text(
                          'Smart Date Selection',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  WeatherCalendarWidget(
                    selectedDate: _selectedDate,
                    onDateSelected: (date) {
                      setState(() {
                        _selectedDate = date;
                      });
                    },
                    weatherData: _weatherData,
                    isOrganizer: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _runDateOptimizer,
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text('Run Smart Date Optimizer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'AI-powered date recommendations based on weather and participant preferences',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  if (_showOptimizer && _optimizedDates.isNotEmpty) ...[
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.stars, color: Colors.amber, size: 24),
                          const SizedBox(width: 8),
                          const Text(
                            'Recommended Dates',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _optimizedDates.length,
                      itemBuilder: (context, index) {
                        final recommendation = _optimizedDates[index];
                        return _buildRecommendationCard(recommendation, index + 1);
                      },
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> recommendation, int rank) {
    final date = DateTime.parse(recommendation['date']);
    final score = recommendation['score'] as double;
    final weather = recommendation['weather'] as Map<String, dynamic>;
    final availability = recommendation['participant_availability'] as Map<String, dynamic>;
    final riskFactors = recommendation['risk_factors'] as List<dynamic>;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: _getScoreColor(score),
                      child: Text(
                        '#$rank',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE, MMM d').format(date),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Score: ${score.toStringAsFixed(1)}/100',
                          style: TextStyle(
                            fontSize: 14,
                            color: _getScoreColor(score),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  weather['icon'] ?? '🌤️',
                  style: const TextStyle(fontSize: 32),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetric('🌡️', '${weather['temperature']?.toStringAsFixed(1)}°C'),
                _buildMetric('💧', '${weather['humidity']}%'),
                _buildMetric('💨', '${weather['wind_speed']?.toStringAsFixed(1)} km/h'),
                _buildMetric('☔', '${weather['precipitation_probability']}%'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.people, color: Colors.blue, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Availability: ${availability['available']}/${availability['total']} participants',
                    style: const TextStyle(color: Colors.blue),
                  ),
                ],
              ),
            ),
            if (riskFactors.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        riskFactors.join(', '),
                        style: const TextStyle(color: Colors.orange),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String emoji, String value) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }
}
