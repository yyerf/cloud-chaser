import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class WeatherCalendarWidget extends StatefulWidget {
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;
  final Map<DateTime, Map<String, dynamic>> weatherData;
  final bool isOrganizer;

  const WeatherCalendarWidget({
    super.key,
    this.selectedDate,
    required this.onDateSelected,
    required this.weatherData,
    this.isOrganizer = false,
  });

  @override
  State<WeatherCalendarWidget> createState() => _WeatherCalendarWidgetState();
}

class _WeatherCalendarWidgetState extends State<WeatherCalendarWidget> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.selectedDate ?? DateTime.now();
    _selectedDay = widget.selectedDate;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Card(
          elevation: 4,
          margin: const EdgeInsets.all(8),
          child: TableCalendar(
            firstDay: DateTime.now().subtract(const Duration(days: 30)),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              widget.onDateSelected(selectedDay);
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarStyle: CalendarStyle(
              markersMaxCount: 1,
              markerDecoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: widget.isOrganizer ? Colors.purple : Colors.blue,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: widget.isOrganizer
                    ? Colors.purple.withOpacity(0.3)
                    : Colors.blue.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              outsideDaysVisible: false,
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonDecoration: BoxDecoration(
                color: widget.isOrganizer ? Colors.purple : Colors.blue,
                borderRadius: BorderRadius.circular(20),
              ),
              formatButtonTextStyle: const TextStyle(color: Colors.white),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final weather = _getWeatherForDate(date);
                if (weather != null) {
                  return Positioned(
                    bottom: 1,
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Text(
                        weather['icon'] ?? '🌤️',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                }
                return null;
              },
              defaultBuilder: (context, date, _) {
                final weather = _getWeatherForDate(date);
                if (weather != null) {
                  return Stack(
                    children: [
                      Center(
                        child: Text(
                          '${date.day}',
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Text(
                          weather['icon'] ?? '🌤️',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ],
                  );
                }
                return null;
              },
            ),
          ),
        ),
        if (_selectedDay != null) _buildWeatherDetails(_selectedDay!),
      ],
    );
  }

  Map<String, dynamic>? _getWeatherForDate(DateTime date) {
    for (var entry in widget.weatherData.entries) {
      if (isSameDay(entry.key, date)) {
        return entry.value;
      }
    }
    return null;
  }

  Widget _buildWeatherDetails(DateTime date) {
    final weather = _getWeatherForDate(date);

    if (weather == null) {
      return Card(
        margin: const EdgeInsets.all(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 8),
              Text(
                'No weather data available for ${DateFormat('MMM d, yyyy').format(date)}',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(date),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  weather['icon'] ?? '🌤️',
                  style: const TextStyle(fontSize: 32),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeatherMetric(
                  icon: Icons.thermostat,
                  label: 'Temperature',
                  value: '${weather['temperature']?.toStringAsFixed(1) ?? '--'}°C',
                  color: Colors.orange,
                ),
                _buildWeatherMetric(
                  icon: Icons.water_drop,
                  label: 'Humidity',
                  value: '${weather['humidity'] ?? '--'}%',
                  color: Colors.blue,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeatherMetric(
                  icon: Icons.air,
                  label: 'Wind Speed',
                  value: '${weather['wind_speed']?.toStringAsFixed(1) ?? '--'} km/h',
                  color: Colors.teal,
                ),
                _buildWeatherMetric(
                  icon: Icons.umbrella,
                  label: 'Rain Chance',
                  value: '${weather['precipitation_probability'] ?? '--'}%',
                  color: Colors.indigo,
                ),
              ],
            ),
            if (weather['description'] != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        weather['description'],
                        style: const TextStyle(color: Colors.blue),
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

  Widget _buildWeatherMetric({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
